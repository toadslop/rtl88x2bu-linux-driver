---
title: "[C-02] Extract ieee80211-ie crate from rtw_ieee80211 pure helpers"
labels: [rust-migration, phase-3, size/~200]
type: child
id: C-02
epic: E13
blocked_by: [C-01]
estimate_loc: 200
---

## Goal

Extract management-frame IE parse/build helpers from the landed
[`rust/rtw_ieee80211.rs`](../../../rust/rtw_ieee80211.rs) ports (W3-03, W3-27/W3-28,
W3-76 lineage) into a standalone crate:

- `rust/crates/ieee80211-ie/` — IE walk/parse and builder helpers that need no
  driver globals or `adapter` context
- Depends on `wlan-types` (path dependency within the workspace)
- Same L2 vectors as the in-tree port ship as the crate's test suite

## Notes

- Prefer extraction over forcing a generic ecosystem dependency — see
  [`ecosystem.md`](../ecosystem.md) Track A mapping ("thinner ecosystem").
- Driver keeps its `extern "C"` shims and calls the crate API; symbols unchanged
  (L1 green).
- Scope line: 802.11 management-frame information elements — parse/build without
  a driver stack.

## Acceptance

- L0 build + L1 symbols + L2 host vectors green with the crate wired into the
  driver build
- `cargo test -p ieee80211-ie` green in isolation (same vectors)
