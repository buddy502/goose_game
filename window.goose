/*
    Refer to -> /usr/x86_64-w64-mingw32/include/
    for any Windows API functions, structs, or enums.

    All functions from C are used as extern. The operating system's loader finds the file
    by checking linux operating system, usually /lib or /usr/lib
    My function locations -> /usr/x86_64-w64-mingw32/include 

    Build: /usr/bin/x86_64-w64-mingw32-gcc is required to build with make
*/

import glyph;
import callback;

// Win32 structs: Goose packs fields, so `pad` is written wherever C would pad (64-bit Windows)
struct WndClass {
    style: u32, pad 4,
    wnd_proc: u64,
    cls_extra: i32, wnd_extra: i32,
    instance: u64, icon: u64, cursor: u64, background: u64, menu_name: u64,
    class_name: u64
}

struct Msg {
    hwnd: u64,
    wparam: u64, lparam: i64,
    time: u32, pt_x: i32,
    message: u32,
    pt_y: i32,
}

extern "kernel32" {
    // Same C function, two shapes: null (0) means "this exe", a string means "that module"
    fn GetSelfModule(name: u64) -> u64 = "GetModuleHandleA";
    fn GetModule(name: const u8&) -> u64 = "GetModuleHandleA";

    fn GetProcAddress(module: u64, name: const u8&) -> u64;
    fn GetProcessHeap() -> u64;
    fn HeapAlloc(heap: u64, flags: u32, bytes: u64) -> u64;
    fn HeapFree(heap: u64, flags: u32, p: u64) -> i32;
    fn RtlMoveMemory(dst: u64, src: const u8&, n: u64);
}

extern "user32" {
    fn RegisterClassA(wc: const WndClass&) -> u16;
    fn CreateWindowExA(ex_style: u32, class_name: const u8&, title: const u8&, style: u32,
                       x: i32, y: i32, w: i32, h: i32,
                       parent: u64, menu: u64, instance: u64, param: u64) -> u64;
    fn ShowWindow(hwnd: u64, cmd: i32) -> i32;
    fn IsWindow(hwnd: u64) -> i32;
    fn GetMessageA(msg: Msg&, hwnd: u64, min: u32, max: u32) -> i32;
    fn TranslateMessage(msg: const Msg&) -> i32;
    fn DispatchMessageA(msg: const Msg&) -> i64;
}

const WS_OVERLAPPEDWINDOW: u32 = 0x00CF0000;
const CW_USEDEFAULT: i32 = -2147483648;
const SW_SHOW: i32 = 5;

// Returns the window handle, or 0 on failure. Safe to call repeatedly.
fn create_window(class_name: const u8[:], title: const u8[:], show: i32) -> u64 {
    let cname = str(class_name, "\0");
    let wtitle = str(title, "\0");

    // A callback can't be written in Goose, so borrow the system's own default window procedure
    let proc = GetProcAddress(GetModule("user32.dll\0"[0]), "DefWindowProcA\0"[0]);

    // A struct can't hold a Goose reference, so the class name is copied to native memory.
    // Windows copies the name into its own table when registering, so it is freed right after.
    let heap = GetProcessHeap();
    let native_name = HeapAlloc(heap, 0, cname.len as u64);
    RtlMoveMemory(native_name, cname[0], cname.len as u64);

    let wc = WndClass {
        style: 0, wnd_proc: proc, cls_extra: 0, wnd_extra: 0,
        instance: GetSelfModule(0), icon: 0, cursor: 0, background: 0, menu_name: 0,
        class_name: native_name
    };
    // Result ignored on purpose: re-registering an existing class fails harmlessly on later calls
    RegisterClassA(wc);
    HeapFree(heap, 0, native_name);

    let hwnd = CreateWindowExA(0, cname[0], wtitle[0], WS_OVERLAPPEDWINDOW,
        CW_USEDEFAULT, CW_USEDEFAULT, CW_USEDEFAULT, CW_USEDEFAULT,
        0, 0, wc.instance, 0);
    if hwnd == 0 { return 0; }
    ShowWindow(hwnd, show);
    return hwnd;
}

// Pumps messages until the window is destroyed (DefWindowProc destroys it on close)
fn run_window(hwnd: u64) {
    var msg = Msg { .. };
    while IsWindow(hwnd) != 0 {
        if GetMessageA(msg, 0, 0, 0) <= 0 { break; }
        TranslateMessage(msg);
        DispatchMessageA(msg);
    }
}

// temporary main function to call create window.
fn main() {
    let font_path: u8[>..] = "/usr/share/fonts/truetype/ubuntu/UbuntuMono-B.ttf";
    if (!load_font_from_file(font_path)) {
        print(src_line());
        E_CODE(Error.GLYPH_LOAD_FAILED, "Failed to load font");
        return -1;
    }

    let hwnd = create_window("Sample Window Class", "Goose Window", SW_SHOW);
    if hwnd == 0 { return -1 ; }
    run_window(hwnd);

    return 0;
}

