package main

import glm "core:math/linalg/glsl"

WORLD_UP :: [3]f32{0, 1, 0}

Camera :: struct {
    position: [3]f32,
    yaw: f32,
    pitch: f32,
    near: f32,
    far: f32,
    fov: f32,
}

init_camera :: proc(
    camera: ^Camera,
    position := [3]f32{},
    yaw := f32(0),
    pitch := f32(0),
    near := f32(1),
    far := f32(8192),
    fov := f32(90),
) {
    camera.position = position
    camera.yaw = yaw
    camera.pitch = pitch
    camera.near = near
    camera.far = far
    camera.fov = fov
}

get_camera_forward :: proc(camera: Camera) -> [3]f32 {
    yaw := glm.radians(camera.yaw)
    pitch := glm.radians(camera.pitch)

    return {
        -glm.sin(yaw) * glm.cos(pitch),
        glm.sin(pitch),
        -glm.cos(yaw) * glm.cos(pitch),
    }
}

get_camera_right :: proc(camera: Camera) -> [3]f32 {
    forward := get_camera_forward(camera)

    return glm.normalize(glm.cross(forward, WORLD_UP))
}

get_camera_up :: proc(camera: Camera) -> [3]f32 {
    forward := get_camera_forward(camera)
    right := get_camera_right(camera)

    return glm.cross(right, forward)
}

get_camera_projection :: proc(camera: Camera, viewport: [2]i32) -> matrix[4, 4]f32 {
    return glm.mat4Perspective(glm.radians(camera.fov), f32(viewport.x) / f32(viewport.y), camera.near, camera.far)
}

get_camera_view :: proc(camera: Camera) -> matrix[4, 4]f32 {
    return glm.mat4LookAt(camera.position, camera.position + get_camera_forward(camera), get_camera_up(camera))
}
