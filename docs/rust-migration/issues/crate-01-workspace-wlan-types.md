---
title: "[C-01] Cargo workspace scaffold + extract wlan-types from domain/types"
labels: [rust-migration, phase-3, size/~200]
type: child
id: C-01
epic: E13
blocked_by: []
estimate_loc: 200
---

## Goal

Create the additive Cargo workspace at `rust/crates/` (Kbuild stays authoritative
for `88x2bu.ko`) and extract the first standalone crate from it:

- `rust/crates/wlan-types/` — `MacAddr`, cipher/security enums, channel/bandwidth
  newtypes, validated-buffer pattern, moved from [`rust/domain/types.rs`](../../../rust/domain/types.rs)
- `no_std` by default with an optional `std` feature for host development
- Unit tests for constructor validation; zero-cost `#[repr(transparent)]` edges

## Notes

- Consolidates the `#[path]` duplication of `domain/types.rs` across Kbuild units
  (see [`ecosystem.md`](../ecosystem.md) "Target repo layout") — Kbuild units
  depend on the crate via `#[path]` include or path dependency; document the
  chosen mechanism in the PR since Cargo deps are not yet wired into Kbuild.
- No behavior change: L0 build + L1 symbols must stay green; driver-linked
  symbols unchanged.
- Scope line for the crate README: shared 802.11/Realtek domain types — wire
  helpers, not a driver framework.

## Acceptance

- L0 build + L1 symbols green with the crate feeding the existing Kbuild units
- `cargo test -p wlan-types` green (host, `std` feature)
- Single copy of the types in the tree (no `#[path]` duplication of `types.rs`)
