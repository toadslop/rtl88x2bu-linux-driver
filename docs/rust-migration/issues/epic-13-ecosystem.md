---
title: "[Epic] Phase 3 — Rust ecosystem (extract + adopt crates)"
labels: [rust-migration, phase-3]
type: epic
id: E13
blocked_by: []
---

## Goal

Extract reusable 802.11 wire-format and security logic as standalone crates for
community contribution (**prioritized now**, ahead of Phase 1 exit — see
"Crate-first prioritization" in [`../../rust-migration.md`](../../rust-migration.md)),
and replace hand-rolled primitives with mature Rust ecosystem crates where L2
parity holds (per module, post-parity).

Normative plan: [`docs/rust-migration/ecosystem.md`](../ecosystem.md).

## Context

- Community value comes from standalone, tested, `no_std`-capable 802.11 building
  blocks — not only from this driver. The extraction wedge (types → IE → frame
  crypto) is largely already in Rust with L2 coverage on the crypto path.
- Kbuild compiles each `rust/*.rs` as its own unit today; `domain/types.rs` is
  duplicated via `#[path]` — consolidation into workspace crates is a prerequisite
  for extraction and removes drift.
- Generic crates (`aes`, `sha2`, `aes-gcm`, `ccm`, …) overlap parts of Wave 2;
  adoption is evaluated **per module, post-parity** (Track A). Extraction (Track B)
  is the prioritized stream.

## Children (crate-first lane — draft IDs `C-*`)

Filed via [`file-issues.sh`](file-issues.sh); `C-*` ranks first in the
`find-work.sh` ready frontier.

- C-01 — Cargo workspace scaffold (`rust/crates/`) + `wlan-types` from `domain/types`
- C-02 — Extract `ieee80211-ie` crate from `rtw_ieee80211` pure helpers (parse/build)
- C-03 — Extract `wlan-crypto` pure AAD/nonce builders (self-contained slice)
- C-04 — Publish readiness: crates.io metadata, licensing (MIT OR Apache-2.0 vs GPL-2.0 driver), MSRV, CI
- C-05 — `wlan-crypto` CCMP/GCMP frame cores behind an AES-CCM/GCM primitive seam

Later candidates (not filed): `wlan-chplan` (only if separated from Realtek static
tables); Track A adoption evaluations (`sha2`, `aes`, …) stay per-module post-parity
and may be drafted under E09/E13 once a module's L2 suite is stable.

## Exit criteria

- At least one workspace crate published or ready to publish with L2-equivalent tests
- Driver builds via Kbuild against path or crates.io deps without losing L0–L3
- Documented license and scope for each published crate (not a driver toolkit)
- Remaining hand-rolled crypto either justified in ecosystem.md or slated for adoption

## Non-goals

- Generic WiFi driver / HAL / USB toolkit
- Dropping GPL-2.0 driver license
- Crate swaps without L2 coverage
