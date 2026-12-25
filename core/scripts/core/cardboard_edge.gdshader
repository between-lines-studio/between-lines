shader_type spatial;
// The side of a character's card: the drawing's silhouette, painted with the colours just inside
// its ink outline and lit as if it curved from the front round to the back.
// Culled like the drawings: the front and back drawings do not line up, so each side's filler
// must only show from its own side or it pokes out past the other drawing.
render_mode cull_back, specular_disabled;

uniform sampler2D source_texture : source_color, repeat_disable, filter_linear_mipmap;
// The drawing's fill colours, spread outward over the ink. Its place on the card is in UV2.
uniform sampler2D paint_texture : source_color, repeat_disable, filter_linear;
// -1 where the drawing's u runs against the card's x, as on the backs.
uniform float u_direction = 1.0;

// Filled by CardboardThickness: -1 at the card's back, 1 at its front.
varying float depth;

void vertex() {
	depth = COLOR.r * 2.0 - 1.0;
}

void fragment() {
	ALBEDO = texture(paint_texture, UV2).rgb;
	ALPHA = texture(source_texture, UV).a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ROUGHNESS = 1.0;
	// The silhouette falls away outward, so the blurred alpha's slope points out of the card.
	vec2 slope = vec2(
			textureLod(source_texture, UV - vec2(0.03, 0.0), 3.0).a
					- textureLod(source_texture, UV + vec2(0.03, 0.0), 3.0).a,
			textureLod(source_texture, UV + vec2(0.0, 0.03), 3.0).a
					- textureLod(source_texture, UV - vec2(0.0, 0.03), 3.0).a);
	vec2 outward = slope / max(length(slope), 0.001);
	vec3 rounded = vec3(outward.x * u_direction, outward.y, depth * 0.8);
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(rounded, 0.0)).xyz + vec3(0.0, 0.0, 0.001));
}
