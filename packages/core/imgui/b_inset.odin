package imgui

Inset :: struct {
    left: f32,
    right: f32,
    bottom: f32,
    top: f32,
}

inset_left :: proc(left: f32) -> Inset {
    return {left = left}
}

inset_right :: proc(right: f32) -> Inset {
    return {right = right}
}

inset_bottom :: proc(bottom: f32) -> Inset {
    return {bottom = bottom}
}

inset_top :: proc(top: f32) -> Inset {
    return {top = top}
}

inset_equal :: proc(value: f32) -> Inset {
    return {
        left = value,
        right = value,
        bottom = value,
        top = value,
    }
}

inset_axial :: proc(x: f32, y: f32) -> Inset {
    return {
        left = x,
        right = x,
        bottom = y,
        top = y,
    }
}

inset_xbt :: proc(x: f32, bottom: f32, top: f32) -> Inset {
    return {
        left = x,
        right = x,
        bottom = bottom,
        top = top,
    }
}

inset_lry :: proc(left: f32, right: f32, y: f32) -> Inset {
    return {
        left = left,
        right = right,
        bottom = y,
        top = y,
    }
}

inset_custom :: proc(left: f32, right: f32, bottom: f32, top: f32) -> Inset {
    return {
        left = left,
        right = right,
        bottom = bottom,
        top = top,
    }
}

get_inset_size :: proc(inset: Inset) -> [2]f32 {
    return {inset.left + inset.right, inset.bottom + inset.top}
}
