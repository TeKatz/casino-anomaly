shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// Small-format pool mosaic. The grid is evaluated in world space, so every
// basin wall, step riser and shower floor shares a continuous tile rhythm.
uniform vec4 tile_color : source_color = vec4(0.055, 0.30, 0.31, 1.0);
uniform vec4 tile_color_b : source_color = vec4(0.035, 0.20, 0.22, 1.0);
uniform vec4 grout_color : source_color = vec4(0.36, 0.37, 0.32, 1.0);
uniform vec2 tile_size = vec2(0.115, 0.115);
uniform float grout_width = 0.007;
uniform float roughness_value = 0.34;
uniform float color_variation = 0.12;
uniform float normal_strength = 0.35;

varying vec3 world_position;

void vertex() {
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    vec3 world_normal = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
    vec2 plane;
    if (abs(world_normal.y) > 0.55) {
        plane = world_position.xz;
    } else if (abs(world_normal.x) > abs(world_normal.z)) {
        plane = world_position.zy;
    } else {
        plane = world_position.xy;
    }

    vec2 tile_uv = plane / tile_size;
    vec2 cell = floor(tile_uv);
    vec2 local = fract(tile_uv);
    float edge = min(min(local.x, 1.0 - local.x), min(local.y, 1.0 - local.y));
    float grout_half = max(grout_width / tile_size.x * 0.5, 0.0001);
    float tile_mask = smoothstep(grout_half, grout_half * 2.2, edge);

    float hash = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
    vec3 tile = mix(tile_color.rgb, tile_color_b.rgb, hash * color_variation + color_variation * 0.35);
    vec3 color = mix(grout_color.rgb, tile, tile_mask);

    // A shallow pillow bevel gives each tile a physical edge under raking light.
    vec2 centered = local - 0.5;
    float bevel = 1.0 - smoothstep(0.0, 0.13, edge);
    vec3 normal = normalize(vec3(-centered.x * normal_strength * bevel,
                                 -centered.y * normal_strength * bevel,
                                 1.0));
    NORMAL_MAP = normal;

    ALBEDO = color;
    ROUGHNESS = mix(0.72, roughness_value, tile_mask);
    METALLIC = 0.0;
    SPECULAR = 0.46;
    AO = mix(0.62, 1.0, tile_mask);
    AO_LIGHT_AFFECT = 0.35;
}
