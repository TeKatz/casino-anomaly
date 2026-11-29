shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_burley, specular_schlick_ggx;

// Midnight Pool water. Two independent ripple fields, a slow swell and a
// screen-space refraction pass give the surface readable movement and depth.
uniform vec4 shallow_color : source_color = vec4(0.10, 0.48, 0.50, 1.0);
uniform vec4 deep_color : source_color = vec4(0.012, 0.14, 0.20, 1.0);
uniform vec4 glint_color : source_color = vec4(0.68, 0.94, 0.92, 1.0);
uniform vec4 edge_foam_color : source_color = vec4(0.72, 0.84, 0.78, 1.0);
uniform sampler2D ripple_a : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D ripple_b : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D depth_texture : hint_depth_texture, filter_linear_mipmap;
uniform vec2 pool_center = vec2(0.0, -12.5);
uniform vec2 pool_size = vec2(6.0, 15.0);
uniform float water_depth = 1.8;
uniform float ripple_scale = 1.0;
uniform float normal_strength = 0.62;
uniform float refraction_strength = 0.0075;
uniform float surface_alpha = 0.46;
uniform float wave_speed = 0.55;

varying vec3 world_position;

void vertex() {
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    // A shallow, slow swell. The amplitude stays under 2 cm so the coping
    // line remains clean and the anomaly transition never clips the rim.
    float swell = sin(world_position.x * 1.35 + TIME * wave_speed * 0.65)
        * cos(world_position.z * 0.92 - TIME * wave_speed * 0.47);
    VERTEX.y += swell * 0.012;
}

void fragment() {
    vec2 uv_a = world_position.xz * 0.115 * ripple_scale + vec2(TIME * 0.021, TIME * 0.014);
    vec2 uv_b = world_position.xz * 0.074 * ripple_scale + vec2(-TIME * 0.013, TIME * 0.018);
    vec3 n_a = texture(ripple_a, uv_a).rgb * 2.0 - 1.0;
    vec3 n_b = texture(ripple_b, uv_b).rgb * 2.0 - 1.0;

    // Long, directional movement on top of the two sampled normal fields.
    float phase_a = world_position.x * 1.55 + world_position.z * 0.62 + TIME * 0.62;
    float phase_b = world_position.x * -0.74 + world_position.z * 1.30 - TIME * 0.48;
    vec2 gradient = vec2(cos(phase_a) * 0.55 + cos(phase_b) * 0.35,
                         sin(phase_a) * 0.45 + sin(phase_b) * 0.30);

    vec2 ripple_xy = (n_a.xy + n_b.xy) * 0.5 * normal_strength + gradient * 0.30;
    // Godot expects a tangent-space normal map encoded in 0..1.
    vec3 tangent_normal = normalize(vec3(ripple_xy.x, ripple_xy.y, 1.0));
    NORMAL_MAP = tangent_normal * 0.5 + 0.5;
    NORMAL_MAP_DEPTH = 0.85;

    float raw_depth = texture(depth_texture, SCREEN_UV).r;
    vec4 ndc = vec4(SCREEN_UV * 2.0 - 1.0, raw_depth, 1.0);
    vec4 view_position = INV_PROJECTION_MATRIX * ndc;
    view_position.xyz /= view_position.w;
    float scene_depth = -view_position.z;
    float surface_depth = -VERTEX.z;
    float thickness = max(scene_depth - surface_depth, 0.0);
    float depth_factor = clamp(thickness / max(water_depth, 0.05), 0.0, 1.0);

    vec3 view_dir = normalize(-VERTEX);
    vec3 surface_normal = normalize(NORMAL);
    float facing = clamp(dot(surface_normal, view_dir), 0.0, 1.0);
    float fresnel = pow(1.0 - facing, 3.0);

    // The basin remains visible through the water; only the deeper centre
    // gains the dense petrol-blue body colour.
    vec3 body_color = mix(shallow_color.rgb, deep_color.rgb, smoothstep(0.0, 1.0, depth_factor));
    vec2 distortion = ripple_xy * refraction_strength;
    vec3 refracted = texture(screen_texture, clamp(SCREEN_UV + distortion, vec2(0.002), vec2(0.998))).rgb;
    vec3 color = mix(refracted, body_color, 0.30 + depth_factor * 0.40);
    color = mix(color, glint_color.rgb, fresnel * 0.20);

    // Soft mineral foam gathers on the last few centimetres at the coping.
    vec2 half_pool = pool_size * 0.5;
    vec2 edge_vector = abs(world_position.xz - pool_center) - half_pool;
    float edge_distance = -max(edge_vector.x, edge_vector.y);
    float foam = 1.0 - smoothstep(0.0, 0.20, edge_distance);
    foam *= 0.45 + 0.55 * (0.5 + 0.5 * sin(world_position.z * 8.0 + TIME * 1.2));
    color = mix(color, edge_foam_color.rgb, foam * 0.30);

    ALBEDO = color;
    ROUGHNESS = 0.06;
    METALLIC = 0.0;
    SPECULAR = 0.60;
    ALPHA = clamp(mix(0.34, 0.70, depth_factor) + foam * 0.12, 0.0, 1.0);
    EMISSION = body_color * 0.05 + glint_color.rgb * fresnel * 0.06;
}
