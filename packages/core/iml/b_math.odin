package iml

import glm "core:math/linalg/glsl"

quat_rotation_dir :: proc(dir: [3]f32) -> glm.quat {
    if glm.dot(dir, WORLD_UP) < -0.9999 {
        return glm.quatAxisAngle({1, 0, 0}, glm.PI)
    }

    return glm.quatFromMat4(glm.mat4Orientation(dir, {0, 1, 0}))
}

quat_rotation_dir2 :: proc(point0: [3]f32, point1: [3]f32) -> glm.quat {
    return quat_rotation_dir(glm.normalize(point1 - point0))
}
