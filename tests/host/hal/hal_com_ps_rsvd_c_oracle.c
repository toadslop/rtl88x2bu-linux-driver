// SPDX-License-Identifier: GPL-2.0
/* C oracle for W4-146 rtw_set_ps_rsvd_page (hal_com_rest.c). */

#include "host_hal_com_ps_rsvd_types.h"

extern u8 rtw_rust_hal_com_adapter_iface_id(struct _adapter *adapter);
extern u8 rtw_rust_hal_com_pwrctl_fw_psmode_iface_id(struct _adapter *adapter);
extern void rtw_rust_hal_com_ps_rsvd_joinbss_report(struct _adapter *adapter,
						    u16 media_status);

s32 rtw_set_ps_rsvd_page_c_oracle(struct _adapter *adapter)
{
	s32 ret = _SUCCESS;
	u16 media_status_rpt = RT_MEDIA_CONNECT;
	u8 iface_id = rtw_rust_hal_com_adapter_iface_id(adapter);
	u8 fw_ps_id = rtw_rust_hal_com_pwrctl_fw_psmode_iface_id(adapter);

	if (iface_id == fw_ps_id)
		return ret;

	rtw_rust_hal_com_ps_rsvd_joinbss_report(adapter, media_status_rpt);
	return ret;
}