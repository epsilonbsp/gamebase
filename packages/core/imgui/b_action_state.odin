package imgui

Action_State :: enum {
    None,
    Hover,
    Active,
}

get_action_state_color :: proc(condition: bool, old_color: u32, new_color: u32) -> u32 {
    return condition ? new_color : old_color
}
