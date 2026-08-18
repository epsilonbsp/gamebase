package main

import "core:fmt"
import gl "vendor:OpenGL"
import sdl "vendor:sdl3"

import platform_sdl "../../packages/core/platform/impl/sdl"
import renderer_gl "../../packages/core/renderer/impl/gl"

import imd "../../packages/core/imd"
import imd_shaders_gl "../../packages/core/imd/shaders/gl"

import imgui "../../packages/core/imgui"

WINDOW_TITLE :: "IMGUI"
WINDOW_WIDTH :: 960
WINDOW_HEIGHT :: 540

main :: proc() {
    if !sdl.Init({.VIDEO, .AUDIO}) {
        fmt.printfln("SDL ERROR: %s", sdl.GetError())

        return
    }

    defer sdl.Quit()

    sdl.GL_SetAttribute(.CONTEXT_PROFILE_MASK, auto_cast(sdl.GLProfile.CORE))
    sdl.GL_SetAttribute(.CONTEXT_MAJOR_VERSION, renderer_gl.GL_VERSION_MAJOR)
    sdl.GL_SetAttribute(.CONTEXT_MINOR_VERSION, renderer_gl.GL_VERSION_MINOR)

    window := sdl.CreateWindow(WINDOW_TITLE, WINDOW_WIDTH, WINDOW_HEIGHT, {.OPENGL, .RESIZABLE})
    defer sdl.DestroyWindow(window)

    gl_context := sdl.GL_CreateContext(window)
    defer sdl.GL_DestroyContext(gl_context)

    gl.load_up_to(renderer_gl.GL_VERSION_MAJOR, renderer_gl.GL_VERSION_MINOR, sdl.gl_set_proc_address)

    sdl.SetWindowPosition(window, sdl.WINDOWPOS_CENTERED, sdl.WINDOWPOS_CENTERED)

    platform_sdl.init(window)
    defer platform_sdl.destroy()

    renderer_gl.init()
    defer renderer_gl.destroy()

    imd_shaders_gl.init()
    imd.init()
    defer imd.destroy()

    imgui.init()
    defer imgui.destroy()

    init()
    defer destroy()

    for !platform_sdl.get_window_is_quit() {
        platform_sdl.update()

        step()

        sdl.GL_SwapWindow(window)
    }
}
