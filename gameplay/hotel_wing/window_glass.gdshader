shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled, depth_draw_never, blend_mix;

// Deliberately no local-light specular: the old material reflected the
// stairwell OmniLight as an enormous white spot on the entire skyline.
// Grazing angles retain a subtle cool glass sheen; frontal views stay clear.
uniform vec4 tint : source_color = vec4(0.42, 0.57, 0.75, 1.0);
uniform float frontal_opacity : hint_range(0.0, 0.15) = 0.012;
uniform float edge_opacity : hint_range(0.0, 0.25) = 0.08;

void fragment() {
    float grazing = pow(1.0 - clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0), 3.0);
    ALBEDO = tint.rgb;
    ALPHA = frontal_opacity + grazing * edge_opacity;
}
