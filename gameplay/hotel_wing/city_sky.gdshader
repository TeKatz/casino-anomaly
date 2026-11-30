shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;

// Exterior-only panorama: do not replace the hotel's WorldEnvironment.
uniform sampler2D night_panorama : source_color, filter_linear_mipmap, repeat_enable;
uniform float sky_exposure : hint_range(0.0, 0.1, 0.001) = 0.018;
uniform float sky_rotation_degrees : hint_range(-180.0, 180.0) = 0.0;
uniform float horizon_blend_height : hint_range(0.08, 0.5) = 0.22;

varying vec3 world_position;
void vertex() {
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
    vec3 direction = normalize(world_position - CAMERA_POSITION_WORLD);
    // Keep the horizon identical to city_facade.gdshader so distant
    // buildings still dissolve into the city glow rather than a hard edge.
    float horizon = exp(-abs(direction.y + 0.055) * 4.2);
    vec3 zenith = vec3(0.0012, 0.0024, 0.0055);
    vec3 glow = vec3(0.010, 0.018, 0.030);
    vec3 haze = mix(zenith, glow, horizon);
    vec2 uv = vec2(atan(direction.x, -direction.z) / TAU + 0.5 + sky_rotation_degrees / 360.0,
        acos(clamp(direction.y, -1.0, 1.0)) / PI);
    vec3 panorama = texture(night_panorama, vec2(uv.x, clamp(uv.y, 0.001, 0.999))).rgb;
    // The supplied HDR contains bright horizon light sources; limit the
    // visible sky luminance and suppress its lower hemisphere/city glow.
    vec3 exposed = panorama * sky_exposure;
    float peak = max(exposed.r, max(exposed.g, exposed.b));
    exposed *= min(1.0, 0.12 / max(peak, 0.0001));
    float visibility = smoothstep(0.015, horizon_blend_height, direction.y);
    ALBEDO = mix(haze, max(haze, exposed), visibility);
}
