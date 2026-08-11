package imgui

import imd "../imd"

begin_window :: proc(position: [2]f32, size: [2]f32) {
    box := push_box({
        position = position,
        size = size,
        border = style.window_box.border,
        padding = style.window_box.padding,
        gap = style.window_box.gap,
    })

    imd.draw_2d_rect_tl(position, size, style.window_border_color)
    imd.draw_2d_rect_tl(get_box_padding_position(box), get_box_padding_space(box), style.window_box_color)
}

end_window :: proc() {
    pop_box()
}
