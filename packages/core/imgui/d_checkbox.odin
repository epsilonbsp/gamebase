package imgui

import imd "../imd"

draw_checkbox :: proc(
    center: [2]f32, size: f32, border: f32, check_size: f32,
    box_color: Action_Color, border_color: Action_Color, check_color: Action_Color,
    action_state: Action_State, value: bool,
    is_round: bool = false,
) {
    box_color := get_action_color(action_state, box_color)
    border_color := get_action_color(action_state, border_color)
    check_color := get_action_color(action_state, check_color)

    if !is_round {
        imd.draw_2d_rect(center, size, border_color)
        imd.draw_2d_rect(center, get_rect_padding_space(size, inset_equal(border)), box_color)

        if value {
            imd.draw_2d_rect(center, check_size, check_color)
        }
    } else {
        box_radius := size / 2
        check_radius := check_size / 2

        imd.draw_2d_circle(center, box_radius, border_color)
        imd.draw_2d_circle(center, box_radius - border, box_color)

        if value {
            imd.draw_2d_circle(center, check_radius, check_color)
        }
    }
}
