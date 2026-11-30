shader_type spatial;
// A single authored carpet surface: decorative lanes and pile direction,
// without stacked coplanar meshes or altered collision/footstep groups.
uniform sampler2D carpet_color : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D carpet_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D carpet_roughness : filter_linear_mipmap, repeat_enable;
uniform vec4 field_color : source_color = vec4(0.45, 0.12, 0.16, 1.0);
uniform vec4 edge_color : source_color = vec4(0.23, 0.075, 0.10, 1.0);
uniform vec4 gold_color : source_color = vec4(0.69, 0.49, 0.25, 1.0);
// 0 = corridor; 1–4 = distinct alcove rug designs.
uniform int alcove_style : hint_range(0, 4) = 0;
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
    // Woven stepped medallions, kept low contrast for readable anomaly hunting.
    float cell_y = abs(fract(p.y / 3.2 + 0.5) - 0.5) * 2.0;
    float medallion = abs(p.x) / 0.80 + cell_y;
    float quiet = max(line_band(medallion, 0.72, 0.018), line_band(medallion, 0.88, 0.012));
    color = mix(color, gold_color.rgb, quiet * 0.17 * (1.0 - edge));
    if (alcove_style > 0) {
        // The entire existing 2.2 x 4.8 m floor is the rug substrate.
        // No carpet overlay, extra collider or change to footstep groups.
        vec2 q = abs(p);
        float inset = min(1.10 - q.x, 2.40 - q.y);
        float border = 1.0 - smoothstep(0.24, 0.26, inset);
        color = mix(field_color.rgb, edge_color.rgb, border);
        gold = max(line_band(inset, 0.13, 0.017), line_band(inset, 0.25, 0.012));
        float axis = abs(q.x / 0.75) + abs(q.y / 1.78);
        float detail = 0.0;
        if (alcove_style == 1) {
            detail = max(line_band(axis, 0.82, 0.023), line_band(axis, 0.96, 0.014));
        } else if (alcove_style == 2) {
            float step_shape = max(q.x / 0.65, q.y / 1.48);
            detail = max(line_band(step_shape, 0.70, 0.022), line_band(step_shape, 1.0, 0.015));
        } else if (alcove_style == 3) {
            float repeating = abs(fract(p.y / 1.12 + 0.5) - 0.5) * 2.0 + q.x / 0.66;
            detail = max(line_band(repeating, 0.77, 0.025), line_band(repeating, 0.93, 0.015));
        } else {
            float octagon = max(max(q.x / 0.66, q.y / 1.62), axis * 0.66);
            detail = max(line_band(octagon, 0.78, 0.022), line_band(octagon, 0.96, 0.013));
        }
        gold = max(gold, detail * (1.0 - border) * 0.48);
    }
    color = mix(color, gold_color.rgb, gold);
    float piping = alcove_style == 0 ? line_band(x, 1.62, 0.018) + line_band(x, 1.92, 0.02) : 0.0;
    ALBEDO = color * grain * (1.0 - 0.23 * clamp(piping, 0.0, 1.0));
    ROUGHNESS = clamp(texture(carpet_roughness, uv).r, 0.76, 1.0);
    NORMAL_MAP = texture(carpet_normal, uv).rgb;
    NORMAL_MAP_DEPTH = 0.35;
}
