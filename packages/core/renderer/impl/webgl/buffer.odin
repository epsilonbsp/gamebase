package renderer_webgl

import hm "core:container/handle_map"
import gl "vendor:OpenGL"

import renderer "../.."

Buffer :: struct {
    handle: renderer.Buffer_Handle,
    id: u32,
}

get_buffer_usage :: proc(usage: renderer.Buffer_Usage) -> u32 {
    switch usage {
    case .Static:
        return gl.STATIC_DRAW
    case .Dynamic:
        return gl.DYNAMIC_DRAW
    case .Stream:
        return gl.STREAM_DRAW
    case:
        return 0
    }
}

create_buffer :: proc() -> renderer.Buffer_Handle {
    buffer: Buffer

    gl.CreateBuffers(1, &buffer.id)

    handle, _ := hm.add(&state.buffers, buffer)

    return handle
}

delete_buffer :: proc(handle: renderer.Buffer_Handle) {
    buffer, ok := hm.get(&state.buffers, handle)

    if !ok {
        return
    }

    gl.DeleteBuffers(1, &buffer.id)

    hm.remove(&state.buffers, handle)
}

write_buffer_data :: proc(handle: renderer.Buffer_Handle, size: int, data: rawptr, usage: renderer.Buffer_Usage) {
    buffer, ok := hm.get(&state.buffers, handle)

    if !ok {
        return
    }

    gl.NamedBufferData(buffer.id, size, data, get_buffer_usage(usage))
}

update_buffer_data :: proc(handle: renderer.Buffer_Handle, offset: int, size: int, data: rawptr) {
    buffer, ok := hm.get(&state.buffers, handle)

    if !ok {
        return
    }

    gl.NamedBufferSubData(buffer.id, offset, size, data)
}

bind_uniform_buffer :: proc(handle: renderer.Buffer_Handle, binding: u32) {
    buffer, ok := hm.get(&state.buffers, handle)

    if !ok {
        return
    }

    gl.BindBufferBase(gl.UNIFORM_BUFFER, binding, buffer.id)
}

bind_storage_buffer :: proc(handle: renderer.Buffer_Handle, binding: u32) {
    buffer, ok := hm.get(&state.buffers, handle)

    if !ok {
        return
    }

    gl.BindBufferBase(gl.SHADER_STORAGE_BUFFER, binding, buffer.id)
}
