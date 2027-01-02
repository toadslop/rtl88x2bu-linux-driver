# rtw-core

Shared 802.11/Realtek domain types for the `88x2bu` Rust Kbuild units —
validated wire-format newtypes (`SecurityType`, `WifiRate`, `ChannelPlanId`,
`AesKey`, …), not a driver framework. Wire helpers only; nothing here may
depend on the kernel, on `std`, or on bindgen output.

- Kernel build: Kbuild links the single `rtw_core` rlib/object produced by
  [`scripts/rust-core-build.sh`](../../../scripts/rust-core-build.sh); the
  former `#[path]` duplication of this code across `rust/*.rs` units is gone.
- Host tooling: run `cargo` commands from [`rust/crates/`](..) (the workspace
  root), e.g. `cargo test -p rtw-core`.
- `publish = false` on purpose: this crate is driver-internal and its surface
  mirrors kernel/Realtek ABI decisions.
