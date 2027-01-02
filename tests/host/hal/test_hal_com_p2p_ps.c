// SPDX-License-Identifier: GPL-2.0
#include <stdio.h>
#include <string.h>
#include "host_hal_com_p2p_ps_types.h"

struct _adapter;
void host_p2p_ps_reset(void);
struct _adapter *host_p2p_ps_adapter(void);
void host_p2p_ps_set_hw_port(u8 port);
void host_p2p_ps_set_sta(u8 has_sta, u8 mac_id);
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
	unsigned dut_calls, ora_calls;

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
}

static void run_enable_noa(const char *tag)
{
	const u32 dur[] = { 100, 200 };
	const u32 ivl[] = { 300, 400 };
	const u32 start[] = { 10, 20 };
	const u8 count[] = { 1, 2 };
	HAL_P2P_PS_PARA dut_cap[4], ora_cap[4];
	unsigned dut_calls, ora_calls;

	host_p2p_ps_reset();
	host_p2p_ps_set_hw_port(4);
	host_p2p_ps_set_sta(1, 5);
	host_p2p_ps_set_wdinfo(10, 0, 2, P2P_ROLE_GO, dur, ivl, start, count);
	rtw_set_p2p_ps_offload_cmd(host_p2p_ps_adapter(), P2P_PS_ENABLE);
	copy_halmac_capture(&dut_calls, dut_cap);

	host_p2p_ps_reset();
	host_p2p_ps_set_hw_port(4);
	host_p2p_ps_set_sta(1, 5);
	host_p2p_ps_set_wdinfo(10, 0, 2, P2P_ROLE_GO, dur, ivl, start, count);
	rtw_set_p2p_ps_offload_cmd_c_oracle(host_p2p_ps_adapter(), P2P_PS_ENABLE);
	copy_halmac_capture(&ora_calls, ora_cap);

	expect_u32(tag, "halmac_calls", dut_calls, ora_calls);
	expect_u32(tag, "halmac_calls_exp", dut_calls, 2);
	expect_u32(tag, "noa1_dur", dut_cap[1].noa_duration_para, dur[1]);
	expect_u32(tag, "port_id", dut_cap[1].p2p_port_id, 4);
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

int main(void)
{
	run_disable("disable");
	run_enable_noa("enable_noa");
	run_no_sta_early("no_sta_enable");
	if (failures) {
		fprintf(stderr, "hal_com_p2p_ps L2 failed (%d)\n", failures);
		return 1;
	}
	puts("OK hal_com_p2p_ps L2");
	return 0;
}