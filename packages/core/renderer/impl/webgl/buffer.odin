package renderer_webgl

import hm "core:container/handle_map"
import gl "vendor:wasm/WebGL"

import renderer "../.."

Buffer :: struct {
    handle: renderer.Buffer_Handle,
    id: gl.Buffer,
}

get_buffer_usage :: proc(usage: renderer.Buffer_Usage) -> gl.Enum {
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

    buffer.id = gl.CreateBuffer()

    handle, _ := hm.add(&state.buffers, buffer)

    return handle
}

delete_buffer :: proc(handle: renderer.Buffer_Handle) {
    buffer, ok := hm.get(&state.buffers, handle)

    if !ok {
        return
    }

    gl.DeleteBuffer(buffer.id)

    hm.remove(&state.buffers, handle)
}

write_buffer_data :: proc(handle: renderer.Buffer_Handle, size: int, data: rawptr, usage: renderer.Buffer_Usage) {
    buffer, ok := hm.get(&state.buffers, handle)

    if !ok {
        return
    }

    gl.BindBuffer(gl.COPY_WRITE_BUFFER, buffer.id)
    gl.BufferData(gl.COPY_WRITE_BUFFER, size, data, get_buffer_usage(usage))
}

update_buffer_data :: proc(handle: renderer.Buffer_Handle, offset: int, size: int, data: rawptr) {
    buffer, ok := hm.get(&state.buffers, handle)

    if !ok {
        return
    }

    gl.BindBuffer(gl.COPY_WRITE_BUFFER, buffer.id)
    gl.BufferSubData(gl.COPY_WRITE_BUFFER, uintptr(offset), size, data)
}

bind_uniform_buffer :: proc(handle: renderer.Buffer_Handle, binding: u32) {
    buffer, ok := hm.get(&state.buffers, handle)

    if !ok {
        return
    }

    gl.BindBufferBase(gl.UNIFORM_BUFFER, i32(binding), buffer.id)
}

bind_storage_buffer :: proc(handle: renderer.Buffer_Handle, binding: u32) {
    panic("bind_storage_buffer() is not supported on WebGL")
}
