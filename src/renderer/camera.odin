package renderer

Camera :: struct {
    origin:  [3]f32,
    forward: [3]f32,
    right:   [3]f32,
    up:      [3]f32,
    fov_y:   f32,
}
