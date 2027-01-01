// SPDX-License-Identifier: GPL-2.0
/* L2 differential tests for W4-146 PS rsvd-page join report. */

#include <stdio.h>
#include "host_hal_com_ps_rsvd_types.h"

struct _adapter;

void host_ps_rsvd_reset(void);
void host_ps_rsvd_set_iface_id(u8 v);
void host_ps_rsvd_set_fw_psmode_iface_id(u8 v);
unsigned host_ps_rsvd_joinbss_count(void);
u16 host_ps_rsvd_joinbss_media(void);
struct _adapter *host_ps_rsvd_adapter(void);

#ifdef RUST_HAL_COM_PS_RSVD_ORACLE
s32 rtw_set_ps_rsvd_page(struct _adapter *adapter);
#else
#define rtw_set_ps_rsvd_page rtw_set_ps_rsvd_page_c_oracle
#endif

s32 rtw_set_ps_rsvd_page_c_oracle(struct _adapter *adapter);

static int failures;

static void expect_u32(const char *tag, const char *name, unsigned got, unsigned expect)
{
	if (got != expect)
		fprintf(stderr, "FAIL %s %s got=%u expect=%u\n", tag, name, got, expect),
			failures++;
}

static void run_case(u8 iface_id, u8 fw_ps_id, unsigned expect_join, const char *tag)
{
	s32 dut_rc, oracle_rc;
	unsigned dut_join, oracle_join;
	u16 dut_media, oracle_media;

	host_ps_rsvd_reset();
	host_ps_rsvd_set_iface_id(iface_id);
	host_ps_rsvd_set_fw_psmode_iface_id(fw_ps_id);

	dut_rc = rtw_set_ps_rsvd_page(host_ps_rsvd_adapter());
	dut_join = host_ps_rsvd_joinbss_count();
	dut_media = host_ps_rsvd_joinbss_media();

	host_ps_rsvd_reset();
	host_ps_rsvd_set_iface_id(iface_id);
	host_ps_rsvd_set_fw_psmode_iface_id(fw_ps_id);

	oracle_rc = rtw_set_ps_rsvd_page_c_oracle(host_ps_rsvd_adapter());
	oracle_join = host_ps_rsvd_joinbss_count();
	oracle_media = host_ps_rsvd_joinbss_media();

	expect_u32(tag, "rc", (unsigned)dut_rc, (unsigned)oracle_rc);
	expect_u32(tag, "join_count", dut_join, oracle_join);
	expect_u32(tag, "join_count_exp", dut_join, expect_join);
	if (expect_join > 0) {
		expect_u32(tag, "media", dut_media, oracle_media);
		expect_u32(tag, "media_rt_connect", dut_media, RT_MEDIA_CONNECT);
	}
}

int main(void)
{
	run_case(0, 0, 0, "match_iface_0");
	run_case(1, 1, 0, "match_iface_1");
	run_case(2, 0, 1, "mismatch_fire_join");
	run_case(0, 2, 1, "mismatch_fire_join_rev");
	return failures ? 1 : 0;
}