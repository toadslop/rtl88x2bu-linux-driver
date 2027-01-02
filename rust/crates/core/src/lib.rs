// SPDX-License-Identifier: GPL-2.0
//! Driver-internal `rtw-core` crate: the shared domain-type surface that used
//! to live in `rust/domain/types.rs` and was `#[path]`-duplicated into every
//! Kbuild unit that needed it.
//!
//! The kernel build links this crate once (see `scripts/rust-core-build.sh`
//! and the `rustflags-y += --extern rtw_core=…` wiring in the top-level
//! `Makefile`); the Cargo workspace exists so host tooling (`cargo test`,
//! `cargo clippy`, `cargo fmt`, `cargo doctor`, …) can operate on the same
//! source. Kbuild stays authoritative for `88x2bu.ko`.
//!
//! Not published to crates.io (`publish = false`): these types encode
//! Realtek/kernel ABI decisions and are not a stable public API.

#![no_std]
// Reason stated inline (lint_reasons): the Kbuild units this crate feeds
// build with `-Wmissing_docs` (-Dwarnings), and the shared types keep their
// docs on the items that are part of the C ABI surface; internals stay
// undocumented by design.
#![allow(
    missing_docs,
    reason = "kernel-facing surface documents its ABI items in types.rs; internals are intentionally sparse"
)]

pub mod types;

pub use types::*;
