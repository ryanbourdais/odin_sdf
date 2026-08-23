package app

import renderer "../renderer"

run :: proc() {
    r, ok := renderer.init(1280, 720, "odin_sdf_lab")
    if !ok {
        return
    }
    defer renderer.shutdown(&r)

    for !renderer.should_close(&r) {
        renderer.poll_events()
        renderer.update_timing(&r)
        renderer.handle_input(&r)
        renderer.render_frame(&r)
        renderer.present(&r)
    }
}
