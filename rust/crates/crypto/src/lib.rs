// SPDX-License-Identifier: GPL-2.0
//! Driver-internal `rtw-crypto` crate: the crypto primitives that lived as
//! per-file Kbuild units under `rust/` (`aes_*`, `sha256*`, `gcmp*`, `ccmp*`,
//! `rtw_crypto_wrap`), moved into the cargo workspace so the standard
//! workspace checks (fmt, clippy, nextest, llvm-cov, audit, Rust Doctor)
//! cover them (issue #2400, slice 1).
//!
//! The kernel build links this crate once via `scripts/rust-core-build.sh
//! --crate rtw_crypto` (see the `RTW_CRYPTO` block in the top-level
//! `Makefile`); the Cargo workspace exists so host tooling can operate on the
//! same source with the `host_crypto_test` stub bindings the L2 differential
//! harness uses. Kbuild stays authoritative for `88x2bu.ko`.
//!
//! Not published to crates.io (`publish = false`): the extern `"C"` surface
//! mirrors `core/crypto/*` ABI decisions and is not a stable public API.

// Kernel builds compile with kbuild's `--sysroot=/dev/null` and no std; host
// cargo builds will run with `--cfg host_crypto_test` (wired by
// rust/crates/.cargo/config.toml in the test-scaffolding PR) and the host
// stubs use `std::os::raw`.
#![cfg_attr(not(host_crypto_test), no_std)]
// Grandfathered lints: the moved Kbuild units predate the workspace and were
// only ever compiled with the per-file advisory clippy allowlist (T20,
// scripts/ci/clippy-check.sh). Tighten per unit in follow-up PRs; do not
// blanket-extend this list to new code.
#![allow(
    dead_code,
    improper_ctypes,
    missing_docs,
    non_camel_case_types,
    non_snake_case,
    non_upper_case_globals,
    unreachable_pub,
    clippy::needless_range_loop,
    clippy::not_unsafe_ptr_arg_deref,
    clippy::result_unit_err
)]

#[cfg(test)]
pub(crate) mod testvec;

pub mod aes_ctr;
pub mod aes_gcm;
pub mod aes_internal;
pub mod aes_internal_enc;
pub mod aes_omac1;
pub mod gcmp;
pub mod sha256;
pub mod sha256_internal;
pub mod sha256_prf;
