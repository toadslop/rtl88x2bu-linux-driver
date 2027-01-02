// SPDX-License-Identifier: GPL-2.0
/* C oracle for W4-149 rtw_hal_pause_rx_dma (USB HCI, hal_com_rest.c layout). */

#include "host_hal_com_wow_rxdma_types.h"

u8 rtw_rust_hal_com_wow_pause_rx_dma_c_oracle(struct _adapter *adapter)
{
	u8 ret = 0;
	s8 trycnt = 100;
	u32 tmp = 0;

	rtw_rust_hal_com_write32(adapter, REG_RXPKT_NUM,
				 rtw_rust_hal_com_read32(adapter, REG_RXPKT_NUM) |
					 RW_RELEASE_EN);
	do {
		if (rtw_rust_hal_com_read32(adapter, REG_RXPKT_NUM) & RXDMA_IDLE) {
			if (_TRUE == adapter->usb_intf_started) {
				host_wow_rxdma_usb_intf_stop(adapter);
			}
			ret = _SUCCESS;
			break;
		} else {
			if (_FALSE == adapter->usb_intf_started)
				host_wow_rxdma_usb_intf_start(adapter);
		}
	} while (trycnt--);

	if (trycnt < 0) {
		tmp = rtw_rust_hal_com_read16(adapter, REG_RXPKT_NUM + 2);
		(void)tmp;
		ret = _FAIL;
	}

	return ret;
}