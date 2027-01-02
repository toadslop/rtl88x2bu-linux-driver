---
title: "[C-03] Extract wlan-crypto crate (pure AAD/nonce + CCMP/GCMP cores)"
labels: [rust-migration, phase-3]
type: child
id: C-03
epic: E13
blocked_by: [C-01]
estimate_loc: 400
---

## Goal

Extract the **pure slice** of 802.11 CCMP/GCMP security logic into a standalone
crate. The crate boundary is byte-slice in / byte-slice out — it must not depend
on the driver's `Adapter` type, `extern "C"` ABI, or OS allocator:

- **In scope (pure helpers):**
  - [`rust/ccmp_support.rs`](../../../rust/ccmp_support.rs):
    `ccmp_aad_nonce`, `ccmp_aad_nonce_pv1`
  - [`rust/gcmp_support.rs`](../../../rust/gcmp_support.rs): `gcmp_aad_nonce`
  - CCMP/GCMP encrypt/decrypt cores from [`rust/ccmp.rs`](../../../rust/ccmp.rs)
    (`ccmp_decrypt_inner`, `ccmp_decrypt_128_inner`, `ccmp_encrypt_inner`,
    `ccmp_encrypt_pv1_inner`) and [`rust/gcmp.rs`](../../../rust/gcmp.rs)
    (`gcmp_decrypt_inner`, `gcmp_encrypt_inner`) — refactor to take caller-owned
    in/out buffers instead of `os_malloc`/`rtw_mfree` (allocator seam lives in
    the driver)
- **Stays in-tree:** the `extern "C"` entry points (`ccmp_decrypt`,
  `ccmp_encrypt`, `ccmp_256_decrypt`, `ccmp_256_encrypt`, `ccmp_encrypt_pv1`,
  `ccmp_get_pn`, `gcmp_decrypt`, `gcmp_encrypt`, probe fns) and any
  `*const Adapter` / `rtw_registrypriv_amsdu_mode` coupling
- `rust/crates/wlan-crypto/` — depends on `wlan-types` (path dependency); the
  same L2 differential vectors ship as the crate's test suite

## Notes

- Parity is the contract: byte-identical encrypt/decrypt on all frozen vectors
  (T2/T5 harness suites) before and after the allocator-seam refactor.
- Driver keeps its `extern "C"` shims and calls the crate API; symbols unchanged
  (L1 green).
- Scope line: 802.11 frame-security AAD/nonce construction and CCMP/GCMP
  cipher-frame cores — not a generic crypto library; block-cipher internals
  (`aes_internal`, SHA) stay in-tree (Track A adoption is a separate decision).

### Sizing

Plan as a **PR stack** under [`plan-stacked-prs`](../../../.cursor/skills/plan-stacked-prs/SKILL.md):
(1) AAD/nonce builders, (2) CCMP cores + allocator seam, (3) GCMP cores + driver
rewire.

## Acceptance

- L0 build + L1 symbols + full L2 crypto suite green with the crate wired into
  the driver build
- `cargo test -p wlan-crypto` green in isolation (same vectors)
- No `Adapter`, `extern "C"`, or OS-allocator dependency in the crate
