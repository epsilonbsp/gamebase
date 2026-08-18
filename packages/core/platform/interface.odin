package platform

import "base:runtime"
import hm "core:container/handle_map"

Handle :: hm.Handle64

Scancode :: enum {
    NONE = 0,

    A = 4,
    B = 5,
    C = 6,
    D = 7,
    E = 8,
    F = 9,
    G = 10,
    H = 11,
    I = 12,
    J = 13,
    K = 14,
    L = 15,
    M = 16,
    N = 17,
    O = 18,
    P = 19,
    Q = 20,
    R = 21,
    S = 22,
    T = 23,
    U = 24,
    V = 25,
    W = 26,
    X = 27,
    Y = 28,
    Z = 29,

    _1 = 30,
    _2 = 31,
    _3 = 32,
    _4 = 33,
    _5 = 34,
    _6 = 35,
    _7 = 36,
    _8 = 37,
    _9 = 38,
    _0 = 39,

    RETURN = 40,
    ESCAPE = 41,
    BACKSPACE = 42,
    TAB = 43,
    SPACE = 44,

    MINUS = 45,
    EQUALS = 46,
    LEFT_BRACKET = 47,
    RIGHT_BRACKET = 48,
    BACKSLASH = 49,
    SEMICOLON = 51,
    APOSTROPHE = 52,
    BACKTICK = 53,
    COMMA = 54,
    PERIOD = 55,
    SLASH = 56,

    CAPS_LOCK = 57,

    F1 = 58,
    F2 = 59,
    F3 = 60,
    F4 = 61,
    F5 = 62,
    F6 = 63,
    F7 = 64,
    F8 = 65,
    F9 = 66,
    F10 = 67,
    F11 = 68,
    F12 = 69,

    PRINT_SCREEN = 70,
    SCROLL_LOCK = 71,
    PAUSE = 72,
    INSERT = 73,
    HOME = 74,
    PAGE_UP = 75,
    DELETE = 76,
    END = 77,
    PAGE_DOWN = 78,

    RIGHT_ARROW = 79,
    LEFT_ARROW = 80,
    DOWN_ARROW = 81,
    UP_ARROW = 82,

    NUM_LOCK = 83,

    KP_DIVIDE = 84,
    KP_MULTIPLY = 85,
    KP_MINUS = 86,
    KP_PLUS = 87,
    KP_ENTER = 88,

    KP_1 = 89,
    KP_2 = 90,
    KP_3 = 91,
    KP_4 = 92,
    KP_5 = 93,
    KP_6 = 94,
    KP_7 = 95,
    KP_8 = 96,
    KP_9 = 97,
    KP_0 = 98,

    KP_PERIOD = 99,
    KP_EQUALS = 103,

    F13 = 104,
    F14 = 105,
    F15 = 106,
    F16 = 107,
    F17 = 108,
    F18 = 109,
    F19 = 110,
    F20 = 111,
    F21 = 112,
    F22 = 113,
    F23 = 114,
    F24 = 115,

    KP_TAB = 186,
    KP_BACKSPACE = 187,

    LEFT_CTRL = 224,
    LEFT_SHIFT = 225,
    LEFT_ALT = 226,
    LEFT_GUI = 227,
    RIGHT_CTRL = 228,
    RIGHT_SHIFT = 229,
    RIGHT_ALT = 230,
    RIGHT_GUI = 231,
}

Button :: enum {
    NONE,

    _1,
    _2,
    _3,
    _4,
    _5,
}

Keymod :: struct {
    alt: bool,
    ctrl: bool,
    shift: bool,
}

Cursor_Type :: enum {
    Default,

    Pointer,
    Text,

    Progress,
    Wait,
    Not_Allowed,

    Move,
    Resize_L,
    Resize_R,
    Resize_D,
    Resize_U,
    Resize_LD,
    Resize_LU,
    Resize_RD,
    Resize_RU,
}

Event_Type :: enum {
    Window_Focus_Gained,
    Window_Focus_Lost,
    Window_Resized,
    Window_Quit,

    Key_Down,
    Key_Up,

    Mouse_Move,
    Mouse_Down,
    Mouse_Up,
    Mouse_Wheel,

    Text_Input,
}

Event_Window_Resized :: struct {
    window_size: [2]i32,
}

Event_Key :: struct {
    scancode: Scancode,
    keymod: Keymod,
}

Event_Mouse :: struct {
    mouse_position: [2]f32,
    mouse_relative: [2]f32,
    mouse_wheel: [2]f32,
    button: Button,
    keymod: Keymod,
}

Event_Text_Input :: struct {
    text: string,
}

Event :: struct {
    type: Event_Type,
    data: union {
        Event_Window_Resized,
        Event_Key,
        Event_Mouse,
        Event_Text_Input
    }
}

Sound_Handle :: distinct Handle

get_relative_dir_path: proc() -> string
set_relative_dir_path: proc(path: string)
get_content_dir_path: proc() -> string
set_content_dir_path: proc(path: string)
get_pref_dir_path: proc(name: string) -> string
read_file: proc(path: string, allocator: runtime.Allocator) -> ([]byte, bool)
write_file: proc(path: string, data: []byte) -> bool
read_resource: proc(key: string, allocator: runtime.Allocator) -> ([]byte, bool)
write_resource: proc(key: string, data: []byte) -> bool

get_window_is_focused: proc() -> bool
get_window_is_quit: proc() -> bool
set_window_is_quit: proc(is_quit: bool)
get_window_size: proc() -> [2]i32
set_window_size: proc(size: [2]i32) -> bool

get_ticks: proc() -> u64
get_delta_time: proc() -> f32
get_elapsed_time: proc() -> f64

get_events: proc() -> []Event

is_key_held: proc(key: Scancode) -> bool

get_mouse_position: proc() -> [2]f32
is_button_held: proc(button: Button) -> bool

get_cursor_is_locked: proc() -> bool
set_cursor_is_locked: proc(is_locked: bool) -> bool
set_cursor_type: proc(cursor: Cursor_Type)

start_text_input: proc()
stop_text_input: proc()
get_clipboard: proc() -> string
set_clipboard: proc(text: string)

load_sound: proc(path: string) -> Sound_Handle
unload_sound: proc(handle: Sound_Handle)
play_effect: proc(handle: Sound_Handle)
set_effect_volume: proc(volume: f32)
play_music: proc(handle: Sound_Handle)
stop_music: proc()
set_music_volume: proc(volume: f32)
