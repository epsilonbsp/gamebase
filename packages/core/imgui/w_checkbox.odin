package imgui

import imd "../imd"

checkbox :: proc(label: string, value: ^bool) -> bool {
    box := get_box()
    font := get_font(style.label_text.font_weight)
    text_info := imd.get_text_info(label, font, style.label_text.font_size, style.label_text.line_height)

    checkbox_size := [2]f32{style.checkbox_size + style.label_gap + text_info.size.x, max(style.checkbox_size, text_info.size.y)}
    checkbox_box_position := box.cursor + {style.checkbox_size / 2, -checkbox_size.y / 2}

    action_state := get_rect_action_state(box.cursor, checkbox_size)

    draw_checkbox(
        checkbox_box_position, style.checkbox_size, style.checkbox_border, style.checkbox_check_size,
        style.checkbox_box_color, style.checkbox_border_color, style.checkbox_check_color,
        action_state, value^
    )

    if len(label) > 0 {
        label_position := box.cursor + {style.checkbox_size + style.label_gap, -checkbox_size.y / 2}

        imd.draw_2d_text_ml(label_position, label, font, style.label_text.font_size, style.label_text.line_height, style.label_color, text_info)
    }

    advance_cursor(checkbox_size)

    changed := action_state != .None && was_button_released(._1)

    if changed {
        value^ = !value^
    }

    return changed
}

radio :: proc(label: string, value: ^int, option: int) -> bool {
    box := get_box()
    font := get_font(style.label_text.font_weight)
    text_info := imd.get_text_info(label, font, style.label_text.font_size, style.label_text.line_height)

    radio_size := [2]f32{style.checkbox_size + style.label_gap + text_info.size.x, max(style.checkbox_size, text_info.size.y)}
    radio_box_position := box.cursor + {style.checkbox_size / 2, -radio_size.y / 2}

    action_state := get_rect_action_state(box.cursor, radio_size)
    selected := value^ == option

    draw_checkbox(
        radio_box_position, style.checkbox_size, style.checkbox_border, style.checkbox_check_size,
        style.checkbox_box_color, style.checkbox_border_color, style.checkbox_check_color,
        action_state, selected,
        true
    )

    if len(label) > 0 {
        label_position := box.cursor + {style.checkbox_size + style.label_gap, -radio_size.y / 2}

        imd.draw_2d_text_ml(label_position, label, font, style.label_text.font_size, style.label_text.line_height, style.label_color, text_info)
    }

    advance_cursor(radio_size)

    changed := !selected && action_state != .None && was_button_released(._1)

    if changed {
        value^ = option
    }

    return changed
}
