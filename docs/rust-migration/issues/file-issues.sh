#!/usr/bin/env bash
# File draft issues from docs/rust-migration/issues/*.md onto GitHub.
# Idempotent: skips draft IDs already present in ISSUE-MAP.md; appends new rows.
# ISSUE-MAP.md is a filing registry (draft ID ↔ #N), not a status tracker.
# Requires: Issues enabled on the repo; gh authenticated with issue write scope.
set -euo pipefail

ISSUE_DIR="$(cd "$(dirname "$0")" && pwd)"
# issues/ -> rust-migration/ -> docs/ -> repo root
ROOT="$(cd "$ISSUE_DIR/../../.." && pwd)"
MAP_FILE="$ISSUE_DIR/ISSUE-MAP.md"
REPO="${GITHUB_REPOSITORY:-$(gh repo view --json nameWithOwner -q .nameWithOwner)}"
# Prefer a long-lived ref so issue links survive branch deletion.
# Override with FILE_ISSUES_REF=... (e.g. a commit SHA) if needed.
if [[ -n "${FILE_ISSUES_REF:-}" ]]; then
  REF="$FILE_ISSUES_REF"
else
  REF="$(gh repo view "$REPO" --json defaultBranchRef -q .defaultBranchRef.name)"
fi
echo "Using blob ref: $REF (set FILE_ISSUES_REF to override)"

if ! gh api "repos/$REPO" --jq .has_issues | grep -q true; then
  echo "ERROR: Issues are disabled on $REPO." >&2
  echo "Enable them: GitHub → Settings → General → Features → Issues" >&2
  echo "Then re-run: $0" >&2
  exit 1
fi

labels=(
  rust-migration
  phase-1
  phase-2
  phase-3
  wave-0 wave-1 wave-2 wave-3 wave-4 wave-5 wave-6
  regression
  "size/~100"
  "size/~200"
)

echo "Ensuring labels on $REPO..."
for label in "${labels[@]}"; do
  color=0E8A16
  case "$label" in
    phase-2) color=5319E7 ;;
    phase-3) color=D4C5F9 ;;
    wave-*) color=1D76DB ;;
    size/*) color=FBCA04 ;;
    rust-migration) color=B60205 ;;
    regression) color=D93F0B ;;
  esac
  gh label create "$label" --repo "$REPO" --color "$color" --force >/dev/null
done

files=(
  epic-01-phase1.md
  epic-02-wave0.md
  epic-03-wave1.md
  epic-04-wave2.md
  epic-05-wave3.md
  epic-06-wave4.md
  epic-07-wave5.md
  epic-08-wave6.md
  epic-09-phase2.md
  epic-10-test-infra.md
  epic-11-architecture.md
  epic-12-distribution.md
  epic-13-ecosystem.md
  crate-01-workspace-wlan-types.md
  crate-02-ieee80211-ie.md
  crate-03-wlan-crypto.md
  crate-04-publish-readiness.md
  crate-05-wlan-crypto-cores.md
  test-00-test-plan-doc.md
  test-01-symbol-check.md
  test-02-host-crypto-harness.md
  test-03-ci-host-tests.md
  test-04-host-chplan-harness.md
  test-05-host-security-wlan-harness.md
  test-06-ci-l0-build.md
  test-07-ci-l1-symbols.md
  test-08-ci-l3-qemu.md
  test-09-merge-gates.md
  test-10-ci-path-filter-refactor.md
  test-11-ci-l1-rest-units.md
  test-12-ci-ko-probes-sync.md
  test-13-ci-host-l2-paths.md
  test-14-ci-bindgen-check.md
  test-15-ci-l3-pr-scope.md
  test-16-ci-rustfmt.md
  test-17-host-wapi-sms4-harness.md
  test-18-branch-protection-enable.md
  test-19-branch-protection-extended-checks.md
  test-20-ci-clippy-warn.md
  release-01-github-releases.md
  arch-00-land-doc.md
  arch-01-domain-types-seed.md
  arch-02-domain-types-chplan.md
  arch-03-domain-types-security.md
  wave0-01-docs.md
  wave0-02-kbuild.md
  wave0-03-scaffold.md
  wave1-01-bindgen.md
  wave1-02-ffi-module.md
  wave1-03-pilot-aes-ctr.md
  wave1-04-pilot-makefile-smoke.md
  wave2-01-aes-omac1.md
  wave2-02-gcmp.md
  wave2-03-aes-siv.md
  wave2-04-aes-ccm.md
  wave2-05-sha256-internal.md
  wave2-06-sha256-prf-wrap.md
  wave2-07-aes-gcm-part1.md
  wave2-08-aes-gcm-part2.md
  wave2-09-ccmp-part1.md
  wave2-10-ccmp-part2.md
  wave2-11-aes-internal-part1.md
  wave2-12-aes-internal-part2.md
  wave2-13-aes-internal-part3.md
  wave2-14-aes-internal-part4.md
  wave2-15-aes-internal-enc.md
  wave2-16-sha256.md
  wave2-17-chplan-lookup.md
  wave2-18-chplan-dfs.md
  wave2-19-chplan-country.md
  wave2-20-chplan-init.md
  wave3-01-swcrypto-ccmp-gcmp.md
  wave3-02-swcrypto-bip-tdls.md
  wave3-03-ie-parse.md
  wave3-04-security-type-str.md
  wave3-05-security-wep-primitives.md
  wave3-06-security-wep-frames.md
  wave3-07-security-tkip-mic.md
  wave3-08-wlan-util-rates.md
  wave3-09-wlan-util-ratetbl.md
  # W3-10..W3-18: filed on GitHub only (#179..#187); no local draft markdown.
  # Excluded from files[] — Tracking refresh for those IDs is via gh issue edit
  # or by adding draft specs in a future PR.
  wave3-19-rf-ch-layout.md
  wave3-20-rf-freq.md
  wave3-21-rf-lookup-tables.md
  wave3-22-rf-op-class.md
  wave3-23-rf-trx-path.md
  wave3-24-rf-txpwr-cac.md
  wave3-25-rf-tx-path-nss.md
  wave3-26-ieee80211-rates.md
  wave3-27-ieee80211-wpa-rsn-p1.md
  wave3-28-ieee80211-wpa-rsn-p2.md
  wave3-29-ieee80211-wapi-wps.md
  wave3-30-ieee80211-mac-str.md
  wave3-31-ieee80211-chbw.md
  wave3-32-ieee80211-frame-ht.md
  wave3-33-rm-util-pure.md
  wave3-34-rm-util-tokens.md
  wave3-35-vht-mcs-nss.md
  wave3-36-vht-ie-restructure.md
  wave3-37-sta-mgt-acl.md
  wave3-38-sta-mgt-aid.md
  wave3-39-recv-leaf.md
  wave3-40-xmit-rate-bmp.md
  wave3-41-ieee80211-rate-section.md
  wave3-42-ieee80211-ht-mcs-amsdu.md
  wave3-43-ieee80211-p2p-ie.md
  wave3-44-ieee80211-wfd-multiap.md
  wave3-45-vht-mcs-rate.md
  wave3-46-recv-llc-ethhdr.md
  wave3-47-recv-pn-decache.md
  wave3-48-xmit-qos-submit-ctx.md
  wave3-49-xmit-rate-bmp-aggregate.md
  wave3-50-iol-append-cmds.md
  wave3-51-rf-regd-exc.md
  wave3-52-rf-txpwr-lmt.md
  wave3-53-mlme-bssid-compare.md
  wave3-54-mlmeext-chset-nonocp.md
  wave3-55-sta-mgt-stctl-ap-tim.md
  wave3-56-rf-op-class-pref.md
  wave3-57-rf-op-class-dump.md
  wave3-58-rf-dump-txpwr-lmt.md
  wave3-59-rf-kfree-tx-gain.md
  wave3-60-cmd-priv-init.md
  wave3-61-cmd-queue-filter.md
  wave3-62-mlme-unassoc-sta.md
  wave3-63-mlme-wmm-rsn-ie.md
  wave3-64-mlme-roaming-candidate.md
  wave3-65-mlme-network-update.md
  wave3-66-mlme-80211d.md
  wave3-67-mlme-ht-ie-restructure.md
  wave3-68-mlmeext-mgnt-attrib.md
  wave3-69-mlmeext-peer-alive.md
  wave3-70-mlmeext-scan-decision.md
  wave3-71-mlmeext-pick-ch.md
  wave3-72-mlmeext-band-ie-format.md
  wave3-73-ap-sta-ie-parse.md
  wave3-74-ap-security-ie-parse.md
  wave3-75-ap-beacon-ie-update.md
  wave3-76-ieee80211-parse-elems.md
  wave3-77-sta-mgt-lookup-init.md
  wave3-78-sta-mgt-alloc.md
  wave3-79-sta-mgt-free-priv.md
  wave3-80-ap-bmc-rate.md
  wave3-81-ap-beacon-ht-wps-update.md
  wave3-82-ap-sta-expire-timeout.md
  wave3-83-ap-update-sta-info.md
  wave3-84-vht-build-handlers.md
  wave3-85-recv-sta-validate-hdr.md
  wave3-86-xmit-update-attrib.md
  wave3-87-mlme-join-select.md
  wave3-88-mlmeext-join-cmd-hdl.md
  wave3-89-mlmeext-sitesurvey-hdl-p1.md
  wave3-90-mlmeext-sitesurvey-hdl-p2.md
  wave3-91-cmd-thread.md
  wave3-92-cmd-join-drvextra.md
  wave3-93-cmd-traffic-lps-watchdog.md
  wave3-94-pwrctrl-ps-gate-lps.md
  wave3-95-sreset-lifecycle.md
  wave3-96-roch-handlers.md
  wave3-97-roch-concurrent-init.md
  wave3-98-p2p-channel-leaf.md
  wave3-99-p2p-ie-builders.md
  wave3-100-p2p-wfd-beacon-probe.md
  wave3-101-p2p-wfd-probe-assoc.md
  wave3-102-tdls-lifecycle.md
  wave3-103-tdls-ht-vht-cap.md
  wave3-104-nat25-addr-hash.md
  wave3-105-nat25-db.md
  wave3-106-rson-leaf.md
  wave3-107-mbo-ie-leaf.md
  wave3-108-wnm-btm-parse.md
  wave3-109-wapi-pn-cam.md
  wave3-110-ft-ie-build.md
  wave3-111-rm-parse-subelem.md
  wave3-112-rm-fsm-queue.md
  wave3-113-mp-pmac-generators.md
  wave3-114-mem-premem-buffers.md
  wave3-115-sdio-cmd-io.md
  wave3-116-eeprom-bitbang.md
  wave3-117-eeprom-read-write.md
  wave3-118-odm-phydm-init.md
  wave3-119-odm-adaptivity-leaf.md
  wave3-120-odm-radar-txpwr.md
  wave3-121-mi-ch-union.md
  wave3-122-mi-status-leaf.md
  wave3-123-mi-netif-buddy.md
  wave3-124-ioctl-connect-leaf.md
  wave3-125-ioctl-scan-channel.md
  wave3-126-btcoex-init-notify.md
  wave3-127-btcoex-handler-policy.md
  wave3-128-bf-entry-packet-leaf.md
  wave3-129-bf-init-cmd-leaf.md
  wave3-130-debug-version-log.md
  wave3-131-debug-drv-cfg-dump.md
  wave3-138-debug-drv-cfg-hci-xmit.md
  wave3-132-debug-test-hooks.md
  wave3-133-debug-sec-cam-dump.md
  wave3-134-debug-tx-rx-dumps.md
  wave3-135-wapi-sms4-core.md
  wave3-136-wapi-sms4-pn-iv.md
  wave3-137-btcoex-wifionly.md
  wave3-139-wapi-sms4-ofb-crypt.md
  wave3-140-wapi-sms4-mic.md
  wave3-141-wapi-pn-qos-cache.md
  wave4-01-hal-hw-rate-map.md
  wave4-02-hal-rsvd-page-cache.md
  wave4-03-hal-dump-chip-info.md
  wave4-04-hal-dump-macaddr.md
  wave4-05-hal-mrate-to-hw-rate.md
  wave4-06-hal-dump-fw-info.md
  wave4-07-hal-intf-dump-trx-mode.md
  wave4-08-hal-intf-dump-rf-nss.md
  wave4-09-hal-phy-bit-shift.md
  wave4-10-hal-halmac-enum-mappers.md
  wave4-11-hal-halmac-rsvd-page-map.md
  wave4-12-hal-halmac-trx-share-dump.md
  wave4-13-hal-set-brate-cfg.md
  wave4-14-hal-legal-channel.md
  wave4-15-hal-out-pipe-mapping.md
  wave4-16-hal-mgntframe-raid.md
  wave4-17-hal-hdata-rate-strings.md
  wave4-18-hal-phy-rf-shadow-core.md
  wave4-19-hal-phy-rf-shadow-flags.md
  wave4-20-hal-phy-rf-shadow-compare.md
  wave4-21-hal-halmac-drv-network-port.md
  wave4-22-hal-halmac-rf-type.md
  wave4-23-hal-halmac-usb-fifo-mappers.md
  wave4-24-hal-halmac-fw-led-phy-param.md
  wave4-25-hal-usb-scaffold.md
  wave4-26-hal-halmac-phy-parameter.md
  wave4-27-hal-halmac-version-string.md
  wave4-28-hal-usb-vendor-wvalue.md
  wave4-29-hal-dm-scaffold.md
  wave4-30-hal-dm-board-type.md
  wave4-31-hal-dm-dump-sta-info.md
  wave4-32-hal-dm-dump-sta-traffic.md
  wave4-33-hal-usb-sync-read.md
  wave4-34-hal-usb-sync-write.md
  wave4-35-hal-phy-rf-max-reg.md
  wave4-36-hal-intf-chip-odm-map.md
  wave4-37-hal-usb-async-vendor-write.md
  wave4-38-hal-dm-odm-endian-hooks.md
  wave4-39-hal-com-tx-aclt-force-dump.md
  wave4-40-hal-com-tx-aclt-confs-dump.md
  wave3-142-wapi-sms4-frame-crypt.md
  wave4-41-hal-dump-hal-spec.md
  wave4-42-hal-dump-tx-fifo.md
  wave4-43-hal-usb-free-recv-priv.md
  wave4-44-hal-usb-c2h-hisr.md
  wave4-45-hal-usb-init-recv-priv-p1.md
  wave4-46-hal-usb-init-recv-priv-p2.md
  wave4-47-hal-com-c2h-evt-read.md
  wave4-48-hal-com-get-port-defaults.md
  wave4-49-hal-com-hw-port-ctrl.md
  wave3-143-debug-mac-bb-reg-dump.md
  wave3-144-debug-adapters-status.md
  wave3-145-debug-proc-mlme-leaf.md
  wave3-146-debug-proc-sec-info.md
  wave3-147-debug-proc-roam-leaf.md
  wave3-148-debug-proc-roam-setters.md
  wave3-149-debug-proc-defs-reg.md
  wave3-150-debug-proc-rx-tx-stat.md
  wave3-151-debug-proc-scan-param.md
  wave3-152-debug-proc-war-offload-p1.md
  wave3-153-debug-proc-war-offload-ipv6.md
  wave3-154-debug-proc-war-offload-mdns-p1.md
  wave3-155-debug-proc-rson-data.md
  wave3-156-debug-proc-survey-info.md
  wave4-50-hal-com-c2h-iqk-offload.md
  wave4-51-hal-com-reqtxrpt-mi-mac.md
  wave4-52-hal-com-sec-cam-rw.md
  wave4-53-hal-usb-set-intf-ops.md
  wave4-54-hal-com-sec-cam-clr.md
  wave4-55-hal-com-sec-cam-ent.md
  wave4-56-hal-com-c2h-debug-leaf.md
  wave3-157-debug-proc-war-offload-mdns-p2.md
  wave3-158-debug-proc-ap-info.md
  wave3-159-debug-proc-trx-info.md
  wave3-160-debug-proc-rate-leaf.md
  wave4-57-hal-com-c2h-mac-hidden.md
  wave4-58-hal-com-c2h-per-rate-lps.md
  wave4-59-hal-intf-chip-configure.md
  wave4-60-hal-intf-chip-version-defaults.md
  wave4-61-hal-intf-data-init.md
  wave4-62-hal-intf-data-teardown.md
  wave4-63-hal-intf-dm-init.md
  wave4-64-hal-intf-chip-rftype.md
  wave4-65-hal-intf-rfpath-init.md
  wave4-66-hal-intf-trxnss-init.md
  wave4-67-hal-intf-power-on-off.md
  wave4-68-hal-intf-sw-led.md
  wave4-69-hal-intf-init-opmode.md
  wave4-70-hal-intf-interrupt-ips.md
  wave4-71-hal-intf-fw-dl.md
  wave4-72-hal-intf-inirp.md
  wave4-73-hal-intf-hwreg-odm.md
  wave4-74-hal-intf-sreset-dispatch.md
  wave4-75-hal-intf-hal-deinit.md
  wave4-76-hal-intf-fw-mem-clear-int.md
  wave4-77-hal-com-c2h-pkt-dispatch.md
  wave4-78-hal-intf-thread-iol-dispatch.md
  wave4-79-hal-dm-fw-offload-caps.md
  wave4-80-hal-intf-iface-init.md
  wave4-81-hal-intf-hal-init.md
  wave4-82-hal-intf-bb-rf-reg.md
  wave4-83-hal-intf-xmit-recv-thread.md
  wave4-84-hal-dm-phydm-priv-odm-iface.md
  wave4-85-hal-dm-init-odm-adaptivity-hooks.md
  wave4-86-hal-com-customer-str-sync.md
  wave4-87-hal-intf-xmit-dispatch.md
  wave4-88-hal-dm-init-odm-hook-tail.md
  wave4-89-hal-dm-phydm-ops-init.md
  wave4-90-hal-com-config-channel-plan-p1.md
  wave4-91-hal-com-config-channel-plan-p2.md
  wave4-92-hal-dm-phydm-igi-iqk-queries.md
  wave4-93-hal-dm-min-rssi-phy-cnt-queries.md
  wave4-94-hal-dm-set-odm-var-core.md
  wave4-95-hal-dm-get-odm-var.md
  wave4-96-hal-dm-set-odm-var-rx-dump.md
  wave4-97-hal-com-update-sta-wset-mimo.md
  wave4-98-hal-dm-iqk-lck-trigger.md
  wave4-99-hal-com-sta-smps-rate-mask.md
  wave4-100-hal-dm-dynamic-txpwr.md
  wave4-101-hal-dm-phydm-cal-trigger.md
  wave4-102-hal-dm-rrsr-ctrl.md
  wave4-103-hal-dm-runtime-trx-path.md
  wave4-104-hal-dm-crystal-cap.md
  wave4-105-hal-dm-iqk-trigger-dbg.md
  wave4-106-hal-dm-dbg-rf-cal-test.md
  wave4-107-hal-dm-ra-registed.md
  wave4-108-hal-dm-trx-cfg-txss.md
  wave4-109-hal-dm-halmac-dm-leaf.md
  wave4-110-hal-dm-cfg-phy-para.md
  wave4-111-hal-dm-dyn-soml.md
  wave4-112-hal-dm-read-efuse-trim.md
  wave4-113-hal-dm-phydm-init.md
  wave4-117-hal-com-update-sta-ra-info.md
  wave4-118-hal-com-req-per-rpt-cmd.md
  wave4-119-hal-com-mbid-cam-search.md
  wave4-120-hal-com-mbid-cam-alloc.md
  wave4-121-hal-com-get-rsvd-page.md
  wave4-122-hal-com-dump-rsvd-fifo.md
  wave4-123-hal-com-gpio-wl-ctrl.md
  wave4-124-hal-com-tx-aclt-setters.md
  wave4-125-hal-com-mbid-cam-cache-dump.md
  wave4-126-hal-com-mbid-cam-hw-push.md
  wave4-127-hal-com-rcr-leaf.md
  wave4-128-hal-com-rcr-chk-bssid.md
  wave4-129-hal-com-tsf-iface-ctrl.md
  wave4-130-hal-com-tsf-periodic-chk.md
  wave4-131-hal-com-dft-port-h2c.md
  wave4-132-hal-com-bcn-interval-adjust.md
  wave4-133-hal-com-mbid-macaddr.md
  wave4-134-hal-com-msr-nettype.md
  wave4-135-hal-com-halmac-bssid-mac.md
  wave4-136-hal-com-fw-rsvdpage-h2c.md
  wave4-137-hal-com-rcr-am-hwvar.md
  wave4-138-hal-com-fw-bcn-offload.md
  wave4-139-hal-com-fw-media-status.md
  wave4-140-hal-com-gpio-pin-mmio.md
  wave4-141-hal-com-mbid-cam-read.md
  wave4-142-hal-com-gpio-api.md
  wave4-143-hal-com-tsf-reset-offload.md
  wave4-144-hal-com-btc-port-h2c.md
  wave4-145-hal-com-fw-aoac-rsvd.md
  wave4-146-hal-com-ps-rsvd-page.md
  wave4-147-hal-com-p2p-ps-offload.md
  wave4-148-hal-com-fw-dbg-msg-h2c.md
  wave4-149-hal-com-wow-rxdma.md
  wave4-150-hal-com-wow-ctrl-chk.md
  wave4-151-hal-com-bf-rf-num.md
  wave4-152-hal-com-bf-csi-rate.md
  wave4-153-hal-com-p2p-rsvd-h2c.md
  wave4-154-hal-com-p2p-wow-offload-h2c.md
  wave4-155-hal-com-lps-frame-construct.md
  wave4-156-hal-com-lps-pg-info-rsvd.md
  wave3-161-debug-proc-rate-setter.md
  wave3-162-debug-proc-rx-cnt-dump.md
  wave3-163-debug-proc-ps-dbg.md
  wave3-164-debug-proc-dbg-logs.md
  wave3-165-debug-proc-hw-status.md
  wave3-166-debug-proc-rx-signal.md
  wave3-167-pwrctrl-ips-enter-leave.md
  wave3-168-debug-proc-test-setters.md
  wave3-169-debug-rf-bb-reg-dump-ex.md
  wave3-170-debug-regsty-rx-ampdu-limit.md
  wave3-171-recv-rx-bh-tk-dump.md
  wave3-172-pwrctrl-fw-ps-state.md
  wave3-173-pwrctrl-ps-processor.md
  wave3-174-pwrctrl-leave-lps-tp-check.md
  wave3-175-pwrctrl-rpwm-cpwm.md
  wave3-176-recv-rx-bh-tk-set.md
  wave3-177-recv-ap-pwrbit-wmmps.md
  wave3-178-recv-signal-headers.md
  wave3-179-pwrctrl-register-alive.md
  wave3-180-pwrctrl-unregister-alive.md
  wave3-181-pwrctrl-exec-lps-rfon.md
  wave3-182-pwrctrl-wow-lps-level.md
  wave3-183-pwrctrl-ps-rdy-check.md
  wave3-184-pwrctrl-pm-setters.md
  wave3-185-pwrctrl-fw-in-ips.md
  wave3-186-pwrctrl-set-ps-mode-p1.md
  wave3-187-pwrctrl-set-ps-mode-p2.md
  wave3-188-pwrctrl-cpwm-int.md
  wave3-189-pwrctrl-init-p1.md
  wave3-190-pwrctrl-init-free-p2.md
  wave3-191-bf-cmd-traffic-leaf.md
  wave3-192-bf-sounding-enter-p1.md
  wave3-193-bf-sounding-leave-p2.md
  wave3-194-pwrctrl-early-suspend-resume.md
  wave3-195-pwrctrl-pwr-wakeup.md
  wave3-196-pwrctrl-wow-pm-setters.md
  wave3-197-bf-update-txbf-attrib.md
  wave3-198-mi-dump-status.md
  wave3-199-mi-scan-drv-threads.md
  wave3-200-pwrctrl-wowlan-priv-store.md
  wave3-201-bf-txvector-cap-leaf.md
  wave3-202-mi-timer-intf-lifecycle.md
  wave3-203-debug-proc-ht-registry.md
  wave3-204-debug-proc-rx-ampdu.md
  wave3-205-debug-proc-driver-ampdu-tuning.md
  wave3-206-debug-proc-tx-ampdu-misc.md
  wave3-207-debug-proc-tx-amsdu.md
  wave3-208-debug-proc-vht-24g.md
  wave3-209-debug-proc-en-fwps.md
  wave3-210-debug-phy-cap-dump.md
  wave3-211-debug-proc-phy-cap-registry.md
  wave3-212-debug-proc-tdls-enable.md
  wave3-213-debug-proc-tdls-network-sta.md
  wave3-214-debug-proc-malloc-best-ch.md
  wave3-215-debug-proc-btcoex-dbg.md
  wave3-216-debug-proc-rf4ce-sreset.md
  wave3-217-debug-proc-wow-registry.md
  wave3-218-debug-proc-wow-pattern.md
  wave3-219-debug-proc-ps-wmm-bcn.md
  wave3-220-debug-proc-monitor-xmit.md
  wave3-221-debug-proc-tx-mgmt-test.md
  wave3-222-debug-proc-mcc-setters.md
  wave3-223-debug-proc-mcc-tp-setters.md
  wave3-224-debug-proc-txss-tp.md
  wave3-225-debug-proc-lps-chk-tp.md
  wave3-226-debug-proc-static-smps.md
  wave3-227-debug-proc-ack-timeout.md
  wave3-228-debug-proc-fw-offload.md
  wave3-229-debug-proc-fw-tbtt.md
  wave3-230-debug-proc-iqk-lck.md
  wave3-231-debug-proc-pci-setters.md
  wave3-232-debug-proc-pci-dumps.md
  wave3-233-debug-proc-ring-dumps.md
  wave3-234-debug-proc-rtkm-info.md
  wave3-235-debug-proc-wow-keepalive.md
  wave3-236-debug-proc-p2p-wowlan.md
  # E14: 2026-11 C→Rust port review regression fixes (+ T21–T24 guards under E10)
  epic-14-port-regression-fixes.md
  fix-01-pwrctrl-systime-width.md
  fix-02-pwrctrl-ps-mode-num.md
  fix-03-debug-adapters-status-dbgdump.md
  fix-04-pwrctrl-set-ps-tdls-nulldata.md
  fix-05-adapter-offsets-exported.md
  fix-06-hal-com-customer-str-gating.md
  fix-07-makefile-cfg-parity.md
  fix-08-debug-proc-cfg-gates.md
  fix-09-hal-shim-guards.md
  fix-10-hal-dm-narrowband-hooks.md
  fix-11-wrapping-arithmetic.md
  fix-12-sec-read-cam-ent-null.md
  fix-13-debug-proc-setter-parity.md
  fix-14-pwrctrl-dropped-diagnostics.md
  fix-15-halmac-dm-print-shift.md
  fix-16-beamforming-sounding-dim.md
  fix-17-extern-signature-drift.md
  fix-18-debug-proc-input-validation.md
  fix-19-c2h-evt-wapi-robustness.md
  test-21-generated-rust-cfgs.md
  test-22-ci-config-matrix.md
  test-23-ci-ffi-drift-panic-inventory.md
  test-24-l2-fidelity.md
)

# draft_id -> github issue number
declare -A ID_TO_NUM=()

load_map() {
  [[ -f "$MAP_FILE" ]] || return 0
  while IFS= read -r line; do
    if [[ "$line" =~ ^\|\ ([A-Za-z0-9-]+)\ \|\ #([0-9]+)\ \| ]]; then
      ID_TO_NUM["${BASH_REMATCH[1]}"]="${BASH_REMATCH[2]}"
    fi
  done <"$MAP_FILE"
}

ensure_map_header() {
  if [[ ! -f "$MAP_FILE" ]]; then
    {
      echo "# Issue map"
      echo ""
      echo "Generated/updated by \`docs/rust-migration/issues/file-issues.sh\`."
      echo ""
      echo "| Draft ID | GitHub | Title |"
      echo "|----------|--------|-------|"
    } >"$MAP_FILE"
  elif ! grep -q '^| Draft ID |' "$MAP_FILE"; then
    {
      echo "# Issue map"
      echo ""
      echo "| Draft ID | GitHub | Title |"
      echo "|----------|--------|-------|"
      cat "$MAP_FILE"
    } >"$MAP_FILE.tmp"
    mv "$MAP_FILE.tmp" "$MAP_FILE"
  fi
}

extract_field() {
  local file="$1" key="$2"
  sed -n "/^---$/,/^---$/p" "$file" | sed -n "s/^${key}:[[:space:]]*//p" | head -1
}

parse_id_list() {
  # "[A, B]" or "[]" -> newline-separated ids
  local raw="$1"
  raw="${raw#\[}"
  raw="${raw%\]}"
  raw="${raw//,/ }"
  for tok in $raw; do
    tok="${tok// /}"
    [[ -n "$tok" ]] && printf '%s\n' "$tok"
  done
}

body_without_frontmatter() {
  local file="$1"
  awk 'BEGIN{fm=0} /^---$/{fm++; next} fm>=2{print}' "$file"
}

# Rewrite markdown links to absolute GitHub blob URLs so they work in Issues UI.
# Handles repo-root paths (core/foo.c) and relative paths from the draft file.
rewrite_links() {
  local src_file="$1"
  local body="$2"
  local src_dir
  src_dir="$(cd "$(dirname "$src_file")" && pwd)"
  REWRITE_BODY="$body" python3 - "$ROOT" "$REPO" "$REF" "$src_dir" <<'PY'
import os, re, sys

root, repo, ref, src_dir = sys.argv[1:5]
body = os.environ["REWRITE_BODY"]
blob = "https://github.com/{}/blob/{}/".format(repo, ref)

def to_repo_rel(url):
    if url.startswith(("http://", "https://", "mailto:", "#")):
        return None
    path = url.split()[0] if url else url
    if path.startswith("/"):
        return None
    abs_path = os.path.normpath(os.path.join(src_dir, path))
    try:
        rel = os.path.relpath(abs_path, root)
    except ValueError:
        return None
    if rel.startswith(".."):
        if path.startswith(("core/", "docs/", "hal/", "os_dep/", "include/", "rust/")):
            return path.lstrip("./")
        return None
    return rel.replace(os.sep, "/")

def repl(m):
    text, url = m.group(1), m.group(2)
    rel = to_repo_rel(url)
    if rel is None:
        return m.group(0)
    return "[{}]({}{})".format(text, blob, rel)

sys.stdout.write(re.sub(r"\[([^\]]+)\]\(([^)]+)\)", repl, body))
PY
}

append_dependency_footer() {
  local body="$1"
  local epic_id="$2"
  local blocked_csv="$3"
  local footer=""

  if [[ -n "$epic_id" && -n "${ID_TO_NUM[$epic_id]:-}" ]]; then
    footer+="- **Epic:** #${ID_TO_NUM[$epic_id]} (\`$epic_id\`)"$'\n'
  elif [[ -n "$epic_id" ]]; then
    footer+="- **Epic:** \`$epic_id\` (not filed yet)"$'\n'
  fi

  local blocked_line=""
  while IFS= read -r dep; do
    [[ -z "$dep" ]] && continue
    if [[ -n "${ID_TO_NUM[$dep]:-}" ]]; then
      blocked_line+="#${ID_TO_NUM[$dep]} (\`$dep\`), "
    else
      blocked_line+="\`$dep\` (not filed yet), "
    fi
  done < <(parse_id_list "$blocked_csv")

  if [[ -n "$blocked_line" ]]; then
    blocked_line="${blocked_line%, }"
    footer+="- **Blocked by:** $blocked_line"$'\n'
  fi

  if [[ -n "$footer" ]]; then
    printf '%s\n\n## Tracking\n\n%s' "$body" "$footer"
  else
    printf '%s' "$body"
  fi
}

map_has_id() {
  local id="$1"
  [[ -n "${ID_TO_NUM[$id]:-}" ]]
}

# Append a row to the main map table (after the last table row, before ## Superseded issues).
append_map_row() {
  local row="$1"
  MAP_ROW="$row" python3 - "$MAP_FILE" <<'PY'
import os, sys
path = sys.argv[1]
row = os.environ["MAP_ROW"]
with open(path) as f:
    lines = f.readlines()
main_lines = lines
superseded_idx = next(
    (i for i, line in enumerate(lines) if line.startswith("## Superseded issues")),
    len(lines),
)
main_lines = lines[:superseded_idx]
last_table_idx = None
for i, line in enumerate(main_lines):
    if line.startswith("| ") and not line.startswith("| Draft ID") and not line.startswith("|----------"):
        last_table_idx = i
if last_table_idx is not None:
    out = lines[: last_table_idx + 1]
    out.append(row + "\n")
    out.extend(lines[last_table_idx + 1 :])
else:
    out = list(lines)
    if out and not out[-1].endswith("\n"):
        out[-1] += "\n"
    out.append(row + "\n")
with open(path, "w") as f:
    f.writelines(out)
PY
}

find_existing_issue_by_title() {
  local title="$1"
  gh issue list --repo "$REPO" --state all --search "in:title \"$title\"" --json number,title \
    | jq --arg title "$title" -r '.[] | select(.title == $title) | .number' | head -1
}

# True if the live GitHub body still has unresolved draft-id placeholders in Tracking.
tracking_needs_refresh() {
  local num="$1"
  local body
  body="$(gh issue view "$num" --repo "$REPO" --json body -q .body)"
  [[ "$body" == *"(not filed yet)"* ]]
}

# Replace only the ## Tracking section (or append it), preserving any manual body edits above it.
patch_tracking_section() {
  local num="$1"
  local new_footer="$2"
  local current
  current="$(gh issue view "$num" --repo "$REPO" --json body -q .body)"
  local patched
  patched="$(CURRENT_BODY="$current" NEW_FOOTER="$new_footer" python3 <<'PY'
import os, re
current = os.environ["CURRENT_BODY"]
footer = os.environ["NEW_FOOTER"].rstrip() + "\n"
parts = re.split(r"\n## Tracking\n", current, maxsplit=1)
base = parts[0].rstrip()
print(base + "\n\n## Tracking\n\n" + footer, end="")
PY
)"
  gh issue edit "$num" --repo "$REPO" --body "$patched" >/dev/null
}

load_map
ensure_map_header

created=0
skipped=0

for f in "${files[@]}"; do
  path="$ISSUE_DIR/$f"
  title="$(extract_field "$path" title | sed 's/^"//;s/"$//')"
  labels_csv="$(extract_field "$path" labels)"
  id="$(extract_field "$path" id)"
  epic_id="$(extract_field "$path" epic)"
  blocked_csv="$(extract_field "$path" blocked_by)"
  [[ -z "$blocked_csv" ]] && blocked_csv="[]"

  if map_has_id "$id"; then
    echo "Skipping $id (already in ISSUE-MAP.md as #${ID_TO_NUM[$id]})"
    skipped=$((skipped + 1))
    continue
  fi

  existing="$(find_existing_issue_by_title "$title" || true)"
  if [[ -n "$existing" ]]; then
    echo "Skipping $id (found existing #$existing by title); recording in map"
    ID_TO_NUM["$id"]="$existing"
    append_map_row "| $id | #$existing | $title |"
    skipped=$((skipped + 1))
    continue
  fi

  label_args=()
  labels_csv="${labels_csv#\[}"
  labels_csv="${labels_csv%\]}"
  IFS=',' read -ra raw_labels <<<"$labels_csv"
  for lab in "${raw_labels[@]}"; do
    lab="$(echo "$lab" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
    [[ -n "$lab" ]] && label_args+=(--label "$lab")
  done

  body="$(body_without_frontmatter "$path")"
  body="$(rewrite_links "$path" "$body")"
  body="$(append_dependency_footer "$body" "$epic_id" "$blocked_csv")"

  echo "Creating: $title"
  url="$(gh issue create --repo "$REPO" --title "$title" --body "$body" "${label_args[@]}")"
  num="${url##*/}"
  ID_TO_NUM["$id"]="$num"
  append_map_row "| $id | #$num | $title |"
  echo "  -> $url"
  created=$((created + 1))
done

# Second pass: refresh ## Tracking only when the live body still has "(not filed yet)"
# placeholders, or when FORCE_REFRESH=1. Never rewrite the full issue body on re-run.
echo ""
echo "Refreshing Tracking footers where deps were unresolved..."
refreshed=0
for f in "${files[@]}"; do
  path="$ISSUE_DIR/$f"
  id="$(extract_field "$path" id)"
  num="${ID_TO_NUM[$id]:-}"
  [[ -z "$num" ]] && continue
  epic_id="$(extract_field "$path" epic)"
  blocked_csv="$(extract_field "$path" blocked_by)"
  [[ -z "$blocked_csv" ]] && blocked_csv="[]"

  if [[ "${FORCE_REFRESH:-0}" != "1" ]] && ! tracking_needs_refresh "$num"; then
    continue
  fi

  # Build footer-only content via append_dependency_footer on empty body, then strip preamble.
  footer_body="$(append_dependency_footer "" "$epic_id" "$blocked_csv")"
  footer="$(printf '%s' "$footer_body" | awk 'BEGIN{p=0} /^## Tracking$/{p=1; next} p{print}')"
  patch_tracking_section "$num" "$footer"
  echo "  refreshed Tracking on #$num ($id)"
  refreshed=$((refreshed + 1))
done

echo ""
echo "Done. created=$created skipped=$skipped refreshed=$refreshed map=$MAP_FILE"
echo "Tip: run after merge to default branch so blob links use \$REF=$REF."
echo "     FORCE_REFRESH=1 rewrites Tracking even when no placeholders remain."
