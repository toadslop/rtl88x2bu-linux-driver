// SPDX-License-Identifier: GPL-2.0
#include "host_hal_com_p2p_ps_types.h"

void rtw_set_p2p_ps_offload_cmd_c_oracle(struct _adapter *adapter, u8 p2p_ps_state)
{
	struct host_hal_data *hal = host_p2p_ps_get_hal(adapter);
	struct host_wdinfo *pwdinfo = host_p2p_ps_get_wd(adapter);
	u8 *cur_network_mac = host_p2p_ps_network_mac(adapter);
	struct host_sta_priv *pstapriv = host_p2p_ps_get_stapriv(adapter);
	struct host_sta_info *psta;
	HAL_P2P_PS_PARA p2p_ps_para;
	int status = -1;
	u8 i;
	u8 hw_port = rtw_hal_get_port(adapter);

	_rtw_memset(&p2p_ps_para, 0, sizeof(HAL_P2P_PS_PARA));
	_rtw_memcpy((&p2p_ps_para), &hal->p2p_ps_offload, sizeof(hal->p2p_ps_offload));

	(&p2p_ps_para)->p2p_port_id = hw_port;
	(&p2p_ps_para)->p2p_group = 0;
	psta = rtw_get_stainfo(pstapriv, cur_network_mac);
	if (psta) {
		(&p2p_ps_para)->p2p_macid = psta->cmn.mac_id;
	} else {
		if (p2p_ps_state != P2P_PS_DISABLE)
			return;
	}

	switch (p2p_ps_state) {
	case P2P_PS_DISABLE:
		_rtw_memset(&p2p_ps_para, 0, sizeof(HAL_P2P_PS_PARA));
		break;

	case P2P_PS_ENABLE:
		if (pwdinfo->ctwindow > 0) {
			(&p2p_ps_para)->ctwindow_en = 1;
			(&p2p_ps_para)->ctwindow_length = pwdinfo->ctwindow;
		}

		if ((pwdinfo->opp_ps == 1) || (pwdinfo->noa_num > 0)) {
			(&p2p_ps_para)->offload_en = 1;
			if (pwdinfo->role == P2P_ROLE_GO) {
				(&p2p_ps_para)->role = 1;
				(&p2p_ps_para)->all_sta_sleep = 0;
			} else
				(&p2p_ps_para)->role = 0;

			(&p2p_ps_para)->discovery = 0;
		}
		for (i = 0; i < pwdinfo->noa_num; i++) {
			(&p2p_ps_para)->noa_sel = i;
			(&p2p_ps_para)->noa_en = 1;
			(&p2p_ps_para)->disable_close_rf = 0;
#ifdef CONFIG_P2P_PS_NOA_USE_MACID_SLEEP
#ifdef CONFIG_CONCURRENT_MODE
			if (rtw_mi_buddy_check_fwstate(adapter, WIFI_ASOC_STATE))
#endif
				(&p2p_ps_para)->disable_close_rf = 1;
#endif
			(&p2p_ps_para)->noa_duration_para = pwdinfo->noa_duration[i];
			(&p2p_ps_para)->noa_interval_para = pwdinfo->noa_interval[i];
			(&p2p_ps_para)->noa_start_time_para = pwdinfo->noa_start_time[i];
			(&p2p_ps_para)->noa_count_para = pwdinfo->noa_count[i];
			status = rtw_halmac_p2pps(adapter_to_dvobj(adapter), (&p2p_ps_para));
			(void)status;
		}
		break;

	case P2P_PS_SCAN:
		return;

	case P2P_PS_SCAN_DONE:
		return;

	default:
		break;
	}

	if (p2p_ps_state != P2P_PS_ENABLE || (&p2p_ps_para)->noa_en == 0) {
		status = rtw_halmac_p2pps(adapter_to_dvobj(adapter), (&p2p_ps_para));
		(void)status;
	}
	_rtw_memcpy(&hal->p2p_ps_offload, (&p2p_ps_para), sizeof(hal->p2p_ps_offload));
}