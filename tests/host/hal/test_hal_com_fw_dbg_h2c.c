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

static int cmp_snap(u8 loc_val)
{
	RSVDPAGE_LOC loc = {0};
	const u8 *dut_buf;
	const u8 *ora_buf;

	loc.loc_fw_dbg_msg_pkt = loc_val;
	host_fw_dbg_h2c_reset();
	rtw_hal_set_fw_dbg_msg_pkt_rsvd_page_cmd(host_fw_dbg_h2c_adapter(), &loc);
	dut_buf = host_fw_dbg_h2c_buf(0);
	host_fw_dbg_h2c_reset();
	rtw_hal_set_fw_dbg_msg_pkt_rsvd_page_cmd_c_oracle(host_fw_dbg_h2c_adapter(), &loc);
	ora_buf = host_fw_dbg_h2c_buf(0);

	if (host_fw_dbg_h2c_count() != 1 || host_fw_dbg_h2c_cmd(0) != H2C_FW_DBG_MSG_PKT ||
	    host_fw_dbg_h2c_len(0) != H2C_FW_DBG_MSG_PKT_LEN)
		return 1;
	if (!dut_buf || !ora_buf || dut_buf[0] != ora_buf[0] || dut_buf[1] != ora_buf[1])
		return 2;
	if ((dut_buf[0] & 1u) != 1u || dut_buf[1] != loc_val)
		return 3;
	return 0;
}

int main(void)
{
	if (cmp_snap(7) != 0) {
		fprintf(stderr, "hal_com_fw_dbg_h2c L2 failed\n");
		return 1;
	}
	printf("OK hal_com_fw_dbg_h2c L2\n");
	return 0;
}