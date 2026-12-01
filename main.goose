import window;
import utils;

fn main() {
    //let font_path: u16[>..] = "/usr/share/fonts/truetype/ubuntu/UbuntuMono-B.ttf";
    //let font_directory: u8[>..] = "/mnt/c/Windows/Fonts/segoeui.ttf\0";

    let font_directory: u8[>..] = "C:\\Windows\\Fonts\\segoeui.ttf";
    let font_path: u16[>..] = font_directory.to_utf16();
    // !!! IMPORTANT: For some unknown reason, font_path prints a character before C 
    // e.g. ":C:\\" like what??? but it works fine because font_path[0] == 'C' ???
    if (!load_font_from_file(font_path)) {
        print("src_line: ", src_line());
        E_CODE(Error.GLYPH_LOAD_FAILED, "Failed to load font");
        return -1;
    }

    let hwnd = create_window("Sample Window Class", "Goose Window", SW_SHOW);
    if hwnd == 0 { return -1 ; }
    run_window(hwnd);

    return 0;
}
