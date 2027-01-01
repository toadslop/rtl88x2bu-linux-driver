// SPDX-License-Identifier: GPL-2.0
/* L1 symbol stub for W4-146 (body in rust/hal_com_ps_rsvd.rs). */

typedef int s32;

s32 rtw_set_ps_rsvd_page(void *adapter)
{
	(void)adapter;
	return 1;
}