// SPDX-License-Identifier: GPL-2.0
/* L2 differential tests for W4-148 fw dbg msg packet H2C. */

#include <stdio.h>
#include <string.h>
#include "host_hal_com_fw_dbg_h2c_types.h"

void host_fw_dbg_h2c_reset(void);
int host_fw_dbg_h2c_count(void);
u8 host_fw_dbg_h2c_cmd(int idx);
unsigned int host_fw_dbg_h2c_len(int idx);
const u8 *host_fw_dbg_h2c_buf(int idx);
struct _adapter *host_fw_dbg_h2c_adapter(void);

#ifdef RUST_HAL_COM_FW_DBG_H2C_ORACLE
void rtw_hal_set_fw_dbg_msg_pkt_rsvd_page_cmd(struct _adapter *, RSVDPAGE_LOC *);
#else
#define rtw_hal_set_fw_dbg_msg_pkt_rsvd_page_cmd \
	rtw_hal_set_fw_dbg_msg_pkt_rsvd_page_cmd_c_oracle
#endif

void rtw_hal_set_fw_dbg_msg_pkt_rsvd_page_cmd_c_oracle(struct _adapter *,
						       RSVDPAGE_LOC *);

struct fw_dbg_h2c_snap {
	int count;
	u8 cmd;
	unsigned int len;
	u8 buf[H2C_FW_DBG_MSG_PKT_LEN];
};

static void snap_dut(RSVDPAGE_LOC *loc, struct fw_dbg_h2c_snap *s)
{
	const u8 *buf;

	host_fw_dbg_h2c_reset();
	rtw_hal_set_fw_dbg_msg_pkt_rsvd_page_cmd(host_fw_dbg_h2c_adapter(), loc);
	s->count = host_fw_dbg_h2c_count();
	s->cmd = host_fw_dbg_h2c_cmd(0);
	s->len = host_fw_dbg_h2c_len(0);
	buf = host_fw_dbg_h2c_buf(0);
	memset(s->buf, 0, sizeof(s->buf));
	if (buf)
		memcpy(s->buf, buf, H2C_FW_DBG_MSG_PKT_LEN);
}

static void snap_oracle(RSVDPAGE_LOC *loc, struct fw_dbg_h2c_snap *s)
{
	const u8 *buf;

	host_fw_dbg_h2c_reset();
	rtw_hal_set_fw_dbg_msg_pkt_rsvd_page_cmd_c_oracle(host_fw_dbg_h2c_adapter(), loc);
	s->count = host_fw_dbg_h2c_count();
	s->cmd = host_fw_dbg_h2c_cmd(0);
	s->len = host_fw_dbg_h2c_len(0);
	buf = host_fw_dbg_h2c_buf(0);
	memset(s->buf, 0, sizeof(s->buf));
	if (buf)
		memcpy(s->buf, buf, H2C_FW_DBG_MSG_PKT_LEN);
}

static int cmp_snap(u8 loc_val)
{
	RSVDPAGE_LOC loc = {0};
	struct fw_dbg_h2c_snap dut;
	struct fw_dbg_h2c_snap ora;

	loc.LocApOffloadBCN = 0xAB;
	loc.loc_fw_dbg_msg_pkt = loc_val;
	snap_dut(&loc, &dut);
	snap_oracle(&loc, &ora);

	if (dut.count != 1 || dut.cmd != H2C_FW_DBG_MSG_PKT ||
	    dut.len != H2C_FW_DBG_MSG_PKT_LEN)
		return 1;
	if (ora.count != dut.count || ora.cmd != dut.cmd || ora.len != dut.len)
		return 2;
	if (memcmp(dut.buf, ora.buf, H2C_FW_DBG_MSG_PKT_LEN) != 0)
		return 3;
	if ((dut.buf[0] & 1u) != 1u || dut.buf[1] != loc_val)
		return 4;
	return 0;
}

int main(void)
{
	static const u8 seeds[] = {0, 7, 0xff};
	unsigned int i;

	for (i = 0; i < sizeof(seeds); i++) {
		if (cmp_snap(seeds[i]) != 0) {
			fprintf(stderr, "hal_com_fw_dbg_h2c L2 failed loc=%u\n",
				(unsigned)seeds[i]);
			return 1;
		}
	}
	printf("OK hal_com_fw_dbg_h2c L2\n");
	return 0;
}