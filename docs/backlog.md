# Backlog

## Current Milestone: Odin OpenGL SDF Foundation

Goal: build a small Odin/OpenGL application that renders shared SDF-of-the-month algorithms through a fullscreen raymarching fragment shader.

Architecture direction:

- Use `Bour-Engine` as an ownership-boundary reference, not as a code coupling target.
- Use Odin as the implementation language.
- Use GLFW for window/input/OpenGL context creation.
- Use Odin's `vendor:OpenGL` package for OpenGL bindings/loading.
- Keep the first renderer as a fullscreen shader playground.
- Keep the project shader-first: most monthly work should happen inside `sdf.frag`.
- Main-line the shading model toward lightweight PBR instead of expanding ad hoc Phong/Blinn-Phong lighting.
- Treat a 2019 MacBook iGPU as the primary performance constraint; prefer measurable shader-cost reductions before adding heavier effects.

## Milestone Exit Criteria

Odin OpenGL SDF Foundation is complete when:

- The project has clear modules for app loop, renderer, input, shader loading, camera, and utilities.
- The app opens a GLFW window.
- OpenGL function loading succeeds and version/vendor/renderer info prints.
- The renderer clears and presents the window.
- A fullscreen triangle renders.
- A fragment shader raymarches a simple SDF sphere.
- The shader receives time, resolution, and camera data.
- The August SDF algorithm can replace the sphere `de(vec3 p)` function.

## Deliverable Set 0: Rename And Direction

Suggested branch: `docs-odin-opengl-direction`

Goal: make the project direction explicit and stop treating `vulkan_sdf` as the conceptual project name.

Tasks:

- [X] Decide to use OpenGL instead of Vulkan.
- [X] Decide to use Odin instead of C/C++.
- [X] Update scaffold to Odin/OpenGL.
- [X] Update backlog to Odin/OpenGL.
- [X] Rename top-level directory/repo from `vulkan_sdf` to `odin_sdf_lab`.
- [X] Update any future build/run docs to use `odin_sdf_lab`.

## Deliverable Set 1: Odin Project Skeleton

Suggested branch: `feat-odin-skeleton`

Goal: create the smallest Odin project layout that can build and run.

Exit criteria:

- `odin run src` builds an executable.
- `main.odin` calls into an app module.
- A `build/` output path exists or is documented.
- The project layout does not fight Odin package rules.

Tasks:

- [X] Add `src/main.odin`.
- [X] Add app loop module.
- [X] Add renderer module.
- [X] Add input module.
- [X] Add utility/file-loading module.
- [X] Add `src/renderer/shaders`.
- [X] Add a tiny build/run command to docs.

## Deliverable Set 2: Window And OpenGL Context

Suggested branch: `feat-odin-window-gl`

Goal: create a GLFW window and initialize OpenGL through Odin's vendor packages.

Exit criteria:

- GLFW initializes.
- A window opens and closes cleanly.
- OpenGL context is current.
- OpenGL procedures load successfully.
- OpenGL version/vendor/renderer strings print.
- Framebuffer resize updates `glViewport`.

Tasks:

- [X] Import and initialize `vendor:glfw`.
- [X] Set OpenGL context window hints.
- [X] Create/destroy the GLFW window.
- [X] Make the OpenGL context current.
- [X] Load OpenGL procedures through `vendor:OpenGL`.
- [X] Add framebuffer resize callback.
- [X] Add vsync option.

## Deliverable Set 3: Clear And Present

Suggested branch: `feat-clear-present`

Goal: prove the frame loop can draw and present every frame.

Exit criteria:

- App polls events.
- Renderer clears the framebuffer.
- Window presents through swap buffers.
- Escape closes the app.
- A basic frame timer exists.

Tasks:

- [X] Add app frame loop.
- [X] Add input polling/callback path.
- [X] Add renderer clear function.
- [X] Add window present function.
- [X] Add Escape-to-close handling.
- [X] Add frame timing.
- [ ] Add optional FPS title update.

## Deliverable Set 4: Fullscreen Shader Pass

Suggested branch: `feat-fullscreen-shader-pass`

Goal: render a fullscreen primitive and move the interesting work into `sdf.frag`.

Exit criteria:

- Vertex shader generates or receives fullscreen primitive positions.
- Fragment shader renders a UV/debug gradient.
- Shader compile/link errors print useful logs.
- The renderer uses one shader program.

Tasks:

- [X] Add `src/renderer/shaders/fullscreen.vert`.
- [X] Add `src/renderer/shaders/sdf.frag`.
- [X] Add shader source loading.
- [X] Add shader compile/link helpers.
- [X] Add fullscreen triangle VAO setup.
- [X] Draw the fullscreen pass.

## Deliverable Set 4A: Shader Uniform Upload

Suggested branch: `feat-shader-uniform-upload`

Goal: make the fullscreen shader pass deterministic by uploading the uniforms `sdf.frag` already expects instead of relying on default zero values.

Exit criteria:

- `u_resolution` receives the current framebuffer size every frame.
- `u_time` receives elapsed time in seconds.
- `u_frame` increments once per rendered frame.
- The yellow/flat-color behavior is replaced by a resolution-correct debug gradient.
- Uniform locations are cached or otherwise kept simple and explicit.

Tasks:

- [X] Add renderer fields for `u_resolution`, `u_time`, and `u_frame` uniform locations.
- [X] Query uniform locations after shader program creation.
- [X] Track frame index in renderer or app state.
- [X] Track elapsed time from app startup.
- [X] Upload uniforms before drawing the fullscreen triangle.
- [X] Verify resizing keeps the gradient normalized to the window.

## Deliverable Set 5: SDF Raymarcher V0

Suggested branch: `feat-sdf-raymarcher-v0`

Goal: establish the shader convention that makes monthly SDF algorithms easy to drop in, inspect, and tune.

Exit criteria:

- `float de(vec3 p)` is the scene distance-estimator entry point.
- A sphere SDF renders.
- Normals are estimated in the shader.
- Basic lighting makes form readable.
- Uniforms provide resolution, time, frame index, and camera basis.
- Camera can move with WASD and mouse look.

Tasks:

- [X] Define uniform names and CPU upload path.
- [X] Add CPU-side camera state and basis generation.
- [X] Add input-driven camera movement.
- [X] Implement raymarch loop.
- [X] Implement normal estimation.
- [X] Implement basic diffuse/specular lighting.
- [X] Add conservative step-scale controls for distance estimators.

## Deliverable Set 5A: Camera Uniforms And Movement

Suggested branch: `feat-camera-uniforms-movement`

Goal: move the camera out of hardcoded shader constants and into CPU-owned state so SDF scenes can be inspected interactively.

Exit criteria:

- Renderer owns or receives camera origin, basis vectors, and FOV.
- Shader receives camera uniforms for origin, forward, right, up, and FOV.
- WASD moves the camera relative to its basis.
- Mouse-look or a simpler first-pass keyboard-look path can rotate the camera.
- The sphere remains visible and inspectable through the uploaded camera.

Tasks:

- [X] Add camera uniform declarations to `sdf.frag`.
- [X] Add camera uniform locations to `Renderer`.
- [X] Add a CPU-side camera struct/state.
- [X] Upload camera uniforms every frame.
- [X] Replace hardcoded `ro`/`rd` in `sdf.frag` with camera uniforms.
- [X] Add first-pass keyboard movement.
- [X] Add first-pass mouse look or defer with a documented reason.

Completed movement slice:

- [X] Add WASD plus Q/E camera translation using the existing camera basis vectors.

Completed timing slice:

- [X] Add frame delta timing and scale camera movement by `dt`.

Decision:

- [X] Use mouse look rather than keyboard yaw/pitch for first-pass camera rotation.

Current next task:

- [X] Add mouse-look camera rotation using GLFW cursor capture.
- [X] Add conservative step-scale controls for distance estimators.
- [X] Add August `rot`, `hash`, `lpNorm`, and `de` functions.
- [ ] Tune August shader performance for laptop GPUs.
- [X] Add a lower-cost prior-month SDF formula as an alternate scene.
- [ ] Start lightweight PBR material model for SDF surfaces.
- [ ] Add a laptop/iGPU performance plan, including CPU-offload experiments where appropriate.

Performance tuning notes:

- [X] Prefer the fast-preview raymarch constants before reducing the August algorithm loop count.
- [X] Avoid disabling normal estimation as the default preview path because it removes too much visual value.
- [ ] Tune `MAX_DISTANCE` down to reduce raymarch work while keeping the structure inspectable.
- [X] Add a warmer miniature/backyard color grade for still renders.
- [X] Add tone mapping and gamma correction for still-render color response.
- [X] Add organic material variation using cell-local radial/petal fields, normals, and surface position.
- [ ] Avoid further Phong/Blinn-Phong expansion; next shading work should feed into a PBR-style material model.

## Deliverable Set 6: August Prompt Integration

Suggested branch: `feat-august-sdf-prompt`

Goal: prove the renderer can host a shared SDF-of-the-month algorithm.

Exit criteria:

- August helper functions are integrated into `sdf.frag`.
- The August `de(vec3 p)` replaces the sphere.
- Camera defaults frame the structure.
- Step scale and max-step constants are easy to tune.
- The shader remains isolated enough that the next monthly algorithm can replace only the SDF section.

Tasks:

- [X] Add August `rot`, `hash`, `lpNorm`, and `de` functions.
- [ ] Tune camera origin/direction/FOV.
- [ ] Tune max distance, hit epsilon, step count, and safety factor.
- [ ] Add a fast-preview preset for expensive monthly distance estimators.
- [X] Add an art-direction pass for color palettes and still-image output.
- [X] Add AO/shadow/tone-map lighting pass before considering full PBR.
- [X] Add a short note documenting which shader block gets swapped each month.

## Deliverable Set 6A: Alternate Prior-Month SDF

Suggested branch: `feat-prior-month-sdf-alt`

Goal: add a prior-month SDF algorithm that is friendlier to limited hardware than the August formula while preserving the shader-lab workflow.

Exit criteria:

- A selected prior-month `de(vec3 p)` replaces the August block cleanly.
- The selected formula uses the existing raymarch, camera, lighting, AO, and tone-map pipeline.
- Raymarch constants are tuned for interactive inspection on the current laptop.
- The previous August formula remains easy to recover from git history or documentation.

Tasks:

- [X] Swap in the fold/inversion prior-month SDF with no trigonometric calls.
- [X] Move any macro-style fold helper into a GLSL helper function.
- [ ] Tune `MAX_STEPS`, `MAX_DISTANCE`, and `HIT_EPSILON` for the alternate formula.
- [ ] Adjust the art-direction block toward an organic rock palette for the alternate formula.

## Deliverable Set 7: Lightweight SDF PBR

Suggested branch: `feat-lightweight-sdf-pbr`

Goal: replace the current ad hoc diffuse/spec/rim lighting stack with a compact PBR-style material model suitable for SDF stills.

Exit criteria:

- Shading uses named material inputs: albedo, roughness, metallic, specular/F0, AO, and emission where useful.
- Direct lighting uses a lightweight microfacet BRDF rather than adding more Phong/Blinn-Phong terms.
- Existing AO, soft shadow, tone mapping, and gamma correction are retained or adapted.
- Organic palette variation feeds material parameters instead of only final color.
- The shader remains understandable enough for monthly SDF algorithm swaps.

Tasks:

- [ ] Add material parameter block in `main` for albedo, roughness, metallic, F0, and emission.
- [ ] Add Schlick Fresnel helper.
- [ ] Add GGX normal distribution helper.
- [ ] Add Smith/Schlick geometry helper.
- [ ] Replace current specular/rim additions with a compact Cook-Torrance direct-light function.
- [ ] Keep diffuse energy roughly balanced with specular response.
- [ ] Re-tune tone mapping after PBR conversion.

## Deliverable Set 8: Laptop/iGPU Performance Plan

Suggested branch: `perf-igpu-sdf-paths`

Goal: make the renderer usable on the current 2019 MacBook/iGPU setup by reducing fragment-shader pressure and evaluating CPU-side alternatives where they make sense.

Exit criteria:

- The renderer has a documented fast-preview path for expensive SDF algorithms.
- Shader cost is reduced before adding new visual effects.
- Performance knobs are named and easy to tune per monthly algorithm.
- CPU-side experiments are scoped to tasks where the CPU can reduce GPU work instead of duplicating expensive per-pixel raymarching.

Tasks:

- [ ] Add an internal low-resolution render target and upscale to the window.
- [ ] Add quality presets for `MAX_STEPS`, `MAX_DISTANCE`, AO samples, shadow samples, and normal epsilon.
- [ ] Add a cheap lighting mode that keeps normals but disables AO/shadow for navigation.
- [ ] Evaluate CPU-generated proxy bounds or tiles to skip empty-space raymarching.
- [ ] Evaluate CPU preview rendering only for still/offline output, not interactive camera movement.
- [ ] Document which monthly formulas are GPU-heavy and why.

## Deferred

- Vulkan backend.
- C or C++ rewrite.
- Dear ImGui editor.
- Scene/ECS system.
- Model loading.
- Textures/material library.
- Compute shader SDF workflows.
- CPU meshing of SDFs.
- Full offline CPU raymarch renderer.
- SDF collision.
- Shader hot reload beyond manual rebuild/restart.
- RenderDoc capture workflow.
