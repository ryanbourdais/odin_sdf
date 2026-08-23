# Odin OpenGL SDF Renderer Project Scaffold

## New Repository Name

Recommended top-level name: `odin_sdf_lab`.

Why:

- `vulkan_sdf` is now misleading.
- `opengl_sdf` is accurate but generic.
- `sdf_lab` is clean, but does not signal the language choice.
- `odin_sdf_lab` says exactly what this project is: an Odin-based SDF playground.

Other acceptable names:

- `sdf_of_the_month`
- `sdf_lab`
- `odin_raymarch`
- `shader_sdf_lab`

Default call: rename the directory/repo to `odin_sdf_lab` when convenient.

## Goal

Build a small Odin/OpenGL renderer for signed distance field and distance-estimator scenes, with enough structure to implement Graphics Programming Discord "SDF of the month" prompts as fragment-shader experiments.

The first useful target is a fullscreen shader playground:

1. Open a native window with GLFW.
2. Initialize OpenGL through Odin's vendor OpenGL package.
3. Draw a fullscreen triangle.
4. Run a GLSL fragment shader that raymarches a `de(vec3 p)` function.
5. Pass time, resolution, and camera parameters to the shader.
6. Iterate on monthly SDF prompts mostly by editing shader code.

## Architecture Direction

Use `Bour-Engine` as a reference for ownership boundaries, but do not tightly couple to it:

- Thin entry point.
- App/engine coordinator owns startup, frame loop, timing, input, and renderer calls.
- Renderer owns OpenGL resources and shader programs.
- Input module owns key/mouse state.
- Utility module owns file loading and small helpers.

Because this is Odin, keep the layout idiomatic rather than copying C file structure one-to-one.

## Local Machine Status

Checked on 2026-08-22:

- OS: macOS / Darwin on Intel x86_64.
- `odin`: installed at `/Users/ryanbourdais/odin-macos-amd64-nightly+2026-07-10//odin`.
- Odin version: `dev-2026-07-nightly:819fdc7`.
- `brew`: installed.
- `glfw`: installed through Homebrew, currently `3.5.1`.
- Vulkan SDK is installed, but this project is no longer using Vulkan.

## Language Choice

Use Odin.

Reasons:

- OpenGL has a small enough API surface that Odin is practical here.
- Odin's vendor packages include OpenGL and GLFW bindings.
- The project is shader-heavy, so language/runtime complexity should stay low.
- Odin gives a clean systems-programming workflow without CMake if the project stays small.
- This is your third or fourth renderer project, so the language experiment has learning value without carrying too much risk.

## Dependencies

Required:

- Odin compiler.
- GLFW system library.
- Odin vendor packages:
  - `vendor:glfw`
  - `vendor:OpenGL`
- GLSL shaders loaded from disk at runtime.

Optional later:

- Odin `vendor:stb/image` for screenshots or texture experiments.
- Dear ImGui only if an editor/debug UI becomes useful.
- RenderDoc or Xcode GPU tools for graphics debugging.

## Bootstrap Policy

This project should be buildable and runnable with Odin's CLI.

macOS:

```sh
brew install glfw
odin version
```

Windows:

- Install Odin from the official releases.
- Install Visual Studio 2022 "Desktop development with C++" for the linker/toolchain requirements.
- Install or provide GLFW.
- Keep `odin.exe` on PATH.

Basic build/run shape:

```sh
./build_and_run.sh
```

Equivalent direct command:

```sh
mkdir -p build
odin run src -out:build/odin_sdf_lab
```

If the project uses package-level directories under `src`, keep `src` as the root collection for the executable.

## Proposed Project Layout

```text
odin_sdf_lab/
  docs/
    backlog.md
    project_scaffold.md
  src/
    main.odin
    app/
      app.odin
      timing.odin
    renderer/
      renderer.odin
      shaders.odin
      camera.odin
      data.odin
      shaders/
        fullscreen.vert
        sdf.frag
    input/
      input.odin
    utils/
      file_reader.odin
  build/
```

Notes:

- If Odin package organization becomes awkward with nested packages, flatten early rather than fighting the compiler.
- Keep `renderer/shaders/` as plain asset files, not Odin source.
- Do not add ECS, editor, model loading, or scene persistence until the fullscreen raymarcher works.

## Renderer Shape

The renderer should draw one fullscreen triangle and let the fragment shader own the SDF raymarcher.

Fullscreen triangle is the default because:

- No vertex/index buffers beyond a tiny VAO setup are needed.
- It avoids a diagonal seam.
- It is standard for shader-toy-style passes.

## Shader Interface

Start with uniforms:

- `u_resolution`: `vec2`
- `u_time`: `float`
- `u_frame`: `int`

Then add camera uniforms:

- `u_camera_origin`: `vec3`
- `u_camera_forward`: `vec3`
- `u_camera_right`: `vec3`
- `u_camera_up`: `vec3`
- `u_fov_y`: `float`

For SDF-of-the-month work, the stable shader convention is:

```glsl
float de(vec3 p);
```

Each monthly prompt should be adapted into that function or a helper block plus that function.

## Milestones

### Milestone 0: Environment

Done when:

- `odin version` runs.
- GLFW is installed.
- A no-render Odin executable builds.

### Milestone 1: Window

Done when:

- A GLFW window opens.
- OpenGL function loading succeeds.
- OpenGL version/vendor/renderer strings print.
- The app exits cleanly.

### Milestone 2: Clear Screen

Done when:

- The renderer clears the window to a visible color.
- `glfwSwapBuffers` presents each frame.
- Framebuffer resize updates `glViewport`.

### Milestone 3: Shader Pipeline

Done when:

- Shader source loads from disk.
- Vertex and fragment shaders compile/link.
- Shader compile/link errors print useful logs.
- A fullscreen triangle renders a UV/debug gradient.

### Milestone 4: Basic Raymarcher

Done when:

- `sdf.frag` renders a sphere SDF.
- Surface normals are estimated in the shader.
- A simple directional light makes the shape readable.
- Missed rays render a background color.

### Milestone 5: Camera

Done when:

- WASD movement works.
- Mouse look works.
- Camera uniforms reach the shader.
- The sphere can be inspected from different angles.

### Milestone 6: August SDF Prompt

Done when:

- The August `de(vec3 p)` function replaces the sphere SDF.
- Marching uses a conservative step scale if the estimator overshoots.
- Camera defaults frame the generated structure.
- Shader constants are easy to tweak.

## August Prompt Integration Notes

The prompt function is written like GLSL and should map naturally into `sdf.frag`.

Keep these helpers near the top of the shader:

```glsl
#define rot(a) mat2(cos(a), sin(a), -sin(a), cos(a))

float hash(float x);
float lpNorm(vec3 p, float n);
float de(vec3 p);
```

The function appears to be a distance estimator rather than a guaranteed exact signed distance field. In the raymarch loop, use a safety factor:

```glsl
t += max(d * 0.75, 0.0005);
```

If the render shows holes, flickering, or rays passing through thin features, reduce the factor to `0.5` or increase the max step count.

## Early OpenGL Policy

Keep the first implementation deliberately plain:

- Use Odin vendor OpenGL bindings directly.
- Use GLFW only for window/input/context.
- Use Odin's built-in math where sufficient; add a small local math module only when needed.
- Use uniforms before uniform buffers.
- Use one shader program.
- Use one fullscreen pass.
- Avoid textures, meshes, framebuffer objects, editor UI, and post-processing until the raymarcher works.

## Validation Rules

Treat these as blockers:

- Shader compile/link errors.
- OpenGL function loading failure.
- OpenGL context creation failure.
- Runtime GL errors around initialization/draw code.
- Text or UI input fighting camera controls once camera input exists.

Treat these as acceptable early limitations:

- No MSAA.
- No depth buffer.
- No model loading.
- No texture loading.
- No GUI.
- No GPU timing.

## Documentation Sources

- Odin install docs: https://odin-lang.org/docs/install/
- Odin vendor OpenGL docs: https://pkg.odin-lang.org/vendor/OpenGL/
- Odin vendor GLFW docs: https://pkg.odin-lang.org/vendor/glfw/
- GLFW documentation: https://www.glfw.org/docs/latest/
