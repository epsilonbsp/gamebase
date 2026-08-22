package main

import gl "vendor:wasm/WebGL"

import platform_wasm "../../packages/core/platform/impl/wasm"
import renderer_webgl "../../packages/core/renderer/impl/webgl"

import imd "../../packages/core/imd"
import imd_shaders_webgl "../../packages/core/imd/shaders/webgl"

import imgui "../../packages/core/imgui"

import game "../../source/game"

CANVAS_ID :: "canvas"

main :: proc() {
    ok := gl.CreateCurrentContextById(CANVAS_ID, gl.DEFAULT_CONTEXT_ATTRIBUTES)

    if !ok {
        return
    }

    platform_wasm.init()

    renderer_webgl.init()

    imd_shaders_webgl.init()
    imd.init()

    imgui.init()
    defer imgui.destroy()

    game.init()
}

@(export)
step :: proc(dt: f32) -> bool {
    platform_wasm.update(dt)

    game.step()

    platform_wasm.clear_events()

    return !platform_wasm.get_window_is_quit()
}
