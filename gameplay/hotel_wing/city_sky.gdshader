shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;

varying vec3 world_position;
void vertex() {
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
    vec3 direction = normalize(world_position - CAMERA_POSITION_WORLD);
    // Matches the opaque city's fog extinction color at the horizon.
    // Far buildings dissolve into this continuous background.
    float horizon = exp(-abs(direction.y + 0.055) * 4.2);
    vec3 zenith = vec3(0.0012, 0.0024, 0.0055);
    vec3 glow = vec3(0.010, 0.018, 0.030);
    float cloud = sin(direction.x * 17.0 + direction.y * 10.0) * sin(direction.z * 11.0 - direction.y * 19.0);
    ALBEDO = mix(zenith, glow, horizon) * (0.96 + 0.04 * cloud);
}
