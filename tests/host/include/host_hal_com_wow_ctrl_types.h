/* SPDX-License-Identifier: GPL-2.0 */
#ifndef HOST_HAL_COM_WOW_CTRL_TYPES_H
#define HOST_HAL_COM_WOW_CTRL_TYPES_H

#include <stdint.h>

typedef uint8_t u8;
typedef uint32_t u32;

#define _TRUE 1
#define _FALSE 0

#define REG_WOW_CTRL 0x0690u
#define REG_WOWLAN_WAKE_REASON 0x01c7u
#define REG_FE1IMR 0x0120u
#define REG_RXPKT_NUM 0x0284u

#define BIT_FS_RXDONE_INT_EN (1u << 16)
#define BIT_RW_RELEASE_EN (1u << 18)
#define WOW_CTRL_BIT1 (1u << 1)

struct _adapter {
	u8 jaguar2_or_3;
};

struct host_wow_ctrl_trace {
	u8 g_wow_ctrl;
	u8 g_wake_reason;
	u32 g_fe1_imr;
	u32 g_rxpkt_num;
	unsigned int wow_ctrl_reads;
	unsigned int wake_reason_reads;
	unsigned int fe1_imr_reads;
	unsigned int rxpkt_reads;
	unsigned int msleep_count;
	unsigned int msleep_ms_sum;
	u8 wow_ctrl_set_bit_on_read;
	u8 wow_ctrl_clear_bit_on_read;
	u8 wake_reason_on_read;
	u8 clear_disable_on_fe1_read;
};

extern struct host_wow_ctrl_trace host_wow_ctrl_trace;

struct _adapter *host_wow_ctrl_adapter(void);
void host_wow_ctrl_reset(void);
void host_wow_ctrl_set_jaguar(u8 v);
void host_wow_ctrl_set_wow_ctrl(u8 v);
void host_wow_ctrl_set_wake_reason(u8 v);
void host_wow_ctrl_set_fe1_imr(u32 v);
void host_wow_ctrl_set_rxpkt(u32 v);
void host_wow_ctrl_set_wow_bit_on_read(unsigned read_idx);
void host_wow_ctrl_clear_wow_bit_on_read(unsigned read_idx);
void host_wow_ctrl_clear_wake_reason_on_read(unsigned read_idx);
void host_wow_ctrl_clear_jaguar_disable_on_fe1_read(unsigned read_idx);

void rtw_rust_hal_com_wow_ctrl_msleep(int ms);

u8 rtw_rust_hal_com_wow_check_ctrl(struct _adapter *a, u8 chk_type);
u8 rtw_hal_check_wow_ctrl_c_oracle(struct _adapter *a, u8 chk_type);

#endif