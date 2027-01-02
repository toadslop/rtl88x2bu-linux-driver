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
# The kernel-mode rustc flags are NOT hardcoded here: the Makefile rule exports
# RTW_CORE_KBUILD_RUSTFLAGS from the same kbuild variables the module's rust
# units compile with ($(KBUILD_RUSTFLAGS) $(KBUILD_RUSTFLAGS_MODULE)
# $(RUSTFLAGS_MODULE)), so kernel-config/arch changes (IBT, rethunk,
# overflow-checks, opt-level, …) flow through. This script only owns the flags
# kbuild's rust_common_cmd would supply for a crate root (--edition,
# --target/--sysroot/-L for the kernel's core, --crate-type/--crate-name) and
# strips any overlapping flags from the passed set.
#
# Host mode (--host) builds a plain rlib against the sysroot core for
# tests/host and cargo tooling.
set -euo pipefail

mode=kernel
emit=all
kdir=
srcdir=
out=

while [ $# -gt 0 ]; do
	case "$1" in
	--kernel | --host)
		mode="${1#--}"
		;;
	--emit)
		emit="$2"
		shift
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

case "${emit}" in
rlib | obj | all) ;;
*)
	echo "rust-core-build: --emit must be rlib, obj, or all (got ${emit})" >&2
	exit 2
	;;
esac

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
: "${srcdir:=$root/rust/crates/core/src}"
: "${out:=$(dirname "$srcdir")/build}"
lib_rs="$srcdir/lib.rs"

[ -f "$lib_rs" ] || {
	echo "rust-core-build: crate source not found: $lib_rs" >&2
	exit 1
}

mkdir -p "$out"
rlib="$out/librtw_core.rlib"

if [ "$mode" = host ]; then
	if [ "${emit}" != obj ]; then
		rustc --edition=2021 --crate-type rlib --crate-name rtw_core \
			-C opt-level=2 -o "$rlib" "$lib_rs"
	fi
	if [ "${emit}" = obj ]; then
		echo "rust-core-build: --emit obj has no meaning in --host mode" >&2
		exit 2
	fi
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

if [ "${emit}" != obj ]; then
	[ -n "${RTW_CORE_KBUILD_RUSTFLAGS:-}" ] || {
		echo "rust-core-build: RTW_CORE_KBUILD_RUSTFLAGS is not set;" >&2
		echo "  invoke via the kbuild rule in the top-level Makefile (it exports" >&2
		echo "  \$(KBUILD_RUSTFLAGS) \$(KBUILD_RUSTFLAGS_MODULE) \$(RUSTFLAGS_MODULE))" >&2
		exit 1
	}

	# Flags this script owns (kbuild's rust_common_cmd equivalents for a crate
	# root); drop them from the passed set to avoid duplicates and relative
	# paths tied to the kernel build directory.
	own_re='^(--target=|--edition|--sysroot=|-L|--crate-type|--crate-name|-o$|-o=|--emit=|--extern=)'
	extra=()
	for flag in ${RTW_CORE_KBUILD_RUSTFLAGS}; do
		[[ "$flag" =~ $own_re ]] || extra+=("$flag")
	done

	: "${RUSTC_BOOTSTRAP:=1}"
	export RUSTC_BOOTSTRAP

	rustc --edition=2021 --crate-type rlib --crate-name rtw_core \
		--target="$kdir/scripts/target.json" \
		--sysroot=/dev/null -L "$kdir/rust" \
		"${extra[@]}" \
		-o "$rlib" "$lib_rs"
fi

if [ "${emit}" != rlib ]; then
	# Single codegen unit (KBUILD_RUSTFLAGS sets -Ccodegen-units=1): the rlib
	# must hold exactly one object member, which we link into the module so the
	# linked code is produced by the same rustc invocation as the metadata the
	# dependent units compiled against.
	cgus="$(ar t "$rlib" | grep '\.o$' || true)"
	[ "$(printf '%s\n' "$cgus" | grep -c .)" -eq 1 ] || {
		echo "rust-core-build: expected exactly one codegen object in $rlib, got:" >&2
		printf '%s\n' "$cgus" >&2
		exit 1
	}
	ar p "$rlib" "$cgus" > "$out/rtw_core_kbuild.o"
fi
