/* SPDX-License-Identifier: GPL-2.0 */
/* Host types for W4-148 FW debug message packet H2C L2 harness. */

#ifndef HOST_HAL_COM_FW_DBG_H2C_TYPES_H
#define HOST_HAL_COM_FW_DBG_H2C_TYPES_H

typedef unsigned char u8;
typedef int s32;

struct _adapter;

/* Matches kernel RSVDPAGE_LOC for default profile (WOWLAN/P2P WOW off). */
typedef struct {
	u8 LocProbeRsp;
	u8 LocPsPoll;
	u8 LocNullData;
	u8 LocQosNull;
	u8 LocBTQosNull;
	u8 LocApOffloadBCN;
	u8 loc_fw_dbg_msg_pkt;
} RSVDPAGE_LOC;

#define H2C_FW_DBG_MSG_PKT 0xE1
#define H2C_FW_DBG_MSG_PKT_LEN 2

void rtw_hal_set_fw_dbg_msg_pkt_rsvd_page_cmd(struct _adapter *adapter,
					      RSVDPAGE_LOC *rsvdpageloc);

#endif