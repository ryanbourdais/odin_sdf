package renderer

import "core:fmt"
import "core:c"
import "core:math"

import glfw "vendor:glfw"
import gl "vendor:OpenGL"

Renderer :: struct {
    window: glfw.WindowHandle,
    width:          i32,
    height:         i32,

    shader_program: u32,
    fullscreen_vao: u32,

    resolution_location: i32,
    time_location:       i32,
    frame_location:      i32,

    start_time:     f64,
    frame_index:    i32,

    camera_origin:  [3]f32,
    camera_forward: [3]f32,
    camera_right:   [3]f32,
    camera_up:      [3]f32,
    camera_fov_y:   f32,

    camera_origin_location:     i32,
    camera_forward_location:    i32,
    camera_right_location:      i32,
    camera_up_location:         i32,
    camera_fov_y_location:      i32,

    yaw: f32,
    pitch: f32,

    mouse_last_x: f64,
    mouse_last_y: f64,
    mouse_initialized: bool,
    mouse_sensitivity: f32,
    
    last_frame_time: f64,
    dt: f32,
}

framebuffer_size_callback :: proc "c" (window: glfw.WindowHandle, width, height: c.int) {
    gl.Viewport(0, 0, cast(i32)width, cast(i32)height)
}

update_timing :: proc(r: ^Renderer) {
    now := glfw.GetTime()
    r.dt = cast(f32)(now - r.last_frame_time)
    r.last_frame_time = now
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

    r.camera_origin_location = gl.GetUniformLocation(r.shader_program, "u_camera_origin")
    r.camera_forward_location = gl.GetUniformLocation(r.shader_program, "u_camera_forward")
    r.camera_right_location = gl.GetUniformLocation(r.shader_program, "u_camera_right")
    r.camera_up_location = gl.GetUniformLocation(r.shader_program, "u_camera_up")
    r.camera_fov_y_location = gl.GetUniformLocation(r.shader_program, "u_fov_y")

    r.camera_origin = [3]f32{0.0, 0.0, 4.0}
    r.camera_forward = [3]f32{0.0, 0.0, -1.0}
    r.camera_right = [3]f32{1.0, 0.0, 0.0}
    r.camera_up = [3]f32{0.0, 1.0, 0.0}
    r.camera_fov_y = 1.5
    
    r.yaw = -1.57079632679
    r.pitch = 0.0
    r.mouse_sensitivity = 0.002

    update_camera_basis_from_angles(&r)

    glfw.SetInputMode(r.window, glfw.CURSOR, glfw.CURSOR_DISABLED)
    r.mouse_last_x, r.mouse_last_y = glfw.GetCursorPos(r.window)
    r.mouse_initialized = true

    r.start_time = glfw.GetTime()
    r.last_frame_time = r.start_time
    r.dt = 0.0

    gl.GenVertexArrays(1, &r.fullscreen_vao)
    
    return r, true
}

should_close :: proc(r: ^Renderer) -> bool {
    return bool(glfw.WindowShouldClose(r.window))
}

poll_events :: proc() {
    glfw.PollEvents()
}

normalize3 :: proc(v: [3]f32) -> [3]f32 {
    len := math.sqrt(v[0]*v[0] + v[1]*v[1] + v[2]*v[2])
    if len <= 0.00001 {
        return [3]f32{0.0, 0.0, 0.0}
    }

    return [3]f32{v[0] / len, v[1] / len, v[2] / len}
}

cross3 :: proc(a, b:  [3]f32) -> [3]f32 {
    return [3]f32{
        a[1]*b[2] - a[2]*b[1],
        a[2]*b[0] - a[0]*b[2],
        a[0]*b[1] - a[1]*b[0],
    }
}

update_mouse_look :: proc(r: ^Renderer) {
    x, y := glfw.GetCursorPos(r.window)

    if !r.mouse_initialized {
        r.mouse_last_x = x
        r.mouse_last_y = y
        r.mouse_initialized = true
        return
    }
    
    dx := cast(f32)(x - r.mouse_last_x)
    dy := cast(f32)(r.mouse_last_y - y)

    r.mouse_last_x = x
    r.mouse_last_y = y

    r.yaw += dx * r.mouse_sensitivity
    r.pitch += dy * r.mouse_sensitivity

    pitch_limit: f32 = 1.5
    if r.pitch > pitch_limit {
        r.pitch = pitch_limit
    }
    if r.pitch < -pitch_limit {
        r.pitch = -pitch_limit
    }

    update_camera_basis_from_angles(r)
}

update_camera_basis_from_angles :: proc(r: ^Renderer) {
    cp := math.cos(r.pitch)

    forward := [3]f32{
        cp * math.cos(r.yaw),
        math.sin(r.pitch),
        cp * math.sin(r.yaw),
    }

    world_up := [3]f32{0.0, 1.0, 0.0}

    r.camera_forward = normalize3(forward)
    r.camera_right = normalize3(cross3(r.camera_forward, world_up))
    r.camera_up = normalize3(cross3(r.camera_right, r.camera_forward))
}

move_camera :: proc(r: ^Renderer, direction: [3]f32, amount: f32) {
    r.camera_origin[0] += direction[0] * amount
    r.camera_origin[1] += direction[1] * amount
    r.camera_origin[2] += direction[2] * amount
}

handle_input :: proc(r: ^Renderer) {
    if glfw.GetKey(r.window, glfw.KEY_ESCAPE) == glfw.PRESS {
        glfw.SetWindowShouldClose(r.window, true)
    }

    update_mouse_look(r)

    move_speed: f32 = 3.0 * r.dt

    if glfw.GetKey(r.window, glfw.KEY_W) == glfw.PRESS {
        move_camera(r, r.camera_forward, move_speed)
    }

    if glfw.GetKey(r.window, glfw.KEY_S) == glfw.PRESS {
        move_camera(r, r.camera_forward, -move_speed)
    }

    if glfw.GetKey(r.window, glfw.KEY_D) == glfw.PRESS {
        move_camera(r, r.camera_right, move_speed)
    }

    if glfw.GetKey(r.window, glfw.KEY_A) == glfw.PRESS {
        move_camera(r, r.camera_right, -move_speed)
    }

    if glfw.GetKey(r.window, glfw.KEY_E) == glfw.PRESS {
        move_camera(r, r.camera_up, move_speed)
    }

    if glfw.GetKey(r.window, glfw.KEY_Q) == glfw.PRESS {
        move_camera(r, r.camera_up, -move_speed)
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

    gl.Uniform3f(
        r.camera_origin_location,
        r.camera_origin[0],
        r.camera_origin[1],
        r.camera_origin[2],
    )

    gl.Uniform3f(
        r.camera_forward_location,
        r.camera_forward[0],
        r.camera_forward[1],
        r.camera_forward[2],
    )
    gl.Uniform3f(
        r.camera_right_location,
        r.camera_right[0],
        r.camera_right[1],
        r.camera_right[2],
    )

    gl.Uniform3f(
        r.camera_up_location,
        r.camera_up[0],
        r.camera_up[1],
        r.camera_up[2],
    )

    gl.Uniform1f(r.camera_fov_y_location, r.camera_fov_y)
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
