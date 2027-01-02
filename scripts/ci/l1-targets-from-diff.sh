#!/bin/bash
# Map changed paths to rust-check-symbols-* make targets (T7 PR3).
# Prints a space-separated target list on stdout; full suite on uncertainty.
set -euo pipefail

BASE_REF="${1:-origin/master}"

if ! git rev-parse --verify "${BASE_REF}" >/dev/null 2>&1; then
	echo "l1-targets-from-diff: cannot resolve ${BASE_REF}, using full suite" >&2
	BASE_REF="HEAD~1"
fi

mapfile -t changed < <(
	git diff --name-only "${BASE_REF}"...HEAD 2>/dev/null \
		|| git diff --name-only "${BASE_REF}" HEAD
)

FULL_SUITE=0
declare -A selected=()

add_target() {
	selected["$1"]=1
}

for path in "${changed[@]}"; do
	case "${path}" in
	scripts/ci/l1-targets-from-diff.sh \
	| scripts/ci/rustfmt-check.sh \
	| scripts/ci/run-l1-unit-checks.sh)
		: # CI helper scripts — do not expand to full L1 suite
		;;
	.github/workflows/rust-lint.yml \
	| docs/rust-migration/dev-environment.md \
	| docs/rust-migration/test-plan.md)
		: # docs / rustfmt workflow — no L1 swap
		;;
	Makefile \
	| docs/rust-migration/scripts/* \
	| scripts/ci/* \
	| .github/workflows/module-l1.yml)
		FULL_SUITE=1
		break
		;;
	rust/rtw_chplan.rs \
	| core/rtw_chplan.c \
	| core/rtw_chplan.h)
		add_target rust-check-symbols-rtw-chplan
		;;
	rust/rtw_chplan_rest.rs \
	| core/rtw_chplan_rest.c \
	| tests/host/chplan/*rest*)
		add_target rust-check-symbols-rtw-chplan-rest
		;;
	rust/rtw_io_rest.rs \
	| core/rtw_io_rest.c \
	| tests/host/io/*)
		add_target rust-check-symbols-rtw-io-rest
		;;
	rust/rtw_swcrypto.rs \
	| core/rtw_swcrypto.c \
	| core/rtw_swcrypto_rest.c)
		add_target rust-check-symbols-rtw-swcrypto
		;;
	rust/rtw_ieee80211.rs \
	| core/rtw_ieee80211.c)
		add_target rust-check-symbols-rtw-ieee80211
		;;
	rust/rtw_ieee80211_rest.rs \
	| core/rtw_ieee80211_rest.c \
	| tests/host/ie/*rest*)
		add_target rust-check-symbols-rtw-ieee80211-rest
		;;
	tests/host/ie/*)
		add_target rust-check-symbols-rtw-ieee80211
		;;
	rust/rtw_security.rs \
	| rust/rtw_security_rest.rs \
	| core/rtw_security.c \
	| core/rtw_security_rest.c \
	| tests/host/security/*)
		add_target rust-check-symbols-rtw-security
		add_target rust-check-symbols-rtw-security-rest-misc
		;;
	rust/rtw_wlan_util.rs \
	| core/rtw_wlan_util.c \
	| tests/host/wlan_util/*)
		add_target rust-check-symbols-rtw-wlan-util
		;;
	rust/rtw_wapi_sms4.rs \
	| core/rtw_wapi_sms4.c \
	| core/rtw_wapi_sms4_rest.c \
	| tests/host/wapi_sms4/*)
		add_target rust-check-symbols-rtw-wapi-sms4
		;;
	rust/rtw_btcoex_wifionly.rs \
	| core/rtw_btcoex_wifionly.c \
	| tests/host/btcoex/btcoex_wifionly_c_ref.c \
	| tests/host/btcoex/*)
		add_target rust-check-symbols-rtw-btcoex-wifionly
		;;
	rust/rtw_pwrctrl_ips.rs \
	| core/rtw_pwrctrl.c \
	| tests/host/pwrctrl/host_pwrctrl_ips_shim.c \
	| tests/host/pwrctrl/test_pwrctrl_ips.c \
	| tests/host/pwrctrl/ips_vectors.json)
		add_target rust-check-symbols-rtw-pwrctrl-ips
		;;
	rust/rtw_pwrctrl_fw_ps.rs \
	| tests/host/pwrctrl/host_pwrctrl_fw_ps_shim.c)
		add_target rust-check-symbols-rtw-pwrctrl-fw-ps
		;;
	rust/rtw_pwrctrl_ps.rs \
	| core/rtw_pwrctrl.c \
	| tests/host/pwrctrl/host_pwrctrl_ps_processor_shim.c \
	| tests/host/pwrctrl/test_pwrctrl_ps_processor.c \
	| tests/host/pwrctrl/ps_processor_vectors.json)
		add_target rust-check-symbols-rtw-pwrctrl-ps
		;;
	rust/rtw_pwrctrl_lps_tp.rs \
	| core/rtw_pwrctrl.c \
	| tests/host/pwrctrl/host_pwrctrl_lps_tp_shim.c \
	| tests/host/pwrctrl/test_pwrctrl_lps_tp.c \
	| tests/host/pwrctrl/lps_tp_vectors.json)
		add_target rust-check-symbols-rtw-pwrctrl-lps-tp
		;;
	rust/rtw_pwrctrl_lps_exec.rs \
	| core/rtw_pwrctrl.c \
	| tests/host/pwrctrl/host_pwrctrl_lps_exec_shim.c \
	| tests/host/pwrctrl/test_pwrctrl_lps_exec.c \
	| tests/host/pwrctrl/lps_exec_vectors.json)
		add_target rust-check-symbols-rtw-pwrctrl-lps-exec
		;;
	rust/rtw_pwrctrl_rpwm.rs \
	| core/rtw_pwrctrl.c \
	| tests/host/pwrctrl/host_pwrctrl_rpwm_shim.c \
	| tests/host/pwrctrl/test_pwrctrl_rpwm.c \
	| tests/host/pwrctrl/rpwm_vectors.json)
		add_target rust-check-symbols-rtw-pwrctrl-rpwm
		;;
	rust/rtw_pwrctrl_cpwm_int.rs \
	| rust/rtw_pwrctrl_cpwm_int_host.rs \
	| core/rtw_pwrctrl.c \
	| tests/host/pwrctrl/host_pwrctrl_cpwm_int_shim.c \
	| tests/host/pwrctrl/test_pwrctrl_cpwm_int.c \
	| tests/host/pwrctrl/cpwm_int_vectors.json)
		add_target rust-check-symbols-rtw-pwrctrl-cpwm-int
		;;
	rust/rtw_pwrctrl_alive.rs \
	| core/rtw_pwrctrl.c \
	| tests/host/pwrctrl/host_pwrctrl_alive_shim.c \
	| tests/host/pwrctrl/test_pwrctrl_register_alive.c \
	| tests/host/pwrctrl/register_alive_vectors.json \
	| tests/host/pwrctrl/test_pwrctrl_unregister_alive.c \
	| tests/host/pwrctrl/unregister_alive_vectors.json)
		add_target rust-check-symbols-rtw-pwrctrl-alive
		;;
	rust/rtw_pwrctrl_wow.rs \
	| core/rtw_pwrctrl.c \
	| tests/host/pwrctrl/host_pwrctrl_wow_lps_shim.c \
	| tests/host/pwrctrl/test_pwrctrl_wow_lps_level.c \
	| tests/host/pwrctrl/wow_lps_level_vectors.json)
		add_target rust-check-symbols-rtw-pwrctrl-wow
		;;
	rust/rtw_pwrctrl_ps_rdy.rs \
	| core/rtw_pwrctrl.c \
	| tests/host/pwrctrl/host_pwrctrl_ps_rdy_shim.c \
	| tests/host/pwrctrl/test_pwrctrl_ps_rdy.c \
	| tests/host/pwrctrl/ps_rdy_vectors.json)
		add_target rust-check-symbols-rtw-pwrctrl-ps-rdy
		;;
	rust/rtw_pwrctrl_init.rs \
	| core/rtw_pwrctrl.c \
	| tests/host/pwrctrl/host_pwrctrl_init_shim.c \
	| tests/host/pwrctrl/test_pwrctrl_init.c \
	| tests/host/pwrctrl/init_vectors.json)
		add_target rust-check-symbols-rtw-pwrctrl-init
		;;
	rust/rtw_pwrctrl_resume.rs \
	| tests/host/pwrctrl/host_pwrctrl_resume_shim.c \
	| tests/host/pwrctrl/test_pwrctrl_resume.c)
		add_target rust-check-symbols-rtw-pwrctrl-resume
		;;
	rust/rtw_pwrctrl_wakeup.rs \
	| rust/rtw_pwrctrl_wakeup_host.rs \
	| core/rtw_pwrctrl.c \
	| tests/host/pwrctrl/host_pwrctrl_wakeup_shim.c \
	| tests/host/pwrctrl/test_pwrctrl_wakeup.c \
	| tests/host/pwrctrl/wakeup_vectors.json)
		add_target rust-check-symbols-rtw-pwrctrl-wakeup
		;;
	rust/rtw_pwrctrl_pm.rs \
	| core/rtw_pwrctrl.c \
	| tests/host/pwrctrl/host_pwrctrl_pm_shim.c \
	| tests/host/pwrctrl/test_pwrctrl_pm_setters.c \
	| tests/host/pwrctrl/pm_setters_vectors.json)
		add_target rust-check-symbols-rtw-pwrctrl-pm
		;;
	rust/rtw_pwrctrl_set_ps.rs \
	| core/rtw_pwrctrl.c \
	| tests/host/pwrctrl/host_pwrctrl_set_ps_shim.c \
	| tests/host/pwrctrl/test_pwrctrl_set_ps.c \
	| tests/host/pwrctrl/set_ps_vectors.json)
		add_target rust-check-symbols-rtw-pwrctrl-set-ps
		;;
	rust/rtw_rf_rest.rs \
	| rust/rtw_rf_op_class_pref.rs \
	| rust/rtw_rf_op_class_dump.rs \
	| rust/rtw_rf_dump_txpwr_lmt.rs \
	| rust/rtw_rf_kfree_tx_gain.rs \
	| core/rtw_rf_rest.c \
	| core/rtw_rf_op_class_pref.c \
	| core/rtw_rf_op_class_dump.c \
	| core/rtw_rf_dump_txpwr_lmt.c \
	| core/rtw_rf_kfree_tx_gain.c \
	| tests/host/rf/*)
		add_target rust-check-symbols-rtw-rf-rest
		add_target rust-check-symbols-rtw-rf-op-class-pref
		add_target rust-check-symbols-rtw-rf-op-class-dump
		add_target rust-check-symbols-rtw-rf-dump-txpwr-lmt
		add_target rust-check-symbols-rtw-rf-kfree-tx-gain
		;;
	rust/rtw_vht.rs \
	| core/rtw_vht.c \
	| core/rtw_vht_rest.c \
	| tests/host/vht/*)
		add_target rust-check-symbols-rtw-vht
		add_target rust-check-symbols-rtw-vht-restructure
		;;
	rust/rtw_sta_mgt.rs \
	| rust/rtw_sta_mgt_aid.rs \
	| rust/rtw_sta_mgt_stctl.rs \
	| rust/rtw_sta_mgt_lookup.rs \
	| rust/rtw_ap_rest.rs \
	| core/rtw_sta_mgt.c \
	| core/rtw_sta_mgt_rest.c \
	| core/rtw_sta_mgt_stctl.c \
	| core/rtw_sta_mgt_lookup.c \
	| core/rtw_ap_rest.c \
	| tests/host/sta_mgt/*)
		add_target rust-check-symbols-rtw-sta-mgt
		add_target rust-check-symbols-rtw-sta-mgt-aid
		add_target rust-check-symbols-rtw-sta-mgt-stctl
		add_target rust-check-symbols-rtw-sta-mgt-lookup
		;;
	rust/rtw_ap_bcn_ie.rs \
	| core/rtw_ap_bcn_ie.c \
	| core/rtw_ap_bcn_ie_rust_acc.c \
	| tests/host/ap/ap_bcn_ie*)
		add_target rust-check-symbols-rtw-ap-bcn-ie
		;;
	rust/rtw_ap_rest.rs \
	| rust/rtw_ap_sta_alive.rs \
	| rust/rtw_ap_expire_asoc.rs \
	| rust/rtw_ap_expire_auth.rs \
	| rust/rtw_ap_aka_chk.rs \
	| rust/rtw_ap_rf18_restore.rs \
	| rust/rtw_ap_expire_timeout.rs \
	| core/rtw_ap_rest.c \
	| core/rtw_ap_sta_alive.c \
	| core/rtw_ap_sta_alive_rust_acc.c \
	| core/rtw_ap_expire_asoc.c \
	| core/rtw_ap_expire_asoc_rust_acc.c \
	| core/rtw_ap_expire_auth.c \
	| core/rtw_ap_expire_auth_rust_acc.c \
	| core/rtw_ap_aka_chk.c \
	| core/rtw_ap_aka_chk_rust_acc.c \
	| core/rtw_ap_rf18_restore.c \
	| core/rtw_ap_rf18_restore_rust_acc.c \
	| core/rtw_ap_expire_timeout.c \
	| core/rtw_ap_expire_timeout_rust_acc.c \
	| tests/host/ap/*)
		add_target rust-check-symbols-rtw-ap-rest
		add_target rust-check-symbols-rtw-ap-sta-alive
		add_target rust-check-symbols-rtw-ap-expire-asoc
		add_target rust-check-symbols-rtw-ap-expire-auth
		add_target rust-check-symbols-rtw-ap-aka-chk
		add_target rust-check-symbols-rtw-ap-rf18-restore
		add_target rust-check-symbols-rtw-ap-expire-timeout
		;;
	rust/rtw_recv.rs \
	| rust/rtw_recv_sta_count.rs \
	| rust/rtw_recv_sta_validate.rs \
	| rust/rtw_recv_bh_dbg.rs \
	| rust/rtw_recv_ap_ps.rs \
	| rust/rtw_recv_signal.rs \
	| core/rtw_recv_bh_dbg_shim.c \
	| core/rtw_recv_ap_ps_shim.c \
	| core/rtw_recv_signal_rest.c \
	| include/rtw_recv_signal.h \
	| core/rtw_recv_rest.c \
	| core/rtw_recv_llc_rest.c \
	| core/rtw_recv_pn_rest.c \
	| core/rtw_recv_sta_rest.c \
	| tests/host/recv/*)
		add_target rust-check-symbols-rtw-recv
		add_target rust-check-symbols-rtw-recv-pn
		add_target rust-check-symbols-rtw-recv-sta-count
		add_target rust-check-symbols-rtw-recv-sta-validate
		add_target rust-check-symbols-rtw-recv-bh-dbg
		add_target rust-check-symbols-rtw-recv-ap-ps
		add_target rust-check-symbols-rtw-recv-signal
		;;
	rust/rtw_xmit.rs \
	| core/rtw_xmit_rest.c \
	| core/rtw_xmit_qos_rest.c \
	| core/rtw_xmit_sctx_rest.c \
	| tests/host/xmit/*)
		add_target rust-check-symbols-rtw-xmit
		add_target rust-check-symbols-rtw-xmit-qos
		add_target rust-check-symbols-rtw-xmit-sctx
		;;
	rust/rtw_iol_rest.rs \
	| core/rtw_iol_rest.c \
	| tests/host/iol/*)
		add_target rust-check-symbols-rtw-iol-rest
		;;
	rust/rtw_cmd_rest.rs \
	| core/rtw_cmd_priv.c \
	| core/rtw_cmd_queue.c \
	| core/rtw_cmd_thread.c \
	| tests/host/cmd/*)
		add_target rust-check-symbols-rtw-cmd-rest
		add_target rust-check-symbols-rtw-cmd-queue
		add_target rust-check-symbols-rtw-cmd-thread
		;;
	rust/rtw_odm.rs \
	| core/rtw_odm_phydm_init.c \
	| tests/host/odm/*)
		add_target rust-check-symbols-rtw-odm-phydm-init
		;;
	rust/rtw_debug.rs \
	| rust/rtw_debug_sec_cam.rs \
	| rust/rtw_debug_tx_rx_dumps.rs \
	| rust/rtw_debug_reg_dump.rs \
	| rust/rtw_debug_regsty.rs \
	| rust/rtw_debug_adapters_status.rs \
	| rust/rtw_debug_proc.rs \
	| rust/rtw_debug_proc_ap.rs \
	| rust/rtw_debug_proc_trx.rs \
	| rust/rtw_debug_proc_rate.rs \
	| rust/rtw_debug_proc_rx_cnt.rs \
	| rust/rtw_debug_proc_ps.rs \
	| rust/rtw_debug_proc_ps_info.rs \
	| rust/rtw_debug_proc_wow_keepalive.rs \
	| rust/rtw_debug_proc_wow_p2p.rs \
	| rust/rtw_debug_proc_dbg_logs.rs \
	| rust/rtw_debug_proc_hw.rs \
	| rust/rtw_debug_proc_signal.rs \
	| rust/rtw_debug_proc_ht.rs \
	| rust/rtw_debug_proc_amsdu.rs \
	| rust/rtw_debug_proc_phy_cap.rs \
	| rust/rtw_debug_proc_misc.rs \
	| rust/rtw_debug_proc_monitor.rs \
	| rust/rtw_debug_proc_tx_mgmt.rs \
	| rust/rtw_debug_proc_txss.rs \
	| rust/rtw_debug_proc_mcc.rs \
	| rust/rtw_debug_proc_lps_tp.rs \
	| rust/rtw_debug_proc_cal.rs \
	| rust/rtw_debug_proc_ack.rs \
	| rust/rtw_debug_proc_pci.rs \
	| rust/rtw_debug_proc_rings.rs \
	| rust/rtw_debug_proc_rtkm.rs \
	| rust/rtw_debug_proc_btcoex.rs \
	| rust/rtw_debug_proc_vht.rs \
	| rust/rtw_debug_proc_tdls.rs \
	| rust/rtw_debug_proc_fwps.rs \
	| rust/rtw_debug_proc_fw_offload.rs \
	| rust/rtw_debug_proc_smps.rs \
	| rust/rtw_debug_proc_sreset.rs \
	| rust/rtw_debug_proc_ampdu.rs \
	| rust/rtw_debug_proc_test.rs \
	| core/rtw_debug_adapters_status_shim.c \
	| core/rtw_debug.c \
	| core/rtw_debug_rest.c \
	| tests/host/debug/*)
		add_target rust-check-symbols-rtw-debug
		add_target rust-check-symbols-rtw-debug-sec-cam
		add_target rust-check-symbols-rtw-debug-tx-rx
		add_target rust-check-symbols-rtw-debug-reg-dump
		add_target rust-check-symbols-rtw-debug-regsty
		add_target rust-check-symbols-rtw-debug-adapters-status
		add_target rust-check-symbols-rtw-debug-proc
		add_target rust-check-symbols-rtw-debug-proc-rson
		add_target rust-check-symbols-rtw-debug-proc-ap
		add_target rust-check-symbols-rtw-debug-proc-trx
		add_target rust-check-symbols-rtw-debug-proc-rate
		add_target rust-check-symbols-rtw-debug-proc-rx-cnt
		add_target rust-check-symbols-rtw-debug-proc-ps
		add_target rust-check-symbols-rtw-debug-proc-ps-info
		add_target rust-check-symbols-rtw-debug-proc-wow-keepalive
		add_target rust-check-symbols-rtw-debug-proc-wow-p2p
		add_target rust-check-symbols-rtw-debug-proc-dbg-logs
		add_target rust-check-symbols-rtw-debug-proc-hw
		add_target rust-check-symbols-rtw-debug-proc-signal
		add_target rust-check-symbols-rtw-debug-proc-test
		add_target rust-check-symbols-rtw-debug-proc-sreset
		add_target rust-check-symbols-rtw-debug-proc-misc
		add_target rust-check-symbols-rtw-debug-proc-monitor
		add_target rust-check-symbols-rtw-debug-proc-tx-mgmt
		add_target rust-check-symbols-rtw-debug-proc-mcc
		add_target rust-check-symbols-rtw-debug-proc-lps-tp
		add_target rust-check-symbols-rtw-debug-proc-cal
		add_target rust-check-symbols-rtw-debug-proc-ack
		add_target rust-check-symbols-rtw-debug-proc-btcoex
		;;
	rust/hal_com.rs \
	| hal/hal_com_rest.c \
	| hal/hal_com.c \
	| tests/host/hal/*)
		add_target rust-check-symbols-hal-com
		;;
	rust/hal_intf.rs \
	| hal/hal_intf_rest.c \
	| hal/hal_intf.c)
		add_target rust-check-symbols-hal-intf
		;;
	rust/hal_halmac.rs \
	| hal/hal_halmac_rest.c \
	| hal/hal_halmac.c \
	| tests/host/hal/hal_halmac_* \
	| tests/host/hal/test_hal_halmac_*)
		add_target rust-check-symbols-hal-halmac
		;;
	rust/hal_phy.rs \
	| hal/hal_phy_rest.c \
	| hal/hal_phy.c \
	| tests/host/hal/hal_phy_bit_shift*)
		add_target rust-check-symbols-hal-phy
		;;
	rust/hal_usb.rs \
	| hal/hal_hci/hal_usb_rest.c \
	| hal/hal_hci/hal_usb.c \
	| tests/host/hal/hal_usb_*)
		add_target rust-check-symbols-hal-usb
		;;
	rust/hal_dm.rs \
	| hal/hal_dm_rest.c \
	| hal/hal_dm.c \
	| tests/host/hal/hal_dm_*)
		add_target rust-check-symbols-hal-dm
		;;
	rust/aes_*.rs \
	| rust/sha256*.rs \
	| rust/gcmp.rs \
	| rust/gcmp_support.rs \
	| rust/ccmp.rs \
	| rust/ccmp_support.rs \
	| rust/domain/* \
	| rust/crates/* \
	| rust/scaffold.rs \
	| rust/ffi.rs \
	| rust/kbuild_stub.rs \
	| rust/bindings/* \
	| rust/domain_types.rs \
	| rust/rtw_crypto_wrap.rs \
	| rust/rtw_rm_util.rs \
	| scripts/rust-core-build.sh)
		: # Wave 1 crypto / scaffold — no per-module L1 swap target yet
		;;
	rust/aes_*.rs \
	| rust/sha256*.rs \
	| rust/gcmp.rs \
	| rust/gcmp_support.rs \
	| rust/ccmp.rs \
	| rust/ccmp_support.rs \
	| rust/domain/* \
	| rust/crates/* \
	| rust/scaffold.rs \
	| rust/ffi.rs \
	| rust/kbuild_stub.rs \
	| rust/bindings/* \
	| rust/domain_types.rs \
	| rust/rtw_crypto_wrap.rs \
	| rust/rtw_rm_util.rs \
	| scripts/rust-core-build.sh)
		: # Wave 1 crypto / scaffold — no per-module L1 swap target yet
		;;
	rust/aes_*.rs \
	| rust/sha256*.rs \
	| rust/gcmp.rs \
	| rust/gcmp_support.rs \
	| rust/ccmp.rs \
	| rust/ccmp_support.rs \
	| rust/domain/* \
	| rust/crates/* \
	| rust/scaffold.rs \
	| rust/ffi.rs \
	| rust/kbuild_stub.rs \
	| rust/bindings/* \
	| rust/domain_types.rs \
	| rust/rtw_crypto_wrap.rs \
	| rust/rtw_rm_util.rs \
	| scripts/rust-core-build.sh)
		: # Wave 1 crypto / scaffold — no per-module L1 swap target yet
		;;
	rust/*)
		FULL_SUITE=1
		break
		;;
	esac
done

ALL_TARGETS=(
	rust-check-symbols-rtw-chplan
	rust-check-symbols-rtw-chplan-rest
	rust-check-symbols-rtw-io-rest
	rust-check-symbols-rtw-swcrypto
	rust-check-symbols-rtw-ieee80211
	rust-check-symbols-rtw-ieee80211-rest
	rust-check-symbols-rtw-security
	rust-check-symbols-rtw-security-rest-misc
	rust-check-symbols-rtw-wlan-util
	rust-check-symbols-rtw-wapi-sms4
	rust-check-symbols-rtw-rf-rest
	rust-check-symbols-rtw-rf-op-class-pref
	rust-check-symbols-rtw-rf-op-class-dump
	rust-check-symbols-rtw-rf-dump-txpwr-lmt
	rust-check-symbols-rtw-vht
	rust-check-symbols-rtw-vht-restructure
	rust-check-symbols-rtw-sta-mgt
	rust-check-symbols-rtw-sta-mgt-aid
	rust-check-symbols-rtw-sta-mgt-stctl
	rust-check-symbols-rtw-sta-mgt-lookup
	rust-check-symbols-rtw-ap-rest
	rust-check-symbols-rtw-recv
	rust-check-symbols-rtw-recv-pn
	rust-check-symbols-rtw-recv-ap-ps
	rust-check-symbols-rtw-xmit
	rust-check-symbols-rtw-xmit-qos
	rust-check-symbols-rtw-xmit-sctx
	rust-check-symbols-rtw-cmd-rest
	rust-check-symbols-rtw-cmd-queue
	rust-check-symbols-rtw-cmd-thread
	rust-check-symbols-rtw-odm-phydm-init
	rust-check-symbols-rtw-debug
	rust-check-symbols-rtw-debug-sec-cam
	rust-check-symbols-rtw-debug-tx-rx
	rust-check-symbols-rtw-debug-proc-misc
	rust-check-symbols-rtw-debug-proc-monitor
	rust-check-symbols-rtw-debug-proc-tx-mgmt
	rust-check-symbols-rtw-debug-proc-mcc
	rust-check-symbols-rtw-debug-proc-lps-tp
	rust-check-symbols-rtw-debug-proc-cal
	rust-check-symbols-rtw-debug-proc-ack
)

emit() {
	local t
	for t in "$@"; do
		printf '%s ' "${t}"
	done
}

if [ "${FULL_SUITE}" = 1 ] || [ "${#changed[@]}" -eq 0 ]; then
	emit "${ALL_TARGETS[@]}"
	exit 0
fi

if [ "${#selected[@]}" -eq 0 ]; then
	exit 0
fi

for t in "${ALL_TARGETS[@]}"; do
	if [ -n "${selected[$t]+x}" ]; then
		emit "${t}"
	fi
done
