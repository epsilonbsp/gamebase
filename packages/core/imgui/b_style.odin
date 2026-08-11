package imgui

import imd "../imd"

Style :: struct {
    font: imd.Font,

    window_border: [2]f32,
    window_padding: [2]f32,
    window_gap: [2]f32,
    window_box_color: u32,
    window_border_color: u32,

    text_font_size: f32,
    text_line_height: f32,
    text_color: u32,

    button_padding: [2]f32,
    button_font_size: f32,
    button_box_color: u32,
    button_box_color_hover: u32,
    button_box_color_active: u32,
    button_text_color: u32,
    button_text_color_hover: u32,
    button_text_color_active: u32,
}

default_style :: proc() -> Style {
    return {
        font = imd.get_base_font(.Regular)^,

        window_border = {2, 2},
        window_padding = {4, 4},
        window_gap = {2, 2},
        window_box_color = 0x1e1e1eff,
        window_border_color = 0x111111ff,

        text_font_size = 12,
        text_line_height = 18,
        text_color = 0xffffffff,

        button_padding = {6, 3},
        button_font_size = 12,
        button_box_color = 0x6f3a3aff,
        button_box_color_hover = 0xa85050ff,
        button_box_color_active = 0xd07070ff,
        button_text_color = 0xffffffff,
        button_text_color_hover = 0xffffffff,
        button_text_color_active = 0xffffffff,
    }
}

style: Style

init_style :: proc() {
    style = default_style()
}
