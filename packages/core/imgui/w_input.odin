package imgui

import "core:fmt"
import "core:strconv"

import imd "../imd"
import platform "../platform"

input_draw :: proc(position: [2]f32, size: [2]f32, focused: bool, text: string) {
    hovered := is_rect_mouse_over(position, size)

    action_state := Action_State.None
    if focused {
        action_state = .Active
    } else if hovered {
        action_state = .Hover
    }

    box_color := get_action_color(action_state, style.field_box_color)
    border_color := get_action_color(action_state, style.field_border_color)
    text_color := get_action_color(action_state, style.field_text_color)

    font := get_font(style.field_text.font_weight)

    box_position := get_rect_padding_position(position, style.field_box.border)
    box_size := get_rect_padding_space(size, style.field_box.border)

    content_position := get_rect_content_position(position, style.field_box.padding, style.field_box.border)
    content_size := get_rect_content_space(size, style.field_box.padding, style.field_box.border)

    ss := input_state.scroll_start

    if focused {
        if input_state.cursor < ss {
            ss = input_state.cursor
        }

        for ss < input_state.cursor && imd.get_text_info(text[ss:input_state.cursor], font, style.field_text.font_size, style.field_text.line_height).size.x > content_size.x {
            ss += 1
        }

        input_state.scroll_start = ss
    }

    imd.draw_2d_rect_tl(position, size, border_color)
    imd.draw_2d_rect_tl(box_position, box_size, box_color)

    if focused && input_has_selection() {
        lo := min(input_state.cursor, input_state.selection_start)
        hi := max(input_state.cursor, input_state.selection_start)
        lo_vis := max(lo, ss)
        hi_vis := min(hi, len(text))

        sel_x0 := content_position.x + imd.get_text_info(text[ss:lo_vis], font, style.field_text.font_size, style.field_text.line_height).size.x
        sel_x1 := content_position.x + imd.get_text_info(text[ss:hi_vis], font, style.field_text.font_size, style.field_text.line_height).size.x

        sel_x0 = clamp(sel_x0, content_position.x, position.x + size.x)
        sel_x1 = clamp(sel_x1, content_position.x, position.x + size.x)

        imd.draw_2d_rect_tl({sel_x0, content_position.y}, {sel_x1 - sel_x0, content_size.y}, style.field_border_color.active)
    }

    visible_text := text

    if focused {
        visible_text = text[ss:]
    }

    text_info := imd.get_text_info(visible_text, font, style.field_text.font_size, style.field_text.line_height)
    text_position := [2]f32{content_position.x, content_position.y - content_size.y / 2}

    imd.draw_2d_text_ml(text_position, visible_text, font, style.field_text.font_size, style.field_text.line_height, text_color, text_info, position.x + size.x)

    if focused {
        caret_text_info := imd.get_text_info(text[ss:input_state.cursor], font, style.field_text.font_size, style.field_text.line_height)
        caret_x := content_position.x + caret_text_info.size.x

        imd.draw_2d_rect_tl({caret_x, content_position.y}, {1, content_size.y}, style.field_text_color.active)
    }
}

input_text :: proc(label: string, buf: []u8, length: ^int) {
    box := get_box()
    label_font := get_font(style.label_text.font_weight)
    label_text_info := imd.get_text_info(label, label_font, style.label_text.font_size, style.label_text.line_height)

    row_size, input_position, input_size, label_position := field_setup(box.cursor, get_box_row_width(box), label_text_info.size, 1)

    id := rawptr(raw_data(buf))
    focused, just_focused, just_unfocused := input_handle_mouse(id, input_position, input_size)

    if just_focused {
        resize(&input_state.buf, len(buf))

        copy_len := length^

        copy(input_state.buf[:copy_len], buf[:copy_len])
        input_state.buf_len = copy_len

        font := get_font(style.field_text.font_weight)
        text_origin_x := get_rect_content_position(input_position, style.field_box.padding, style.field_box.border).x

        input_state.cursor = input_cursor_at_x(string(input_state.buf[:copy_len]), font, style.field_text.font_size, text_origin_x, get_mouse_position().x)
        input_state.selection_start = input_state.cursor
    }

    if focused {
        input_handle_keys()

        if len(get_text_input()) > 0 {
            input_insert_text(get_text_input())
        }

        if was_key_pressed(.RETURN) || just_unfocused {
            copy_len := input_state.buf_len

            copy(buf[:copy_len], input_state.buf[:copy_len])
            length^ = copy_len

            if was_key_pressed(.RETURN) {
                unfocus_input()
                focused = false
            }
        } else if was_key_pressed(.ESCAPE) {
            unfocus_input()
            focused = false
        }
    }

    text := focused ? string(input_state.buf[:input_state.buf_len]) : string(buf[:length^])

    input_draw(input_position, input_size, focused, text)

    if len(label) > 0 {
        imd.draw_2d_text_tl(label_position, label, label_font, style.label_text.font_size, style.label_text.line_height, style.label_color, label_text_info)
    }

    advance_cursor(row_size)
}

input_element :: proc($T: typeid, position: [2]f32, size: [2]f32, id: rawptr, value: f64, format: string) -> f64 where T == i32 || T == f32 {
    focused, just_focused, _ := input_handle_mouse(id, position, size)

    if just_focused {
        input_state.value = value

        resize(&input_state.buf, 32)

        buf_str: string

        when T == i32 {
            buf_str = fmt.bprintf(input_state.buf[:], format, i64(value))
        } else {
            buf_str = fmt.bprintf(input_state.buf[:], format, value)
        }

        input_state.buf_len = len(buf_str)

        font := get_font(style.field_text.font_weight)
        text_origin_x := get_rect_content_position(position, style.field_box.padding, style.field_box.border).x

        input_state.cursor = input_cursor_at_x(buf_str, font, style.field_text.font_size, text_origin_x, get_mouse_position().x)
        input_state.selection_start = input_state.cursor
    }

    result := value

    if focused {
        input_handle_keys()

        if len(get_text_input()) > 0 {
            input_insert_text(get_text_input())
        }

        if was_key_pressed(.RETURN) || was_key_pressed(.ESCAPE) {
            if was_key_pressed(.ESCAPE) {
                result = input_state.value
            }

            unfocus_input()
            focused = false
        } else {
            buf_str := string(input_state.buf[:input_state.buf_len])

            when T == i32 {
                if v, ok := strconv.parse_i64(buf_str); ok {
                    result = f64(v)
                }
            } else {
                if v, ok := strconv.parse_f64(buf_str); ok {
                    result = v
                }
            }
        }
    }

    text_buffer: [32]byte
    text: string

    if focused {
        text = string(input_state.buf[:input_state.buf_len])
    } else {
        when T == i32 {
            text = fmt.bprintf(text_buffer[:], format, i64(result))
        } else {
            text = fmt.bprintf(text_buffer[:], format, result)
        }
    }

    input_draw(position, size, focused, text)

    return result
}

input_n :: proc($T: typeid, $N: int, label: string, value: ^[N]T, format: string) where T == i32 || T == f32 {
    box := get_box()
    font := get_font(style.label_text.font_weight)
    text_info := imd.get_text_info(label, font, style.label_text.font_size, style.label_text.line_height)

    row_size, input_position, input_size, label_position := field_setup(box.cursor, get_box_row_width(box), text_info.size, N)

    for i in 0 ..< N {
        position := input_position + {(input_size.x + style.field_box.gap.x) * f32(i), 0}

        value[i] = T(input_element(T, position, input_size, rawptr(&value[i]), f64(value[i]), format))
    }

    if len(label) > 0 {
        imd.draw_2d_text_tl(label_position, label, font, style.label_text.font_size, style.label_text.line_height, style.label_color, text_info)
    }

    advance_cursor(row_size)
}

input_int :: proc(label: string, value: ^i32, format: string = "%d") {
    input_n(i32, 1, label, transmute(^[1]i32)value, format)
}

input_int2 :: proc(label: string, value: ^[2]i32, format: string = "%d") {
    input_n(i32, 2, label, value, format)
}

input_int3 :: proc(label: string, value: ^[3]i32, format: string = "%d") {
    input_n(i32, 3, label, value, format)
}

input_int4 :: proc(label: string, value: ^[4]i32, format: string = "%d") {
    input_n(i32, 4, label, value, format)
}

input_float :: proc(label: string, value: ^f32, format: string = "%.3f") {
    input_n(f32, 1, label, transmute(^[1]f32)value, format)
}

input_float2 :: proc(label: string, value: ^[2]f32, format: string = "%.3f") {
    input_n(f32, 2, label, value, format)
}

input_float3 :: proc(label: string, value: ^[3]f32, format: string = "%.3f") {
    input_n(f32, 3, label, value, format)
}

input_float4 :: proc(label: string, value: ^[4]f32, format: string = "%.3f") {
    input_n(f32, 4, label, value, format)
}
