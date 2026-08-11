package imgui

import platform "../platform"

io: struct {
    buttons_pressed: [platform.Button]bool,
    buttons_released: [platform.Button]bool,
}

clear_inputs :: proc() {
    io.buttons_pressed = {}
    io.buttons_released = {}
}

process_event :: proc(event: platform.Event) {
    #partial switch event.type {
    case .Mouse_Down:
        data := event.data.(platform.Event_Mouse)

        io.buttons_pressed[data.button] = true
    case .Mouse_Up:
        data := event.data.(platform.Event_Mouse)

        io.buttons_released[data.button] = true
    }
}

was_button_pressed :: proc(button: platform.Button) -> bool {
    return io.buttons_pressed[button]
}

was_button_released :: proc(button: platform.Button) -> bool {
    return io.buttons_released[button]
}

get_mouse_position :: proc() -> [2]f32 {
    mouse_position := platform.get_mouse_position()

    return {mouse_position.x, -mouse_position.y}
}
