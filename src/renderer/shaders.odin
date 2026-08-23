package renderer

import gl "vendor:OpenGL"

Shader_Paths :: struct {
    vertex:   string,
    fragment: string,
}

DEFAULT_SHADER_PATHS :: Shader_Paths {
    vertex   = "src/renderer/shaders/fullscreen.vert",
    fragment = "src/renderer/shaders/sdf.frag",
}

load_shader_program :: proc(paths: Shader_Paths) -> (program: u32, ok: bool) {
    return gl.load_shaders_file(paths.vertex, paths.fragment)
}
