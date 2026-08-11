package imgui

box_stack: [dynamic]Box

push_box :: proc(box: Box) -> Box {
    box := box
    box.cursor = get_box_content_position(box)

    append(&box_stack, box)

    return box
}

pop_box :: proc() {
    pop(&box_stack)
}

clear_boxes :: proc() {
    clear(&box_stack)
}

get_box :: proc() -> Box {
    return box_stack[len(box_stack) - 1]
}

get_box_pointer :: proc() -> ^Box {
    return &box_stack[len(box_stack) - 1]
}

advance_box_cursor :: proc(size: [2]f32) {
    box := get_box_pointer()

    box.cursor += {0, -size.y} + {0, -box.gap.y}
}
