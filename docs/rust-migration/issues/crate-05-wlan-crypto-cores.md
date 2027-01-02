---
title: "[C-05] wlan-crypto frame cores + AES-CCM/GCM primitive seam"
labels: [rust-migration, phase-3]
type: child
id: C-05
epic: E13
blocked_by: [C-03]
estimate_loc: 600
---

## Goal

Extend `wlan-crypto` (from **C-03**) with the CCMP/GCMP frame encrypt/decrypt
cores, which requires first deciding and building the **AES-CCM/GCM primitive
seam** — the cores call `aes_ccm_ad`/`aes_ccm_ae`
([`rust/aes_ccm.rs`](../../../rust/aes_ccm.rs)) and `aes_gcm_ad`/`aes_gcm_ae`
([`rust/aes_gcm.rs`](../../../rust/aes_gcm.rs)), and those today reach AES block
ops through bindgen (`aes_encrypt*` from the C tree), which a standalone
`no_std` crate cannot link.

### Primitive seam (decide at planning time, record in the PR)

| Option | Shape | Trade-off |
|--------|-------|-----------|
| **A. Move the mode layer in-crate (recommended)** | Port `aes_ccm`/`aes_gcm` mode logic (minus `extern "C"` shims and bindgen) into `wlan-crypto::ccm`/`::gcm`; satisfy block ops via a `no_std` block-cipher backend in the crate (vendored pure-Rust AES or a `no_std` crate dependency chosen per Track A criteria in [`ecosystem.md`](../ecosystem.md)) | Largest slice; gives a fully self-contained, independently testable crate; L2 vectors gate the backend swap |
| **B. `no_std` primitive trait** | Crate defines a block-cipher trait; the driver injects its in-tree implementation | Smaller slice, but `cargo test -p wlan-crypto` needs a crate-local test backend anyway, so most of Option A's work happens regardless |
| **C. Defer cores** | Keep only AAD/nonce (C-03) until primitives can move | Smallest, but the most reusable piece (frame cores) stays unexposed |

## Notes

- Parity is the contract: byte-identical encrypt/decrypt on all frozen T2/T5
  vectors before and after the backend swap; any intentional difference is a
  documented spec change with updated vectors.
- Driver keeps its `extern "C"` shims and calls the crate API; symbols unchanged
  (L1 green).
- Track A note: if a `no_std` crates.io dependency (e.g. `aes`, `aes-gcm`,
  `ccm`) is chosen, it must pass the ecosystem adoption criteria
  (`no_std` + GPL-compatible license + RfL/Kbuild integration + audit surface).

### Sizing

Plan as a **PR stack** under [`plan-stacked-prs`](../../../.cursor/skills/plan-stacked-prs/SKILL.md):
(1) block-cipher backend behind the seam, (2) CCM mode port, (3) GCM mode port,
(4) CCMP/GCMP cores + allocator seam + driver rewire.

## Acceptance

- L0 build + L1 symbols + full T2/T5 crypto suite green with the crate wired
  into the driver build
- `cargo test -p wlan-crypto` green in isolation, running the same frozen
  vectors against the crate's own primitive backend
- Primitive seam decision recorded; no `Adapter`, `extern "C"`, or OS-allocator
  dependency in the crate
