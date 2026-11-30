shader_type spatial;
// A single authored carpet surface: decorative lanes and pile direction,
// without stacked coplanar meshes or altered collision/footstep groups.
uniform sampler2D carpet_color : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D carpet_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D carpet_roughness : filter_linear_mipmap, repeat_enable;
uniform vec4 field_color : source_color = vec4(0.45, 0.12, 0.16, 1.0);
uniform vec4 edge_color : source_color = vec4(0.23, 0.075, 0.10, 1.0);
uniform vec4 gold_color : source_color = vec4(0.69, 0.49, 0.25, 1.0);
varying vec3 local_position;
void vertex() {
    local_position = VERTEX;
}
float line_band(float value, float center, float half_width) {
    float aa = max(fwidth(value), 0.001);
    return 1.0 - smoothstep(half_width - aa, half_width + aa, abs(value - center));
}
void fragment() {
    vec2 p = local_position.xz;
    float x = abs(p.x);
    vec2 uv = p * 0.86;
    vec3 weave = texture(carpet_color, uv).rgb;
    float grain = clamp(dot(weave, vec3(0.2126, 0.7152, 0.0722)) * 0.85 + 0.67, 0.60, 1.20);
    float aa = max(fwidth(x), 0.002);
    float edge = smoothstep(1.64-aa, 1.64+aa, x);
    vec3 color = mix(field_color.rgb, edge_color.rgb, edge);
    float gold = max(line_band(x, 1.57, 0.018), line_band(x, 1.88, 0.026));
    gold = max(gold, line_band(x, 2.48, 0.013) * 0.65);
    // Repeating geometric Art Deco motif in the side borders only.
    float diamond = abs(fract(p.y / 0.70 + 0.5) - 0.5) * 2.0 + abs(x - 1.735) / 0.105;
    float motif = line_band(diamond, 0.84, 0.065) * (1.0 - smoothstep(0.10, 0.13, abs(x - 1.735)));
    gold = max(gold, motif * 0.66);
    // Quiet transverse end bands frame the runner at the stair and lift.
    float end = max(line_band(abs(p.y), 11.55, 0.022), line_band(abs(p.y), 11.39, 0.012));
    gold = max(gold, end * (1.0 - smoothstep(1.86, 1.91, x)));
    color = mix(color, gold_color.rgb, gold);
    float piping = line_band(x, 1.62, 0.018) + line_band(x, 1.92, 0.02);
    ALBEDO = color * grain * (1.0 - 0.23 * clamp(piping, 0.0, 1.0));
    ROUGHNESS = clamp(texture(carpet_roughness, uv).r, 0.76, 1.0);
    NORMAL_MAP = texture(carpet_normal, uv).rgb;
    NORMAL_MAP_DEPTH = 0.35;
}
