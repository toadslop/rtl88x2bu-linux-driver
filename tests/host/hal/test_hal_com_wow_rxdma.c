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

static u8 run_pause(unsigned int idle_poll)
{
	struct _adapter *a = host_wow_rxdma_adapter();

	host_wow_rxdma_reset();
	if (idle_poll)
		host_wow_rxdma_set_idle_on_poll(idle_poll);
#ifdef RUST_HAL_COM_WOW_RXDMA_RUST
	return rtw_rust_hal_com_wow_pause_rx_dma(a);
#else
	return rtw_rust_hal_com_wow_pause_rx_dma_c_oracle(a);
#endif
}

int main(void)
{
	host_wow_rxdma_set_usb_started(_TRUE);
	expect_u32("succ_ret", run_pause(2), _SUCCESS);
	expect_u32("succ_polls", host_wow_rxdma_trace.idle_poll_count, 2);
	expect_u32("succ_stop", host_wow_rxdma_trace.usb_intf_stop_calls, 1);

	host_wow_rxdma_set_usb_started(_FALSE);
	expect_u32("to_ret", run_pause(0), _FAIL);
	expect_u32("to_polls", host_wow_rxdma_trace.idle_poll_count, 102);
	expect_u32("to_start", host_wow_rxdma_trace.usb_intf_start_calls, 1);

	if (fail) {
		fprintf(stderr, "hal_com_wow_rxdma L2 failed\n");
		return 1;
	}
	printf("OK hal_com_wow_rxdma L2\n");
	return 0;
}