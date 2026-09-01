package game

import imd "../../packages/core/imd"
import platform "../../packages/core/platform"
import renderer "../../packages/core/renderer"

player: Player

init :: proc() {
    imd.init()

    init_player(&player)
}

destroy :: proc() {
    imd.destroy()
}

step :: proc() {
    player_input: Player_Input

    for event in platform.get_events() {
        #partial switch event.type {
        case .Window_Quit:
            platform.set_window_is_quit(true)
        case .Key_Down:
            data := event.data.(platform.Event_Key)

            #partial switch data.scancode {
            case .BACKTICK:
                platform.set_cursor_is_locked(true)
            case .ESCAPE:
                platform.set_cursor_is_locked(false)
            }
        }

        process_player_input_event(&player_input, event)
    }

    process_player_input_frame(&player_input)

    rotate_player_camera(&player, player_input)
    update_player_movement(&player, player_input, platform.get_delta_time())

    viewport := platform.get_window_size()
    projection := get_camera_projection(player.camera, viewport)
    view := get_camera_view(player.camera)

    imd.set_camera_position(player.camera.position)
    imd.set_proj_view(projection, view)

    imd.draw_3d_box_aa({}, 32, 0xaacceeff)

    renderer.set_viewport(0, 0, viewport.x, viewport.y)
    renderer.clear(color = [4]f32{0.5, 0.5, 0.5, 1.0}, depth = 1)
    imd.draw_buffers()
}
