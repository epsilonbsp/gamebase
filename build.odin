package main

import tool "packages/core/tool"

EXE_BASE :: "gamebase"
DEFAULT_TARGET :: tool.Target.SDL_GL

main :: proc() {
    tool.init_cli()
    defer tool.destroy_cli()

    command := tool.get_cli_arg(0)
    target := tool.get_cli_option("target", tool.target_to_string(DEFAULT_TARGET))

    switch command {
    case "run":
        tool.run_target_cmd(target, EXE_BASE)
    case "run-dev":
        tool.run_target_cmd(target, EXE_BASE, true)
    case "build":
        tool.build_target_cmd(target, EXE_BASE)
    case "build-dev":
        tool.build_target_cmd(target, EXE_BASE , true)
    case:
        tool.handle_cmd()
    }

    free_all(context.temp_allocator)
}
