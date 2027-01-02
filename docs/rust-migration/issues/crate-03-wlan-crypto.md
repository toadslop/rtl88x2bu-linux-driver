---
title: "[C-03] Extract wlan-crypto crate (pure AAD/nonce builders)"
labels: [rust-migration, phase-3]
type: child
id: C-03
epic: E13
blocked_by: [C-01]
estimate_loc: 300
---

## Goal

Extract the **self-contained pure slice** of 802.11 CCMP/GCMP security logic into
a standalone crate — byte-slice in / byte-slice out, no driver types, no
`extern "C"`, no OS allocator, **no block-cipher dependency**:

- **In scope (pure helpers, vectors to be frozen first — see Sizing):**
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
  frozen AAD/nonce vectors ship as the crate's test suite.

### Sizing

Plan as a **PR stack** under [`plan-stacked-prs`](../../../.cursor/skills/plan-stacked-prs/SKILL.md):
(1) freeze AAD/nonce vectors + host-callable C oracle, (2) crate extraction +
driver rewire.

## Notes

- **No AAD/nonce vectors exist yet.** The existing suites do not cover these
  helpers: `tests/host/crypto/ccmp_vectors.json` / `gcmp_vectors.json` exercise
  frame encrypt/decrypt (plus `ccmp_get_pn`), T5 `ccmp_primitive_vectors.json`
  is AES/xor, and the construct vectors cover `host_ccmp_construct_mic_iv`. The
  C oracles `ccmp_aad_nonce` / `gcmp_aad_nonce` are `static` in
  `core/crypto/ccmp.c` / `gcmp.c`, so the current host harness cannot call them.
  **C-03 must first freeze AAD/nonce vectors** per the characterize → freeze →
  port rule: export a host-callable C oracle (new exported shim or test build
  of the static functions), capture vectors including PV1 and AMSDU/QoS header
  cases, then port against them. That freezing work is part of this issue's
  stack (PR 1), not assumed existing coverage.
- Parity is the contract: byte-identical AAD/nonce output on the newly frozen
  vectors.
- Driver keeps its `extern "C"` shims and calls the crate API; symbols unchanged
  (L1 green).
- Scope line: 802.11 frame-security AAD/nonce construction — not a generic
  crypto library; block-cipher internals stay in-tree until the C-05 seam.

## Acceptance

- Frozen AAD/nonce vectors (incl. PV1, AMSDU/QoS cases) committed with a
  host-callable C oracle
- L0 build + L1 symbols green with the crate wired into the driver build
- Frozen AAD/nonce vectors green both via the driver harness and
  `cargo test -p wlan-crypto` in isolation
- No `Adapter`, `extern "C"`, OS-allocator, or AES-block dependency in the crate
