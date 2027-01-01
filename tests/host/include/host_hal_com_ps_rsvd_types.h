/* SPDX-License-Identifier: GPL-2.0 */
/* Host types for W4-146 PS reserved-page join report L2 harness. */

#ifndef HOST_HAL_COM_PS_RSVD_TYPES_H
#define HOST_HAL_COM_PS_RSVD_TYPES_H

typedef unsigned char u8;
typedef unsigned short u16;
typedef int s32;

struct _adapter;

#define HW_VAR_H2C_FW_JOINBSSRPT 0xa5
#define RT_MEDIA_CONNECT 1
#define _SUCCESS 1

s32 rtw_set_ps_rsvd_page(struct _adapter *adapter);

#endif