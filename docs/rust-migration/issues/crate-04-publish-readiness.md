---
title: "[C-04] Publish readiness for E13 crates (metadata, licensing, MSRV, CI)"
labels: [rust-migration, phase-3, size/~100]
type: child
id: C-04
epic: E13
blocked_by: [C-02, C-03]
estimate_loc: 100
---

## Goal

Make the extracted E13 crates publishable to crates.io:

- Crate metadata (`description`, `repository`, `keywords`, `categories`, README
  scope lines per [`ecosystem.md`](../ecosystem.md))
- **Licensing decision and attribution review:** extracted code originates in a
  GPL-2.0 driver; publishing libraries under `MIT OR Apache-2.0` requires
  copyright/attribution review — document the outcome per crate
- MSRV pinned to the kernel toolchain's `rustc` (1.83) and documented
- CI running the crate test suites (L2-equivalent vectors) on crates.io-bound
  changes; document publish mechanics (who owns the crates.io account, versioning)

## Notes

- Publishing itself happens after this issue is closed and a maintainer confirms
  the license review — do not publish from this issue.
- The driver stays GPL-2.0. The **license of each extracted crate is an outcome
  of this review** (`GPL-2.0` vs `MIT OR Apache-2.0` dual-license vs another
  compatible option) — do not assume or pre-select a relicense; record the
  decision and attribution analysis per crate.

## Acceptance

- Each E13 crate has complete metadata, README scope line, chosen license, MSRV,
  and CI-tested vectors
- License/attribution review recorded in the crate (or a docs note) with a
  maintainer go/no-go for publish
