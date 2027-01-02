#!/usr/bin/env bash
# Build a workspace crate (rust/crates/<crate>) for the kernel Kbuild link or
# for host tooling/tests.
#
# Kernel mode (--kernel) produces, in --out:
#   lib<crate>.rlib        — the metadata Kbuild units resolve via
#                            `--extern <crate>=…` (wired in the top Makefile)
#   <crate>_kbuild.o       — the crate's codegen object, linked into 88x2bu.ko
#                            so the module carries a single copy of the types
#
# The kernel-mode rustc flags are NOT hardcoded here: the Makefile rule exports
# <CRATE>_KBUILD_RUSTFLAGS from the same kbuild variables the module's rust
# units compile with ($(KBUILD_RUSTFLAGS) $(KBUILD_RUSTFLAGS_MODULE)
# $(RUSTFLAGS_MODULE)), so kernel-config/arch changes (IBT, rethunk,
# overflow-checks, opt-level, …) flow through. This script only owns the flags
# kbuild's rust_common_cmd would supply for a crate root (--edition,
# --target/--sysroot/-L for the kernel's core, --crate-type/--crate-name) and
# strips any overlapping flags from the passed set.
#
# Host mode (--host) builds a plain rlib against the sysroot core for
# tests/host and cargo tooling.
#
# Multi-crate (C-01 follow-up, #2400): `--crate <name>` selects the workspace
# crate root rust/crates/<name>/src/lib.rs (default rtw_core for backward
# compatibility). `--dep name=path` (repeatable) appends `--extern name=path`
# so a crate can resolve earlier workspace crates; deps are never stripped
# from the passed flag set.
set -euo pipefail

mode=kernel
emit=all
kdir=
srcdir=
out=
crate=rtw_core
deps=()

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
	--crate)
		crate="$2"
		shift
		;;
	--dep)
		deps+=("$2")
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
: "${srcdir:=$root/rust/crates/${crate#rtw_}/src}"
: "${out:=$(dirname "$srcdir")/build}"
lib_rs="$srcdir/lib.rs"

[ -f "$lib_rs" ] || {
	echo "rust-core-build: crate source not found: $lib_rs" >&2
	exit 1
}

mkdir -p "$out"
rlib="$out/lib${crate}.rlib"
obj="$out/${crate}_kbuild.o"

dep_args=()
for dep in ${deps[@]+"${deps[@]}"}; do
	dep_args+=(--extern "$dep")
done

if [ "$mode" = host ]; then
	if [ "${emit}" != obj ]; then
		rustc --edition=2021 --crate-type rlib --crate-name "$crate" \
			-C opt-level=2 "${dep_args[@]}" -o "$rlib" "$lib_rs"
	fi
	if [ "${emit}" = obj ]; then
		echo "rust-core-build: --emit obj has no meaning in --host mode" >&2
		exit 2
	fi
	exit 0
fi

flags_var="$(printf '%s' "$crate" | tr '[:lower:]-' '[:upper:]_')_KBUILD_RUSTFLAGS"

[ -n "$kdir" ] || {
	echo "rust-core-build: --kdir is required in --kernel mode" >&2
	exit 2
}
[ -f "$kdir/scripts/target.json" ] || {
	echo "rust-core-build: kernel target spec not found: $kdir/scripts/target.json" >&2
	exit 1
}

if [ "${emit}" != obj ]; then
	[ -n "${!flags_var:-}" ] || {
		echo "rust-core-build: ${flags_var} is not set;" >&2
		echo "  invoke via the kbuild rule in the top-level Makefile (it exports" >&2
		echo "  \$(KBUILD_RUSTFLAGS) \$(KBUILD_RUSTFLAGS_MODULE) \$(RUSTFLAGS_MODULE))" >&2
		exit 1
	}

	# Flags this script owns (kbuild's rust_common_cmd equivalents for a crate
	# root); drop them from the passed set to avoid duplicates and relative
	# paths tied to the kernel build directory. Crate-to-crate deps travel via
	# --dep, never via the passed kbuild flag set.
	own_re='^(--target=|--edition|--sysroot=|-L|--crate-type|--crate-name|-o$|-o=|--emit=|--extern=)'
	extra=()
	for flag in ${!flags_var}; do
		[[ "$flag" =~ $own_re ]] || extra+=("$flag")
	done

	: "${RUSTC_BOOTSTRAP:=1}"
	export RUSTC_BOOTSTRAP

	rustc --edition=2021 --crate-type rlib --crate-name "$crate" \
		--target="$kdir/scripts/target.json" \
		--sysroot=/dev/null -L "$kdir/rust" \
		"${dep_args[@]}" \
		"${extra[@]}" \
		-o "$rlib" "$lib_rs"
fi

if [ "${emit}" != rlib ]; then
	# Single codegen unit (KBUILD_RUSTFLAGS sets -Ccodegen-units=1): the rlib
	# must hold exactly one object member, which we link into the module so the
	# linked code is produced by the same rustc invocation as the metadata the
	# dependent units compiled against. A crate whose only items are inert
	# (docs, cfg'd-out modules) must still force one codegen object — keep a
	# small codegen-emitting item in its lib.rs so this extraction holds.
	cgus="$(ar t "$rlib" | grep '\.o$' || true)"
	[ "$(printf '%s\n' "$cgus" | grep -c .)" -eq 1 ] || {
		echo "rust-core-build: expected exactly one codegen object in $rlib, got:" >&2
		printf '%s\n' "$cgus" >&2
		exit 1
	}
	ar p "$rlib" "$cgus" > "$obj"
fi
