// SPDX-License-Identifier: GPL-2.0
#include "host_hal_com_wow_ctrl_types.h"

extern u8 rtw_rust_hal_com_wow_ctrl_is_jaguar2_or_3(struct _adapter *adapter);
extern u8 rtw_rust_hal_com_read8(struct _adapter *adapter, u32 addr);
extern u32 rtw_rust_hal_com_read32(struct _adapter *adapter, u32 addr);
extern void rtw_rust_hal_com_wow_ctrl_msleep(int ms);

u8 rtw_hal_check_wow_ctrl_c_oracle(struct _adapter *adapter, u8 chk_type)
{
	u32 fe1_imr;
	u32 rxpkt_num;
	u8 mstatus;
	u8 reason;
	u8 trycnt = 25;
	u8 res = _FALSE;

	if (rtw_rust_hal_com_wow_ctrl_is_jaguar2_or_3(adapter)) {
		if (chk_type) {
			reason = rtw_rust_hal_com_read8(adapter,
							REG_WOWLAN_WAKE_REASON);
			while (reason && trycnt > 1) {
				reason = rtw_rust_hal_com_read8(adapter,
								REG_WOWLAN_WAKE_REASON);
				trycnt--;
				rtw_rust_hal_com_wow_ctrl_msleep(20);
			}
			res = reason ? _FALSE : _TRUE;
		} else {
			fe1_imr = rtw_rust_hal_com_read32(adapter, REG_FE1IMR);
			rxpkt_num = rtw_rust_hal_com_read32(adapter, REG_RXPKT_NUM);
			while (((fe1_imr & BIT_FS_RXDONE_INT_EN) ||
				(rxpkt_num & BIT_RW_RELEASE_EN)) &&
			       trycnt > 1) {
				rtw_rust_hal_com_wow_ctrl_msleep(20);
				fe1_imr = rtw_rust_hal_com_read32(adapter,
								   REG_FE1IMR);
				rxpkt_num = rtw_rust_hal_com_read32(adapter,
								    REG_RXPKT_NUM);
				trycnt--;
			}
			if ((fe1_imr & BIT_FS_RXDONE_INT_EN) ||
			    (rxpkt_num & BIT_RW_RELEASE_EN))
				res = _FALSE;
			else
				res = _TRUE;
		}
	} else {
		mstatus = rtw_rust_hal_com_read8(adapter, REG_WOW_CTRL);
		if (chk_type) {
			while (!(mstatus & WOW_CTRL_BIT1) && trycnt > 1) {
				mstatus = rtw_rust_hal_com_read8(adapter,
								 REG_WOW_CTRL);
				trycnt--;
				rtw_rust_hal_com_wow_ctrl_msleep(20);
			}
			res = (mstatus & WOW_CTRL_BIT1) ? _TRUE : _FALSE;
		} else {
			while ((mstatus & WOW_CTRL_BIT1) && trycnt > 1) {
				mstatus = rtw_rust_hal_com_read8(adapter,
								 REG_WOW_CTRL);
				trycnt--;
				rtw_rust_hal_com_wow_ctrl_msleep(20);
			}
			res = (mstatus & WOW_CTRL_BIT1) ? _FALSE : _TRUE;
		}
	}
	return res;
}