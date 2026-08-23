#version 330 core

in vec2 v_uv;
out vec4 frag_color;

uniform vec2 u_resolution;
uniform float u_time;
uniform int u_frame;

uniform vec3 u_camera_origin;
uniform vec3 u_camera_forward;
uniform vec3 u_camera_right;
uniform vec3 u_camera_up;
uniform float u_fov_y;

// Raymarch tuning knobs. Monthly distance estimators often need these adjusted.
const int MAX_STEPS = 64;
const float MAX_DISTANCE = 80.0;
const float HIT_EPSILON = 0.003;
const float NORMAL_EPSILON = 0.003;
const float STEP_SCALE = 1.0;

// Monthly SDF algorithm block. Replace this section for each SDF-of-the-month prompt.
#define rot(a) mat2(cos(a), sin(a), -sin(a), cos(a))

float hash(float x) {
    return fract(sin(x * 234.123 + 156.2));
}

float lpNorm(vec3 p, float n) {
    p = pow(abs(p), vec3(n));
    return pow(p.x + p.y + p.z, 1.0 / n);
}

float de(vec3 p) {
    vec2 id = floor(p.xz);
    p.xz = mod(p.xz, 1.0) - 0.5;
    p.y = abs(p.y) - 0.5;
    p.y = abs(p.y) - 0.5;
    p.xy *= rot(hash(dot(id, vec2(12.3, 46.7))));
    p.yz *= rot(hash(dot(id, vec2(32.9, 76.2))));

    float s = 1.0;
    for (int i = 0; i < 6; i++) {
        float r2 = 1.2 / pow(lpNorm(p.xyz, 5.0), 1.5);
        p -= 0.1;
        p *= r2;
        s *= r2;
        p = p - 2.0 * round(p / 2.0);
    }

    return 0.6 * dot(abs(p), normalize(vec3(1.0, 2.0, 3.0))) / s - 0.002;
}

// Renderer support code. Keep this stable unless changing the lighting/rendering model.
vec3 estimate_normal(vec3 p) {
    float e = NORMAL_EPSILON;
    return normalize(vec3(
                de(p + vec3(e, 0.0, 0.0)) - de(p - vec3(e, 0.0, 0.0)),
                de(p + vec3(0.0, e, 0.0)) - de(p - vec3(0.0, e, 0.0)),
                de(p + vec3(0.0, 0.0, e)) - de(p - vec3(0.0, 0.0, e))
            ));
}

float raymarch(vec3 ro, vec3 rd) {
    float t = 0.0;

    for (int i = 0; i < MAX_STEPS; i++) {
        vec3 p = ro + rd * t;
        float d = de(p);

        if (d < HIT_EPSILON) {
            return t;
        }

        if (t > MAX_DISTANCE) {
            break;
        }

        t += max(d * STEP_SCALE, HIT_EPSILON);
    }
    return -1.0;
}

float ambient_occlusion(vec3 p, vec3 n) {
    float occ = 0.0;
    float scale = 1.0;

    for (int i = 1; i <= 5; i++) {
        float h = 0.015 * float(i);
        float d = de(p + n * h);
        occ += (h - d) * scale;
        scale *= 0.7;
    }
    return clamp(1.0 - occ * 3.0, 0.0, 1.0);
}

float soft_shadow(vec3 ro, vec3 rd, float mint, float maxt) {
    float res = 1.0;
    float t = mint;

    for (int i = 0; i < 32; i++) {
        float h = de(ro + rd * t);
        if (h < HIT_EPSILON) {
            return 0.0;
        }

        res = min(res, 12.0 * h / t);
        t += clamp(h, 0.02, 0.2);

        if ( t > maxt) {
            break;
        }
    }
    return clamp(res, 0.0, 1.0);
}

void main() {
    vec2 uv = (gl_FragCoord.xy * 2.0 - u_resolution.xy) / max(u_resolution.y, 1.0);

    vec3 ro = u_camera_origin;
    vec3 rd = normalize(
            u_camera_forward +
            uv.x * u_camera_right * u_fov_y +
            uv.y * u_camera_up * u_fov_y
        );

    float t = raymarch(ro, rd);

    if (t < 0.0) {
        frag_color = vec4(0.02, 0.03, 0.05, 1.0);
        return;
    }

    vec3 p = ro + rd * t;
    vec3 n = estimate_normal(p);

    vec3 light_dir = normalize(vec3(0.35, 0.85, 0.25));
    float diffuse = max(dot(n, light_dir), 0.0);

    float ao = ambient_occlusion(p, n);
    float shadow = soft_shadow(p + n * HIT_EPSILON * 4.0, light_dir, 0.02, 8.0);

    vec3 view_dir = normalize(ro - p);
    vec3 half_dir = normalize(light_dir + view_dir);

    float spec = pow(max(dot(n, half_dir), 0.0), 24.0) * 0.25;
    float wrap = max(dot(n, light_dir) * 0.5 + 0.5, 0.0);

    vec2 cell_p = fract(p.xz) - 0.5;
    float radial = length(cell_p) * 2.0;
    float bloom = smoothstep(1.0, 0.0, radial);
    float petal = 0.5 + 0.5 * sin(atan(cell_p.y, cell_p.x) * 6.0 + radial * 8.0);

    float grain =
        0.5 +
        0.5 * sin(p.x * 17.0 + p.y * 23.0 + p.z * 19.0);

    float vein = smoothstep(0.45, 0.55, sin(atan(cell_p.y, cell_p.x) * 12.0 + radial * 18.0));

    float rim = pow(1.0 - max(dot(n, -rd), 0.0), 2.0);

    // Art direction block. Tune this per scene without changing the distance estimator.
    vec3 leaf_shadow = vec3(0.035, 0.075, 0.045);
    vec3 leaf_green = vec3(0.16, 0.34, 0.09);
    vec3 warm_green = vec3(0.36, 0.46, 0.14);
    vec3 petal_gold = vec3(0.95, 0.55, 0.16);
    vec3 petal_orange = vec3(0.85, 0.28, 0.08);

    vec3 leaf = mix(leaf_green, warm_green, bloom * 0.55);
    vec3 flower = mix(petal_orange, petal_gold, petal);
    vec3 base = mix(leaf, flower, bloom * 0.85);
    
    base *= 0.85 + grain * 0.25;
    base = mix(base, petal_gold, vein * bloom * 0.18);

    vec3 color = base * (0.12 + wrap * 0.45 * ao + diffuse * shadow * 0.85);
    color += petal_gold * spec * shadow * bloom;
    color += vec3(0.9, 0.35, 0.08) * rim * bloom * 0.2;
    color *= mix(0.25, 1.0, ao);

    float fog = smoothstep(8.0, MAX_DISTANCE, t);
    color = mix(color, vec3(0.035, 0.055, 0.05), fog);

    color = color / (color + vec3(1.0));
    color = pow(color, vec3(1.0 / 2.2));
    frag_color = vec4(color, 1.0);
}
