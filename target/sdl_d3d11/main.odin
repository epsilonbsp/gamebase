package main

import "core:fmt"
import "core:os"
import win32 "core:sys/windows"
import sdl "vendor:sdl3"

import imd_shaders_d3d11 "../../packages/core/imd/shaders/d3d11"
import platform_sdl "../../packages/core/platform/impl/sdl"
import renderer_d3d11 "../../packages/core/renderer/impl/d3d11"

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

    window := sdl.CreateWindow(WINDOW_TITLE, WINDOW_WIDTH, WINDOW_HEIGHT, {.RESIZABLE})
    defer sdl.DestroyWindow(window)

    sdl.SetWindowPosition(window, sdl.WINDOWPOS_CENTERED, sdl.WINDOWPOS_CENTERED)

    platform_sdl.init(window)
    defer platform_sdl.destroy()

    {
        relative_dir_path := get_relative_dir_path()
        defer delete(relative_dir_path)

        content_dir_path, _ := os.join_path({relative_dir_path, ASSETS_DIR_PATH}, context.allocator)
        defer delete(content_dir_path)

        platform_sdl.set_relative_dir_path(relative_dir_path)
        platform_sdl.set_content_dir_path(content_dir_path)
    }

    renderer_d3d11.init(win32.HWND(sdl.GetPointerProperty(sdl.GetWindowProperties(window), sdl.PROP_WINDOW_WIN32_HWND_POINTER, nil)))
    defer renderer_d3d11.destroy()

    imd_shaders_d3d11.init()

    game.init()
    defer game.destroy()

    for !platform_sdl.get_window_is_quit() {
        platform_sdl.update()

        game.step()

        renderer_d3d11.present()
    }
}
