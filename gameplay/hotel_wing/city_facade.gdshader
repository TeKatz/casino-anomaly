shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;

// Metre-based grid on actual building geometry. The seed belongs to each
// mesh instance; no TIME or world position, so normal loops never drift.
uniform vec4 facade_color : source_color = vec4(0.10, 0.13, 0.17, 1.0);
uniform vec4 glass_color : source_color = vec4(0.022, 0.035, 0.055, 1.0);
uniform vec4 haze_color : source_color = vec4(0.095, 0.13, 0.19, 1.0);
uniform vec2 window_pitch = vec2(1.7, 2.8);
uniform vec2 window_size = vec2(0.60, 0.66);
uniform float lit_fraction : hint_range(0.0, 1.0) = 0.26;
uniform float haze_amount : hint_range(0.0, 1.0) = 0.15;
uniform float light_strength : hint_range(0.0, 1.0) = 0.7;
// 0 masonry, 1 modern office, 2 residential, 3 art-deco stone.
uniform int facade_style : hint_range(0, 3) = 0;
instance uniform float building_seed = 0.0;

varying vec3 local_position;
varying vec3 local_normal;

float window_random(vec2 cell, float seed) {
    return fract(sin(dot(cell, vec2(127.1, 311.7)) + seed * 17.13) * 43758.5453);
}

float rectangle(vec2 p, vec2 half_size, vec2 aa) {
    vec2 inside = 1.0 - smoothstep(half_size - aa, half_size + aa, abs(p));
    return inside.x * inside.y;
}

void vertex() {
    local_position = VERTEX;
    local_normal = NORMAL;
}

void fragment() {
    vec3 n = normalize(local_normal);
    vec3 color = facade_color.rgb;
    if (abs(n.y) < 0.5) {
        bool side = abs(n.x) > 0.5;
        float across = side ? local_position.z : local_position.x;
        vec2 coord = vec2(across, local_position.y) / window_pitch;
        vec2 cell = floor(coord);
        vec2 p = fract(coord) - 0.5;
        vec2 aa = clamp(fwidth(coord), vec2(0.001), vec2(0.22));
        float seed = building_seed + (side ? 23.0 : 0.0) + (n.x + n.z) * 3.0;
        float tone = window_random(cell + vec2(31.0, 17.0), seed);
        float occupancy = window_random(cell, seed);
        float floor_bias = window_random(vec2(0.0, cell.y), seed + 53.0);
        float lit = step(1.0 - lit_fraction * mix(0.55, 1.35, floor_bias), occupancy);

        // Architectural rhythm: stone joints, concrete slab lines, or
        // narrow vertical metal mullions, depending on the building type.
        float spandrel = smoothstep(0.39, 0.47, abs(p.y));
        float pilaster = smoothstep(0.43, 0.49, abs(p.x));
        float joint = smoothstep(0.46, 0.49, abs(fract(local_position.y / 0.65) - 0.5));
        float stone = 0.91 + 0.13 * window_random(vec2(floor(across / 0.72), floor(local_position.y / 0.65)), seed);
        color *= stone * (1.0 - 0.23 * spandrel - 0.12 * pilaster);
        if (facade_style == 0 || facade_style == 3) {
            color *= 1.0 - 0.16 * joint;
        }
        if (facade_style == 1) {
            color = mix(color, glass_color.rgb * 0.8, 0.42 * (1.0 - pilaster));
            color += facade_color.rgb * 0.25 * pilaster;
        }
        if (facade_style == 2) {
            color += facade_color.rgb * 0.32 * (1.0 - smoothstep(0.018, 0.04, abs(p.y + 0.36)));
        }
        if (facade_style == 3) {
            color += facade_color.rgb * 0.34 * pilaster;
        }

        // Layered reveal, frame and glass. Interior lights deliberately
        // use subdued linear values rather than flat yellow rectangles.
        vec2 half_size = window_size * 0.5;
        float opening = rectangle(p, half_size + vec2(0.035, 0.028), aa);
        float frame = rectangle(p, half_size, aa);
        float pane = rectangle(p, half_size - vec2(0.038, 0.027), aa);
        vec3 amber = vec3(0.34, 0.17, 0.065);
        vec3 cream = vec3(0.43, 0.32, 0.17);
        vec3 cool = vec3(0.20, 0.30, 0.43);
        vec3 lit_color = mix(amber, cream, smoothstep(0.18, 0.66, tone));
        lit_color = mix(lit_color, cool, smoothstep(0.82, 0.93, tone));
        float interior_gradient = mix(0.46, 1.0, smoothstep(-0.25, 0.24, p.y));
        // Some windows have lowered blinds; others show a darker sill and
        // divided panes. Details remain stable per floor and window.
        float blinds = step(0.63, window_random(cell + vec2(17.0, 2.0), seed));
        float blind_height = mix(-0.04, 0.20, tone);
        float blind_mask = blinds * smoothstep(blind_height - aa.y, blind_height + aa.y, p.y);
        float slats = 0.85 + 0.15 * cos(p.y * 115.0);
        float detail_weight = 1.0 - smoothstep(0.035, 0.15, max(aa.x, aa.y));
        vec3 interior = lit_color * light_strength * (0.50 + tone * 0.50) * interior_gradient;
        interior *= mix(1.0, 0.35 + 0.27 * slats, blind_mask * detail_weight);
        vec3 panes = mix(glass_color.rgb * (0.75 + 0.35 * tone), interior, lit);
        float center_bar = 1.0 - smoothstep(0.014 - aa.x, 0.020 + aa.x, abs(p.x));
        float cross_bar = 1.0 - smoothstep(0.013 - aa.y, 0.021 + aa.y, abs(p.y + 0.10));
        float divisions = facade_style == 1 ? center_bar * 0.75 : max(center_bar, cross_bar * 0.65);
        panes = mix(panes, facade_color.rgb * 0.58, divisions * detail_weight);
        color = mix(color, facade_color.rgb * 0.35, opening);
        color = mix(color, facade_color.rgb * 1.15, frame);
        color = mix(color, panes, pane);
        color *= side ? 0.70 : 1.0;
        // Reduce subpixel shimmer in distant repetitive window grids.
        vec3 average = mix(facade_color.rgb, glass_color.rgb + vec3(0.055, 0.035, 0.018) * lit_fraction, 0.26);
        color = mix(color, average, smoothstep(0.12, 0.28, max(aa.x, aa.y)));
    } else {
        color *= 0.66;
    }
    ALBEDO = mix(color, haze_color.rgb, haze_amount);
}
