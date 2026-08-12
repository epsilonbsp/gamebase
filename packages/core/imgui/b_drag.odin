package imgui

Drag_State :: struct {
    id: rawptr,
    start_value: f64,
    start_mouse: [2]f32,
}

drag_state: Drag_State

begin_drag :: proc(id: rawptr, value: f64) {
    drag_state.id = id
    drag_state.start_value = value
    drag_state.start_mouse = get_mouse_position()
}

end_drag :: proc() {
    drag_state = {}
}

is_dragging :: proc(id: rawptr) -> bool {
    return drag_state.id == id
}
