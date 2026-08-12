package imgui

box_stack: [dynamic]Box

get_box :: proc() -> Box {
    if len(box_stack) == 0 {
        return {}
    }

    return box_stack[len(box_stack) - 1]
}

get_box_pointer :: proc() -> ^Box {
    if len(box_stack) == 0 {
        return nil
    }

    return &box_stack[len(box_stack) - 1]
}

push_box :: proc(box: Box) -> Box {
    box := box
    box.cursor = get_box_cursor_start(box)

    append(&box_stack, box)

    return box
}

pop_box :: proc() {
    if len(box_stack) == 0 {
        return
    }

    box := pop(&box_stack)

    if len(box_stack) > 0 {
        parent := get_box_pointer()
        box_size := get_rect_box_size(box.content, box.padding, box.border)

        parent.cursor = box.position + {0, -box_size.y} + {0, -parent.gap.y}
        parent.content = {max(parent.content.x, box_size.x), parent.content.y + box_size.y + parent.gap.y}
    }
}

clear_boxes :: proc() {
    clear(&box_stack)
}

advance_cursor :: proc(size: [2]f32) {
    if box := get_box_pointer(); box != nil {
        box.cursor += {0, -size.y} + {0, -box.gap.y}
        box.content = {max(box.content.x, size.x), box.content.y + size.y + box.gap.y}
    }
}

indent :: proc(amount: f32) {
    if box := get_box_pointer(); box != nil {
        box.indent += amount
        box.cursor.x += amount
    }
}

unindent :: proc(amount: f32) {
    if box := get_box_pointer(); box != nil {
        box.indent -= amount
        box.cursor.x -= amount
    }
}
