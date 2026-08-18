package game

import glm "core:math/linalg/glsl"

M_SENSITIVITY :: f32(3)
M_YAW_SPEED :: f32(0.022)
M_PITCH_SPEED :: f32(0.022)

PL_NOCLIP_SPEED :: f32(100)

Player :: struct {
    position: [3]f32,
    camera: Camera,
}

init_player :: proc(player: ^Player) {
    init_camera(&player.camera)
}

rotate_player_camera :: proc(player: ^Player, input: Player_Input) {
    player.camera.yaw -= input.yaw * M_YAW_SPEED * M_SENSITIVITY
    player.camera.pitch = glm.clamp(player.camera.pitch - input.pitch * M_PITCH_SPEED * M_SENSITIVITY, -89, 89)
}

move_player_noclip :: proc(player: ^Player, input: Player_Input, tick_rate: f32) {
    speed := PL_NOCLIP_SPEED * tick_rate

    player.position += get_camera_forward(player.camera) * input.dir.z * speed
    player.position += get_camera_right(player.camera) * input.dir.x * speed
}

update_player_movement :: proc(player: ^Player, input: Player_Input, tick_rate: f32) {
    move_player_noclip(player, input, tick_rate)

    player.camera.position = player.position
}
