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
