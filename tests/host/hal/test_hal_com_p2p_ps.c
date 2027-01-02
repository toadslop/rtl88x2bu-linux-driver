// SPDX-License-Identifier: GPL-2.0
#include <stdio.h>
#include <string.h>
#include "host_hal_com_p2p_ps_types.h"

struct _adapter;
void host_p2p_ps_reset(void);
struct _adapter *host_p2p_ps_adapter(void);
void host_p2p_ps_set_hw_port(u8 port);
void host_p2p_ps_set_sta(u8 has_sta, u8 mac_id);
void host_p2p_ps_set_buddy_asoc(u8 v);
void host_p2p_ps_set_wdinfo(u8 ct, u8 opp, u8 noa_n, u8 role,
			    const u32 *dur, const u32 *ivl, const u32 *st, const u8 *cnt);
unsigned host_p2p_ps_halmac_call_count(void);
unsigned host_p2p_ps_halmac_capture_count(void);
const HAL_P2P_PS_PARA *host_p2p_ps_halmac_capture(unsigned idx);

#ifdef RUST_HAL_COM_P2P_PS_ORACLE
void rtw_set_p2p_ps_offload_cmd(struct _adapter *adapter, u8 p2p_ps_state);
#else
#define rtw_set_p2p_ps_offload_cmd rtw_set_p2p_ps_offload_cmd_c_oracle
#endif

void rtw_set_p2p_ps_offload_cmd_c_oracle(struct _adapter *adapter, u8 p2p_ps_state);

static int failures;

static void expect_u32(const char *tag, const char *name, unsigned got, unsigned expect)
{
	if (got != expect)
		fprintf(stderr, "FAIL %s %s got=%u expect=%u\n", tag, name, got, expect),
			failures++;
}

static void expect_para_eq(const char *tag, unsigned idx, const HAL_P2P_PS_PARA *got,
			   const HAL_P2P_PS_PARA *expect)
{
	if (memcmp(got, expect, sizeof(HAL_P2P_PS_PARA)))
		fprintf(stderr, "FAIL %s halmac_para[%u] mismatch vs oracle\n", tag, idx),
			failures++;
}

static void copy_halmac_capture(unsigned *calls, HAL_P2P_PS_PARA out[4])
{
	unsigned i, n;

	*calls = host_p2p_ps_halmac_call_count();
	n = host_p2p_ps_halmac_capture_count();
	if (n > 4)
		n = 4;
	for (i = 0; i < n; i++)
		memcpy(&out[i], host_p2p_ps_halmac_capture(i), sizeof(HAL_P2P_PS_PARA));
}

static void run_disable(const char *tag)
{
	HAL_P2P_PS_PARA dut_cap[4], ora_cap[4];
	unsigned dut_calls, ora_calls, i, n;

	host_p2p_ps_reset();
	host_p2p_ps_set_hw_port(2);
	host_p2p_ps_set_sta(1, 7);
	rtw_set_p2p_ps_offload_cmd(host_p2p_ps_adapter(), P2P_PS_DISABLE);
	copy_halmac_capture(&dut_calls, dut_cap);

	host_p2p_ps_reset();
	host_p2p_ps_set_hw_port(2);
	host_p2p_ps_set_sta(1, 7);
	rtw_set_p2p_ps_offload_cmd_c_oracle(host_p2p_ps_adapter(), P2P_PS_DISABLE);
	copy_halmac_capture(&ora_calls, ora_cap);

	expect_u32(tag, "halmac_calls", dut_calls, ora_calls);
	expect_u32(tag, "halmac_calls_exp", dut_calls, 1);
	n = dut_calls < 4 ? dut_calls : 4;
	for (i = 0; i < n; i++)
		expect_para_eq(tag, i, &dut_cap[i], &ora_cap[i]);
}

static void run_enable_noa(const char *tag)
{
	const u32 dur[] = { 100, 200 };
	const u32 ivl[] = { 300, 400 };
	const u32 start[] = { 10, 20 };
	const u8 count[] = { 1, 2 };
	HAL_P2P_PS_PARA dut_cap[4], ora_cap[4];
	unsigned dut_calls, ora_calls, i, n;

	host_p2p_ps_reset();
	host_p2p_ps_set_hw_port(4);
	host_p2p_ps_set_sta(1, 5);
	host_p2p_ps_set_buddy_asoc(1);
	host_p2p_ps_set_wdinfo(10, 0, 2, P2P_ROLE_GO, dur, ivl, start, count);
	rtw_set_p2p_ps_offload_cmd(host_p2p_ps_adapter(), P2P_PS_ENABLE);
	copy_halmac_capture(&dut_calls, dut_cap);

	host_p2p_ps_reset();
	host_p2p_ps_set_hw_port(4);
	host_p2p_ps_set_sta(1, 5);
	host_p2p_ps_set_buddy_asoc(1);
	host_p2p_ps_set_wdinfo(10, 0, 2, P2P_ROLE_GO, dur, ivl, start, count);
	rtw_set_p2p_ps_offload_cmd_c_oracle(host_p2p_ps_adapter(), P2P_PS_ENABLE);
	copy_halmac_capture(&ora_calls, ora_cap);

	expect_u32(tag, "halmac_calls", dut_calls, ora_calls);
	expect_u32(tag, "halmac_calls_exp", dut_calls, 2);
	n = dut_calls < 4 ? dut_calls : 4;
	for (i = 0; i < n; i++)
		expect_para_eq(tag, i, &dut_cap[i], &ora_cap[i]);
	expect_u32(tag, "disable_close_rf_noa1", dut_cap[1].disable_close_rf, 1);
}

static void run_no_sta_early(const char *tag)
{
	HAL_P2P_PS_PARA dut_cap[4], ora_cap[4];
	unsigned dut_calls, ora_calls;

	host_p2p_ps_reset();
	host_p2p_ps_set_sta(0, 0);
	rtw_set_p2p_ps_offload_cmd(host_p2p_ps_adapter(), P2P_PS_ENABLE);
	copy_halmac_capture(&dut_calls, dut_cap);

	host_p2p_ps_reset();
	host_p2p_ps_set_sta(0, 0);
	rtw_set_p2p_ps_offload_cmd_c_oracle(host_p2p_ps_adapter(), P2P_PS_ENABLE);
	copy_halmac_capture(&ora_calls, ora_cap);

	expect_u32(tag, "halmac_calls", dut_calls, ora_calls);
	expect_u32(tag, "halmac_calls_exp", dut_calls, 0);
}

static void run_scan_early(u8 state, const char *tag)
{
	HAL_P2P_PS_PARA dut_cap[4], ora_cap[4];
	unsigned dut_calls, ora_calls;

	host_p2p_ps_reset();
	host_p2p_ps_set_sta(1, 3);
	rtw_set_p2p_ps_offload_cmd(host_p2p_ps_adapter(), state);
	copy_halmac_capture(&dut_calls, dut_cap);

	host_p2p_ps_reset();
	host_p2p_ps_set_sta(1, 3);
	rtw_set_p2p_ps_offload_cmd_c_oracle(host_p2p_ps_adapter(), state);
	copy_halmac_capture(&ora_calls, ora_cap);

	expect_u32(tag, "halmac_calls", dut_calls, ora_calls);
	expect_u32(tag, "halmac_calls_exp", dut_calls, 0);
}

int main(void)
{
	run_disable("disable");
	run_enable_noa("enable_noa");
	run_no_sta_early("no_sta_enable");
	run_scan_early(P2P_PS_SCAN, "scan_early");
	run_scan_early(P2P_PS_SCAN_DONE, "scan_done_early");
	if (failures) {
		fprintf(stderr, "hal_com_p2p_ps L2 failed (%d)\n", failures);
		return 1;
	}
	puts("OK hal_com_p2p_ps L2");
	return 0;
}