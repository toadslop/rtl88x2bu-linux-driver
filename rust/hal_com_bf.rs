// SPDX-License-Identifier: GPL-2.0
// Beamforming RF chain count queries from hal_com_rest.c (W4-151).

use core::ffi::c_void;

type U8 = u8;

const RF_3T3R: U8 = 5;
const RF_4T4R: U8 = 7;

extern "C" {
    fn rtw_rust_hal_com_bf_registry_bfer(adapter: *mut c_void) -> U8;
    fn rtw_rust_hal_com_bf_registry_bfee(adapter: *mut c_void) -> U8;
    fn rtw_rust_hal_com_bf_hal_rf_type(adapter: *mut c_void) -> U8;
    fn rtw_rust_hal_com_bf_assoc_ap_vendor(adapter: *mut c_void) -> U8;
    fn rtw_rust_hal_com_bf_reg_override_hw(adapter: *mut c_void) -> U8;
    fn rtw_rust_hal_com_bf_is_8814ae(adapter: *mut c_void) -> U8;
    fn rtw_rust_hal_com_bf_is_8814ae_or_au(adapter: *mut c_void) -> U8;
}

#[inline]
fn reg_override_hw(adapter: *mut c_void) -> bool {
    // SAFETY: C shim reads adapter fields.
    unsafe { rtw_rust_hal_com_bf_reg_override_hw(adapter) != 0 }
}

#[cfg(any(config_beamforming, host_hal_com_bf_test))]
#[no_mangle]
pub extern "C" fn rtw_hal_query_txbfer_rf_num(adapter: *mut c_void) -> U8 {
    // SAFETY: C passes a valid `_adapter`; shims match hal_com_rest.c.
    unsafe {
        let reg = rtw_rust_hal_com_bf_registry_bfer(adapter);
        if reg != 0 && reg_override_hw(adapter) {
            return reg;
        }
        if rtw_rust_hal_com_bf_is_8814ae(adapter) != 0 {
            match rtw_rust_hal_com_bf_hal_rf_type(adapter) {
                RF_3T3R => return 2,
                RF_4T4R => return 3,
                _ => return 1,
            }
        }
        1
    }
}

#[cfg(any(config_beamforming, host_hal_com_bf_test))]
#[no_mangle]
pub extern "C" fn rtw_hal_query_txbfee_rf_num(adapter: *mut c_void) -> U8 {
    unsafe {
        let reg = rtw_rust_hal_com_bf_registry_bfee(adapter);
        if reg != 0 && reg_override_hw(adapter) {
            return reg;
        }
        if rtw_rust_hal_com_bf_is_8814ae_or_au(adapter) != 0 {
            // Matches C: vendor is read; both Broadcom and other peers return 2 today.
            let _ = rtw_rust_hal_com_bf_assoc_ap_vendor(adapter);
            return 2;
        }
        1
    }
}
