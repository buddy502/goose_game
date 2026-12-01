/*
    Create glyph for text inside window.
*/

fn load_font_from_file(font_path: const u16[>..]&) -> bool {
    var result = AddFontResourceExW(font_path[0], FR_PRIVATE, 0);
    return result > 0;
}
