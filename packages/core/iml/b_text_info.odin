package iml

Text_Info :: struct {
    box_width: f32,
    box_height: f32,
    line_height: f32,
    line_count: i32,
}

get_text_info :: proc(text: string, font: ^Font, font_size: f32, line_height: f32 = -1) -> (info: Text_Info) {
    scale := font_size / font.em_size

    line_width: f32 = 0
    info.line_count = 1

    for char in text {
        if char == '\n' {
            info.box_width = max(info.box_width, line_width)
            line_width = 0
            info.line_count += 1

            continue
        }

        glyph, ok := get_font_glyph(font, i32(char))

        if !ok {
            continue
        }

        line_width += glyph.advance * scale
    }

    info.box_width = max(info.box_width, line_width)

    if line_height > 0 {
        info.line_height = line_height
    } else {
        info.line_height = (font.ascender - font.descender) * scale
    }

    info.box_height = info.line_height * f32(info.line_count)

    return
}
