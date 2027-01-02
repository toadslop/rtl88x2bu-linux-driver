/* SPDX-License-Identifier: GPL-2.0 */
#ifndef HOST_HAL_COM_BF_TYPES_H
#define HOST_HAL_COM_BF_TYPES_H

#include <stdint.h>

typedef uint8_t u8;

#define _TRUE 1
#define _FALSE 0

#define RF_3T3R 5U
#define RF_4T4R 7U
#define HT_IOT_PEER_BROADCOM 3U

/* Host fixture hardware buckets (not full HARDWARE_TYPE enum). */
enum host_bf_hw_kind {
	HOST_BF_HW_OTHER = 0,
	HOST_BF_HW_8814AE,
	HOST_BF_HW_8814AU,
	HOST_BF_HW_8822BU,
	HOST_BF_HW_8821C,
};

struct host_bf_fixture {
	u8 hw_kind;
	u8 registry_bfer;
	u8 registry_bfee;
	u8 hal_rf_type;
	u8 assoc_ap_vendor;
};

struct _adapter {
	struct host_bf_fixture bf;
};

struct _adapter *host_bf_adapter(void);
void host_bf_reset(void);
void host_bf_set(const struct host_bf_fixture *fx);

u8 rtw_hal_query_txbfer_rf_num(struct _adapter *adapter);
u8 rtw_hal_query_txbfee_rf_num(struct _adapter *adapter);
u8 rtw_hal_query_txbfer_rf_num_c_oracle(struct _adapter *adapter);
u8 rtw_hal_query_txbfee_rf_num_c_oracle(struct _adapter *adapter);

#endif /* HOST_HAL_COM_BF_TYPES_H */