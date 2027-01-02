// SPDX-License-Identifier: GPL-2.0
// PS reserved-page join report under CONFIG_FW_MULTI_PORT_SUPPORT (W4-146).

use core::ffi::c_void;

type U8 = u8;
type U16 = u16;
type S32 = i32;

const RT_MEDIA_CONNECT: U16 = 1;
const _SUCCESS: S32 = 1;

extern "C" {
    fn rtw_rust_hal_com_adapter_iface_id(adapter: *mut c_void) -> U8;
    fn rtw_rust_hal_com_pwrctl_fw_psmode_iface_id(adapter: *mut c_void) -> U8;
    fn rtw_rust_hal_com_ps_rsvd_joinbss_report(adapter: *mut c_void, media_status: U16);
}

#[cfg(config_fw_multi_port_support)]
#[no_mangle]
pub extern "C" fn rtw_set_ps_rsvd_page(adapter: *mut c_void) -> S32 {
    let ret = _SUCCESS;
    let iface_id = unsafe { rtw_rust_hal_com_adapter_iface_id(adapter) };
    let fw_ps_id = unsafe { rtw_rust_hal_com_pwrctl_fw_psmode_iface_id(adapter) };

    if iface_id == fw_ps_id {
        return ret;
    }

    let media_status_rpt = RT_MEDIA_CONNECT;
    unsafe { rtw_rust_hal_com_ps_rsvd_joinbss_report(adapter, media_status_rpt) };
    ret
}
