package imgui

Box :: struct {
    position: [2]f32,
    size: [2]f32,
    border: [2]f32,
    padding: [2]f32,
    gap: [2]f32,
    cursor: [2]f32,
}

get_box_padding_position :: proc(box: Box) -> [2]f32 {
    return get_rect_padding_position(box.position, box.border)
}

get_box_padding_space :: proc(box: Box) -> [2]f32 {
    return get_rect_padding_space(box.size, box.border)
}

get_box_content_position :: proc(box: Box) -> [2]f32 {
    return get_rect_content_position(box.position, box.padding, box.border)
}

get_box_content_space :: proc(box: Box) -> [2]f32 {
    return get_rect_content_space(box.size, box.padding, box.border)
}
