// SPDX-License-Identifier: GPL-2.0
#include <string.h>
#include "host_hal_com_bf_types.h"

static struct _adapter g_adapter;

struct _adapter *host_bf_adapter(void)
{
	return &g_adapter;
}

void host_bf_reset(void)
{
	memset(&g_adapter, 0, sizeof(g_adapter));
}

void host_bf_set(const struct host_bf_fixture *fx)
{
	if (fx)
		g_adapter.bf = *fx;
}

static u8 reg_override_hw(const struct host_bf_fixture *fx)
{
	return fx->hw_kind == HOST_BF_HW_8814AE ||
	       fx->hw_kind == HOST_BF_HW_8814AU ||
	       fx->hw_kind == HOST_BF_HW_8822BU ||
	       fx->hw_kind == HOST_BF_HW_8821C;
}

u8 rtw_rust_hal_com_bf_registry_bfer(struct _adapter *adapter)
{
	return adapter->bf.registry_bfer;
}

u8 rtw_rust_hal_com_bf_registry_bfee(struct _adapter *adapter)
{
	return adapter->bf.registry_bfee;
}

u8 rtw_rust_hal_com_bf_hal_rf_type(struct _adapter *adapter)
{
	return adapter->bf.hal_rf_type;
}

u8 rtw_rust_hal_com_bf_assoc_ap_vendor(struct _adapter *adapter)
{
	return adapter->bf.assoc_ap_vendor;
}

u8 rtw_rust_hal_com_bf_reg_override_hw(struct _adapter *adapter)
{
	return reg_override_hw(&adapter->bf) ? 1 : 0;
}

u8 rtw_rust_hal_com_bf_is_8814ae(struct _adapter *adapter)
{
	return adapter->bf.hw_kind == HOST_BF_HW_8814AE ? 1 : 0;
}

u8 rtw_rust_hal_com_bf_is_8814ae_or_au(struct _adapter *adapter)
{
	return (adapter->bf.hw_kind == HOST_BF_HW_8814AE ||
		adapter->bf.hw_kind == HOST_BF_HW_8814AU) ? 1 : 0;
}