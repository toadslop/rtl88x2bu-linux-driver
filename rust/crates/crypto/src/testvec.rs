// SPDX-License-Identifier: GPL-2.0
//! Test-only helpers driving the frozen `tests/host/crypto/*_vectors.json`
//! fixtures from cargo tests: a minimal JSON reader, no deps.

use std::fs;

/// Read a vector file from `tests/host/crypto/` at the repo root.
pub(crate) fn load(name: &str) -> String {
    let path = format!(
        "{}/../../../tests/host/crypto/{name}",
        env!("CARGO_MANIFEST_DIR")
    );
    fs::read_to_string(&path).unwrap_or_else(|e| panic!("testvec: cannot read {path}: {e}"))
}

pub(crate) fn hex(s: &str) -> Vec<u8> {
    (0..s.len())
        .step_by(2)
        .map(|i| u8::from_str_radix(&s[i..i + 2], 16).expect("testvec: bad hex"))
        .collect()
}

/// Encode bytes as lowercase hex for comparing against vector expectations.
pub(crate) fn unhex(bytes: &[u8]) -> String {
    use core::fmt::Write as _;
    bytes.iter().fold(String::new(), |mut s, b| {
        let _ = write!(s, "{b:02x}");
        s
    })
}

// Link shims: the host L2 harness resolves the moved units' allocator externs
// from C shims; cargo test binaries link these minimal in-crate definitions.
// Allocation deliberately leaks and free is a no-op: callers free with a size
// that may differ from the allocation size, and test processes are short-lived.
#[no_mangle]
extern "C" fn os_malloc(sz: usize) -> *mut core::ffi::c_void {
    if sz == 0 {
        return core::ptr::null_mut();
    }
    let mut v = vec![0u8; sz];
    let p = v.as_mut_ptr();
    core::mem::forget(v);
    p as *mut core::ffi::c_void
}

#[no_mangle]
extern "C" fn rtw_mfree(_ptr: *mut core::ffi::c_void, _sz: usize) {}

// The GCMP units read the registry AMSDU mode through an extern the host L2
// harness resolves from a C shim; cargo tests set the mode on this atomic.
static AMSDU_MODE: std::sync::atomic::AtomicU8 = std::sync::atomic::AtomicU8::new(0);

pub(crate) fn set_amsdu_mode(mode: u8) {
    AMSDU_MODE.store(mode, std::sync::atomic::Ordering::Relaxed);
}

#[no_mangle]
extern "C" fn rtw_registrypriv_amsdu_mode(_padapter: *const core::ffi::c_void) -> u8 {
    AMSDU_MODE.load(std::sync::atomic::Ordering::Relaxed)
}

// Kernel debug externs (aes_gcm): the host L2 harness links C shims; the
// wpa_printf no-op keeps the same symbol and ignores the C varargs.
#[no_mangle]
extern "C" fn wpa_printf(_level: i32, _fmt: *const u8) {}

#[no_mangle]
extern "C" fn wpa_hexdump_key(_l: i32, _t: *const u8, _b: *const u8, _len: usize) {}

#[no_mangle]
extern "C" fn os_memcmp_const(a: *const u8, b: *const u8, n: usize) -> i32 {
    let mut diff = 0u8;
    unsafe {
        for i in 0..n {
            diff |= *a.add(i) ^ *b.add(i);
        }
    }
    (diff != 0) as i32
}

#[derive(Debug)]
pub(crate) enum Value {
    Bool(bool),
    Num(i64),
    Str(String),
    Arr(Vec<Value>),
    Obj(Vec<(String, Value)>),
}

impl Value {
    pub(crate) fn get(&self, key: &str) -> Option<&Value> {
        match self {
            Value::Obj(pairs) => pairs.iter().find(|(k, _)| k == key).map(|(_, v)| v),
            _ => None,
        }
    }

    pub(crate) fn as_str(&self) -> &str {
        match self {
            Value::Str(s) => s,
            other => panic!("testvec: expected string, got {other:?}"),
        }
    }

    pub(crate) fn as_i64(&self) -> i64 {
        match self {
            Value::Num(n) => *n,
            other => panic!("testvec: expected number, got {other:?}"),
        }
    }

    pub(crate) fn as_arr(&self) -> &[Value] {
        match self {
            Value::Arr(items) => items,
            other => panic!("testvec: expected array, got {other:?}"),
        }
    }

    /// Hex string or array-of-hex-strings under `key`, decoded; an absent
    /// key yields an empty vec (the vector files use both spellings).
    pub(crate) fn hex_part(&self, key: &str) -> Vec<Vec<u8>> {
        match self.get(key) {
            None => Vec::new(),
            Some(Value::Str(s)) => vec![hex(s)],
            Some(Value::Arr(items)) => items.iter().map(|e| hex(e.as_str())).collect(),
            Some(other) => panic!("testvec: expected string or array, got {other:?}"),
        }
    }
}

struct Parser<'a> {
    bytes: &'a [u8],
    pos: usize,
}

/// Parse a vector file; panics on malformed input (the files are frozen
/// fixtures, so a panic beats a Result here).
pub(crate) fn parse(s: &str) -> Value {
    let mut p = Parser {
        bytes: s.as_bytes(),
        pos: 0,
    };
    let v = p.value();
    p.skip_ws();
    assert!(p.pos >= p.bytes.len(), "testvec: trailing JSON input");
    v
}

impl Parser<'_> {
    fn skip_ws(&mut self) {
        while self.pos < self.bytes.len() && self.bytes[self.pos].is_ascii_whitespace() {
            self.pos += 1;
        }
    }

    fn peek(&self) -> u8 {
        *self
            .bytes
            .get(self.pos)
            .unwrap_or_else(|| panic!("testvec: unexpected end of JSON"))
    }

    fn expect(&mut self, c: u8) {
        assert_eq!(self.peek(), c, "testvec: expected '{}'", c as char);
        self.pos += 1;
    }

    fn value(&mut self) -> Value {
        self.skip_ws();
        match self.peek() {
            b'{' => self.object(),
            b'[' => self.array(),
            b'"' => Value::Str(self.string()),
            b't' => self.literal("true", Value::Bool(true)),
            b'f' => self.literal("false", Value::Bool(false)),
            _ => self.number(),
        }
    }

    fn object(&mut self) -> Value {
        self.expect(b'{');
        let mut pairs = Vec::new();
        self.skip_ws();
        if self.peek() == b'}' {
            self.pos += 1;
            return Value::Obj(pairs);
        }
        loop {
            self.skip_ws();
            let key = self.string();
            self.skip_ws();
            self.expect(b':');
            let val = self.value();
            pairs.push((key, val));
            self.skip_ws();
            match self.peek() {
                b',' => self.pos += 1,
                b'}' => {
                    self.pos += 1;
                    return Value::Obj(pairs);
                }
                c => panic!("testvec: expected ',' or '}}', got '{}'", c as char),
            }
        }
    }

    fn array(&mut self) -> Value {
        self.expect(b'[');
        let mut items = Vec::new();
        self.skip_ws();
        if self.peek() == b']' {
            self.pos += 1;
            return Value::Arr(items);
        }
        loop {
            items.push(self.value());
            self.skip_ws();
            match self.peek() {
                b',' => self.pos += 1,
                b']' => {
                    self.pos += 1;
                    return Value::Arr(items);
                }
                c => panic!("testvec: expected ',' or ']', got '{}'", c as char),
            }
        }
    }

    fn string(&mut self) -> String {
        self.expect(b'"');
        let start = self.pos;
        while self.peek() != b'"' {
            self.pos += 1;
        }
        let s = core::str::from_utf8(&self.bytes[start..self.pos])
            .expect("testvec: non-UTF8 string")
            .to_owned();
        self.pos += 1;
        s
    }

    fn literal(&mut self, word: &str, value: Value) -> Value {
        assert!(self.bytes[self.pos..].starts_with(word.as_bytes()));
        self.pos += word.len();
        value
    }

    fn number(&mut self) -> Value {
        let start = self.pos;
        while self.pos < self.bytes.len()
            && (self.bytes[self.pos].is_ascii_digit() || matches!(self.bytes[self.pos], b'-'))
        {
            self.pos += 1;
        }
        let s = core::str::from_utf8(&self.bytes[start..self.pos]).expect("testvec: bad number");
        Value::Num(s.parse().expect("testvec: bad number"))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn loads_vectors() {
        let doc = parse(&load("sha256_internal_vectors.json"));
        let vectors = doc.get("vectors").expect("vectors key").as_arr();
        assert!(!vectors.is_empty());
        // Fixtures for later stack PRs carry booleans; parse them here too.
        let bool_files = [
            "gcmp_vectors.json",
            "aes_gcm_vectors.json",
            "aes_omac1_vectors.json",
            "ccmp_vectors.json",
        ];
        for name in bool_files {
            let doc = parse(&load(name));
            let vectors = doc.get("vectors").unwrap().as_arr();
            assert!(!vectors.is_empty());
        }
    }
}
