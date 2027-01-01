shader_type canvas_item;
// Blurs whatever is behind this node, then covers it with the node's own colour.

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float blur : hint_range(0.0, 5.0) = 3.0;

void fragment() {
	vec2 step_size = SCREEN_PIXEL_SIZE * exp2(blur);
	vec3 behind = vec3(0.0);
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			behind += textureLod(screen, SCREEN_UV + vec2(float(x), float(y)) * step_size, blur).rgb;
		}
	}
	COLOR = vec4(mix(behind / 9.0, COLOR.rgb, COLOR.a), 1.0);
}
