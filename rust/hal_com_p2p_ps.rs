// SPDX-License-Identifier: GPL-2.0
// P2P PS HALMAC offload under CONFIG_P2P_PS + RTW_HALMAC (W4-147).

use core::ffi::c_void;

type U8 = u8;
type U32 = u32;
type S32 = i32;

const P2P_PS_DISABLE: U8 = 0;
const P2P_PS_ENABLE: U8 = 1;
const P2P_PS_SCAN: U8 = 2;
const P2P_PS_SCAN_DONE: U8 = 3;
const P2P_ROLE_GO: U8 = 3;
const WIFI_ASOC_STATE: S32 = 0x00000001;
const P2P_PS_OFFLOAD_STORED_BYTES: usize = 2;
static P2P_PS_FN: &[u8] = b"rtw_set_p2p_ps_offload_cmd\0";

#[repr(C)]
pub struct HalP2pPsPara {
    pub bits0: U8,
    pub p2p_port_id: U8,
    pub p2p_group: U8,
    pub p2p_macid: U8,
    pub ctwindow_length: U8,
    pub rsvd3: U8,
    pub rsvd4: U8,
    pub rsvd5: U8,
    pub noa_duration_para: U32,
    pub noa_interval_para: U32,
    pub noa_start_time_para: U32,
    pub noa_count_para: U32,
}

fn bit_set(byte: &mut U8, bit: U8, on: bool) {
    let mask = 1u8 << bit;
    if on {
        *byte |= mask;
    } else {
        *byte &= !mask;
    }
}

extern "C" {
    fn rtw_rust_hal_com_p2p_ps_hal_byte(adapter: *mut c_void) -> *mut U8;
    fn rtw_rust_hal_com_p2p_ps_wd(adapter: *mut c_void) -> *mut c_void;
    fn rtw_rust_hal_com_p2p_ps_wd_ctwindow(wd: *mut c_void) -> U8;
    fn rtw_rust_hal_com_p2p_ps_wd_opp_ps(wd: *mut c_void) -> U8;
    fn rtw_rust_hal_com_p2p_ps_wd_noa_num(wd: *mut c_void) -> U8;
    fn rtw_rust_hal_com_p2p_ps_wd_role(wd: *mut c_void) -> U8;
    fn rtw_rust_hal_com_p2p_ps_wd_noa_duration(wd: *mut c_void, i: U8) -> U32;
    fn rtw_rust_hal_com_p2p_ps_wd_noa_interval(wd: *mut c_void, i: U8) -> U32;
    fn rtw_rust_hal_com_p2p_ps_wd_noa_start(wd: *mut c_void, i: U8) -> U32;
    fn rtw_rust_hal_com_p2p_ps_wd_noa_count(wd: *mut c_void, i: U8) -> U8;
    fn rtw_rust_hal_com_p2p_ps_sta_macid(psta: *mut c_void) -> U8;
    fn rtw_rust_hal_com_p2p_ps_lookup_sta(adapter: *mut c_void) -> *mut c_void;
    fn rtw_hal_get_port(adapter: *mut c_void) -> U8;
    fn rtw_rust_hal_com_adapter_to_dvobj(adapter: *mut c_void) -> *mut c_void;
    fn rtw_halmac_p2pps(dvobj: *mut c_void, pp2p_ps_para: *mut HalP2pPsPara) -> S32;
    fn rtw_mi_buddy_check_fwstate(adapter: *mut c_void, state: S32) -> S32;
    #[cfg(not(host_hal_com_p2p_ps_test))]
    fn rtw_rust_hal_com_log_p2p_ps_psta_null(func: *const u8);
    #[cfg(not(host_hal_com_p2p_ps_test))]
    fn rtw_rust_hal_com_log_p2p_ps_disable();
    #[cfg(not(host_hal_com_p2p_ps_test))]
    fn rtw_rust_hal_com_log_p2p_ps_enable();
    #[cfg(not(host_hal_com_p2p_ps_test))]
    fn rtw_rust_hal_com_log_p2p_ps_halmac_fail(func: *const u8);
}

#[cfg(all(config_p2p_ps, config_rtw_halmac, not(host_hal_com_p2p_ps_test)))]
#[no_mangle]
pub extern "C" fn rtw_set_p2p_ps_offload_cmd(adapter: *mut c_void, p2p_ps_state: U8) {
    p2p_ps_offload_inner(adapter, p2p_ps_state);
}

#[cfg(host_hal_com_p2p_ps_test)]
#[no_mangle]
pub extern "C" fn rtw_set_p2p_ps_offload_cmd(adapter: *mut c_void, p2p_ps_state: U8) {
    p2p_ps_offload_inner(adapter, p2p_ps_state);
}

fn p2p_ps_offload_inner(adapter: *mut c_void, p2p_ps_state: U8) {
    let mut p2p_ps_para: HalP2pPsPara = unsafe { core::mem::zeroed() };
    let hal_byte = unsafe { rtw_rust_hal_com_p2p_ps_hal_byte(adapter) };
    let wd = unsafe { rtw_rust_hal_com_p2p_ps_wd(adapter) };
    let hw_port = unsafe { rtw_hal_get_port(adapter) };

    if !hal_byte.is_null() {
        unsafe {
            core::ptr::copy_nonoverlapping(
                hal_byte,
                (&mut p2p_ps_para as *mut HalP2pPsPara).cast::<u8>(),
                P2P_PS_OFFLOAD_STORED_BYTES,
            );
        }
    }

    p2p_ps_para.p2p_port_id = hw_port;

    let psta = unsafe { rtw_rust_hal_com_p2p_ps_lookup_sta(adapter) };
    if !psta.is_null() {
        p2p_ps_para.p2p_macid = unsafe { rtw_rust_hal_com_p2p_ps_sta_macid(psta) };
    } else if p2p_ps_state != P2P_PS_DISABLE {
        #[cfg(not(host_hal_com_p2p_ps_test))]
        unsafe {
            rtw_rust_hal_com_log_p2p_ps_psta_null(P2P_PS_FN.as_ptr());
        }
        return;
    }

    match p2p_ps_state {
        P2P_PS_DISABLE => {
            #[cfg(not(host_hal_com_p2p_ps_test))]
            unsafe {
                rtw_rust_hal_com_log_p2p_ps_disable();
            }
            p2p_ps_para = unsafe { core::mem::zeroed() };
        }
        P2P_PS_ENABLE => {
            #[cfg(not(host_hal_com_p2p_ps_test))]
            unsafe {
                rtw_rust_hal_com_log_p2p_ps_enable();
            }
            let ct = unsafe { rtw_rust_hal_com_p2p_ps_wd_ctwindow(wd) };
            if ct > 0 {
                bit_set(&mut p2p_ps_para.bits0, 2, true);
                p2p_ps_para.ctwindow_length = ct;
            }
            let opp = unsafe { rtw_rust_hal_com_p2p_ps_wd_opp_ps(wd) };
            let noa_num = unsafe { rtw_rust_hal_com_p2p_ps_wd_noa_num(wd) };
            if opp == 1 || noa_num > 0 {
                bit_set(&mut p2p_ps_para.bits0, 0, true);
                if unsafe { rtw_rust_hal_com_p2p_ps_wd_role(wd) } == P2P_ROLE_GO {
                    bit_set(&mut p2p_ps_para.bits0, 1, true);
                    bit_set(&mut p2p_ps_para.bits0, 5, false);
                } else {
                    bit_set(&mut p2p_ps_para.bits0, 1, false);
                }
                bit_set(&mut p2p_ps_para.bits0, 6, false);
            }
            let mut i: U8 = 0;
            while i < noa_num {
                bit_set(&mut p2p_ps_para.bits0, 4, (i & 1) != 0);
                bit_set(&mut p2p_ps_para.bits0, 3, true);
                bit_set(&mut p2p_ps_para.bits0, 7, false);
                #[cfg(any(
                    config_p2p_ps_noa_use_macid_sleep,
                    host_hal_com_p2p_ps_noa_macid_sleep
                ))]
                {
                    #[cfg(any(config_concurrent_mode, host_hal_com_p2p_ps_concurrent))]
                    {
                        if unsafe {
                            rtw_mi_buddy_check_fwstate(adapter, WIFI_ASOC_STATE)
                        } != 0
                        {
                            bit_set(&mut p2p_ps_para.bits0, 7, true);
                        }
                    }
                    #[cfg(not(any(
                        config_concurrent_mode,
                        host_hal_com_p2p_ps_concurrent
                    )))]
                    {
                        bit_set(&mut p2p_ps_para.bits0, 7, true);
                    }
                }
                p2p_ps_para.noa_duration_para =
                    unsafe { rtw_rust_hal_com_p2p_ps_wd_noa_duration(wd, i) };
                p2p_ps_para.noa_interval_para =
                    unsafe { rtw_rust_hal_com_p2p_ps_wd_noa_interval(wd, i) };
                p2p_ps_para.noa_start_time_para =
                    unsafe { rtw_rust_hal_com_p2p_ps_wd_noa_start(wd, i) };
                p2p_ps_para.noa_count_para =
                    unsafe { rtw_rust_hal_com_p2p_ps_wd_noa_count(wd, i) } as U32;
                let dvobj = unsafe { rtw_rust_hal_com_adapter_to_dvobj(adapter) };
                let status = unsafe { rtw_halmac_p2pps(dvobj, &mut p2p_ps_para) };
                if status == -1 {
                    #[cfg(not(host_hal_com_p2p_ps_test))]
                    unsafe {
                        rtw_rust_hal_com_log_p2p_ps_halmac_fail(P2P_PS_FN.as_ptr());
                    }
                }
                i = i.wrapping_add(1);
            }
        }
        P2P_PS_SCAN | P2P_PS_SCAN_DONE => return,
        _ => {}
    }

    if p2p_ps_state != P2P_PS_ENABLE || !para_noa_en(&p2p_ps_para) {
        let dvobj = unsafe { rtw_rust_hal_com_adapter_to_dvobj(adapter) };
        let status = unsafe { rtw_halmac_p2pps(dvobj, &mut p2p_ps_para) };
        if status == -1 {
            #[cfg(not(host_hal_com_p2p_ps_test))]
            unsafe {
                rtw_rust_hal_com_log_p2p_ps_halmac_fail(P2P_PS_FN.as_ptr());
            }
        }
    }

    if !hal_byte.is_null() {
        unsafe {
            core::ptr::copy_nonoverlapping(
                (&p2p_ps_para as *const HalP2pPsPara).cast::<u8>(),
                hal_byte,
                P2P_PS_OFFLOAD_STORED_BYTES,
            );
        }
    }
}

fn para_noa_en(p: &HalP2pPsPara) -> bool {
    (p.bits0 & (1 << 3)) != 0
}