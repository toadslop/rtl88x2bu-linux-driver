// SPDX-License-Identifier: GPL-2.0
//! HMAC-SHA256 — Rust port of `core/crypto/sha256.c` (W2-16b).
//!
//! Uses `sha256_vector` from `sha256_internal.rs` at link time (same ABI as C).

#![allow(
    dead_code,
    improper_ctypes,
    missing_docs,
    non_camel_case_types,
    non_snake_case,
    non_upper_case_globals,
    unreachable_pub
)]

#[cfg(not(host_crypto_test))]
use core::ffi::c_int;
#[cfg(host_crypto_test)]
use std::os::raw::c_int;

const SHA256_MAC_LEN: usize = 32;
const IPAD: u8 = 0x36;
const OPAD: u8 = 0x5c;

#[cfg(host_crypto_test)]
mod bindings {
    use std::os::raw::c_uchar;

    pub type u8 = c_uchar;

    extern "C" {
        pub fn sha256_vector(
            num_elem: usize,
            addr: *const *const u8,
            len: *const usize,
            mac: *mut u8,
        ) -> i32;
    }
}

#[cfg(not(host_crypto_test))]
mod bindings {
    use core::ffi::c_int;

    extern "C" {
        pub fn sha256_vector(
            num_elem: usize,
            addr: *const *const u8,
            len: *const usize,
            mac: *mut u8,
        ) -> c_int;
    }
}

use bindings::sha256_vector;

/// Typed HMAC-SHA256 over a slice vector (oracle: `hmac_sha256_vector`).
pub fn hmac_sha256_vector_typed(
    key: &[u8],
    parts: &[&[u8]],
    mac: &mut [u8; SHA256_MAC_LEN],
) -> Result<(), ()> {
    if parts.len() > 5 {
        return Err(());
    }

    let mut tk = [0u8; SHA256_MAC_LEN];
    let key = if key.len() > 64 {
        let key_len = key.len();
        let rc = unsafe { sha256_vector(1, &key.as_ptr(), &key_len, tk.as_mut_ptr()) };
        if rc < 0 {
            return Err(());
        }
        &tk[..SHA256_MAC_LEN]
    } else {
        key
    };

    let mut k_pad = [0u8; 64];
    k_pad[..key.len()].copy_from_slice(key);
    for b in k_pad.iter_mut() {
        *b ^= IPAD;
    }

    let inner_count = 1 + parts.len();
    let mut inner_addr: [*const u8; 6] = [core::ptr::null(); 6];
    let mut inner_len: [usize; 6] = [0; 6];
    inner_addr[0] = k_pad.as_ptr();
    inner_len[0] = 64;
    for (i, part) in parts.iter().enumerate() {
        inner_addr[i + 1] = part.as_ptr();
        inner_len[i + 1] = part.len();
    }
    let rc = unsafe {
        sha256_vector(
            inner_count,
            inner_addr.as_ptr(),
            inner_len.as_ptr(),
            mac.as_mut_ptr(),
        )
    };
    if rc < 0 {
        return Err(());
    }

    k_pad.fill(0);
    k_pad[..key.len()].copy_from_slice(key);
    for b in k_pad.iter_mut() {
        *b ^= OPAD;
    }

    let outer_addr = [k_pad.as_ptr(), mac.as_ptr()];
    let outer_len = [64usize, SHA256_MAC_LEN];
    let rc = unsafe { sha256_vector(2, outer_addr.as_ptr(), outer_len.as_ptr(), mac.as_mut_ptr()) };
    if rc < 0 {
        return Err(());
    }
    Ok(())
}

/// C ABI: `hmac_sha256_vector` from `core/crypto/sha256.c`.
#[no_mangle]
pub extern "C" fn hmac_sha256_vector(
    key: *const u8,
    key_len: usize,
    num_elem: usize,
    addr: *const *const u8,
    len: *const usize,
    mac: *mut u8,
) -> c_int {
    if num_elem > 5 {
        return -1;
    }
    if mac.is_null() {
        return -1;
    }
    if key_len > 0 && key.is_null() {
        return -1;
    }
    if num_elem > 0 && (addr.is_null() || len.is_null()) {
        return -1;
    }

    let key_slice = if key_len == 0 {
        &[][..]
    } else {
        unsafe { core::slice::from_raw_parts(key, key_len) }
    };

    let mut parts_storage: [&[u8]; 5] = [&[], &[], &[], &[], &[]];
    for i in 0..num_elem {
        let inlen = unsafe { *len.add(i) };
        let ptr = unsafe { *addr.add(i) };
        if inlen > 0 && ptr.is_null() {
            return -1;
        }
        parts_storage[i] = if inlen == 0 {
            &[]
        } else {
            unsafe { core::slice::from_raw_parts(ptr, inlen) }
        };
    }

    let mac_buf = unsafe { &mut *(mac as *mut [u8; SHA256_MAC_LEN]) };
    match hmac_sha256_vector_typed(key_slice, &parts_storage[..num_elem], mac_buf) {
        Ok(()) => 0,
        Err(()) => -1,
    }
}

/// Link-time probe for L1 (distinct from the exported crypto symbols).
#[no_mangle]
pub extern "C" fn rtw_rust_sha256_probe() -> c_int {
    SHA256_MAC_LEN as c_int
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::testvec;

    /// The frozen C-oracle vectors from the host L2 harness
    /// (tests/host/crypto/hmac_sha256_vectors.json) drive the typed API.
    #[test]
    fn l2_vectors() {
        let doc = testvec::parse(&testvec::load("hmac_sha256_vectors.json"));
        for v in doc.get("vectors").expect("vectors key").as_arr() {
            let name = v.get("name").expect("name").as_str();
            let key = testvec::hex(v.get("key").expect("key").as_str());
            let parts = v.hex_part("elements");
            let refs: Vec<&[u8]> = parts.iter().map(|p| p.as_slice()).collect();
            let expect_ret = v.get("expect_ret").expect("expect_ret").as_i64();
            let mut mac = [0u8; SHA256_MAC_LEN];
            let ret = hmac_sha256_vector_typed(&key, &refs, &mut mac);
            if expect_ret == 0 {
                assert!(ret.is_ok(), "vector {name}: expected success");
                assert_eq!(
                    testvec::unhex(&mac),
                    v.get("mac").expect("mac").as_str(),
                    "vector {name}"
                );
            } else {
                assert!(ret.is_err(), "vector {name}: expected failure");
            }
        }
    }

    #[test]
    fn extern_shim_guards() {
        let mut mac = [0u8; SHA256_MAC_LEN];
        let key = [0x0bu8; 20];
        let data = b"Hi There";
        let addr: [*const u8; 1] = [data.as_ptr()];
        let lens: [usize; 1] = [data.len()];

        assert_eq!(
            hmac_sha256_vector(
                key.as_ptr(),
                key.len(),
                1,
                addr.as_ptr(),
                lens.as_ptr(),
                mac.as_mut_ptr()
            ),
            0
        );
        assert_eq!(
            testvec::unhex(&mac),
            "b0344c61d8db38535ca8afceaf0bf12b881dc200c9833da726e9376c2e32cff7"
        );

        // Argument guards: >5 elements, null mac, null key, null addr/len.
        assert_eq!(
            hmac_sha256_vector(
                key.as_ptr(),
                key.len(),
                6,
                addr.as_ptr(),
                lens.as_ptr(),
                mac.as_mut_ptr()
            ),
            -1
        );
        assert_eq!(
            hmac_sha256_vector(
                key.as_ptr(),
                key.len(),
                1,
                addr.as_ptr(),
                lens.as_ptr(),
                core::ptr::null_mut()
            ),
            -1
        );
        assert_eq!(
            hmac_sha256_vector(
                core::ptr::null(),
                1,
                1,
                addr.as_ptr(),
                lens.as_ptr(),
                mac.as_mut_ptr()
            ),
            -1
        );
        assert_eq!(
            hmac_sha256_vector(
                key.as_ptr(),
                key.len(),
                1,
                core::ptr::null(),
                core::ptr::null(),
                mac.as_mut_ptr()
            ),
            -1
        );
        assert_eq!(rtw_rust_sha256_probe(), SHA256_MAC_LEN as c_int);
    }

    #[test]
    fn typed_edge_paths() {
        let mut mac = [0u8; SHA256_MAC_LEN];
        // Long keys (>64 bytes) take the hashed-key path.
        let key = [0xaau8; 100];
        assert!(hmac_sha256_vector_typed(&key, &[b"x"], &mut mac).is_ok());
        // More than 5 parts is rejected up front.
        let empty: Vec<u8> = Vec::new();
        let refs: Vec<&[u8]> = vec![&empty; 6];
        assert!(hmac_sha256_vector_typed(&key, &refs, &mut mac).is_err());
    }
}
