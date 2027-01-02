---
title: "[C-03] Extract wlan-crypto crate (CCMP/GCMP framing + 802.11 security composition)"
labels: [rust-migration, phase-3, size/~200]
type: child
id: C-03
epic: E13
blocked_by: [C-01]
estimate_loc: 200
---

## Goal

Extract 802.11 security composition (frame crypto framing, PN/key handling) from
the landed ports — [`rust/ccmp.rs`](../../../rust/ccmp.rs),
[`rust/gcmp.rs`](../../../rust/gcmp.rs), and pure slices of
[`rust/rtw_swcrypto.rs`](../../../rust/rtw_swcrypto.rs) — into a standalone crate:

- `rust/crates/wlan-crypto/` — 802.11 security primitives **not** covered cleanly
  by generic `aes-gcm` alone (per [`ecosystem.md`](../ecosystem.md) Track B)
- Depends on `wlan-types` (path dependency); generic block-cipher internals stay
  in-tree for now (adoption of `aes`/`sha2` is a separate Track A decision)
- Same L2 differential vectors as the in-tree port ship as the crate's test suite

## Notes

- Parity is the contract: byte-identical encrypt/decrypt on all frozen vectors
  (T2/T5 harness suites).
- Driver keeps its `extern "C"` shims and calls the crate API; symbols unchanged
  (L1 green).
- Scope line: 802.11 wired-equivalent-privacy frame crypto composition — not a
  generic crypto library.

## Acceptance

- L0 build + L1 symbols + full L2 crypto suite green with the crate wired into
  the driver build
- `cargo test -p wlan-crypto` green in isolation (same vectors)
