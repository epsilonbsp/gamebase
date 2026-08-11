package imgui

Box_Style :: struct {
    border: [2]f32,
    padding: [2]f32,
    gap: [2]f32,
}

Text_Style :: struct {
    font_size: f32,
    line_height: f32,
    font_weight: Font_Weight,
}

Action_State :: enum {
    None,
    Hover,
    Active,
}

Action_Color :: struct {
    none: u32,
    hover: u32,
    active: u32,
}

Style :: struct {
    window_box: Box_Style,
    window_box_color: u32,
    window_border_color: u32,

    text: Text_Style,
    text_color: u32,

    button_padding: [2]f32,
    button_text: Text_Style,
    button_box_color: Action_Color,
    button_text_color: Action_Color,

    label_gap: f32,
    label_text: Text_Style,
    label_color: u32,

    field_box: Box_Style,
    field_text: Text_Style,
    field_box_color: Action_Color,
    field_border_color: Action_Color,
    field_text_color: Action_Color,

    checkbox_size: f32,
    checkbox_border: f32,
    checkbox_check_size: f32,
    checkbox_box_color: Action_Color,
    checkbox_border_color: Action_Color,
    checkbox_check_color: Action_Color,
}

get_action_color :: proc(action_state: Action_State, action_color: Action_Color) -> u32 {
    switch action_state {
    case .None:
        return action_color.none
    case .Hover:
        return action_color.hover
    case .Active:
        return action_color.active
    }

    return action_color.none
}

get_default_style :: proc() -> Style {
    return {
        window_box = {
            border = {2, 2},
            padding = {4, 4},
            gap = {2, 2}
        },
        window_box_color = 0x1e1e1eff,
        window_border_color = 0x111111ff,

        text = {
            font_size = 12,
            line_height = 18,
            font_weight = .Regular,
        },
        text_color = 0xffffffff,

        button_padding = {6, 3},
        button_text = {
            font_size = 12,
            line_height = 18,
        },
        button_box_color = {
            none = 0x6f3a3aff,
            hover = 0xa85050ff,
            active = 0xd07070ff,
        },
        button_text_color = {
            none = 0xffffffff,
            hover = 0xffffffff,
            active = 0xffffffff
        },

        label_gap = 4,
        label_text = {
            font_size = 12,
            line_height = 18,
            font_weight = .Regular,
        },
        label_color = 0xddccccff,

        field_box = {
            border = {1, 1},
            padding = {4, 4},
            gap = {2, 2},
        },
        field_text = {
            font_size = 12,
            line_height = 18,
            font_weight = .Regular,
        },
        field_box_color = {
            none = 0x221111ff,
            hover = 0x4a2222ff,
            active = 0x783333ff,
        },
        field_border_color = {
            none = 0x553333ff,
            hover = 0x884c4cff,
            active = 0xae6666ff,
        },
        field_text_color = {
            none = 0xffffffff,
            hover = 0xffffffff,
            active = 0xffffffff,
        },

        checkbox_size = 18,
        checkbox_border = 1,
        checkbox_check_size = 10,
        checkbox_box_color = {
            none = 0x221111ff,
            hover = 0x4a2222ff,
            active = 0x783333ff,
        },
        checkbox_border_color = {
            none = 0x553333ff,
            hover = 0x884c4cff,
            active = 0xae6666ff,
        },
        checkbox_check_color = {
            none = 0x442222ff,
            hover = 0x803838ff,
            active = 0xaa5050ff,
        },
    }
}

style: Style

init_style :: proc() {
    style = get_default_style()
}
