# Rust migration (88x2bu)

Incremental port of this out-of-tree `88x2bu` USB driver from C to Rust-for-Linux (RfL). Work is tracked on [GitHub Issues](https://github.com/toadslop/rtl88x2bu-linux-driver/issues) (authoritative). Draft spec templates and the filing registry live in [`docs/rust-migration/issues/`](rust-migration/issues/README.md).

Normative companions:

- [`rust-migration/architecture.md`](rust-migration/architecture.md) — layers, domain types, unsafe at edges
- [`rust-migration/test-plan.md`](rust-migration/test-plan.md) — L0–L4 gates (offline-first)
- [`rust-migration/porting-guide.md`](rust-migration/porting-guide.md) — FFI rules and known C→Rust pitfalls (bindings, cfg parity, panics, NULL contracts)
- [`rust-migration/ecosystem.md`](rust-migration/ecosystem.md) — extract standalone crates (prioritized now), adopt external crates (per module, post-parity)
- [`rust-migration/dev-environment.md`](rust-migration/dev-environment.md) — toolchain, pinned kernel, L0/L3 gotchas (Wave 0 lessons)
- [`smoke-test.md`](smoke-test.md) — L4 hardware STA checklist only

## Phases

### Phase 1 — Behavior parity (exact translation)

Port C → Rust in ~200 LOC PRs. Observable behavior must match the C oracle (characterization tests). New Rust APIs use validated **domain types**; raw `extern "C"` / `#[repr(C)]` stays only at the mixed-C ABI edge.

Exit (USB 8822B default config): no remaining `.c` objects in the module link; STA works on supported USB IDs.

### Crate-first prioritization (active policy)

Community-reusable crates are the **primary near-term deliverable**, not a post-parity afterthought: the audience for standalone 802.11 building blocks (types, IE parse/build, frame crypto) is far larger than the audience for this specific driver. When choosing the next work item, prefer slices that feed an extraction crate (epic **E13**), and **extract that slice into a workspace crate before moving on**. Concretely:

- Crate-lane issues (draft IDs `C-*`) rank first in the ready frontier (`find-work.sh`).
- Each extraction keeps the parity contract: L0–L2 gates and domain types are unchanged; extraction moves code into `rust/crates/`, it does not relax tests.
- The remaining kernel-tied port (USB/HAL/os_dep) continues in parallel lanes so Phase 1 exit does not stall — crate work does **not** crowd out all parity work.

### Phase 2 — Idiomatic Rust

After Phase 1 is green on hardware: RfL safe abstractions, tighter ownership, shrink `unsafe` / `extern "C"` between Rust-only units. Behavior changes only with deliberate test updates.

Per-module **crate adoption** (e.g. `aes`, `sha2` instead of hand-rolled primitives) may start once L2 parity tests lock that module — see [`ecosystem.md`](rust-migration/ecosystem.md).

### Phase 3 — Ecosystem contribution

Reuse and publish: adopt mature crates.io dependencies where L2 parity holds, and publish the extracted crates (`wlan-types`, `ieee80211-ie`, `wlan-crypto`) from E13 for the wider Rust community. USB/HAL/`cfg80211` integration stays in the driver. Full criteria and process: [`ecosystem.md`](rust-migration/ecosystem.md).

## Working rules

1. **Characterize → freeze tests → port** — do not port first and “add tests later.”
2. **~200 LOC per PR** — one coherent chunk; do not bundle unrelated files.
3. **Default merge gates are L0–L2** (build, symbols, host/unit parity). L3 for init/USB registration; L4 only at wave milestones. See [test-plan.md](rust-migration/test-plan.md).
4. **Architecture checklist** on every translation PR — domain types at Rust APIs; `unsafe` only in abi/os shims. See [architecture.md](rust-migration/architecture.md).

## ABI rules (mixed C/Rust era)

| Rule | Detail |
|------|--------|
| Preserve symbols | Global `extern "C"` names that C still calls must keep the same binding (`T`/`R`/`D` as documented per chunk). |
| `#[repr(C)]` | Structs crossing FFI are bindgen-backed or explicitly `#[repr(C)]`. |
| Thin shims | Rust services use domain types; convert to/from raw at the ABI edge only. |
| No duplicate defs | Never link the full original C TU **and** a Rust object that defines the same symbols. Extract/remove definitions from C first (see architecture “Multi-part file ports”). |
| Shrink over time | When the last C caller of a symbol goes away, prefer dropping the shim and calling the typed API. |

## Build: pinned Rust-enabled kernel

Distro headers without `CONFIG_RUST=y` are **not** sufficient for migration builds.

Pin a kernel tree built with Rust support, then:

```bash
make clean
make KDIR=/path/to/rust-enabled-kernel LLVM=1 -j"$(nproc)"
```

Notes:

- **`KDIR`** — path to the Rust-enabled kernel build tree (RfL out-of-tree pattern). When set, it overrides the platform `KSRC` default (`/lib/modules/$(uname -r)/build` on `CONFIG_PLATFORM_I386_PC`).
- **`LLVM=1`** — forwarded to the kernel make; required for the Clang/LLVM toolchain path used with RfL out-of-tree modules. When set, the Makefile adds Clang-quieting `ccflags-y` (e.g. `-Wno-missing-prototypes`, including Clang-only forms like `-Wno-frame-larger-than=`) so the C tree builds under Clang without Wave-0 mass churn. Default GCC builds omit that block.
- **`.rs` objects** — linked into `88x2bu.ko` only when the target kernel has `CONFIG_RUST=y` (see `rust/kbuild_stub.rs`, `rust/scaffold.rs`, `rust/ffi.rs`, `rust/domain_types.rs`, `rust/aes_ctr.rs`, `rust/aes_omac1.rs`, `rust/gcmp.rs`, `rust/aes_siv.rs`, `rust/aes_ccm.rs`, `rust/sha256_internal.rs`, `rust/sha256.rs`, `rust/sha256_prf.rs`, `rust/rtw_crypto_wrap.rs`). `rtw_drv_entry` calls `rtw_rust_scaffold_init()` once when Rust is enabled.
- **C-only / legacy:** `make` and `make KSRC=...` still build when `KDIR` is unset, but migrated crypto TUs (`aes-ctr`, `aes-omac1`, `gcmp`, `aes-siv`, `aes-ccm`, `sha256-internal`, `sha256`, `sha256-prf`, `rtw_crypto_wrap`) are no longer in `rtk_core` — there is no `ifndef CONFIG_RUST` fallback to the old C objects. Phase 1 targets Rust-enabled kernels (`KDIR` + `LLVM=1`); distro headers without `CONFIG_RUST=y` will not provide those symbols.
- **Product config** for Phase 1 exit remains default `CONFIG_RTL8822B=y` + `CONFIG_USB_HCI=y` (module name `88x2bu`).

### FFI seam + regenerating bindgen (W1-01 / W1-02)

`rust/ffi.rs` is the mixed-migration ABI edge: it documents which symbols Rust
**owns** vs only **binds**, and re-exports the allowlisted bindgen output from
`rust/bindings/generated.rs`. See the ownership map in that file’s crate docs.

The generated blob is committed; regenerate after changing
`rust/bindings/bindgen_helper.h` or the allowlist in the script:

```bash
export LIBCLANG_PATH=/usr/lib/llvm-18/lib   # adjust to host clang
KDIR=/path/to/rust-enabled-kernel ./scripts/bindgen_rtw.sh
# writes rust/bindings/generated.rs
# Fail if the committed blob is stale (same check CI runs in module-l0.yml):
# ./scripts/bindgen_rtw.sh --check
```

`KDIR` defaults to `/opt/linux` and must exist (Wave 0 pin); the aes.h pilot
surface does not pass kernel include paths to clang yet.

Requires `bindgen` 0.65.1 (same pin as Wave 0). The script allowlists only `aes_encrypt_*` / `aes_decrypt_*` / `AES_BLOCK_SIZE` — not `aes_ctr_*` (those symbols are defined in `rust/aes_ctr.rs`). Full `drv_types.h` surface is intentionally excluded.

First-time L0/L3 setup (packages, `ld.lld` symlinks, bindgen `--locked`, QEMU without KVM): see [`rust-migration/dev-environment.md`](rust-migration/dev-environment.md).

### Per-file C → Rust object swap (W1-04 pilot)

When Rust takes over symbols that C used to define, swap objects in the Makefile — never link both TUs if they export the same `extern "C"` names.

**Example: `core/crypto/aes-ctr.c` → `rust/aes_ctr.rs`**

1. Implement typed Rust logic + `extern "C"` shims preserving the original symbol names (`aes_ctr_encrypt`, `aes_128_ctr_encrypt`).
2. Add `$(MODULE_NAME)-y += rust/aes_ctr.o` under the existing `ifdef CONFIG_RUST` block.
3. Remove `core/crypto/aes-ctr.o` from the `rtk_core` object list (unconditionally — only the Rust `.o` is gated on `CONFIG_RUST`).
4. Run L0 (build), L1 (`make rust-check-symbols OLD=… NEW=…` or `check-symbols.sh`), and L2 (`make -C tests/host/crypto test` — C oracle + Rust staticlib both green against `aes_ctr_vectors.json`).
5. Leave the C source file in-tree for reference until the wave is done; only the **object** is dropped from the link.

**C-only builds:** Distro-header builds without `CONFIG_RUST=y` lose the migrated symbols (no `ifndef CONFIG_RUST` fallback to the old C objects). This is intentional for Phase 1 — use a Rust-enabled `KDIR` for migration work. The normative policy and CI matrix scope live in [architecture.md — Phase 1 build policy](rust-migration/architecture.md#phase-1-build-policy-t22).

Repeat this pattern for each Wave 2 crypto unit. For large `.c` files, extract remaining C to `foo_rest.c` rather than linking the full TU alongside Rust (see [architecture.md](rust-migration/architecture.md) “Multi-part file ports”).

## In-tree rtw88 blacklist

On Linux 5.18+, some distros ship experimental in-tree **rtw88** USB support (including 8822BU). That stack loads with higher priority than this out-of-tree driver. For L4 hardware smoke (and any bring-up of `88x2bu`), blacklist the conflicting module if it is present:

```bash
echo "blacklist rtw88_8822bu" | sudo tee /etc/modprobe.d/rtw8822bu.conf
# reboot, or unload rtw88_* and load 88x2bu after
```

Check with `lsmod`: `rtw88_*` means in-tree; `88x2bu` means this driver. Full STA steps: [`smoke-test.md`](smoke-test.md).

## Wave map (Phase 1)

| Wave | Focus |
|------|--------|
| 0 | Docs, Kbuild `.rs` support, trivial scaffold |
| 1 | bindgen / FFI + crypto pilot (`aes-ctr`) |
| 2 | Leaf/pure units (remaining crypto) |
| 2 (tail) | `rtw_chplan.c` leaf ports (W2-17…W2-20; tables stay in C) |
| 3 | Core protocol (`core/`) — tranche 1: swcrypto, IE parse, security start, wlan_util rates |
| 3–6 | core (tranche 2) → HAL → os_dep → `module!` (children filed as tranches complete) |

## PR verification snippet

Copy into translation PRs. Source of truth: [test-plan.md § Per-PR checklist](rust-migration/test-plan.md#per-pr-checklist-copy-into-pr-template) (keep this block identical when editing either side):

```markdown
## Verification
- [ ] Characterization: C behavior identified; vectors/tests added before or with the port
- [ ] L0: builds with pinned KDIR + LLVM=1
- [ ] L1: symbol check vs previous .o (attached or CI log)
- [ ] L2: host/unit parity tests passing (if pure chunk)
- [ ] L3: VM insmod/rmmod (if init/USB registration touched)
- [ ] L4: hardware smoke (only if this closes a wave/milestone)

## Architecture
- [ ] Domain types at Rust API (no new public raw pointers / mystery integers)
- [ ] `unsafe` confined to abi/os shim
- [ ] `extern "C"` shim only if C still calls this symbol
- [ ] Behavior change vs C? If yes, tests updated and called out as spec change

## Porting (see docs/rust-migration/porting-guide.md)
- [ ] `extern "C"` imports match the C definitions (width/sign/return; `systime` = `c_ulong`); no retyped constants or struct offsets
- [ ] Every new `#[cfg]` maps to the C macro condition C actually sees; Rust object links in every config the cfg allows
- [ ] No overflow/shift/index/div panics on C-supplied values (`wrapping_*`/`checked_*`/`get()` where C wrapped or trusted input)
- [ ] NULL handling, log lines, counters, and errno match C (or are called out as spec change)
```
