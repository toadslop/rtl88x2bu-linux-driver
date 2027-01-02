// SPDX-License-Identifier: GPL-2.0
#include <stdio.h>
#include "host_hal_com_wow_rxdma_types.h"

static int fail;

static void expect_u32(const char *n, unsigned int g, unsigned int e)
{
	if (g != e) {
		fprintf(stderr, "FAIL %s got=%u expect=%u\n", n, g, e);
		fail = 1;
	}
}

#ifdef RUST_HAL_COM_WOW_RXDMA_RUST
#define WOW_FORCE_ENABLE(a) rtw_rust_hal_com_wow_force_enable_rxdma((a))
#define WOW_RELEASE(a) rtw_rust_hal_com_wow_release_rx_dma((a))
#define WOW_PAUSE(a) rtw_rust_hal_com_wow_pause_rx_dma((a))
#else
#define WOW_FORCE_ENABLE(a) rtw_rust_hal_com_wow_force_enable_rxdma_c_oracle((a))
#define WOW_RELEASE(a) rtw_rust_hal_com_wow_release_rx_dma_c_oracle((a))
#define WOW_PAUSE(a) rtw_rust_hal_com_wow_pause_rx_dma_c_oracle((a))
#endif

static void run_force_enable(void)
{
	struct _adapter *a = host_wow_rxdma_adapter();

	host_wow_rxdma_reset();
	host_wow_rxdma_trace.g_rxpkt_num = 0x00010000 | RW_RELEASE_EN;
	WOW_FORCE_ENABLE(a);
	expect_u32("fe_wow_ctrl", host_wow_rxdma_trace.g_wow_ctrl, 0xa0);
	expect_u32("fe_rxpkt", host_wow_rxdma_trace.g_rxpkt_num, 0x00010000);
}

static void run_release(u32 initial)
{
	struct _adapter *a = host_wow_rxdma_adapter();

	host_wow_rxdma_reset();
	host_wow_rxdma_trace.g_rxpkt_num = initial;
	WOW_RELEASE(a);
	expect_u32("rel_rxpkt",
		   host_wow_rxdma_trace.g_rxpkt_num,
		   initial & ~RW_RELEASE_EN);
}

static u8 run_pause(unsigned int idle_poll, u8 usb_started)
{
	struct _adapter *a = host_wow_rxdma_adapter();

	host_wow_rxdma_reset();
	host_wow_rxdma_set_usb_started(usb_started);
	if (idle_poll)
		host_wow_rxdma_set_idle_on_poll(idle_poll);
	return WOW_PAUSE(a);
}

int main(void)
{
	run_force_enable();
	run_release(0x00050000 | RW_RELEASE_EN);

	expect_u32("succ_ret", run_pause(2, _TRUE), _SUCCESS);
	expect_u32("succ_polls", host_wow_rxdma_trace.idle_poll_count, 2);
	expect_u32("succ_stop", host_wow_rxdma_trace.usb_intf_stop_calls, 1);
	expect_u32("succ_release_w",
		   host_wow_rxdma_trace.rxpkt_or_release_writes >= 1u, 1);

	expect_u32("to_ret", run_pause(0, _FALSE), _FAIL);
	expect_u32("to_polls", host_wow_rxdma_trace.idle_poll_count, 102);
	expect_u32("to_start", host_wow_rxdma_trace.usb_intf_start_calls, 1);
	expect_u32("to_release_w",
		   host_wow_rxdma_trace.rxpkt_or_release_writes >= 1u, 1);

	if (fail) {
		fprintf(stderr, "hal_com_wow_rxdma L2 failed\n");
		return 1;
	}
	printf("OK hal_com_wow_rxdma L2\n");
	return 0;
}