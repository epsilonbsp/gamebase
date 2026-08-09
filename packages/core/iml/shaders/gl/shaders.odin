package iml_shaders_gl

import renderer "../../../renderer"

init :: proc() {
    renderer.add_shader_spec("iml_base_default",
        {
            load_type = .Data,
            type = "vertex",
            data = #load("base_default/base_default.vs"),
        },
        {
            load_type = .Data,
            type = "fragment",
            data = #load("base_default/base_default.fs"),
        }
    )

    renderer.add_shader_spec("iml_base_grid",
        {
            load_type = .Data,
            type = "vertex",
            data = #load("base_grid/base_grid.vs"),
        },
        {
            load_type = .Data,
            type = "fragment",
            data = #load("base_grid/base_grid.fs"),
        }
    )

    renderer.add_shader_spec("iml_primitive",
        {
            load_type = .Data,
            type = "vertex",
            data = #load("primitive/primitive.vs"),
        },
        {
            load_type = .Data,
            type = "fragment",
            data = #load("primitive/primitive.fs"),
        }
    )

    renderer.add_shader_spec("iml_wire",
        {
            load_type = .Data,
            type = "vertex",
            data = #load("wire/wire.vs"),
        },
        {
            load_type = .Data,
            type = "geometry",
            data = #load("wire/wire.gs"),
        },
        {
            load_type = .Data,
            type = "fragment",
            data = #load("wire/wire.fs"),
        }
    )
}
