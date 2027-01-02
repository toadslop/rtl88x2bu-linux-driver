---
title: "[C-01] Cargo workspace scaffold + extract wlan-types from domain/types"
labels: [rust-migration, phase-3]
type: child
id: C-01
epic: E13
blocked_by: []
estimate_loc: 700
---

## Goal

Create the additive Cargo workspace at `rust/crates/` (Kbuild stays authoritative
for `88x2bu.ko`) and extract the first standalone crate from it:

- `rust/crates/wlan-types/` — the **existing landed surface** of
  [`rust/domain/types.rs`](../../../rust/domain/types.rs) (~700 lines), moved as-is:
  `DomainError`, `SecurityType`, `WifiRate`, `NetworkType`, `ChannelPlanId`,
  `CountryCode`, `RegulatoryDomain`, `BipGmcs`, `AesCtrNonce`, `AesMac`, `AesKey`.
  Do **not** add new types in this issue (e.g. `MacAddr` from `architecture.md`
  is aspirational and has not landed — new types need their own issue first).
- `no_std` by default with an optional `std` feature for host development
- Unit tests for constructor validation; zero-cost `#[repr(transparent)]` edges

## Notes

- Consolidates the `#[path]` duplication of `domain/types.rs` across Kbuild units
  (see [`ecosystem.md`](../ecosystem.md) "Target repo layout"). Current
  `#[path = "domain/types.rs"]` users to rewire: `aes_ccm.rs`, `aes_ctr.rs`,
  `aes_gcm.rs`, `aes_omac1.rs`, `ccmp.rs`, `gcmp.rs`, `rtw_security.rs`,
  `rtw_wlan_util.rs`, `domain_types.rs` — enumerate at planning time; new users
  may have landed.
- No behavior change: L0 build + L1 symbols must stay green; driver-linked
  symbols unchanged.
- Scope line for the crate README: shared 802.11/Realtek domain types — wire
  helpers, not a driver framework.

### Sizing

This cannot land as one ~200-line PR (the move alone is ~700 lines plus Kbuild
rewires). Path B must plan a **PR stack** under [`plan-stacked-prs`](../../../.cursor/skills/plan-stacked-prs/SKILL.md),
roughly: (1) workspace scaffold + crate with types moved, (2–3) Kbuild unit
rewires in small batches, (4) delete the `#[path]` duplication.

## Acceptance

- L0 build + L1 symbols green with the crate feeding the existing Kbuild units
- `cargo test -p wlan-types` green (host, `std` feature)
- Single copy of the types in the tree (no `#[path]` duplication of `types.rs`)
