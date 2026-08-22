package main

import "core:fmt"
import "core:os"
import gl "vendor:OpenGL"
import sdl "vendor:sdl3"

import platform_sdl "../../packages/core/platform/impl/sdl"
import renderer_gl "../../packages/core/renderer/impl/gl"

import imd "../../packages/core/imd"
import imd_shaders_gl "../../packages/core/imd/shaders/gl"

import imgui "../../packages/core/imgui"

import game "../../source/game"

DEV_MODE :: #config(DEV_MODE, false)
ASSETS_DIR_PATH :: "assets"

WINDOW_TITLE :: "Gamebase"
WINDOW_WIDTH :: 960
WINDOW_HEIGHT :: 540

get_relative_dir_path :: proc() -> string {
    when DEV_MODE {
        relative_dir_path := ""
    } else {
        relative_dir_path, _ := os.get_executable_directory(context.allocator)
    }

    return relative_dir_path
}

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

    relative_dir_path := get_relative_dir_path()
    content_dir_path, _ := os.join_path({relative_dir_path, ASSETS_DIR_PATH}, context.allocator)

    platform_sdl.set_relative_dir_path(relative_dir_path)
    platform_sdl.set_content_dir_path(content_dir_path)

    delete(relative_dir_path)
    delete(content_dir_path)

    renderer_gl.init()
    defer renderer_gl.destroy()

    imd_shaders_gl.init()
    imd.init()
    defer imd.destroy()

    imgui.init()
    defer imgui.destroy()

    game.init()
    defer game.destroy()

    for !platform_sdl.get_window_is_quit() {
        platform_sdl.update()

        game.step()

        sdl.GL_SwapWindow(window)
    }
}
