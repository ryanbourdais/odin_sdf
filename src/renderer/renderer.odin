package renderer

import "core:fmt"
import "core:c"

import glfw "vendor:glfw"
import gl "vendor:OpenGL"

Renderer :: struct {
    window: glfw.WindowHandle,
    width: i32,
    height: i32,

    shader_program: u32,
    fullscreen_vao: u32,

    resolution_location: i32,
    time_location: i32,
    frame_location: i32,

    start_time: f64,
    frame_index: i32,
}

framebuffer_size_callback :: proc "c" (window: glfw.WindowHandle, width, height: c.int) {
    gl.Viewport(0, 0, cast(i32)width, cast(i32)height)
}

init :: proc(width, height: i32, title: cstring) -> (Renderer, bool) {
    r := Renderer {
        width  = width,
        height = height,
    }

    if !glfw.Init() {
        fmt.eprintln("Failed to initialize GLFW")
        return r, false
    }

    glfw.WindowHint(glfw.CONTEXT_VERSION_MAJOR,3)
    glfw.WindowHint(glfw.CONTEXT_VERSION_MINOR,3)
    glfw.WindowHint(glfw.OPENGL_PROFILE, glfw.OPENGL_CORE_PROFILE)
    glfw.WindowHint(glfw.OPENGL_FORWARD_COMPAT, true)

    r.window = glfw.CreateWindow(
        cast(c.int)width,
        cast(c.int)height,
        title,
        nil,
        nil,
    )

    if r.window == nil {
        fmt.eprintln("Failed to create GLFW window")
        glfw.Terminate()
        return r, false
    }

    glfw.MakeContextCurrent(r.window)
    glfw.SwapInterval(1)

    gl.load_up_to(3, 3, glfw.gl_set_proc_address)

    glfw.SetFramebufferSizeCallback(r.window, framebuffer_size_callback)

    fmt.println("OpenGL Vendor: ", gl.GetString(gl.VENDOR))
    fmt.println("OpenGL Renderer: ", gl.GetString(gl.RENDERER))
    fmt.println("OpenGL Version: ", gl.GetString(gl.VERSION))

    fb_width, fb_height := glfw.GetFramebufferSize(r.window)
    gl.Viewport(0, 0, cast(i32)fb_width, cast(i32)fb_height)
    
    ok: bool
    r.shader_program, ok = load_shader_program(DEFAULT_SHADER_PATHS)
    if !ok {
        fmt.eprintln("Failed to load shader program")
        glfw.DestroyWindow(r.window)
        glfw.Terminate()
        return r, false
    }

    r.resolution_location = gl.GetUniformLocation(r.shader_program, "u_resolution")
    r.time_location = gl.GetUniformLocation(r.shader_program, "u_time")
    r.frame_location = gl.GetUniformLocation(r.shader_program, "u_frame")

    r.start_time = glfw.GetTime()
    r.frame_index = 0

    gl.GenVertexArrays(1, &r.fullscreen_vao)
    
    return r, true
}

should_close :: proc(r: ^Renderer) -> bool {
    return bool(glfw.WindowShouldClose(r.window))
}

poll_events :: proc() {
    glfw.PollEvents()
}

handle_input :: proc(r: ^Renderer) {
    if glfw.GetKey(r.window, glfw.KEY_ESCAPE) == glfw.PRESS {
        glfw.SetWindowShouldClose(r.window, true)
    }
}

upload_frame_uniforms :: proc(r: ^Renderer) {
    fb_width, fb_height := glfw.GetFramebufferSize(r.window)
    elapsed := glfw.GetTime() - r.start_time

    gl.Uniform2f(
        r.resolution_location,
        cast(f32)fb_width,
        cast(f32)fb_height,
    )

    gl.Uniform1f(r.time_location, cast(f32)elapsed)
    gl.Uniform1i(r.frame_location, r.frame_index)
}

render_frame :: proc(r: ^Renderer) {
    gl.ClearColor(0.08, 0.10, 0.14, 1.0)
    gl.Clear(gl.COLOR_BUFFER_BIT)

    gl.UseProgram(r.shader_program)
    upload_frame_uniforms(r)

    gl.BindVertexArray(r.fullscreen_vao)
    gl.DrawArrays(gl.TRIANGLES, 0, 3)
    gl.BindVertexArray(0)

    r.frame_index += 1
}

present :: proc(r: ^Renderer) {
    glfw.SwapBuffers(r.window)
}

shutdown :: proc(r: ^Renderer) {
    if r.fullscreen_vao != 0 {
        gl.DeleteVertexArrays(1, &r.fullscreen_vao)
        r.fullscreen_vao = 0
    }

    if r.shader_program != 0 {
        gl.DeleteProgram(r.shader_program)
        r.shader_program = 0
    }

    if r.window != nil {
        glfw.DestroyWindow(r.window)
        r.window = nil
    }

    glfw.Terminate()
}
