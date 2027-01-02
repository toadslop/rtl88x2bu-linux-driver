/* SPDX-License-Identifier: GPL-2.0 */
#ifndef HOST_HAL_COM_WOW_RXDMA_TYPES_H
#define HOST_HAL_COM_WOW_RXDMA_TYPES_H

typedef unsigned char u8;
typedef unsigned short u16;
typedef unsigned int u32;
typedef signed char s8;

#define REG_RXPKT_NUM 0x0284
#define REG_WOW_CTRL 0x0690
#define RXDMA_IDLE (1U << 17)
#define RW_RELEASE_EN (1U << 18)

#define _SUCCESS 1
#define _FAIL 0
#define _TRUE 1
#define _FALSE 0

struct _adapter {
	u8 usb_intf_started;
};

struct host_wow_rxdma_trace {
	unsigned int idle_poll_count;
	u32 idle_on_poll_idx;
	unsigned int usb_intf_start_calls;
	unsigned int usb_intf_stop_calls;
	unsigned int enable_func_rx;
	unsigned int enable_func_tx;
	unsigned int rxpkt_or_release_writes;
	u8 g_wow_ctrl;
	u32 g_rxpkt_num;
};

extern struct host_wow_rxdma_trace host_wow_rxdma_trace;

struct _adapter *host_wow_rxdma_adapter(void);
void host_wow_rxdma_reset(void);
void host_wow_rxdma_set_usb_started(u8 v);
void host_wow_rxdma_set_idle_on_poll(unsigned int poll_idx);

u8 rtw_rust_hal_com_read8(struct _adapter *adapter, u32 addr);
void rtw_rust_hal_com_write8(struct _adapter *adapter, u32 addr, u8 val);
u32 rtw_rust_hal_com_read32(struct _adapter *adapter, u32 addr);
void rtw_rust_hal_com_write32(struct _adapter *adapter, u32 addr, u32 val);
u16 rtw_rust_hal_com_read16(struct _adapter *adapter, u32 addr);

u8 host_wow_rxdma_usb_intf_started(void *adapter);
void host_wow_rxdma_usb_intf_stop(void *adapter);
void host_wow_rxdma_usb_intf_start(void *adapter);

void rtw_rust_hal_com_wow_force_enable_rxdma(struct _adapter *adapter);
void rtw_rust_hal_com_wow_release_rx_dma(struct _adapter *adapter);
u8 rtw_rust_hal_com_wow_pause_rx_dma(struct _adapter *adapter);

void rtw_rust_hal_com_wow_force_enable_rxdma_c_oracle(struct _adapter *adapter);
void rtw_rust_hal_com_wow_release_rx_dma_c_oracle(struct _adapter *adapter);
u8 rtw_rust_hal_com_wow_pause_rx_dma_c_oracle(struct _adapter *adapter);

void rtw_rust_hal_com_wow_usb_stop_if_started(struct _adapter *adapter);
void rtw_rust_hal_com_wow_usb_start_if_stopped(struct _adapter *adapter);

#endif