// SPDX-License-Identifier: GPL-2.0
#include <string.h>
#include "host_hal_com_wow_rxdma_types.h"

struct host_wow_rxdma_trace host_wow_rxdma_trace;
static struct _adapter g_adapter;

struct _adapter *host_wow_rxdma_adapter(void)
{
	return &g_adapter;
}

void host_wow_rxdma_reset(void)
{
	memset(&g_adapter, 0, sizeof(g_adapter));
	memset(&host_wow_rxdma_trace, 0, sizeof(host_wow_rxdma_trace));
	host_wow_rxdma_trace.g_wow_ctrl = 0xab;
	host_wow_rxdma_trace.g_rxpkt_num = 0x00010000;
	host_wow_rxdma_trace.idle_on_poll_idx = 0xffffffffu;
}

void host_wow_rxdma_set_usb_started(u8 v)
{
	g_adapter.usb_intf_started = v ? _TRUE : _FALSE;
}

void host_wow_rxdma_set_idle_on_poll(unsigned int poll_idx)
{
	host_wow_rxdma_trace.idle_on_poll_idx = (u32)poll_idx;
}

u8 rtw_rust_hal_com_read8(struct _adapter *adapter, u32 addr)
{
	(void)adapter;
	return addr == REG_WOW_CTRL ? host_wow_rxdma_trace.g_wow_ctrl : 0;
}

void rtw_rust_hal_com_write8(struct _adapter *adapter, u32 addr, u8 val)
{
	(void)adapter;
	if (addr == REG_WOW_CTRL)
		host_wow_rxdma_trace.g_wow_ctrl = val;
}

u32 rtw_rust_hal_com_read32(struct _adapter *adapter, u32 addr)
{
	u32 poll;

	(void)adapter;
	if (addr != REG_RXPKT_NUM)
		return 0;
	host_wow_rxdma_trace.idle_poll_count++;
	poll = host_wow_rxdma_trace.idle_poll_count;
	if (host_wow_rxdma_trace.idle_on_poll_idx != 0xffffffffu &&
	    poll == host_wow_rxdma_trace.idle_on_poll_idx)
		host_wow_rxdma_trace.g_rxpkt_num |= RXDMA_IDLE;
	return host_wow_rxdma_trace.g_rxpkt_num;
}

void rtw_rust_hal_com_write32(struct _adapter *adapter, u32 addr, u32 val)
{
	(void)adapter;
	if (addr == REG_RXPKT_NUM) {
		if (val & RW_RELEASE_EN)
			host_wow_rxdma_trace.rxpkt_or_release_writes++;
		host_wow_rxdma_trace.g_rxpkt_num = val;
	}
}

u16 rtw_rust_hal_com_read16(struct _adapter *adapter, u32 addr)
{
	(void)adapter;
	if (addr == REG_RXPKT_NUM + 2)
		return (u16)((host_wow_rxdma_trace.g_rxpkt_num >> 16) & 0xffff);
	return 0;
}

u8 host_wow_rxdma_usb_intf_started(void *adapter)
{
	return ((struct _adapter *)adapter)->usb_intf_started;
}

void host_wow_rxdma_usb_intf_stop(void *adapter)
{
	(void)adapter;
	host_wow_rxdma_trace.usb_intf_stop_calls++;
	host_wow_rxdma_trace.enable_func_rx++;
	host_wow_rxdma_trace.enable_func_tx++;
	g_adapter.usb_intf_started = _FALSE;
}

void host_wow_rxdma_usb_intf_start(void *adapter)
{
	(void)adapter;
	host_wow_rxdma_trace.usb_intf_start_calls++;
	g_adapter.usb_intf_started = _TRUE;
}

void rtw_rust_hal_com_wow_usb_stop_if_started(struct _adapter *adapter)
{
	if (_TRUE == adapter->usb_intf_started)
		host_wow_rxdma_usb_intf_stop(adapter);
}

void rtw_rust_hal_com_wow_usb_start_if_stopped(struct _adapter *adapter)
{
	if (_FALSE == adapter->usb_intf_started)
		host_wow_rxdma_usb_intf_start(adapter);
}