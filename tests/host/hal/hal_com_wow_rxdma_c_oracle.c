// SPDX-License-Identifier: GPL-2.0
/*
 * C oracles from hal/hal_com_rest.c @ master (static WOW RX-DMA helpers,
 * USB HCI branch). MMIO uses rtw_rust_hal_com_* host shims; USB uses the same
 * helpers as the kernel rtw_rust_hal_com_wow_usb_* shim layer.
 */

#include "host_hal_com_wow_rxdma_types.h"

void rtw_rust_hal_com_wow_force_enable_rxdma_c_oracle(struct _adapter *adapter)
{
	rtw_rust_hal_com_write8(adapter, REG_WOW_CTRL,
				rtw_rust_hal_com_read8(adapter, REG_WOW_CTRL) & 0xf0);
	rtw_rust_hal_com_write32(
		adapter, REG_RXPKT_NUM,
		rtw_rust_hal_com_read32(adapter, REG_RXPKT_NUM) & ~RW_RELEASE_EN);
}

void rtw_rust_hal_com_wow_release_rx_dma_c_oracle(struct _adapter *adapter)
{
	u32 val32 = rtw_rust_hal_com_read32(adapter, REG_RXPKT_NUM);

	rtw_rust_hal_com_write32(adapter, REG_RXPKT_NUM, val32 & ~RW_RELEASE_EN);
}

u8 rtw_rust_hal_com_wow_pause_rx_dma_c_oracle(struct _adapter *adapter)
{
	u8 ret = 0;
	s8 trycnt = 100;
	u32 tmp = 0;

	rtw_rust_hal_com_write32(
		adapter, REG_RXPKT_NUM,
		rtw_rust_hal_com_read32(adapter, REG_RXPKT_NUM) | RW_RELEASE_EN);
	do {
		if (rtw_rust_hal_com_read32(adapter, REG_RXPKT_NUM) & RXDMA_IDLE) {
			rtw_rust_hal_com_wow_usb_stop_if_started(adapter);
			ret = _SUCCESS;
			break;
		}
#ifdef CONFIG_USB_HCI
		else {
			rtw_rust_hal_com_wow_usb_start_if_stopped(adapter);
		}
#endif
	} while (trycnt--);

	if (trycnt < 0) {
		tmp = rtw_rust_hal_com_read16(adapter, REG_RXPKT_NUM + 2);
		(void)tmp;
		ret = _FAIL;
	}

	return ret;
}