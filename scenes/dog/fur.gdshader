shader_type canvas_item;
// Wet fur is darker and a little bluish. "wet" covers the whole dog, "part" says where this picture lies on her (0..1).

uniform sampler2D wet : filter_linear, repeat_disable, hint_default_black;
uniform vec4 part = vec4(0.0, 0.0, 1.0, 1.0);

void fragment() {
	vec4 colour = COLOR;
	float wetness = texture(wet, part.xy + UV * part.zw).r;
	vec2 at = UV * part.zw * vec2(1440.0, 1100.0);
	float strands = smoothstep(0.72, 0.95, sin(at.x * 0.16 + sin(at.y * 0.045) * 2.2) * 0.5 + 0.5);
	vec3 soaked = colour.rgb * vec3(0.60, 0.61, 0.70) + vec3(0.045, 0.055, 0.07) * strands;
	COLOR = vec4(mix(colour.rgb, soaked, wetness), colour.a);
}
