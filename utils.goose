extern "gdi32" {
    fn AddFontResourceExW(name: const u16&, fl: u32, res: u64) -> i32;
}

extern "kernel32" {
    fn MultiByteToWideChar(
            CodePage: u32,
            dwFlags: u32,
            lpMultiByteStr: u8&,
            cbMultiByte: i32,
            lpWideCharStr: u16&,
            cchWideChar: i32
            ) -> i32;
}

/*****************************************
        WINDOWS CODE PAGE IDENTIFIERS   
******************************************/
const CP_UTF8: u16 = 65001;
const FR_PRIVATE = 16;

fn to_utf16(s: u8[>..]&) -> u16[>..] {
    var result: u16[>..] = [];

    var idx: i64 = 0;

    while idx < s.len {
        var cp, bytes_read = utf8_decode(s, idx);
        var high, low, units = utf16_encode(cp);

        result.push(high);

        if units == 2 {
            result.push(low);
        }

        idx += bytes_read;
    }

    return result;
}

// Encode to utf16 for windows api font. Helper function for to_utf16().
fn utf16_encode(cp: i64) -> u16, u16, i64 {
    if cp <= 0xFFFF {
        // Surrogate code points are invalid Unicode scalars
        if cp >= 0xD800 && cp <= 0xDFFF {
            return 0xFFFD, 0, 1
        }

        return cp as u16, 0, 1
    }

    if cp > 0x10FFFF { return 0xFFFD, 0, 1 }

    // surrogate pair
    var n = cp - 0x10000;
    var high = 0xD800 | (n >> 10);
    var low = 0xDC00 | (n & 0x3FF);

    return high as u16, low as u16, 2
}

// Decode utf8 for utf16 conversion, helper function.
fn utf8_decode(s: u8[>..]&, idx: i64) -> i64, i64 {
    var b = s[idx];

    if b < 0x80 { return b, 1 }
    if b < 0xE0 { return (((b & 0x1F) << 6) | (s[idx+1] & 0x3F)), 2 }
    if b < 0xF0 { return (
            ((b & 0x0F) << 12) | ((s[idx+1] & 0x3F) << 6) |
            (s[idx+2] & 0x3F)), 3
    }

    return (
            ((b & 0x07) << 18) | ((s[idx+1] & 0x3F) << 12) | ((s[idx+2] & 0x3F) << 6) |
            (s[idx+3] & 0x3F)), 4
}
