package main

import "core:fmt"
import "core:os"
import win32 "core:sys/windows"
import sdl "vendor:sdl3"

import platform "../../packages/core/platform"
import platform_sdl "../../packages/core/platform/impl/sdl"
import renderer_d3d11 "../../packages/core/renderer/impl/d3d11"

import imd "../../packages/core/imd"
import imd_shaders_d3d11 "../../packages/core/imd/shaders/d3d11"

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

    window := sdl.CreateWindow(WINDOW_TITLE, WINDOW_WIDTH, WINDOW_HEIGHT, {.RESIZABLE})
    defer sdl.DestroyWindow(window)

    sdl.SetWindowPosition(window, sdl.WINDOWPOS_CENTERED, sdl.WINDOWPOS_CENTERED)

    window_props := sdl.GetWindowProperties(window)
    hwnd := win32.HWND(sdl.GetPointerProperty(window_props, sdl.PROP_WINDOW_WIN32_HWND_POINTER, nil))

    platform_sdl.init(window)
    defer platform_sdl.destroy()

    relative_dir_path := get_relative_dir_path()
    content_dir_path, _ := os.join_path({relative_dir_path, ASSETS_DIR_PATH}, context.allocator)

    platform_sdl.set_relative_dir_path(relative_dir_path)
    platform_sdl.set_content_dir_path(content_dir_path)

    delete(relative_dir_path)
    delete(content_dir_path)

    renderer_d3d11.init(hwnd, WINDOW_WIDTH, WINDOW_HEIGHT)
    defer renderer_d3d11.destroy()

    imd_shaders_d3d11.init()
    imd.init()
    defer imd.destroy()

    imgui.init()
    defer imgui.destroy()

    game.init()
    defer game.destroy()

    for !platform_sdl.get_window_is_quit() {
        platform_sdl.update()

        for event in platform.get_events() {
            #partial switch event.type {
            case .Window_Resized:
                data := event.data.(platform.Event_Window_Resized)

                renderer_d3d11.resize(data.window_size.x, data.window_size.y)
            }
        }

        game.step()

        renderer_d3d11.present()
    }
}
