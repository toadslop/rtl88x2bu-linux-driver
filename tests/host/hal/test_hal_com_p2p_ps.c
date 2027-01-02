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
u16 host_p2p_ps_offload_stored(void);
void host_p2p_ps_seed_offload(u16 v);

#ifdef RUST_HAL_COM_P2P_PS_ORACLE
void rtw_set_p2p_ps_offload_cmd(struct _adapter *adapter, u8 p2p_ps_state);
#else
#define rtw_set_p2p_ps_offload_cmd rtw_set_p2p_ps_offload_cmd_c_oracle
#endif

void rtw_set_p2p_ps_offload_cmd_c_oracle(struct _adapter *adapter, u8 p2p_ps_state);

/* Golden HAL_P2P_PS_PARA blobs for stock RTL8822B (MACID-sleep, no concurrent mode). */
static const u8 GOLDEN_DISABLE_PARA[sizeof(HAL_P2P_PS_PARA)] = {
	0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
	0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
	0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
};

static const u8 GOLDEN_ENABLE_NOA0[sizeof(HAL_P2P_PS_PARA)] = {
	0x8f, 0x04, 0x00, 0x05, 0x0a, 0x00, 0x00, 0x00,
	0x64, 0x00, 0x00, 0x00, 0x2c, 0x01, 0x00, 0x00,
	0x0a, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00,
};

static const u8 GOLDEN_ENABLE_NOA1[sizeof(HAL_P2P_PS_PARA)] = {
	0x9f, 0x04, 0x00, 0x05, 0x0a, 0x00, 0x00, 0x00,
	0xc8, 0x00, 0x00, 0x00, 0x90, 0x01, 0x00, 0x00,
	0x14, 0x00, 0x00, 0x00, 0x02, 0x00, 0x00, 0x00,
};

#define GOLDEN_OFFLOAD_ENABLE_NOA      1183u
#define GOLDEN_OFFLOAD_ENABLE_CLIENT   769u
#define GOLDEN_OFFLOAD_ENABLE_GO_OPP   771u
#define GOLDEN_SCAN_OFFLOAD_SEED       0xBEEFu
#define GOLDEN_OFFLOAD_ROLE_DISCOVERY  0x42u

static const u8 GOLDEN_ENABLE_CLIENT_OPP[sizeof(HAL_P2P_PS_PARA)] = {
	0x01, 0x03, 0x00, 0x09, 0x00, 0x00, 0x00, 0x00,
	0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
	0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
};

static const u8 GOLDEN_ENABLE_GO_OPP[sizeof(HAL_P2P_PS_PARA)] = {
	0x03, 0x03, 0x00, 0x09, 0x00, 0x00, 0x00, 0x00,
	0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
	0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
};

static int failures;

static void expect_u32(const char *tag, const char *name, unsigned got, unsigned expect)
{
	if (got != expect)
		fprintf(stderr, "FAIL %s %s got=%u expect=%u\n", tag, name, got, expect),
			failures++;
}

static void expect_para_golden(const char *tag, unsigned idx, const HAL_P2P_PS_PARA *got,
			       const u8 *golden)
{
	if (memcmp(got, golden, sizeof(HAL_P2P_PS_PARA)))
		fprintf(stderr, "FAIL %s halmac_para[%u] mismatch vs golden\n", tag, idx),
			failures++;
}

static void copy_halmac_capture(unsigned *calls, HAL_P2P_PS_PARA out[4])
{
	unsigned i, n;

	*calls = host_p2p_ps_halmac_call_count();
	if (!out)
		return;
	n = host_p2p_ps_halmac_capture_count();
	if (n > 4)
		n = 4;
	for (i = 0; i < n; i++)
		memcpy(&out[i], host_p2p_ps_halmac_capture(i), sizeof(HAL_P2P_PS_PARA));
}

static void run_disable(const char *tag)
{
	HAL_P2P_PS_PARA cap[4];
	unsigned calls;

	host_p2p_ps_reset();
	host_p2p_ps_set_hw_port(2);
	host_p2p_ps_set_sta(1, 7);
	rtw_set_p2p_ps_offload_cmd(host_p2p_ps_adapter(), P2P_PS_DISABLE);
	copy_halmac_capture(&calls, cap);

	expect_u32(tag, "halmac_calls", calls, 1);
	expect_para_golden(tag, 0, &cap[0], GOLDEN_DISABLE_PARA);
	expect_u32(tag, "stored_offload", host_p2p_ps_offload_stored(), 0);
}

static void run_disable_null_sta(const char *tag)
{
	unsigned calls;
	HAL_P2P_PS_PARA cap[4];

	host_p2p_ps_reset();
	host_p2p_ps_set_sta(0, 0);
	rtw_set_p2p_ps_offload_cmd(host_p2p_ps_adapter(), P2P_PS_DISABLE);
	copy_halmac_capture(&calls, cap);

	expect_u32(tag, "halmac_calls", calls, 1);
	expect_para_golden(tag, 0, &cap[0], GOLDEN_DISABLE_PARA);
	expect_u32(tag, "stored_offload", host_p2p_ps_offload_stored(), 0);
}

static void run_enable_noa_body(const char *tag, u8 buddy_asoc)
{
	const u32 dur[] = { 100, 200 };
	const u32 ivl[] = { 300, 400 };
	const u32 start[] = { 10, 20 };
	const u8 count[] = { 1, 2 };
	HAL_P2P_PS_PARA cap[4];
	unsigned calls;

	host_p2p_ps_reset();
	host_p2p_ps_set_hw_port(4);
	host_p2p_ps_set_sta(1, 5);
	host_p2p_ps_set_buddy_asoc(buddy_asoc);
	host_p2p_ps_set_wdinfo(10, 0, 2, P2P_ROLE_GO, dur, ivl, start, count);
	rtw_set_p2p_ps_offload_cmd(host_p2p_ps_adapter(), P2P_PS_ENABLE);
	copy_halmac_capture(&calls, cap);

	expect_u32(tag, "halmac_calls", calls, 2);
	expect_para_golden(tag, 0, &cap[0], GOLDEN_ENABLE_NOA0);
	expect_para_golden(tag, 1, &cap[1], GOLDEN_ENABLE_NOA1);
	expect_u32(tag, "stored_offload", host_p2p_ps_offload_stored(),
		   GOLDEN_OFFLOAD_ENABLE_NOA);
}

static void run_enable_go_opp_clear_stale(const char *tag)
{
	HAL_P2P_PS_PARA cap[4];
	unsigned calls;

	host_p2p_ps_reset();
	host_p2p_ps_seed_offload(GOLDEN_OFFLOAD_ROLE_DISCOVERY);
	host_p2p_ps_set_sta(1, 9);
	host_p2p_ps_set_wdinfo(0, 1, 0, P2P_ROLE_GO, NULL, NULL, NULL, NULL);
	rtw_set_p2p_ps_offload_cmd(host_p2p_ps_adapter(), P2P_PS_ENABLE);
	copy_halmac_capture(&calls, cap);

	expect_u32(tag, "halmac_calls", calls, 1);
	expect_para_golden(tag, 0, &cap[0], GOLDEN_ENABLE_GO_OPP);
	expect_u32(tag, "stored_offload", host_p2p_ps_offload_stored(),
		   GOLDEN_OFFLOAD_ENABLE_GO_OPP);
}

static void run_enable_client_opp_clear_stale(const char *tag)
{
	HAL_P2P_PS_PARA cap[4];
	unsigned calls;

	host_p2p_ps_reset();
	host_p2p_ps_seed_offload(GOLDEN_OFFLOAD_ROLE_DISCOVERY);
	host_p2p_ps_set_sta(1, 9);
	host_p2p_ps_set_wdinfo(0, 1, 0, P2P_ROLE_CLIENT, NULL, NULL, NULL, NULL);
	rtw_set_p2p_ps_offload_cmd(host_p2p_ps_adapter(), P2P_PS_ENABLE);
	copy_halmac_capture(&calls, cap);

	expect_u32(tag, "halmac_calls", calls, 1);
	expect_para_golden(tag, 0, &cap[0], GOLDEN_ENABLE_CLIENT_OPP);
	expect_u32(tag, "stored_offload", host_p2p_ps_offload_stored(),
		   GOLDEN_OFFLOAD_ENABLE_CLIENT);
}

static void run_no_sta_early(const char *tag)
{
	unsigned calls;

	host_p2p_ps_reset();
	host_p2p_ps_set_sta(0, 0);
	rtw_set_p2p_ps_offload_cmd(host_p2p_ps_adapter(), P2P_PS_ENABLE);
	copy_halmac_capture(&calls, NULL);

	expect_u32(tag, "halmac_calls", calls, 0);
	expect_u32(tag, "stored_offload", host_p2p_ps_offload_stored(), 0);
}

static void run_scan_early(u8 state, const char *tag)
{
	unsigned calls;

	host_p2p_ps_reset();
	host_p2p_ps_seed_offload(GOLDEN_SCAN_OFFLOAD_SEED);
	host_p2p_ps_set_sta(1, 3);
	rtw_set_p2p_ps_offload_cmd(host_p2p_ps_adapter(), state);
	copy_halmac_capture(&calls, NULL);

	expect_u32(tag, "halmac_calls", calls, 0);
	expect_u32(tag, "stored_offload", host_p2p_ps_offload_stored(),
		   GOLDEN_SCAN_OFFLOAD_SEED);
}

int main(void)
{
	run_disable("disable");
	run_disable_null_sta("disable_null_sta");
	run_enable_noa_body("enable_noa_buddy_asoc", 1);
	run_enable_noa_body("enable_noa_no_buddy_asoc", 0);
	run_enable_go_opp_clear_stale("enable_go_opp_stale");
	run_enable_client_opp_clear_stale("enable_client_opp_stale");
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