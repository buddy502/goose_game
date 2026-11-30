/*
    Create the components of a text box
        - Characters, font-size, coloring, vim, autosave

    Characters -> saved in struct and file is cached
    font-size -> Implement glyphs utf-8
    coloring -> rgb colors, background etc
    vim -> Movement
    autosave -> save, cmd line possibly like vim or just save feature

    Implement 3d axis where x & y use SLine & SPosition and z axis
        uses another z struct for windows. 
    Access window through keybind
*/

struct SGlyph {
}

/*************************************
            X & Y axis
**************************************/
// We write to the current SLine and SPosition

// Current line inside the current text window.
struct SLine {
    capacity: u32 = 10000,
    line_count: u16 = 1,
    begin: u8,  // top of the windows screen
    end: u8,    // bottom of windows screen
    cur_line: u8 = 1,
}

// Current position in SLine.
struct SPosition {
    line: SLine,
    begin: u8,  // begin the text at this position
    end: u8,    // end the text at this position, ended at last character
                    // before '\n' & 'EOF'
    cur_pos: u8 = 1, // current position includes SLine
}

struct SText {
    capacity: u32 = 1000,
    count: u32,
    character: SGlyph, // character user types, uses glyphs <- UNIMPLEMENTED
    position: SPosition,   // cur position
}
