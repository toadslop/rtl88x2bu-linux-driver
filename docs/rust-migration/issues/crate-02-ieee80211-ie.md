---
title: "[C-02] Extract ieee80211-ie crate from rtw_ieee80211 IE helpers"
labels: [rust-migration, phase-3]
type: child
id: C-02
epic: E13
blocked_by: [C-01]
estimate_loc: 800
---

## Goal

Extract management-frame IE parse/build helpers into a standalone crate from the
**two** files where the landed W3 ports live:

- [`rust/rtw_ieee80211.rs`](../../../rust/rtw_ieee80211.rs) (W3-03):
  `rtw_get_ie`, `rtw_get_ie_ex`, `rtw_ies_remove_ie`
- [`rust/rtw_ieee80211_rest.rs`](../../../rust/rtw_ieee80211_rest.rs)
  (~2600 lines — extract only the pure IE slice, not the whole file):
  - W3-27 cipher-suite getters: `rtw_get_wpa_cipher_suite` and siblings
  - W3-28 WPA/RSN IE parse: `rtw_parse_wpa_ie`, `rtw_parse_wpa2_ie`
  - W3-76 generic element parse: `rtw_ieee802_11_parse_elems`

  Enumerate the exact pure helpers at planning time; helpers that touch driver
  globals or `adapter` context stay in-tree.

- `rust/crates/ieee80211-ie/` — depends on `wlan-types` (path dependency within
  the workspace); same L2 vectors as the in-tree port ship as the crate's test
  suite

## Notes

- Prefer extraction over forcing a generic ecosystem dependency — see
  [`ecosystem.md`](../ecosystem.md) Track A mapping ("thinner ecosystem").
- Driver keeps its `extern "C"` shims and calls the crate API; symbols unchanged
  (L1 green).
- Scope line: 802.11 management-frame information elements — parse/build without
  a driver stack.

### Sizing

The rest-file slice alone is far more than one PR. Path B must plan a **PR
stack** under [`plan-stacked-prs`](../../../.cursor/skills/plan-stacked-prs/SKILL.md)
(e.g. W3-03 walk/remove helpers → cipher-suite getters → WPA/RSN IE parse →
`parse_elems`), each ≤250 changed lines.

## Acceptance

- L0 build + L1 symbols + L2 host vectors green with the crate wired into the
  driver build
- `cargo test -p ieee80211-ie` green in isolation (same vectors)
