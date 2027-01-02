// SPDX-License-Identifier: GPL-2.0
/* C oracle for W4-151 beamforming RF chain counts (hal_com_rest.c logic). */

#include "host_hal_com_bf_types.h"

static u8 reg_override_hw(const struct host_bf_fixture *fx)
{
	return fx->hw_kind == HOST_BF_HW_8814AE ||
	       fx->hw_kind == HOST_BF_HW_8814AU ||
	       fx->hw_kind == HOST_BF_HW_8822BU ||
	       fx->hw_kind == HOST_BF_HW_8821C;
}

u8 rtw_hal_query_txbfer_rf_num_c_oracle(struct _adapter *adapter)
{
	const struct host_bf_fixture *fx = &adapter->bf;

	if (fx->registry_bfer && reg_override_hw(fx))
		return fx->registry_bfer;
	if (fx->hw_kind == HOST_BF_HW_8814AE) {
		if (fx->hal_rf_type == RF_3T3R)
			return 2;
		if (fx->hal_rf_type == RF_4T4R)
			return 3;
		return 1;
	}
	return 1;
}

u8 rtw_hal_query_txbfee_rf_num_c_oracle(struct _adapter *adapter)
{
	const struct host_bf_fixture *fx = &adapter->bf;

	if (fx->registry_bfee && reg_override_hw(fx))
		return fx->registry_bfee;
	if (fx->hw_kind == HOST_BF_HW_8814AE || fx->hw_kind == HOST_BF_HW_8814AU) {
		if (fx->assoc_ap_vendor == HT_IOT_PEER_BROADCOM)
			return 2;
		return 2;
	}
	return 1;
}