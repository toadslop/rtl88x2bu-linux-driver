// SPDX-License-Identifier: GPL-2.0
/* Host shims for W4-146 PS rsvd-page join report L2 harness. */

#include <string.h>
#include "host_hal_com_ps_rsvd_types.h"

struct host_pwrctrl {
	u8 fw_psmode_iface_id;
};

struct host_adapter {
	u8 iface_id;
	struct host_pwrctrl pwrctl;
};

static struct host_adapter g_adapter;
static u8 g_joinbss_hwreg_count;
static u16 g_joinbss_media;

void host_ps_rsvd_reset(void)
{
	memset(&g_adapter, 0, sizeof(g_adapter));
	g_joinbss_hwreg_count = 0;
	g_joinbss_media = 0;
}

void host_ps_rsvd_set_iface_id(u8 v)
{
	g_adapter.iface_id = v;
}

void host_ps_rsvd_set_fw_psmode_iface_id(u8 v)
{
	g_adapter.pwrctl.fw_psmode_iface_id = v;
}

unsigned host_ps_rsvd_joinbss_count(void)
{
	return g_joinbss_hwreg_count;
}

u16 host_ps_rsvd_joinbss_media(void)
{
	return g_joinbss_media;
}

struct _adapter *host_ps_rsvd_adapter(void)
{
	return (struct _adapter *)&g_adapter;
}

u8 rtw_rust_hal_com_adapter_iface_id(struct _adapter *adapter)
{
	struct host_adapter *a = (struct host_adapter *)adapter;

	return a ? a->iface_id : 0;
}

u8 rtw_rust_hal_com_pwrctl_fw_psmode_iface_id(struct _adapter *adapter)
{
	struct host_adapter *a = (struct host_adapter *)adapter;

	return a ? a->pwrctl.fw_psmode_iface_id : 0;
}

void rtw_rust_hal_com_ps_rsvd_joinbss_report(struct _adapter *adapter, u16 media_status)
{
	(void)adapter;
	g_joinbss_hwreg_count++;
	g_joinbss_media = media_status;
}