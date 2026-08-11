package imgui

import imd "../imd"

text :: proc(text: string) {
    font := imd.get_base_font(.Regular)
    box := get_box()
    text_info := imd.get_text_info(text, font, style.text_font_size, style.text_line_height)

    imd.draw_2d_text_tl(box.cursor, text, font, style.text_font_size, style.text_line_height, style.text_color, text_info)

    advance_box_cursor(text_info.size)
}
