package game

import platform "../../packages/core/platform"
import renderer "../../packages/core/renderer"

init :: proc() {

}

destroy :: proc() {

}

step :: proc() {
    viewport := platform.get_window_size()

    for event in platform.get_events() {
        #partial switch event.type {
        case .Window_Quit:
            platform.set_window_is_quit(true)
        }
    }

    renderer.set_viewport(0, 0, viewport.x, viewport.y)
    renderer.clear(color = [4]f32{0.5, 0.5, 0.5, 1.0}, depth = 1)
}
