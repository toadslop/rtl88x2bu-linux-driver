// SPDX-License-Identifier: GPL-2.0
//! GCMP (GCM with GMAC Protocol) — Rust port of `core/crypto/gcmp.c` (W2-02e).
//!
//! Shared logic in `gcmp_support.rs`; this crate root exports the C ABI shims.
//!
//! Domain types come from the shared `rtw-core` workspace crate
//! (`rust/crates/core`), linked once into `88x2bu.ko`.
//!
//! The `extern "C"` shims are intentionally stricter than C on invalid `tk_len`:
//! `AesKey::try_from_slice` accepts only 16/24/32-byte keys and returns `NULL`
//! otherwise, whereas C passes `tk_len` straight through to `aes_gcm_*`.

#![allow(
    dead_code,
    improper_ctypes,
    missing_docs,
    non_camel_case_types,
    non_snake_case,
    non_upper_case_globals,
    unreachable_pub
)]

// Shared domain types come from the rtw-core workspace crate (rust/crates/core),
// linked once into 88x2bu.ko; see rustflags-y --extern rtw_core in the Makefile.
use rtw_core as types;

#[path = "gcmp_support.rs"]
mod support;

use support::bindings::{aes_gcm_ad, aes_gcm_ae, rtw_registrypriv_amsdu_mode, Adapter};
use support::{gcmp_aad_nonce, os_malloc, rtw_mfree, Ieee80211Hdr, AES_BLOCK_SIZE};
use types::AesKey;

fn gcmp_decrypt_inner(
    amsdu_mode: u8,
    tk: AesKey,
    hdr: &Ieee80211Hdr,
    data: &[u8],
    decrypted_len: &mut usize,
) -> *mut u8 {
    if data.len() < 8 + 16 {
        return core::ptr::null_mut();
    }

    let alloc_len = data.len() + AES_BLOCK_SIZE as usize;
    let plain = os_malloc(alloc_len);
    if plain.is_null() {
        return core::ptr::null_mut();
    }

    let mlen = data.len() - 8 - 16;
    let m = &data[8..8 + mlen];
    let tag = &data[8 + mlen..];

    let mut aad = [0u8; 30];
    let mut nonce: [u8; 12] = Default::default();
    let aad_len = gcmp_aad_nonce(amsdu_mode, hdr, data, &mut aad, &mut nonce);

    let key = tk.as_bytes();
    let rc = unsafe {
        aes_gcm_ad(
            key.as_ptr(),
            key.len(),
            nonce.as_ptr(),
            nonce.len(),
            m.as_ptr(),
            mlen,
            aad.as_ptr(),
            aad_len,
            tag.as_ptr(),
            plain as *mut u8,
        )
    };
    if rc < 0 {
        rtw_mfree(plain, alloc_len);
        return core::ptr::null_mut();
    }

    *decrypted_len = mlen;
    plain as *mut u8
}

fn gcmp_encrypt_inner(
    amsdu_mode: u8,
    tk: AesKey,
    frame: &[u8],
    hdrlen: usize,
    pn: Option<&[u8; 6]>,
    keyid: i32,
    encrypted_len: &mut usize,
) -> *mut u8 {
    if frame.len() < hdrlen || hdrlen < 24 {
        return core::ptr::null_mut();
    }
    let plen = frame.len() - hdrlen;
    let alloc_len = hdrlen + 8 + plen + 16 + AES_BLOCK_SIZE as usize;
    let crypt = os_malloc(alloc_len);
    if crypt.is_null() {
        return core::ptr::null_mut();
    }

    let (hdr_ptr, pos, pdata) = if let Some(pn_bytes) = pn {
        unsafe {
            core::ptr::copy_nonoverlapping(frame.as_ptr(), crypt as *mut u8, hdrlen);
        }
        let mut pos = hdrlen;
        unsafe {
            let c = crypt as *mut u8;
            *c.add(pos) = pn_bytes[5];
            pos += 1;
            *c.add(pos) = pn_bytes[4];
            pos += 1;
            *c.add(pos) = 0x00;
            pos += 1;
            *c.add(pos) = 0x20 | ((keyid as u8) << 6);
            pos += 1;
            *c.add(pos) = pn_bytes[3];
            pos += 1;
            *c.add(pos) = pn_bytes[2];
            pos += 1;
            *c.add(pos) = pn_bytes[1];
            pos += 1;
            *c.add(pos) = pn_bytes[0];
            pos += 1;
        }
        (crypt as *mut Ieee80211Hdr, pos, unsafe {
            frame.as_ptr().add(hdrlen)
        })
    } else {
        unsafe {
            core::ptr::copy_nonoverlapping(frame.as_ptr(), crypt as *mut u8, hdrlen + 8);
        }
        (crypt as *mut Ieee80211Hdr, hdrlen + 8, unsafe {
            frame.as_ptr().add(hdrlen + 8)
        })
    };

    let mut aad = [0u8; 30];
    let mut nonce: [u8; 12] = Default::default();
    let data_for_nonce =
        unsafe { core::slice::from_raw_parts((crypt as *const u8).add(hdrlen), 8) };
    let aad_len =
        unsafe { gcmp_aad_nonce(amsdu_mode, &*hdr_ptr, data_for_nonce, &mut aad, &mut nonce) };

    let key = tk.as_bytes();
    let rc = unsafe {
        aes_gcm_ae(
            key.as_ptr(),
            key.len(),
            nonce.as_ptr(),
            nonce.len(),
            pdata,
            plen,
            aad.as_ptr(),
            aad_len,
            (crypt as *mut u8).add(pos),
            (crypt as *mut u8).add(pos + plen),
        )
    };
    if rc < 0 {
        rtw_mfree(crypt, alloc_len);
        return core::ptr::null_mut();
    }

    *encrypted_len = hdrlen + 8 + plen + 16;
    crypt as *mut u8
}

/// C ABI: `gcmp_decrypt` from `core/crypto/gcmp.c`.
#[no_mangle]
pub extern "C" fn gcmp_decrypt(
    padapter: *const Adapter,
    tk: *const u8,
    tk_len: usize,
    hdr: *const Ieee80211Hdr,
    data: *const u8,
    data_len: usize,
    decrypted_len: *mut usize,
) -> *mut u8 {
    if tk.is_null() || hdr.is_null() || data.is_null() || decrypted_len.is_null() {
        return core::ptr::null_mut();
    }

    let aes_key = match AesKey::try_from_slice(unsafe { core::slice::from_raw_parts(tk, tk_len) }) {
        Ok(k) => k,
        Err(_) => return core::ptr::null_mut(),
    };

    let data_slice = unsafe { core::slice::from_raw_parts(data, data_len) };
    let hdr_ref = unsafe { &*hdr };
    let amsdu_mode = unsafe { rtw_registrypriv_amsdu_mode(padapter) };

    gcmp_decrypt_inner(amsdu_mode, aes_key, hdr_ref, data_slice, unsafe {
        &mut *decrypted_len
    })
}

/// C ABI: `gcmp_encrypt` from `core/crypto/gcmp.c`.
#[no_mangle]
pub extern "C" fn gcmp_encrypt(
    padapter: *const Adapter,
    tk: *const u8,
    tk_len: usize,
    frame: *const u8,
    len: usize,
    hdrlen: usize,
    qos: *const u8,
    pn: *const u8,
    keyid: i32,
    encrypted_len: *mut usize,
) -> *mut u8 {
    let _ = qos;
    if tk.is_null() || frame.is_null() || encrypted_len.is_null() {
        return core::ptr::null_mut();
    }

    let aes_key = match AesKey::try_from_slice(unsafe { core::slice::from_raw_parts(tk, tk_len) }) {
        Ok(k) => k,
        Err(_) => return core::ptr::null_mut(),
    };

    let frame_slice = unsafe { core::slice::from_raw_parts(frame, len) };
    let amsdu_mode = unsafe { rtw_registrypriv_amsdu_mode(padapter) };
    let pn_opt = if pn.is_null() {
        None
    } else {
        Some(unsafe { &*(pn as *const [u8; 6]) })
    };

    gcmp_encrypt_inner(
        amsdu_mode,
        aes_key,
        frame_slice,
        hdrlen,
        pn_opt,
        keyid,
        unsafe { &mut *encrypted_len },
    )
}

/// Link-time probe for L1 (distinct from the exported crypto symbols).
#[no_mangle]
pub extern "C" fn rtw_rust_gcmp_probe() -> core::ffi::c_int {
    AES_BLOCK_SIZE as core::ffi::c_int
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::testvec;

    /// The frozen C-oracle vectors from the host L2 harness
    /// (tests/host/crypto/gcmp_vectors.json) drive the C ABI shims; the
    /// registry AMSDU mode travels through the testvec atomic shim.
    #[test]
    fn l2_vectors() {
        let doc = testvec::parse(&testvec::load("gcmp_vectors.json"));
        for v in doc.get("vectors").expect("vectors key").as_arr() {
            let name = v.get("name").expect("name").as_str();
            testvec::set_amsdu_mode(v.get("amsdu_mode").map(|m| m.as_i64() as u8).unwrap_or(0));
            let key = testvec::hex(v.get("key").expect("key").as_str());
            let expect_ret = v.get("expect_ret").expect("expect_ret").as_i64();
            let adapter: *const Adapter = core::ptr::null();
            let mut out_len: usize = 0;
            let out = match v.get("fn").expect("fn").as_str() {
                "gcmp_encrypt" => {
                    let frame = testvec::hex(v.get("frame").expect("frame").as_str());
                    let hdrlen = v.get("hdrlen").expect("hdrlen").as_i64() as usize;
                    let pn_hex = v.get("pn").map(|p| testvec::hex(p.as_str()));
                    let pn_ptr = pn_hex
                        .as_ref()
                        .map(|h| h.as_ptr())
                        .unwrap_or(core::ptr::null());
                    let frame_len = if v.get("null_pn").is_some() {
                        frame.len() - 8
                    } else {
                        frame.len()
                    };
                    gcmp_encrypt(
                        adapter,
                        key.as_ptr(),
                        key.len(),
                        frame.as_ptr(),
                        frame_len,
                        hdrlen,
                        core::ptr::null(),
                        pn_ptr,
                        v.get("keyid").map(|k| k.as_i64() as i32).unwrap_or(0),
                        &mut out_len,
                    )
                }
                "gcmp_decrypt" => {
                    let hdr = testvec::hex(v.get("hdr").expect("hdr").as_str());
                    let data = testvec::hex(v.get("data").expect("data").as_str());
                    gcmp_decrypt(
                        adapter,
                        key.as_ptr(),
                        key.len(),
                        hdr.as_ptr() as *const Ieee80211Hdr,
                        data.as_ptr(),
                        data.len(),
                        &mut out_len,
                    )
                }
                other => panic!("unknown vector fn {other}"),
            };
            assert_eq!(!out.is_null() as i64, expect_ret, "vector {name}");
            if out.is_null() {
                continue;
            }
            let expect_field = v
                .get("ciphertext")
                .or_else(|| v.get("plaintext"))
                .expect("expected output");
            let out_slice = unsafe { core::slice::from_raw_parts(out, out_len) };
            assert_eq!(
                testvec::unhex(out_slice),
                expect_field.as_str(),
                "vector {name}"
            );
            rtw_mfree(out as *mut core::ffi::c_void, out_len + 16);
        }
    }

    #[test]
    fn shim_guards() {
        testvec::set_amsdu_mode(0);
        let frame = [0u8; 40];
        let mut out_len: usize = 0;
        let adapter: *const Adapter = core::ptr::null();

        // Null-pointer and bad-key-length guards return NULL.
        assert!(gcmp_encrypt(
            adapter,
            core::ptr::null(),
            16,
            frame.as_ptr(),
            frame.len(),
            24,
            core::ptr::null(),
            core::ptr::null(),
            0,
            &mut out_len
        )
        .is_null());
        assert_eq!(rtw_rust_gcmp_probe(), AES_BLOCK_SIZE as i32);
    }
}
