/*
    Create glyph for text inside window.
*/

extern "gdi32" {
    fn AddFontResourceExW(name: u8[>..]&, fl: u32, res: u64) -> i32;
}

const FR_PRIVATE = 16;

fn load_font_from_file(font_path: u8[>..]&) -> bool {
    var nFonts: i32 = AddFontResourceExW(font_path, FR_PRIVATE, 0);
    if (nFonts == 0) {
        return false;
    }

    return true;
}
