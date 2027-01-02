// SPDX-License-Identifier: GPL-2.0
/* C oracle for W4-148 rtw_hal_set_fw_dbg_msg_pkt_rsvd_page_cmd. */

#include <string.h>
#include "host_hal_com_fw_dbg_h2c_types.h"

#define BIT_LEN_MASK_8(__BitLen) (0xFFu >> (8 - (__BitLen)))
#define BIT_OFFSET_LEN_MASK_8(__BitOffset, __BitLen) \
	(BIT_LEN_MASK_8(__BitLen) << (__BitOffset))

#define LE_BITS_CLEARED_TO_1BYTE(__pStart, __BitOffset, __BitLen) \
	((*(u8 *)(__pStart)) & (~BIT_OFFSET_LEN_MASK_8(__BitOffset, __BitLen)))

#define SET_BITS_TO_LE_1BYTE(__pStart, __BitOffset, __BitLen, __Value)       \
	do {                                                               \
		if (__BitOffset == 0 && __BitLen == 8)                     \
			*(u8 *)(__pStart) = (u8)(__Value);                 \
		else {                                                     \
			*(u8 *)(__pStart) =                                \
				LE_BITS_CLEARED_TO_1BYTE(__pStart, __BitOffset, __BitLen) | \
				((((u8)(__Value)) & BIT_LEN_MASK_8(__BitLen)) << (__BitOffset)); \
		}                                                          \
	} while (0)

#define SET_H2CCMD_FW_DBG_MSG_PKT_EN(__pH2CCmd, __Value) \
	SET_BITS_TO_LE_1BYTE(__pH2CCmd, 0, 1, __Value)
#define SET_H2CCMD_RSVDPAGE_LOC_FW_DBG_MSG_PKT(__pH2CCmd, __Value) \
	SET_BITS_TO_LE_1BYTE((__pH2CCmd) + 1, 0, 8, __Value)

extern s32 rtw_hal_fill_h2c_cmd(struct _adapter *adapter, u8 cmd, unsigned int len,
				u8 *buf);

void rtw_hal_set_fw_dbg_msg_pkt_rsvd_page_cmd_c_oracle(struct _adapter *adapter,
						       RSVDPAGE_LOC *rsvdpageloc)
{
	u8 u1H2C_fw_dbg_msg_pkt_parm[H2C_FW_DBG_MSG_PKT_LEN] = {0};

	(void)adapter;

	SET_H2CCMD_FW_DBG_MSG_PKT_EN(u1H2C_fw_dbg_msg_pkt_parm, 1);
	SET_H2CCMD_RSVDPAGE_LOC_FW_DBG_MSG_PKT(u1H2C_fw_dbg_msg_pkt_parm,
					       rsvdpageloc->loc_fw_dbg_msg_pkt);
	rtw_hal_fill_h2c_cmd(adapter, H2C_FW_DBG_MSG_PKT, H2C_FW_DBG_MSG_PKT_LEN,
			     u1H2C_fw_dbg_msg_pkt_parm);
}