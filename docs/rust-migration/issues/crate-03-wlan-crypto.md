---
title: "[C-03] Extract wlan-crypto crate (pure AAD/nonce builders)"
labels: [rust-migration, phase-3]
type: child
id: C-03
epic: E13
blocked_by: [C-01]
estimate_loc: 150
---

## Goal

Extract the **self-contained pure slice** of 802.11 CCMP/GCMP security logic into
a standalone crate — byte-slice in / byte-slice out, no driver types, no
`extern "C"`, no OS allocator, **no block-cipher dependency**:

- **In scope (pure helpers with frozen L2 vectors):**
  - [`rust/ccmp_support.rs`](../../../rust/ccmp_support.rs):
    `ccmp_aad_nonce`, `ccmp_aad_nonce_pv1`
  - [`rust/gcmp_support.rs`](../../../rust/gcmp_support.rs): `gcmp_aad_nonce`
  - slice-based PN helpers where the logic is pure (e.g. `ccmp_get_pn`'s
    mapping re-expressed on `&[u8]`; the `extern "C"` wrapper stays in-tree)
- **Out of scope (follow-up C-05):** the CCMP/GCMP frame encrypt/decrypt cores.
  They call `aes_ccm_ad`/`aes_ccm_ae`/`aes_gcm_ad`/`aes_gcm_ae`, which today
  reach AES block ops through bindgen (`aes_encrypt*` from the C tree) — a
  standalone `no_std` crate cannot link those, so the cores wait for the
  primitive seam defined in **C-05**.
- **Stays in-tree:** all `extern "C"` entry points (`ccmp_decrypt`,
  `ccmp_encrypt`, `ccmp_256_*`, `ccmp_encrypt_pv1`, `ccmp_get_pn`,
  `gcmp_decrypt`, `gcmp_encrypt`, probe fns) and any `*const Adapter` /
  `rtw_registrypriv_amsdu_mode` coupling.
- `rust/crates/wlan-crypto/` — depends on `wlan-types` (path dependency); the
  frozen L2 AAD/nonce vectors ship as the crate's test suite.

## Notes

- Parity is the contract: byte-identical AAD/nonce output on all frozen vectors
  (T5 harness).
- Driver keeps its `extern "C"` shims and calls the crate API; symbols unchanged
  (L1 green).
- Scope line: 802.11 frame-security AAD/nonce construction — not a generic
  crypto library; block-cipher internals stay in-tree until the C-05 seam.

## Acceptance

- L0 build + L1 symbols green with the crate wired into the driver build
- L2 AAD/nonce vectors green both via the driver harness and
  `cargo test -p wlan-crypto` in isolation
- No `Adapter`, `extern "C"`, OS-allocator, or AES-block dependency in the crate
