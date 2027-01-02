// SPDX-License-Identifier: GPL-2.0
#include <string.h>
#include "host_hal_com_wow_ctrl_types.h"

struct host_wow_ctrl_trace host_wow_ctrl_trace;
static struct _adapter g_adapter;

struct _adapter *host_wow_ctrl_adapter(void) { return &g_adapter; }

void host_wow_ctrl_reset(void)
{
	memset(&g_adapter, 0, sizeof(g_adapter));
	memset(&host_wow_ctrl_trace, 0, sizeof(host_wow_ctrl_trace));
	host_wow_ctrl_trace.wow_ctrl_set_bit_on_read = 0xff;
	host_wow_ctrl_trace.wow_ctrl_clear_bit_on_read = 0xff;
	host_wow_ctrl_trace.wake_reason_on_read = 0xff;
	host_wow_ctrl_trace.clear_disable_on_fe1_read = 0xff;
}

void host_wow_ctrl_set_jaguar(u8 v)
{
	g_adapter.jaguar2_or_3 = v ? _TRUE : _FALSE;
}

void host_wow_ctrl_set_wow_ctrl(u8 v)
{
	host_wow_ctrl_trace.g_wow_ctrl = v;
}

void host_wow_ctrl_set_wake_reason(u8 v)
{
	host_wow_ctrl_trace.g_wake_reason = v;
}

void host_wow_ctrl_set_fe1_imr(u32 v)
{
	host_wow_ctrl_trace.g_fe1_imr = v;
}

void host_wow_ctrl_set_rxpkt(u32 v)
{
	host_wow_ctrl_trace.g_rxpkt_num = v;
}

void host_wow_ctrl_set_wow_bit_on_read(unsigned read_idx)
{
	host_wow_ctrl_trace.wow_ctrl_set_bit_on_read = (u8)read_idx;
}

void host_wow_ctrl_clear_wow_bit_on_read(unsigned read_idx)
{
	host_wow_ctrl_trace.wow_ctrl_clear_bit_on_read = (u8)read_idx;
}

void host_wow_ctrl_clear_wake_reason_on_read(unsigned read_idx)
{
	host_wow_ctrl_trace.wake_reason_on_read = (u8)read_idx;
}

void host_wow_ctrl_clear_jaguar_disable_on_fe1_read(unsigned read_idx)
{
	host_wow_ctrl_trace.clear_disable_on_fe1_read = (u8)read_idx;
}

u8 rtw_rust_hal_com_wow_ctrl_is_jaguar2_or_3(struct _adapter *adapter)
{
	return adapter->jaguar2_or_3;
}

u8 rtw_rust_hal_com_read8(struct _adapter *adapter, u32 addr)
{
	(void)adapter;
	if (addr == REG_WOW_CTRL) {
		host_wow_ctrl_trace.wow_ctrl_reads++;
		if (host_wow_ctrl_trace.wow_ctrl_set_bit_on_read != 0xff &&
		    host_wow_ctrl_trace.wow_ctrl_reads ==
			host_wow_ctrl_trace.wow_ctrl_set_bit_on_read)
			host_wow_ctrl_trace.g_wow_ctrl |= WOW_CTRL_BIT1;
		if (host_wow_ctrl_trace.wow_ctrl_clear_bit_on_read != 0xff &&
		    host_wow_ctrl_trace.wow_ctrl_reads ==
			host_wow_ctrl_trace.wow_ctrl_clear_bit_on_read)
			host_wow_ctrl_trace.g_wow_ctrl &= (u8)~WOW_CTRL_BIT1;
		return host_wow_ctrl_trace.g_wow_ctrl;
	}
	if (addr == REG_WOWLAN_WAKE_REASON) {
		host_wow_ctrl_trace.wake_reason_reads++;
		if (host_wow_ctrl_trace.wake_reason_on_read != 0xff &&
		    host_wow_ctrl_trace.wake_reason_reads ==
			host_wow_ctrl_trace.wake_reason_on_read)
			host_wow_ctrl_trace.g_wake_reason = 0;
		return host_wow_ctrl_trace.g_wake_reason;
	}
	return 0;
}

u32 rtw_rust_hal_com_read32(struct _adapter *adapter, u32 addr)
{
	(void)adapter;
	if (addr == REG_FE1IMR) {
		host_wow_ctrl_trace.fe1_imr_reads++;
		if (host_wow_ctrl_trace.clear_disable_on_fe1_read != 0xff &&
		    host_wow_ctrl_trace.fe1_imr_reads ==
			host_wow_ctrl_trace.clear_disable_on_fe1_read) {
			host_wow_ctrl_trace.g_fe1_imr &= ~BIT_FS_RXDONE_INT_EN;
			host_wow_ctrl_trace.g_rxpkt_num &= ~BIT_RW_RELEASE_EN;
		}
		return host_wow_ctrl_trace.g_fe1_imr;
	}
	if (addr == REG_RXPKT_NUM) {
		host_wow_ctrl_trace.rxpkt_reads++;
		return host_wow_ctrl_trace.g_rxpkt_num;
	}
	return 0;
}

void rtw_msleep_os(unsigned int ms)
{
	host_wow_ctrl_trace.msleep_count++;
	host_wow_ctrl_trace.msleep_ms_sum += ms;
}

void rtw_rust_hal_com_wow_ctrl_msleep(int ms)
{
	rtw_msleep_os((unsigned int)ms);
}