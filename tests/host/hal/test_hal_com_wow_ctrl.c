// SPDX-License-Identifier: GPL-2.0
#include <stdio.h>
#include "host_hal_com_wow_ctrl_types.h"

static int fail;

static void expect_u32(const char *n, unsigned int g, unsigned int e)
{
	if (g != e) {
		fprintf(stderr, "FAIL %s got=%u expect=%u\n", n, g, e);
		fail = 1;
	}
}

static void expect_msleep(unsigned count)
{
	expect_u32("msleep_count", host_wow_ctrl_trace.msleep_count, count);
	expect_u32("msleep_ms_sum", host_wow_ctrl_trace.msleep_ms_sum, 20u * count);
}

static void expect_no_msleep(void)
{
	expect_u32("msleep_count", host_wow_ctrl_trace.msleep_count, 0);
	expect_u32("msleep_ms_sum", host_wow_ctrl_trace.msleep_ms_sum, 0);
}

#ifdef RUST_HAL_COM_WOW_CTRL_RUST
#define CHECK(a, t) rtw_rust_hal_com_wow_check_ctrl((a), (t))
#else
#define CHECK(a, t) rtw_hal_check_wow_ctrl_c_oracle((a), (t))
#endif

static u8 run_legacy_enable_ready(void)
{
	struct _adapter *a = host_wow_ctrl_adapter();

	host_wow_ctrl_reset();
	host_wow_ctrl_set_wow_ctrl(WOW_CTRL_BIT1);
	return CHECK(a, _TRUE);
}

static u8 run_legacy_enable_success(void)
{
	struct _adapter *a = host_wow_ctrl_adapter();

	host_wow_ctrl_reset();
	host_wow_ctrl_set_wow_ctrl(0);
	host_wow_ctrl_set_wow_bit_on_read(2);
	return CHECK(a, _TRUE);
}

static u8 run_legacy_enable_timeout(void)
{
	struct _adapter *a = host_wow_ctrl_adapter();

	host_wow_ctrl_reset();
	host_wow_ctrl_set_wow_ctrl(0);
	return CHECK(a, _TRUE);
}

static u8 run_legacy_disable_ready(void)
{
	struct _adapter *a = host_wow_ctrl_adapter();

	host_wow_ctrl_reset();
	host_wow_ctrl_set_wow_ctrl(0);
	return CHECK(a, _FALSE);
}

static u8 run_legacy_disable_success(void)
{
	struct _adapter *a = host_wow_ctrl_adapter();

	host_wow_ctrl_reset();
	host_wow_ctrl_set_wow_ctrl(WOW_CTRL_BIT1);
	host_wow_ctrl_clear_wow_bit_on_read(2);
	return CHECK(a, _FALSE);
}

static u8 run_legacy_disable_stuck(void)
{
	struct _adapter *a = host_wow_ctrl_adapter();

	host_wow_ctrl_reset();
	host_wow_ctrl_set_wow_ctrl(WOW_CTRL_BIT1);
	return CHECK(a, _FALSE);
}

static u8 run_jaguar_enable_ready(void)
{
	struct _adapter *a = host_wow_ctrl_adapter();

	host_wow_ctrl_reset();
	host_wow_ctrl_set_jaguar(_TRUE);
	host_wow_ctrl_set_wake_reason(0);
	return CHECK(a, _TRUE);
}

static u8 run_jaguar_enable_clear(void)
{
	struct _adapter *a = host_wow_ctrl_adapter();

	host_wow_ctrl_reset();
	host_wow_ctrl_set_jaguar(_TRUE);
	host_wow_ctrl_set_wake_reason(0x55);
	host_wow_ctrl_clear_wake_reason_on_read(2);
	return CHECK(a, _TRUE);
}

static u8 run_jaguar_enable_timeout(void)
{
	struct _adapter *a = host_wow_ctrl_adapter();

	host_wow_ctrl_reset();
	host_wow_ctrl_set_jaguar(_TRUE);
	host_wow_ctrl_set_wake_reason(0x55);
	return CHECK(a, _TRUE);
}

static u8 run_jaguar_disable_ready(void)
{
	struct _adapter *a = host_wow_ctrl_adapter();

	host_wow_ctrl_reset();
	host_wow_ctrl_set_jaguar(_TRUE);
	host_wow_ctrl_set_fe1_imr(0);
	host_wow_ctrl_set_rxpkt(0);
	return CHECK(a, _FALSE);
}

static u8 run_jaguar_disable_clear(void)
{
	struct _adapter *a = host_wow_ctrl_adapter();

	host_wow_ctrl_reset();
	host_wow_ctrl_set_jaguar(_TRUE);
	host_wow_ctrl_set_fe1_imr(BIT_FS_RXDONE_INT_EN);
	host_wow_ctrl_set_rxpkt(BIT_RW_RELEASE_EN);
	host_wow_ctrl_clear_jaguar_disable_on_fe1_read(2);
	return CHECK(a, _FALSE);
}

static u8 run_jaguar_disable_stuck_fe1(void)
{
	struct _adapter *a = host_wow_ctrl_adapter();

	host_wow_ctrl_reset();
	host_wow_ctrl_set_jaguar(_TRUE);
	host_wow_ctrl_set_fe1_imr(BIT_FS_RXDONE_INT_EN);
	host_wow_ctrl_set_rxpkt(0);
	return CHECK(a, _FALSE);
}

static u8 run_jaguar_disable_stuck_rxpkt(void)
{
	struct _adapter *a = host_wow_ctrl_adapter();

	host_wow_ctrl_reset();
	host_wow_ctrl_set_jaguar(_TRUE);
	host_wow_ctrl_set_fe1_imr(0);
	host_wow_ctrl_set_rxpkt(BIT_RW_RELEASE_EN);
	return CHECK(a, _FALSE);
}

int main(void)
{
	expect_u32("leg_en_ready", run_legacy_enable_ready(), _TRUE);
	expect_no_msleep();

	expect_u32("leg_en_ok", run_legacy_enable_success(), _TRUE);
	expect_msleep(1);

	expect_u32("leg_en_to", run_legacy_enable_timeout(), _FALSE);
	expect_msleep(24);

	expect_u32("leg_dis_ready", run_legacy_disable_ready(), _TRUE);
	expect_no_msleep();

	expect_u32("leg_dis_ok", run_legacy_disable_success(), _TRUE);
	expect_msleep(1);

	expect_u32("leg_dis_stuck", run_legacy_disable_stuck(), _FALSE);
	expect_msleep(24);

	expect_u32("jag_en_ready", run_jaguar_enable_ready(), _TRUE);
	expect_no_msleep();

	expect_u32("jag_en", run_jaguar_enable_clear(), _TRUE);
	expect_msleep(1);

	expect_u32("jag_en_to", run_jaguar_enable_timeout(), _FALSE);
	expect_msleep(24);

	expect_u32("jag_dis_ready", run_jaguar_disable_ready(), _TRUE);
	expect_no_msleep();

	expect_u32("jag_dis_ok", run_jaguar_disable_clear(), _TRUE);
	expect_msleep(1);

	expect_u32("jag_dis_stuck_fe1", run_jaguar_disable_stuck_fe1(), _FALSE);
	expect_msleep(24);

	expect_u32("jag_dis_stuck_rx", run_jaguar_disable_stuck_rxpkt(), _FALSE);
	expect_msleep(24);

	if (fail) {
		fprintf(stderr, "hal_com_wow_ctrl L2 failed\n");
		return 1;
	}
	printf("OK hal_com_wow_ctrl L2\n");
	return 0;
}