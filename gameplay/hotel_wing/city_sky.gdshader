shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;

varying vec3 sky_direction;

void vertex() {
    sky_direction = normalize(VERTEX);
}

void fragment() {
    vec3 direction = normalize(sky_direction);
    float altitude = direction.y;
    float horizon = exp(-abs(altitude + 0.055) * 5.2);
    // Linear color values: keep the actual zenith dark under filmic
    // tonemapping. A restrained blue horizon separates the far silhouettes.
    vec3 zenith = vec3(0.0014, 0.0025, 0.0065);
    vec3 glow = vec3(0.008, 0.014, 0.027);
    float cloud = sin(direction.x * 17.0 + direction.y * 10.0)
                * sin(direction.z * 11.0 - direction.y * 19.0);
    float haze = smoothstep(0.15, 0.9, cloud) * horizon * 0.12;
    ALBEDO = mix(zenith, glow, clamp(horizon * 0.87 + haze, 0.0, 1.0));
}
