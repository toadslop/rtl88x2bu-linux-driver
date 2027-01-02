// SPDX-License-Identifier: GPL-2.0
// WOW enable/disable control check from hal_com_rest.c (W4-150).

use core::ffi::{c_int, c_void};

type U8 = u8;
type U32 = u32;

const REG_WOW_CTRL: U32 = 0x0690;
const REG_WOWLAN_WAKE_REASON: U32 = 0x01c7;
const REG_FE1IMR: U32 = 0x0120;
const REG_RXPKT_NUM: U32 = 0x0284;

const BIT_FS_RXDONE_INT_EN: U32 = 1 << 16;
const BIT_RW_RELEASE_EN: U32 = 1 << 18;
const WOW_CTRL_BIT1: U8 = 1 << 1;

const _TRUE: U8 = 1;
const _FALSE: U8 = 0;

extern "C" {
    fn rtw_rust_hal_com_read8(adapter: *mut c_void, addr: U32) -> U8;
    fn rtw_rust_hal_com_read32(adapter: *mut c_void, addr: U32) -> U32;
    fn rtw_rust_hal_com_wow_ctrl_msleep(ms: c_int);
    fn rtw_rust_hal_com_wow_ctrl_is_jaguar2_or_3(adapter: *mut c_void) -> U8;
    #[cfg(not(host_hal_com_wow_ctrl_test))]
    fn rtw_rust_hal_com_wow_ctrl_log_start(tag: U8, val: U8, a: U32, b: U32);
    #[cfg(not(host_hal_com_wow_ctrl_test))]
    fn rtw_rust_hal_com_wow_ctrl_log_loop(wide: U8, trycnt: U8, val: U8, a: U32, b: U32);
    #[cfg(not(host_hal_com_wow_ctrl_test))]
    fn rtw_rust_hal_com_wow_ctrl_log_done(chk_type: U8, res: U8, loops: U8);
}

#[cfg(any(config_wowlan, host_hal_com_wow_ctrl_test))]
#[no_mangle]
pub extern "C" fn rtw_rust_hal_com_wow_check_ctrl(adapter: *mut c_void, chk_type: U8) -> U8 {
    let mut trycnt: U8 = 25;
    let res;

    // SAFETY: C passes a valid `_adapter`; MMIO shims match hal_com_rest.c.
    unsafe {
        if rtw_rust_hal_com_wow_ctrl_is_jaguar2_or_3(adapter) != 0 {
            if chk_type != 0 {
                let mut reason = rtw_rust_hal_com_read8(adapter, REG_WOWLAN_WAKE_REASON);
                #[cfg(not(host_hal_com_wow_ctrl_test))]
                rtw_rust_hal_com_wow_ctrl_log_start(1, reason, 0, 0);

                while reason != 0 && trycnt > 1 {
                    reason = rtw_rust_hal_com_read8(adapter, REG_WOWLAN_WAKE_REASON);
                    #[cfg(not(host_hal_com_wow_ctrl_test))]
                    rtw_rust_hal_com_wow_ctrl_log_loop(0, trycnt, reason, 0, 0);
                    trycnt = trycnt.wrapping_sub(1);
                    rtw_rust_hal_com_wow_ctrl_msleep(20);
                }
                res = if reason == 0 { _TRUE } else { _FALSE };
            } else {
                let mut fe1_imr = rtw_rust_hal_com_read32(adapter, REG_FE1IMR);
                let mut rxpkt_num = rtw_rust_hal_com_read32(adapter, REG_RXPKT_NUM);
                #[cfg(not(host_hal_com_wow_ctrl_test))]
                rtw_rust_hal_com_wow_ctrl_log_start(2, 0, fe1_imr, rxpkt_num);

                while ((fe1_imr & BIT_FS_RXDONE_INT_EN) != 0
                    || (rxpkt_num & BIT_RW_RELEASE_EN) != 0)
                    && trycnt > 1
                {
                    rtw_rust_hal_com_wow_ctrl_msleep(20);
                    fe1_imr = rtw_rust_hal_com_read32(adapter, REG_FE1IMR);
                    rxpkt_num = rtw_rust_hal_com_read32(adapter, REG_RXPKT_NUM);
                    #[cfg(not(host_hal_com_wow_ctrl_test))]
                    rtw_rust_hal_com_wow_ctrl_log_loop(1, trycnt, 0, fe1_imr, rxpkt_num);
                    trycnt = trycnt.wrapping_sub(1);
                }

                if (fe1_imr & BIT_FS_RXDONE_INT_EN) != 0 || (rxpkt_num & BIT_RW_RELEASE_EN) != 0 {
                    res = _FALSE;
                } else {
                    res = _TRUE;
                }
            }
        } else {
            let mut mstatus = rtw_rust_hal_com_read8(adapter, REG_WOW_CTRL);
            #[cfg(not(host_hal_com_wow_ctrl_test))]
            rtw_rust_hal_com_wow_ctrl_log_start(0, mstatus, 0, 0);

            if chk_type != 0 {
                while (mstatus & WOW_CTRL_BIT1) == 0 && trycnt > 1 {
                    mstatus = rtw_rust_hal_com_read8(adapter, REG_WOW_CTRL);
                    #[cfg(not(host_hal_com_wow_ctrl_test))]
                    rtw_rust_hal_com_wow_ctrl_log_loop(0, trycnt, mstatus, 0, 0);
                    trycnt = trycnt.wrapping_sub(1);
                    rtw_rust_hal_com_wow_ctrl_msleep(20);
                }
                res = if (mstatus & WOW_CTRL_BIT1) != 0 {
                    _TRUE
                } else {
                    _FALSE
                };
            } else {
                while (mstatus & WOW_CTRL_BIT1) != 0 && trycnt > 1 {
                    mstatus = rtw_rust_hal_com_read8(adapter, REG_WOW_CTRL);
                    #[cfg(not(host_hal_com_wow_ctrl_test))]
                    rtw_rust_hal_com_wow_ctrl_log_loop(0, trycnt, mstatus, 0, 0);
                    trycnt = trycnt.wrapping_sub(1);
                    rtw_rust_hal_com_wow_ctrl_msleep(20);
                }
                res = if (mstatus & WOW_CTRL_BIT1) != 0 {
                    _FALSE
                } else {
                    _TRUE
                };
            }
        }

        #[cfg(not(host_hal_com_wow_ctrl_test))]
        rtw_rust_hal_com_wow_ctrl_log_done(chk_type, res, 25u8.wrapping_sub(trycnt));
    }
    res
}
