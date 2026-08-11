package imgui

import imd "../imd"

button :: proc(label: string) -> bool {
    box := get_box()
    text_info := imd.get_text_info(label, &style.font, style.text_font_size, style.text_line_height)
    button_size := get_rect_box_size(text_info.size, style.button_padding)
    text_position := get_rect_content_position(box.cursor, style.button_padding)

    action_state := get_rect_action_state(box.cursor, button_size)

    box_color := get_action_state_color(action_state == .Hover, style.button_box_color, style.button_box_color_hover)
    box_color = get_action_state_color(action_state == .Active, box_color, style.button_box_color_active)

    text_color := get_action_state_color(action_state == .Hover, style.button_text_color, style.button_text_color_hover)
    text_color = get_action_state_color(action_state == .Active, text_color, style.button_text_color_active)

    imd.draw_2d_rect_tl(box.cursor, button_size, box_color)
    imd.draw_2d_text_tl(text_position, label, &style.font, style.text_font_size, style.text_line_height, text_color, text_info)

    advance_box_cursor(button_size)

    return action_state != .None && was_button_released(._1)
}
