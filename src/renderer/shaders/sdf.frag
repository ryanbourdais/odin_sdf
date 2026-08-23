#version 330 core

in vec2 v_uv;
out vec4 frag_color;

uniform vec2 u_resolution;
uniform float u_time;
uniform int u_frame;

float de(vec3 p) {
    return length(p) - 1.0;
}

void main() {
    vec2 uv = (gl_FragCoord.xy * 2.0 - u_resolution.xy) / max(u_resolution.y, 1.0);
    vec3 color = vec3(0.5 + 0.5 * uv.x, 0.5 + 0.5 * uv.y, 0.5 + 0.5 * sin(u_time));
    frag_color = vec4(color, 1.0);
}
