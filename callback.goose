enum Error {
    GLYPH_LOAD_FAILED,
    UNKOWN_ERR,
}

fn print_line_file(line: i64 = src_line(), file: const u8[:] = src_file()) {
    print("line: ", line, " file: ", file);
}

fn E_CODE(err_code: Error, err_msg: u8[>..]) {
    match err_code {
        GLYPH_LOAD_FAILED => print("GLYPH_LOAD_FAILED: ", err_msg),
        UNKOWN_ERR => print("UNKOWN_ERR: ", err_msg),
        _ => {print("Non valid error")},
    }
}
