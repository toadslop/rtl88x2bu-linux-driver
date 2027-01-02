# Rust migration test plan (no hardware required)

Most incremental PRs will not be runnable on a real RTL8822BU dongle. This plan defines **offline gates** that must pass before merge, plus rarer optional hardware milestones.

## Existing project coverage

**There is no automated regression test suite to reuse.** This tree has no `tests/`, no `.github/workflows`, no KUnit/selftests, and no host unit tests.

What exists instead (not a drop-in CI suite):

- Ad-hoc bring-up scripts: `runwpa`, `wlan0dhcp`, `clean` (need a live interface)
- **MP / manufacturing mode** (`CONFIG_MP_INCLUDED`, `core/rtw_mp.c`, `os_dep/linux/ioctl_mp.c`) — factory RF/ioctl tooling on real hardware, not vectorized offline tests
- Manual debug via `/proc/net/rtl88x2bu/` and module params

So the L0–L2 harness in this document is **new infrastructure**, not a port of an existing suite. The closest “reuse” is treating current **C crypto `.c` files as oracles** in host differential tests until each file is fully swapped to Rust.

Architecture (domain types, unsafe edges): [`architecture.md`](architecture.md).
Ecosystem reuse (crate adoption / extraction — extraction is prioritized now, see the crate-first policy in [`../rust-migration.md`](../rust-migration.md)): [`ecosystem.md`](ecosystem.md).

## Principles

1. **Characterize, then port** — identify current C behavior, freeze it in Rust unit/host tests, then implement until tests pass.
2. **Parity tests first, spec tests later** — initially assertions mean “same as C”; intentional behavior changes update tests in the same PR.
3. **Every PR proves something without hardware** — at least build + symbol/ABI checks; pure code also gets host/unit tests.
4. **Hardware is a milestone, not the default CI** — use it when a whole wave lands or before Phase 1 exit.
5. **Keep tests near ~200 LOC chunks** — grow the harness in small issues too.
6. **Oracle = original C, subject = shipped Rust.** Build the oracle from `git show <port>^:<file>.c` (never a hand-copied model or retyped constants) and exercise the kernel Rust function, not a `#[cfg(host_*)]` rewrite. Fake clocks use full-width `unsigned long` starting near 2^32. See [`porting-guide.md`](porting-guide.md#testing-the-port-what-l2-must-actually-prove).

## Characterization workflow (per ported chunk)

```text
Identify I/O & errors  →  Capture from C oracle  →  Freeze Rust tests
        →  Port with domain types  →  Keep parity tests green
```

Minimum for a pure/leaf chunk (e.g. crypto):

1. List functions/symbols and their contracts (buffers in-place? return -1?).
2. Add vectors: known-answer plus edge cases (zero length, max key length, unaligned sizes if C allows).
3. Run vectors against **C** in the host harness (oracle still green).
4. Implement Rust (typed API + `extern "C"` shim if C callers remain).
5. Same vectors run against Rust; require byte/return identity with C.
6. Only after that, remove the C `.o` from the module link.

Do **not** port first and “add tests later.”

## Gate levels

| Level | When | What | Hardware? |
|-------|------|------|-----------|
| L0 Build | Every PR | Module (or affected objects) compile with pinned `KDIR` + `LLVM=1` | No (CI via `module-l0.yml`) |
| L1 Symbols | Every file/chunk swap C→Rust | Exported `extern "C"` symbol set matches the old `.o` | No |
| L2 Host diff | Pure / leaf units (crypto, IE helpers, chplan math) | Userspace tests: C reference vs Rust, fixed vectors | No |
| L3 Link/init | After Wave 0 scaffold; module-entry changes | `modprobe`/`insmod` in VM **without** device (or with dummy), check dmesg + clean `rmmod` | No dongle |
| L4 Hardware | Wave boundaries / Phase 1 exit | Scan, associate, ping (see smoke checklist) | Yes |

**Merge rule for Phase 1 translation PRs:** L0 + L1 always. L2 when the chunk is pure enough. L3 when touching init/USB registration. L4 only at agreed milestones.

## L0 — Build gate

```bash
make clean
make KDIR=/path/to/rust-enabled-kernel LLVM=1 -j"$(nproc)"
```

CI (when added) should run this on the pinned kernel tree or a cached build container. Distro headers without `CONFIG_RUST` are **not** sufficient.

**CI status:** automated via [`.github/workflows/module-l0.yml`](../../.github/workflows/module-l0.yml) using the pre-built image documented in [`dev-environment.md`](dev-environment.md#ci-l0-image). Probe verification: [`scripts/ci/verify-ko-probes.sh`](../../scripts/ci/verify-ko-probes.sh).

**Non-default configs (T22, advisory):** [`.github/workflows/module-l0-matrix.yml`](../../.github/workflows/module-l0-matrix.yml) runs [`scripts/ci/l0-config-matrix.sh`](../../scripts/ci/l0-config-matrix.sh) for alternate Makefile toggles on the default 8822BU USB product. Expected failures cite FX issues until parity fixes land. Build policy: [`architecture.md` — Phase 1 build policy](architecture.md#phase-1-build-policy-t22).

Host toolchain, kernel pin recipe, and Clang/`LLVM=1` pitfalls: [`dev-environment.md`](dev-environment.md).

## L1 — Symbol / ABI gate

When replacing `foo.c` with `foo.rs` (or moving a function group):

1. Build the **pre-change** `foo.o` (or keep artifacts from `master`).
2. Build the **post-change** Rust object.
3. Compare global defined symbols:

```bash
./docs/rust-migration/scripts/check-symbols.sh path/to/old.o path/to/new.o
# or
make rust-check-symbols OLD=path/to/old.o NEW=path/to/new.o
```

Every global symbol defined in the OLD object must still be defined in NEW with the
same nm type letter (`T` text, `R` rodata, `D` data, `B` bss, etc.). Extra symbols
in NEW are allowed (e.g. `rtw_rust_*` probes). Fail if a previously global symbol
disappears or changes binding.

**Allowlist** (intentional renames/drops — rare in Phase 1):

```bash
./docs/rust-migration/scripts/check-symbols.sh old.o new.o \
  --allowlist docs/rust-migration/scripts/fixtures/aes_ctr_rename_smoke.allow
```

Template (comment-only; copy per swap): `symbol-allowlist.example`. Format:

```text
drop legacy_symbol_only_in_c
rename old_export_name new_export_name
```

Dropping every OLD global requires `--allow-vacuous` (intentional smoke tests only;
production swaps should leave at least one symbol to verify).

Self-test against the W1-03 aes-ctr pilot (builds only `rust/aes_ctr.o`, not the full
module). The C reference in the selftest uses host `gcc` + `HOST_CRYPTO_TEST` for
speed; **production L1 on a swap should use a kbuild-produced `OLD.o` from `master`.**

```bash
make KDIR=/opt/linux LLVM=1 rust-check-symbols-selftest
```

**Supplemental L1 checks (T23, advisory → required):**

| Check | Script | What it catches |
|-------|--------|-----------------|
| FFI signature drift | [`scripts/ci/check-ffi-drift.py`](../../scripts/ci/check-ffi-drift.py) | Hand-written `extern "C"` shims diverging from C / duplicate declarations |
| Panic-site inventory | [`scripts/ci/panic-sites.sh`](../../scripts/ci/panic-sites.sh) | New `core::panicking::*` / slice guard calls inside touched `#[no_mangle]` exports |

`module-l0.yml` runs `panic-sites.sh` after the L0 build (baseline:
[`panic-sites-baseline.txt`](../../scripts/ci/panic-sites-baseline.txt)). `check-ffi-drift.py`
runs on L1 paths when Rust FFI changes (see `module-l1.yml`).

**CI status:** automated selftest via [`.github/workflows/module-l1.yml`](../../.github/workflows/module-l1.yml) inside the same L0 container image as the build gate (issue T7, #152). Per-unit aggregate targets run via [`scripts/ci/run-l1-unit-checks.sh`](../../scripts/ci/run-l1-unit-checks.sh); scope is narrowed by [`scripts/ci/l1-targets-from-diff.sh`](../../scripts/ci/l1-targets-from-diff.sh):

| Changed paths | L1 unit target |
|---------------|----------------|
| `rust/rtw_chplan.rs`, `core/rtw_chplan.*` | `rust-check-symbols-rtw-chplan` |
| `rust/rtw_chplan_rest.rs`, `core/rtw_chplan_rest.c`, `tests/host/chplan/*rest*` | `rust-check-symbols-rtw-chplan-rest` |
| `rust/rtw_io_rest.rs`, `core/rtw_io_rest.c`, `tests/host/io/**` | `rust-check-symbols-rtw-io-rest` |
| `rust/rtw_swcrypto.rs`, `core/rtw_swcrypto*.c` | `rust-check-symbols-rtw-swcrypto` |
| `rust/rtw_ieee80211.rs`, `core/rtw_ieee80211.c` | `rust-check-symbols-rtw-ieee80211` |
| `rust/rtw_ieee80211_rest.rs`, `core/rtw_ieee80211_rest.c`, `tests/host/ie/*rest*` | `rust-check-symbols-rtw-ieee80211-rest` |
| `tests/host/ie/**` (non-rest harnesses) | `rust-check-symbols-rtw-ieee80211` |
| `rust/rtw_security.rs`, `rust/rtw_security_rest.rs`, `tests/host/security/**` | `rust-check-symbols-rtw-security`, `rust-check-symbols-rtw-security-rest-misc` |
| `rust/rtw_wlan_util.rs`, `tests/host/wlan_util/**` | `rust-check-symbols-rtw-wlan-util` |
| `rust/rtw_rf_rest.rs`, `core/rtw_rf_rest.c`, `tests/host/rf/**` | `rust-check-symbols-rtw-rf-rest` |
| `Makefile`, `check-symbols.sh`, `*.allow`, unmapped `rust/**` | full suite (all ten) |

Also required in the PR description:

- List of `extern "C"` symbols owned by this chunk
- Confirmation structs crossing FFI remain `#[repr(C)]` / bindgen-backed

## L2 — Host differential tests (leaf / crypto first)

For `core/crypto/*` and similar pure code:

1. **Keep the C file as the oracle** until the chunk is swapped (or compile C sources into a userspace test binary).
2. Build a small **host** test binary (no kernel) that:
   - Links or compiles the C implementation
   - Links the Rust translation compiled with `#[cfg]` host shims **or** calls the same algorithm via a tiny `cdylib`/`staticlib` built for userspace
3. Run known vectors (NIST / project-local fixtures) and random lengths; require **byte-identical** output and return codes.

Layout (target):

```text
tests/host/
  chplan/
    chplan_vectors.json
    test_chplan.c           # W2-17a lookup-helper oracle
  crypto/
    aes_ctr_vectors.json
    test_aes_ctr.c          # or .rs host harness
  README.md
```

Rules:

- Prefer **one harness per crypto family**, extended as files translate.
- Do not require kernel headers for L2.
- If a function is too entangled with kernel types, extract only the pure core for L2 and leave the thin wrapper to L0/L1.
- **Fidelity (T24):** the C oracle for a ported unit is the **pre-port C** at `git show <port-commit>^:<path>.c` when the harness exercises a pure algorithm. When the **shipped** kernel/Rust path is intentionally stubbed or early-returns, the host C oracle and `#[cfg(host_*)]` helpers must **mirror that shipped behaviour** — not a hand-written “ideal” implementation. The Rust under test is always the **same object/crate the kernel links** (or `cpwm_polling_core` / equivalent shared core), not a parallel `*_host.rs` rewrite of the algorithm.

## L3 — Module load without device

Once Wave 0 lands, periodically (and always for init/USB table changes):

1. Boot a QEMU VM (or CI runner) with the **same** Rust-enabled kernel.
2. `insmod 88x2bu.ko` with **no** matching USB device.
3. Expect: module loads (or fails only for documented reasons), scaffold/init logs appear, `rmmod` is clean (no WARN/Oops).

This does **not** prove TX/RX; it catches link errors, missing symbols, and init/exit regressions.

**Practical note (W0-02):** `virtme-ng` needs a real PTY and working virtio-serial for `--script-sh`; agents without `/dev/kvm` should use the busybox initramfs + QEMU (TCG) recipe in [`dev-environment.md`](dev-environment.md#reliable-fallback-busybox-initramfs--qemu-tcg).

**CI status:** automated on `master` merges via [`.github/workflows/module-l3.yml`](../../.github/workflows/module-l3.yml) inside the L0 container image (issue T8, #153). Builds `88x2bu.ko`, assembles the busybox initramfs ([`scripts/ci/build-l3-initrd.sh`](../../scripts/ci/build-l3-initrd.sh)), and runs QEMU TCG ([`scripts/ci/run-l3-qemu.sh`](../../scripts/ci/run-l3-qemu.sh)). Expect ~3–10 minutes (TCG). On failure, the workflow uploads `l3-serial.log`.

**PR-scoped L3 (T15, #309):** the same workflow also runs on pull requests that touch high-risk init/USB/scaffold paths (`os_dep/**`, `rust/scaffold.rs`, `rust/kbuild_stub.rs`, `rust/ffi.rs`, `include/drv_conf.h`, `include/autoconf.h`). Translation-only PRs (crypto, chplan, security, etc.) do not trigger PR L3 by default; they still get the post-merge `master` backstop when their paths appear in the push filter above.

## L4 — Hardware milestones (infrequent)

Use [`docs/smoke-test.md`](../smoke-test.md) (added in W0-01) at:

- End of Wave 0 / 1 / 2
- After first STA-critical core batches (Wave 3)
- Phase 1 exit

Failures at L4 block the wave epic, not every tiny PR, if L0–L2 were green—but they must be investigated before opening the next wave’s children.

## Per-PR checklist

Canonical checklist for new pull requests: [`.github/PULL_REQUEST_TEMPLATE.md`](../../.github/PULL_REQUEST_TEMPLATE.md) (issue T9, #154). Copy below for reference only — keep the template in sync if you edit this list.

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

**T9 CI status:** PR template and required-check documentation landed in-repo. Branch protection on `master` is a GitHub Settings change for a repo admin — see [`dev-environment.md`](dev-environment.md#branch-protection).

## What we will automate first (issues)

1. **T0** — Document this plan + PR checklist (this file).
2. **T1** — `check-symbols.sh` + Make target `rust-check-symbols` (done).
3. **T2** — Host crypto harness scaffolding + first vectors for `aes-ctr` (ties to W1-03).
4. **T3** — GitHub Actions (`.github/workflows/host-l2.yml`): L2 host tests on `ubuntu-latest` (`make -C tests/host/domain test` + `make -C tests/host/crypto all` + `make -C tests/host/chplan test` + `make -C tests/host/ie test` + `make -C tests/host/swcrypto test` + `make -C tests/host/security test` + `make -C tests/host/wlan_util test`).
5. **T4** — Host chplan harness (`tests/host/chplan/`): C oracle for W2-17 lookup helpers via `HOST_CHPLAN_TEST` build of `core/rtw_chplan.c`. DFS/country vectors land with W2-18/W2-19.
6. **T5** — Host security + wlan_util harness (`tests/host/security/`, `tests/host/wlan_util/`): C oracles for Wave 3 security and wlan_util ports; wired in CI via `host-l2.yml`.
7. **T6** — GitHub Actions (`.github/workflows/module-l0.yml`): L0 module build on `ghcr.io/<owner>/rtl88x2bu-l0:v6.12.9` with bindgen freshness check (`scripts/bindgen_rtw.sh --check`) and probe verify via `scripts/ci/verify-ko-probes.sh` (T14, #308).
8. **T7** — GitHub Actions (`.github/workflows/module-l1.yml`): L1 symbol/ABI checks on path-scoped `rust/*.o` swaps inside the L0 container (issue #152).
9. **T8** — GitHub Actions (`.github/workflows/module-l3.yml`): L3 QEMU `insmod`/`rmmod` on `master` merges inside the L0 container (issue #153).
10. **T15** — Path-scoped L3 on pull requests touching init/USB/scaffold paths (issue #309).
11. **T9** — PR template (`.github/PULL_REQUEST_TEMPLATE.md`), contributing docs ([`docs/contributing.md`](../contributing.md)), and branch-protection admin notes ([`dev-environment.md`](dev-environment.md#branch-protection)) (done).
12. **T16** — GitHub Actions (`.github/workflows/rust-lint.yml`): `rustfmt --check` on `rust/**` PRs via `scripts/ci/rustfmt-check.sh` (issue #310). Skips `rust/bindings/generated.rs` (bindgen output).
13. **T20** — GitHub Actions (`.github/workflows/rust-lint.yml`, job `Rust clippy (advisory)`): warn-only `clippy-driver` pass per Kbuild crate root via `scripts/ci/clippy-check.sh` (issue #1797). Not required for merge; L1/L2 remain the blocking ABI/parity gates. Miri and sanitizers on kernel `unsafe` stay out of scope (see below).
14. **T17** — Host WAPI SMS4 block-cipher harness (`tests/host/wapi_sms4/`): C oracle for `SMS4Crypt` / `SMS4KeyExt` / `xor_block` in `core/rtw_wapi_sms4.c` (GB/T 32907 inputs; expected outputs match the driver’s `WAPI_LITTLE_ENDIAN` layout). Run `make -C tests/host/wapi_sms4 all` locally; CI via `host-l2.yml`. Unblocks W3-135/W3-136 Rust ports with L2 differential parity.

## Out of scope (for now)

- Full USB/Wi-Fi device emulation in QEMU
- Bit-exact compare of entire `.ko` binaries
- Relying on Miri for kernel `unsafe` (not applicable to RfL modules as shipped)
