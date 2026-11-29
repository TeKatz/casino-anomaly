shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;

varying vec3 sky_direction;

void vertex() {
    sky_direction = normalize(VERTEX);
}

void fragment() {
    float altitude = normalize(sky_direction).y;
    float horizon = exp(-abs(altitude + 0.08) * 4.0);
    vec3 zenith = vec3(0.007, 0.014, 0.032);
    vec3 city_glow = vec3(0.035, 0.052, 0.082);
    ALBEDO = mix(zenith, city_glow, horizon);
}
