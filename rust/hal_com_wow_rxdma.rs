// SPDX-License-Identifier: GPL-2.0
// WOW RX-DMA pause / release helpers from hal_com_rest.c (W4-149).

use core::ffi::c_void;

type U8 = u8;
type U16 = u16;
type U32 = u32;
type S8 = i8;

const REG_RXPKT_NUM: U32 = 0x0284;
const REG_WOW_CTRL: U32 = 0x0690;
const RXDMA_IDLE: U32 = 1 << 17;
const RW_RELEASE_EN: U32 = 1 << 18;
const BIT3: U16 = 1 << 3;

const _SUCCESS: U8 = 1;
const _FAIL: U8 = 0;
const _TRUE: U8 = 1;
const _FALSE: U8 = 0;

extern "C" {
    fn rtw_rust_hal_com_read8(adapter: *mut c_void, addr: U32) -> U8;
    fn rtw_rust_hal_com_write8(adapter: *mut c_void, addr: U32, val: U8);
    fn rtw_rust_hal_com_read32(adapter: *mut c_void, addr: U32) -> U32;
    fn rtw_rust_hal_com_write32(adapter: *mut c_void, addr: U32, val: U32);
    fn rtw_rust_hal_com_read16(adapter: *mut c_void, addr: U32) -> U16;
    #[cfg(not(host_hal_com_wow_rxdma_test))]
    fn rtw_rust_hal_com_wow_log_force_enable_rxdma();
    #[cfg(not(host_hal_com_wow_rxdma_test))]
    fn rtw_rust_hal_com_wow_log_release_rxdma(val: U32);
    #[cfg(not(host_hal_com_wow_rxdma_test))]
    fn rtw_rust_hal_com_wow_log_pause_dma();
    #[cfg(not(host_hal_com_wow_rxdma_test))]
    fn rtw_rust_hal_com_wow_log_rx_dma_idle();
    #[cfg(not(host_hal_com_wow_rxdma_test))]
    fn rtw_rust_hal_com_wow_log_pause_fail(tmp_hi: U16, has_req: U8);
    #[cfg(all(not(host_hal_com_wow_rxdma_test), config_usb_hci))]
    fn rtw_rust_hal_com_wow_usb_stop_if_started(adapter: *mut c_void);
    #[cfg(all(not(host_hal_com_wow_rxdma_test), config_usb_hci))]
    fn rtw_rust_hal_com_wow_usb_start_if_stopped(adapter: *mut c_void);
    #[cfg(all(
        not(host_hal_com_wow_rxdma_test),
        any(config_sdio_hci, config_gspi_hci)
    ))]
    fn RecvOnePkt(adapter: *mut c_void) -> i32;
    #[cfg(all(
        not(host_hal_com_wow_rxdma_test),
        any(config_sdio_hci, config_gspi_hci)
    ))]
    fn rtw_rust_hal_com_wow_log_recv_one_pkt(res: i32);
}

#[cfg(any(config_wowlan, config_ap_wowlan, host_hal_com_wow_rxdma_test))]
#[no_mangle]
pub extern "C" fn rtw_rust_hal_com_wow_force_enable_rxdma(adapter: *mut c_void) {
    unsafe {
        #[cfg(not(host_hal_com_wow_rxdma_test))]
        rtw_rust_hal_com_wow_log_force_enable_rxdma();
        let wow = rtw_rust_hal_com_read8(adapter, REG_WOW_CTRL);
        rtw_rust_hal_com_write8(adapter, REG_WOW_CTRL, wow & 0xf0);
        let rx = rtw_rust_hal_com_read32(adapter, REG_RXPKT_NUM);
        rtw_rust_hal_com_write32(adapter, REG_RXPKT_NUM, rx & !RW_RELEASE_EN);
    }
}

#[cfg(any(config_wowlan, config_ap_wowlan, host_hal_com_wow_rxdma_test))]
#[no_mangle]
pub extern "C" fn rtw_rust_hal_com_wow_release_rx_dma(adapter: *mut c_void) {
    unsafe {
        let val32 = rtw_rust_hal_com_read32(adapter, REG_RXPKT_NUM);
        let cleared = val32 & !RW_RELEASE_EN;
        rtw_rust_hal_com_write32(adapter, REG_RXPKT_NUM, cleared);
        #[cfg(not(host_hal_com_wow_rxdma_test))]
        rtw_rust_hal_com_wow_log_release_rxdma(cleared);
    }
}

#[cfg(any(config_wowlan, config_ap_wowlan, host_hal_com_wow_rxdma_test))]
#[no_mangle]
pub extern "C" fn rtw_rust_hal_com_wow_pause_rx_dma(adapter: *mut c_void) -> U8 {
    let mut ret = 0u8;
    unsafe {
        #[cfg(not(host_hal_com_wow_rxdma_test))]
        rtw_rust_hal_com_wow_log_pause_dma();
        let release_val = rtw_rust_hal_com_read32(adapter, REG_RXPKT_NUM) | RW_RELEASE_EN;
        rtw_rust_hal_com_write32(adapter, REG_RXPKT_NUM, release_val);

        let mut trycnt: S8 = 100;
        loop {
            if (rtw_rust_hal_com_read32(adapter, REG_RXPKT_NUM) & RXDMA_IDLE) != 0 {
                #[cfg(config_usb_hci)]
                {
                    #[cfg(not(host_hal_com_wow_rxdma_test))]
                    rtw_rust_hal_com_wow_usb_stop_if_started(adapter);
                    #[cfg(host_hal_com_wow_rxdma_test)]
                    {
                        if host_wow_rxdma_usb_intf_started(adapter) == _TRUE {
                            host_wow_rxdma_usb_intf_stop(adapter);
                        }
                    }
                }

                #[cfg(not(host_hal_com_wow_rxdma_test))]
                rtw_rust_hal_com_wow_log_rx_dma_idle();
                ret = _SUCCESS;
                break;
            }

            #[cfg(any(config_sdio_hci, config_gspi_hci))]
            {
                let res = RecvOnePkt(adapter);
                #[cfg(not(host_hal_com_wow_rxdma_test))]
                rtw_rust_hal_com_wow_log_recv_one_pkt(res);
            }

            #[cfg(config_usb_hci)]
            {
                #[cfg(not(host_hal_com_wow_rxdma_test))]
                rtw_rust_hal_com_wow_usb_start_if_stopped(adapter);
                #[cfg(host_hal_com_wow_rxdma_test)]
                {
                    if host_wow_rxdma_usb_intf_started(adapter) == _FALSE {
                        host_wow_rxdma_usb_intf_start(adapter);
                    }
                }
            }

            if trycnt == 0 {
                trycnt = -1;
                break;
            }
            trycnt = trycnt.wrapping_sub(1);
        }

        if trycnt < 0 {
            #[cfg(not(host_hal_com_wow_rxdma_test))]
            let tmp = rtw_rust_hal_com_read16(adapter, REG_RXPKT_NUM.wrapping_add(2));
            #[cfg(host_hal_com_wow_rxdma_test)]
            let _ = rtw_rust_hal_com_read16(adapter, REG_RXPKT_NUM.wrapping_add(2));
            #[cfg(not(host_hal_com_wow_rxdma_test))]
            {
                let hi = ((tmp & 0xff00) >> 8) as U16;
                let has_req = if tmp & BIT3 != 0 { _TRUE } else { _FALSE };
                rtw_rust_hal_com_wow_log_pause_fail(hi, has_req);
            }
            ret = _FAIL;
        }
    }
    ret
}

#[cfg(host_hal_com_wow_rxdma_test)]
extern "C" {
    fn host_wow_rxdma_usb_intf_started(adapter: *mut c_void) -> U8;
    fn host_wow_rxdma_usb_intf_stop(adapter: *mut c_void);
    fn host_wow_rxdma_usb_intf_start(adapter: *mut c_void);
}
