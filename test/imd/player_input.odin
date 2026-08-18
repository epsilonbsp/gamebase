package main

import platform "../../packages/core/platform"

Player_Input :: struct {
    yaw: f32,
    pitch: f32,
    dir: [3]f32,
}

process_player_input_event :: proc(player_input: ^Player_Input, event: platform.Event) {
    #partial switch event.type {
    case .Mouse_Move:
        data := event.data.(platform.Event_Mouse)

        if platform.get_cursor_is_locked() {
            player_input.yaw += data.mouse_relative.x
            player_input.pitch += data.mouse_relative.y
        }
    }
}

process_player_input_frame :: proc(player_input: ^Player_Input) {
    if platform.get_cursor_is_locked() {
        if platform.is_key_held(.A) {
            player_input.dir.x = -1
        }

        if platform.is_key_held(.D) {
            player_input.dir.x = 1
        }

        if platform.is_key_held(.S) {
            player_input.dir.z = -1
        }

        if platform.is_key_held(.W) {
            player_input.dir.z = 1
        }
    }
}
