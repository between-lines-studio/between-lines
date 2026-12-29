shader_type spatial;
// The kraft side of a character's card: the drawing's silhouette in one flat colour.
// Culled like the drawings: the front and back drawings do not line up, so each side's kraft
// must only show from its own side or it pokes out past the other drawing.
render_mode cull_back, specular_disabled;

uniform sampler2D source_texture : source_color, repeat_disable, filter_linear_mipmap;
// A little darker than the drawn #B98A52 rim, so the edge reads as depth.
uniform vec3 edge_colour : source_color = vec3(0.612, 0.443, 0.259);

void fragment() {
	ALBEDO = edge_colour;
	ALPHA = texture(source_texture, UV).a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ROUGHNESS = 1.0;
}
