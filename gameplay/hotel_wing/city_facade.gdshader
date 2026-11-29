shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;

// Every cuboid carries its exact mesh dimensions. Fit COMPLETE window
// bays inside the face, instead of clipping an infinite repeating grid.
uniform vec4 facade_color : source_color = vec4(0.10, 0.13, 0.17, 1.0);
uniform vec4 glass_color : source_color = vec4(0.022, 0.035, 0.055, 1.0);
uniform vec2 window_pitch = vec2(1.7, 2.8);
uniform vec2 window_size = vec2(0.60, 0.66);
uniform float lit_fraction : hint_range(0.0, 1.0) = 0.26;
uniform float light_strength : hint_range(0.0, 1.0) = 0.7;
uniform int facade_style : hint_range(0, 3) = 0;
uniform bool solid_surface = false;
uniform bool aviation_beacon = false;
instance uniform float beacon_phase = 0.0;
uniform float fog_density : hint_range(0.0, 0.1) = 0.028;
instance uniform float building_seed = 0.0;
instance uniform vec3 building_extent = vec3(6.0, 30.0, 6.0);

varying vec3 local_position;
varying vec3 local_normal;
varying vec3 world_position;

float window_random(vec2 cell, float seed) {
    return fract(sin(dot(cell, vec2(127.1, 311.7)) + seed * 17.13) * 43758.5453);
}

float rectangle(vec2 p, vec2 half_size, vec2 aa) {
    vec2 inside = 1.0 - smoothstep(half_size - aa, half_size + aa, abs(p));
    return inside.x * inside.y;
}

vec3 night_haze(vec3 direction) {
    float horizon = exp(-abs(direction.y + 0.055) * 4.2);
    return mix(vec3(0.0012, 0.0024, 0.0055), vec3(0.010, 0.018, 0.030), horizon);
}

void vertex() {
    local_position = VERTEX;
    local_normal = NORMAL;
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    vec3 n = normalize(local_normal);
    vec3 color = facade_color.rgb;
    bool side = abs(n.x) > 0.5;
    float across = side ? local_position.z : local_position.x;
    float width = side ? building_extent.z : building_extent.x;
    float height = building_extent.y;
    if (!solid_surface && abs(n.y) < 0.5 && height >= 2.5) {
        vec2 face = vec2(width, height);
        // Keep masonry returns at the corners, roof and plinth. The fitted
        // grid is centered and occupies only an integral number of bays.
        vec2 margin = vec2(min(0.36, width * 0.12), min(0.58, height * 0.16));
        vec2 usable = max(face - margin * 2.0, vec2(0.1));
        vec2 count = max(floor(usable / window_pitch), vec2(1.0));
        vec2 pitch = usable / count;
        vec2 coord = (vec2(across, local_position.y) + usable * 0.5) / pitch;
        vec2 cell = floor(coord);
        vec2 p = fract(coord) - 0.5;
        vec2 aa = clamp(fwidth(coord), vec2(0.001), vec2(0.22));
        float valid = step(0.0, cell.x) * step(0.0, cell.y) * (1.0 - step(count.x, cell.x)) * (1.0 - step(count.y, cell.y));
        float seed = building_seed + (side ? 23.0 : 0.0) + (n.x + n.z) * 3.0;
        float tone = window_random(cell + vec2(31.0, 17.0), seed);
        float occupancy = window_random(cell, seed);
        float floor_bias = window_random(vec2(0.0, cell.y), seed + 53.0);
        float lit = step(1.0 - lit_fraction * mix(0.55, 1.35, floor_bias), occupancy);

        // Dark recess shadows, understated stone courses and integral bays.
        float spandrel = smoothstep(0.36, 0.48, abs(p.y));
        float pilaster = smoothstep(0.41, 0.49, abs(p.x));
        float joint = smoothstep(0.46, 0.49, abs(fract(local_position.y / 0.65) - 0.5));
        float stone = 0.94 + 0.09 * window_random(vec2(floor(across / 0.72), floor(local_position.y / 0.65)), seed);
        color *= stone * (1.0 - 0.30 * spandrel * valid - 0.18 * pilaster * valid);
        if (facade_style == 0 || facade_style == 3) {
            color *= 1.0 - 0.13 * joint;
        }
        if (facade_style == 1) {
            color = mix(color, glass_color.rgb * 0.75, 0.36 * (1.0 - pilaster) * valid);
        }
        if (facade_style == 2) {
            color += facade_color.rgb * 0.13 * (1.0 - smoothstep(0.018, 0.04, abs(p.y + 0.40))) * valid;
        }
        if (facade_style == 3) {
            color += facade_color.rgb * 0.14 * pilaster * valid;
        }

        // All masks share the same fitted bay. Reserve enough space even
        // for the wider office frames and antialiasing at mesh boundaries.
        vec2 half_size = min(window_size * 0.5, vec2(0.40, 0.39));
        float opening = rectangle(p, half_size + vec2(0.025, 0.025), aa) * valid;
        float frame = rectangle(p, half_size, aa) * valid;
        float pane = rectangle(p, half_size - vec2(0.034, 0.025), aa) * valid;
        vec3 amber = vec3(0.34, 0.17, 0.065);
        vec3 cream = vec3(0.43, 0.32, 0.17);
        vec3 cool = vec3(0.20, 0.30, 0.43);
        vec3 lit_color = mix(amber, cream, smoothstep(0.18, 0.66, tone));
        lit_color = mix(lit_color, cool, smoothstep(0.82, 0.93, tone));
        float interior_gradient = mix(0.42, 1.0, smoothstep(-0.25, 0.24, p.y));
        float blinds = step(0.63, window_random(cell + vec2(17.0, 2.0), seed));
        float blind_height = mix(-0.04, 0.20, tone);
        float blind_mask = blinds * smoothstep(blind_height - aa.y, blind_height + aa.y, p.y);
        float detail_weight = 1.0 - smoothstep(0.035, 0.15, max(aa.x, aa.y));
        float slats = 0.90 + 0.10 * cos(p.y * 78.0);
        vec3 interior = lit_color * light_strength * (0.50 + tone * 0.50) * interior_gradient;
        interior *= mix(1.0, 0.42 + 0.25 * slats, blind_mask * detail_weight);
        // Stable curtain coverage and rare, subdued television glow.
        float curtain = step(0.73, window_random(cell + vec2(8.0, 43.0), seed));
        float curtain_side = step(0.5, window_random(cell + vec2(7.0, 9.0), seed));
        float fabric = smoothstep(0.03, 0.10, p.x * (curtain_side * 2.0 - 1.0));
        interior *= mix(1.0, 0.32, curtain * fabric * detail_weight);
        // Subtle television flicker: rare, irregular and phase-varied so it
        // never reads as a synchronized effect across the skyline.
        float tv_pick = step(0.991, window_random(cell + vec2(79.0, 101.0), seed));
        float tv_phase = tone * 23.0 + window_random(cell + vec2(3.0, 71.0), seed) * 11.0;
        float tv_time = TIME + tv_phase;
        float tv_wave = 0.60 + 0.23 * sin(tv_time * (1.35 + 0.55 * tone))
                + 0.12 * sin(tv_time * (2.55 + 0.35 * tone));
        vec3 tv_base = mix(vec3(0.06, 0.12, 0.22), vec3(0.10, 0.16, 0.26), tone);
        vec3 tv_glow = tv_base * (0.48 + 0.30 * tv_wave);
        float tv_mask = rectangle(p - vec2(0.05, -0.06), vec2(0.16, 0.12), aa);
        vec3 panes = mix(glass_color.rgb * (0.68 + 0.32 * tone), interior, lit);
        panes += tv_glow * tv_pick * tv_mask * detail_weight * (1.0 - lit * 0.7);
        float center_bar = 1.0 - smoothstep(0.014 - aa.x, 0.020 + aa.x, abs(p.x));
        float cross_bar = 1.0 - smoothstep(0.013 - aa.y, 0.021 + aa.y, abs(p.y + 0.10));
        float divisions = facade_style == 1 ? center_bar * 0.75 : max(center_bar, cross_bar * 0.65);
        panes = mix(panes, facade_color.rgb * 0.40, divisions * detail_weight);
        color = mix(color, facade_color.rgb * 0.16, opening);
        color = mix(color, facade_color.rgb * 0.70, frame);
        color = mix(color, panes, pane);
        // Directional facade shadows and local sill/overhang occlusion.
        float roof_shadow = smoothstep(height * 0.5 - 1.1, height * 0.5 - 0.12, local_position.y);
        float corner_shadow = smoothstep(width * 0.5 - 0.65, width * 0.5 - 0.05, abs(across));
        float shade = (n.x < -0.5 ? 0.44 : side ? 0.67 : n.z < 0.0 ? 0.49 : 0.82);
        color *= mix(shade * (1.0 - 0.30 * roof_shadow) * (1.0 - 0.22 * corner_shadow), 0.93, pane * lit);
        vec3 average = mix(facade_color.rgb * shade, glass_color.rgb + vec3(0.055, 0.035, 0.018) * lit_fraction, 0.26);
        color = mix(color, average, smoothstep(0.12, 0.28, max(aa.x, aa.y)) * valid);
    } else {
        color *= abs(n.y) > 0.5 ? 0.64 : (n.x < -0.5 ? 0.48 : side ? 0.68 : 0.86);
    }
    if (aviation_beacon) {
        // Slow, phase- and frequency-varied red beacon. Each high building
        // pulses independently so the skyline does not flash in unison.
        float beacon_frequency = 1.45 + 0.95 * fract(beacon_phase * 0.37 + 0.13);
        float pulse = 0.5 + 0.5 * cos(TIME * beacon_frequency + beacon_phase);
        color = mix(vec3(0.055, 0.004, 0.002), vec3(1.15, 0.05, 0.02), smoothstep(0.40, 0.92, pulse));
    }
    // Exterior-only distance + height fog. All opaque architecture,
    // rooftop props and street geometry use the same aerial perspective.
    vec3 delta = world_position - CAMERA_POSITION_WORLD;
    float distance_to_eye = length(delta);
    vec3 ray = delta / max(distance_to_eye, 0.001);
    float low_mist = 1.0 + 0.70 * exp(-max(world_position.y + 5.0, 0.0) * 0.065);
    float optical_depth = max(distance_to_eye - 12.0, 0.0) * fog_density * low_mist;
    float fog = 1.0 - exp(-optical_depth);
    ALBEDO = mix(color, night_haze(ray), fog);
}
