#!/usr/bin/env bash
# Build the rtw-core workspace crate (rust/crates/core) for the kernel Kbuild
# link or for host tooling/tests.
#
# Kernel mode (--kernel) produces, in --out:
#   librtw_core.rlib      — the metadata Kbuild units resolve via
#                           `--extern rtw_core=…` (wired in the top Makefile)
#   rtw_core_kbuild.o     — the crate's codegen object, linked into 88x2bu.ko
#                           so the module carries a single copy of the types
#
# The kernel-mode flags mirror the rustc invocation kbuild uses for rust/*.rs
# objects (rust_common_cmd in the pinned kernel's scripts/Makefile.build) so
# ABI/codegen settings match the consuming units. RUSTC_BOOTSTRAP mirrors the
# kernel Makefile's own export (stable rustc 1.83 accepts -Z only with it).
#
# Host mode (--host) builds a plain rlib against the sysroot core for
# tests/host and cargo tooling.
set -euo pipefail

mode=kernel
kdir=
srcdir=
out=

while [ $# -gt 0 ]; do
	case "$1" in
	--kernel | --host)
		mode="${1#--}"
		;;
	--kdir)
		kdir="$2"
		shift
		;;
	--src)
		srcdir="$2"
		shift
		;;
	--out)
		out="$2"
		shift
		;;
	*)
		echo "rust-core-build: unknown argument: $1" >&2
		exit 2
		;;
	esac
	shift
done

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
: "${srcdir:=$root/rust/crates/core/src}"
: "${out:=$(dirname "$srcdir")/build}"
lib_rs="$srcdir/lib.rs"

[ -f "$lib_rs" ] || {
	echo "rust-core-build: crate source not found: $lib_rs" >&2
	exit 1
}

mkdir -p "$out"

if [ "$mode" = host ]; then
	rustc --edition=2021 --crate-type rlib --crate-name rtw_core \
		-C opt-level=2 -o "$out/librtw_core.rlib" "$lib_rs"
	exit 0
fi

[ -n "$kdir" ] || {
	echo "rust-core-build: --kdir is required in --kernel mode" >&2
	exit 2
}
[ -f "$kdir/scripts/target.json" ] || {
	echo "rust-core-build: kernel target spec not found: $kdir/scripts/target.json" >&2
	exit 1
}

: "${RUSTC_BOOTSTRAP:=1}"
export RUSTC_BOOTSTRAP

rlib="$out/librtw_core.rlib"
rustc --edition=2021 --crate-type rlib --crate-name rtw_core \
	--target="$kdir/scripts/target.json" \
	--sysroot=/dev/null -L "$kdir/rust" \
	-Cpanic=abort -Cembed-bitcode=n -Clto=n -Cforce-unwind-tables=n \
	-Ccodegen-units=1 -Csymbol-mangling-version=v0 -Crelocation-model=static \
	-Zfunction-sections=n \
	-Ctarget-feature=-sse,-sse2,-sse3,-ssse3,-sse4.1,-sse4.2,-avx,-avx2 \
	-Zcf-protection=branch -Zno-jump-tables -Ztune-cpu=generic \
	-Cno-redzone=y -Ccode-model=kernel -Zfunction-return=thunk-extern \
	-Zpatchable-function-entry=16,16 \
	-Copt-level=2 -Cdebug-assertions=n -Coverflow-checks=y \
	-o "$rlib" "$lib_rs"

# Single codegen unit (see -Ccodegen-units=1): the rlib must hold exactly one
# object member, which we link into the module so the linked code is produced
# by the same rustc invocation as the metadata the dependents compiled against.
cgus="$(ar t "$rlib" | grep '\.o$' || true)"
[ "$(printf '%s\n' "$cgus" | grep -c .)" -eq 1 ] || {
	echo "rust-core-build: expected exactly one codegen object in $rlib, got:" >&2
	printf '%s\n' "$cgus" >&2
	exit 1
}
ar p "$rlib" "$cgus" > "$out/rtw_core_kbuild.o"
