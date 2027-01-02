// SPDX-License-Identifier: GPL-2.0
#include <stdio.h>
#include "host_hal_com_bf_types.h"

static int fail;

static void expect_u8(const char *name, u8 got, u8 expect)
{
	if (got != expect) {
		fprintf(stderr, "FAIL %s got=%u expect=%u\n", name, got, expect);
		fail = 1;
	}
}

#ifdef RUST_HAL_COM_BF_RUST
#define TXBFER(a) rtw_hal_query_txbfer_rf_num((a))
#define TXBFEE(a) rtw_hal_query_txbfee_rf_num((a))
#else
#define TXBFER(a) rtw_hal_query_txbfer_rf_num_c_oracle((a))
#define TXBFEE(a) rtw_hal_query_txbfee_rf_num_c_oracle((a))
#endif

struct bf_vector {
	const char *name;
	struct host_bf_fixture fx;
	u8 exp_bfer;
	u8 exp_bfee;
};

static const struct bf_vector vectors[] = {
	{
		.name = "8822bu_default",
		.fx = {
			.hw_kind = HOST_BF_HW_8822BU,
			.registry_bfer = 0,
			.registry_bfee = 0,
			.hal_rf_type = RF_3T3R,
			.assoc_ap_vendor = 0,
		},
		.exp_bfer = 1,
		.exp_bfee = 1,
	},
	{
		.name = "registry_override_bfer",
		.fx = {
			.hw_kind = HOST_BF_HW_8822BU,
			.registry_bfer = 4,
			.registry_bfee = 0,
			.hal_rf_type = RF_3T3R,
			.assoc_ap_vendor = 0,
		},
		.exp_bfer = 4,
		.exp_bfee = 1,
	},
	{
		.name = "8814ae_3t3r",
		.fx = {
			.hw_kind = HOST_BF_HW_8814AE,
			.registry_bfer = 0,
			.registry_bfee = 0,
			.hal_rf_type = RF_3T3R,
			.assoc_ap_vendor = 0,
		},
		.exp_bfer = 2,
		.exp_bfee = 2,
	},
	{
		.name = "8814ae_4t4r",
		.fx = {
			.hw_kind = HOST_BF_HW_8814AE,
			.registry_bfer = 0,
			.registry_bfee = 0,
			.hal_rf_type = RF_4T4R,
			.assoc_ap_vendor = 0,
		},
		.exp_bfer = 3,
		.exp_bfee = 2,
	},
	{
		.name = "8814au_broadcom",
		.fx = {
			.hw_kind = HOST_BF_HW_8814AU,
			.registry_bfer = 0,
			.registry_bfee = 0,
			.hal_rf_type = RF_3T3R,
			.assoc_ap_vendor = HT_IOT_PEER_BROADCOM,
		},
		.exp_bfer = 1,
		.exp_bfee = 2,
	},
	{
		.name = "registry_override_bfee",
		.fx = {
			.hw_kind = HOST_BF_HW_8821C,
			.registry_bfer = 0,
			.registry_bfee = 3,
			.hal_rf_type = RF_3T3R,
			.assoc_ap_vendor = 0,
		},
		.exp_bfer = 1,
		.exp_bfee = 3,
	},
};

int main(void)
{
	struct _adapter *a = host_bf_adapter();

	for (size_t i = 0; i < sizeof(vectors) / sizeof(vectors[0]); i++) {
		const struct bf_vector *v = &vectors[i];
		char buf[96];

		host_bf_reset();
		host_bf_set(&v->fx);
		snprintf(buf, sizeof(buf), "%s_txbfer", v->name);
		expect_u8(buf, TXBFER(a), v->exp_bfer);
		snprintf(buf, sizeof(buf), "%s_txbfee", v->name);
		expect_u8(buf, TXBFEE(a), v->exp_bfee);
	}

	if (fail)
		return 1;
	puts("test_hal_com_bf: OK");
	return 0;
}