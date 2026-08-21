package main

import "core:fmt"
import "core:os"

import tool "packages/core/tool"

DEFAULT_TARGET :: "sdl_gl"
EXE_BASE :: "gamebase"

BUILD_DIR_PATH :: "_build"
BUILD_OUTPUT_DIR_PATH :: BUILD_DIR_PATH + "/output"
BUILD_BIN_DIR_PATH :: BUILD_DIR_PATH + "/bin"
BUILD_TEMP_DIR_PATH :: BUILD_DIR_PATH + "/temp"
BUILD_VENDOR_DIR_PATH :: BUILD_DIR_PATH + "/vendor"

ASSETS_DIR_PATH :: "assets"
FONTS_DIR_PATH :: ASSETS_DIR_PATH + "/fonts"

TARGET_DIR_PATH :: "target"
TEST_DIR_PATH :: "test"

SDL_VERSION :: "release-3.4.2"
SDL_DIR_PATH :: BUILD_VENDOR_DIR_PATH + "/sdl"

run_odin :: proc(source_dir_path: string, exe_path: string, is_debug: bool = false) {
    command: [dynamic]string
    defer delete(command)

    if is_debug {
        append(&command,
            "odin",
            "run",
            source_dir_path,
            tool.odin_flag("out", exe_path),
            tool.odin_flag("debug"),
            tool.odin_flag_define("DEV_MODE", "true")
        )
    } else {
        append(&command,
            "odin",
            "run",
            source_dir_path,
            tool.odin_flag("out", exe_path),
        )

        when ODIN_OS == .Windows {
            append(&command, tool.odin_flag("subsystem", "windows"))
        }
    }

    tool.run_command(..command[:])
}

build_odin :: proc(source_dir_path: string, exe_path: string, is_debug: bool = false) {
    command: [dynamic]string
    defer delete(command)

    if is_debug {
        append(&command,
            "odin",
            "build",
            source_dir_path,
            tool.odin_flag("out", exe_path),
            tool.odin_flag("debug"),
            tool.odin_flag_define("DEV_MODE", "true")
        )
    } else {
        append(&command,
            "odin",
            "build",
            source_dir_path,
            tool.odin_flag("out", exe_path),
        )

        when ODIN_OS == .Windows {
            append(&command, tool.odin_flag("subsystem", "windows"))
        }
    }

    tool.run_command(..command[:])
}

build_wasm :: proc(source_dir_path: string, output_dir_path: string, is_debug: bool = false) {
    os.copy_file(tool.join_path(output_dir_path, "index.html"), tool.join_path(source_dir_path, "index.html"))
    os.copy_file(tool.join_path(output_dir_path, "index.js"), tool.join_path(source_dir_path, "index.js"))
    os.copy_file(tool.join_path(output_dir_path, "odin.js"), tool.join_path(ODIN_ROOT, "core", "sys", "wasm", "js", "odin.js"))

    tool.run_command(
        "odin",
        "build",
        source_dir_path,
        tool.odin_flag("target", "js_wasm32"),
        tool.odin_flag("out", tool.join_path(output_dir_path, tool.join_filename(EXE_BASE, "wasm"))),
        tool.odin_flag("o", "size"),
    )
}

validate_target :: proc(target: string) -> bool {
    switch target {
    case "sdl_gl", "wasm_webgl":
        return true
    }

    return false
}

get_target_source_dir_path :: proc(target: string) -> string {
    return tool.join_path(TARGET_DIR_PATH, target)
}

get_target_output_dir_path :: proc(target: string) -> string {
    return tool.join_path(BUILD_OUTPUT_DIR_PATH, target)
}

get_target_exe_path :: proc (target: string, exe_base: string) -> string {
    when ODIN_OS == .Windows {
        exe_name := tool.join_filename(exe_base, "exe")
    } else {
        exe_name := exe_base
    }

    return tool.join_path(BUILD_OUTPUT_DIR_PATH, target, exe_name)
}

run_target :: proc(target: string, is_debug: bool = false) {
    if !validate_target(target) {
        fmt.printfln("ERROR: '%s' is not a valid target", target)

        return
    }

    switch target {
    case "sdl_gl":
        run_odin(get_target_source_dir_path(target), get_target_exe_path(target, EXE_BASE), is_debug)
    case:
        fmt.printfln("ERROR: '%s' target cannot be run", target)
    }
}

build_target :: proc(target: string, is_debug: bool = false) {
    if !validate_target(target) {
        fmt.printfln("ERROR: '%s' is not a valid target", target)

        return
    }

    switch target {
    case "sdl_gl":
        build_odin(get_target_source_dir_path(target), get_target_exe_path(target, EXE_BASE), is_debug)
    case "wasm_webgl":
        build_wasm(get_target_source_dir_path(target), get_target_output_dir_path(target))
    }
}

main :: proc() {
    tool.init_cli()
    defer tool.destroy_cli()

    command := tool.get_cli_arg(0)

    if command == "" {
        fmt.println("ERROR: Command was not specfied")

        return
    }

    target := tool.get_cli_option("target", DEFAULT_TARGET)

    if validate_target(target) {
        os.make_directory_all(get_target_output_dir_path(target))
    }

    switch command {
    case "run":
        run_target(target)
    case "build":
        build_target(target)

    case "run-debug":
        run_target(target, true)
    case "build-debug":
        build_target(target, true)

    case "test":
        test_name := tool.get_cli_arg(1)

        if test_name == "" {
            fmt.println("ERROR: Usage: test <test_name>")

            return
        }

        run_odin(tool.join_path(TEST_DIR_PATH, test_name), get_target_exe_path(target, test_name), true)

    case "build-sdl":
        if ODIN_OS != .Windows && ODIN_OS != .Linux {
            fmt.println("ERROR: 'build-sdl' command is not supported on your OS")
        }

        if tool.build_sdl(SDL_DIR_PATH, SDL_VERSION) && ODIN_OS == .Windows {
            tool.copy_sdl_lib_files(SDL_DIR_PATH, get_target_output_dir_path(target))
        }
    case "download-sdl":
        if ODIN_OS != .Windows {
            fmt.println("ERROR: 'download-sdl' command is not supported on your OS")

            return
        }

        tool.download_sdl_lib_files(get_target_output_dir_path(target))

    case "generate-font":
        if ODIN_OS != .Windows {
            fmt.println("ERROR: 'generate-font' command is not supported on your OS")

            return
        }

        ttf_url := tool.get_cli_arg(1)
        font_name := tool.get_cli_arg(2)

        if ttf_url == "" || font_name == "" {
            fmt.println("ERROR: Usage: generate-font <ttf_url> <font_name>")

            return
        }

        tool.generate_font(
            BUILD_BIN_DIR_PATH,
            BUILD_TEMP_DIR_PATH,
            ttf_url,
            FONTS_DIR_PATH,
            font_name,
        )

    case:
        fmt.printfln("ERROR: '%s' is not a valid command", command)
    }

    free_all(context.temp_allocator)
}
