package main

import glm "core:math/linalg/glsl"

import platform "../../packages/core/platform"
import renderer "../../packages/core/renderer"

import imd "../../packages/core/imd"
import imgui "../../packages/core/imgui"

init :: proc() {

}

destroy :: proc() {

}

step :: proc() {
    imgui.new_frame()

    for event in platform.get_events() {
        imgui.process_event(event)

        #partial switch event.type {
        case .Window_Quit:
            platform.set_window_is_quit(true)
        }
    }

    viewport := platform.get_window_size()

    imd.set_proj_view(imd.get_screen_projection(viewport), glm.identity(matrix[4, 4]f32))

    imgui.begin_window({20, -20}, {300, 500})
    imgui.text("Hello, World!")
    imgui.end_window()

    renderer.set_viewport(0, 0, viewport.x, viewport.y)
    renderer.clear(color = [4]f32{0.5, 0.5, 0.5, 1.0}, depth = 1)
    imd.draw_buffers()
}
