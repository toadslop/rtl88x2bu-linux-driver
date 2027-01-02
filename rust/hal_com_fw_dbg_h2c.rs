// SPDX-License-Identifier: GPL-2.0
// rtw_hal_set_fw_dbg_msg_pkt_rsvd_page_cmd — FW debug msg rsvd page H2C (W4-148).

use core::ffi::c_void;

type U8 = u8;
type U32 = u32;

const H2C_FW_DBG_MSG_PKT: U8 = 0xE1;
const H2C_FW_DBG_MSG_PKT_LEN: U32 = 2;

#[inline]
fn set_bits_to_le_1byte(byte: &mut U8, bit_offset: U8, bit_len: U8, value: U8) {
    let mask = if bit_len >= 8 {
        0xffu8
    } else {
        (1u8 << bit_len).wrapping_sub(1)
    };
    let cleared = *byte & !(mask.wrapping_shl(bit_offset as u32));
    *byte = cleared | ((value & mask).wrapping_shl(bit_offset as u32));
}

#[cfg(host_hal_com_fw_dbg_h2c_test)]
#[repr(C)]
pub struct RsvdPageLocHost {
    pub LocProbeRsp: U8,
    pub LocPsPoll: U8,
    pub LocNullData: U8,
    pub LocQosNull: U8,
    pub LocBTQosNull: U8,
    pub LocApOffloadBCN: U8,
    pub loc_fw_dbg_msg_pkt: U8,
}

extern "C" {
    fn rtw_hal_fill_h2c_cmd(
        adapter: *mut c_void,
        element_id: U8,
        cmd_len: U32,
        cmd_buf: *mut U8,
    ) -> i32;
    #[cfg(not(host_hal_com_fw_dbg_h2c_test))]
    fn rtw_rust_hal_com_fw_dbg_msg_pkt_loc(rsvdpageloc: *mut c_void) -> U8;
    #[cfg(not(host_hal_com_fw_dbg_h2c_test))]
    fn rtw_rust_hal_com_log_fw_dbg_msg_pkt_loc(loc: U8);
}

#[cfg(any(dbg_fw_debug_msg_pkt, host_hal_com_fw_dbg_h2c_test))]
#[no_mangle]
pub extern "C" fn rtw_hal_set_fw_dbg_msg_pkt_rsvd_page_cmd(
    padapter: *mut c_void,
    rsvdpageloc: *mut c_void,
) {
    let loc_byte = unsafe {
        #[cfg(host_hal_com_fw_dbg_h2c_test)]
        {
            (*(rsvdpageloc as *mut RsvdPageLocHost)).loc_fw_dbg_msg_pkt
        }
        #[cfg(not(host_hal_com_fw_dbg_h2c_test))]
        {
            rtw_rust_hal_com_fw_dbg_msg_pkt_loc(rsvdpageloc)
        }
    };

    #[cfg(not(host_hal_com_fw_dbg_h2c_test))]
    unsafe {
        rtw_rust_hal_com_log_fw_dbg_msg_pkt_loc(loc_byte);
    }

    let mut parm = [0u8; H2C_FW_DBG_MSG_PKT_LEN as usize];
    set_bits_to_le_1byte(&mut parm[0], 0, 1, 1);
    set_bits_to_le_1byte(&mut parm[1], 0, 8, loc_byte);

    unsafe {
        let _ = rtw_hal_fill_h2c_cmd(
            padapter,
            H2C_FW_DBG_MSG_PKT,
            H2C_FW_DBG_MSG_PKT_LEN,
            parm.as_mut_ptr(),
        );
    }
}
