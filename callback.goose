enum Error {
    GLYPH_LOAD_FAILED,
}

fn E_CODE(err_code: Error, err_msg: u8[>..]) {
    match err_code {
        GLYPH_LOAD_FAILED => format(err_msg),
    }
}
