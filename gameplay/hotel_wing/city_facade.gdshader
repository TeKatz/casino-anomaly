shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;

uniform vec4 facade_color : source_color = vec4(0.12, 0.17, 0.23, 1.0);
uniform vec4 glass_color : source_color = vec4(0.045, 0.065, 0.095, 1.0);
uniform vec4 haze_color : source_color = vec4(0.15, 0.21, 0.29, 1.0);
uniform vec2 window_pitch = vec2(1.25, 1.65);
uniform vec2 window_size = vec2(0.59, 0.69);
uniform float lit_fraction : hint_range(0.0, 1.0) = 0.32;
uniform float haze_amount : hint_range(0.0, 1.0) = 0.18;
uniform float light_strength : hint_range(0.0, 1.0) = 0.7;
instance uniform float building_seed = 0.0;

varying vec3 local_position;
varying vec3 local_normal;

float window_random(vec2 cell, float seed) {
    return fract(sin(dot(cell, vec2(127.1, 311.7)) + seed * 17.13) * 43758.5453);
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
        vec2 tile = abs(fract(coord) - 0.5);
        // Anti-aliased procedural window apertures on all four actual faces.
        vec2 edge = max(fwidth(coord), vec2(0.002));
        vec2 mask = 1.0 - smoothstep(window_size * 0.5 - edge, window_size * 0.5 + edge, tile);
        float aperture = mask.x * mask.y;
        float seed = building_seed + (side ? 23.0 : 0.0) + (n.x + n.z) * 3.0;
        float rand = window_random(cell, seed);
        float tone = window_random(cell + vec2(31.0, 17.0), seed);
        vec3 warm = mix(vec3(0.83, 0.47, 0.16), vec3(0.54, 0.71, 0.85), step(0.80, tone));
        vec3 panes = mix(glass_color.rgb, warm * (0.32 + 0.68 * tone) * light_strength, step(1.0 - lit_fraction, rand));
        // Slight floor bands and vertical pilaster rhythm add depth even
        // on dark windows, without geometry or actual light sources.
        float band = smoothstep(0.42, 0.48, tile.y);
        float mullion = smoothstep(0.44, 0.49, tile.x);
        color *= 1.0 - 0.18 * band - 0.10 * mullion;
        color = mix(color, panes, aperture);
        color *= side ? 0.76 : 1.0;
    } else {
        color *= 0.70;
    }
    ALBEDO = mix(color, haze_color.rgb, haze_amount);
}
