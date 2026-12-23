shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// A soft shaft of window light hanging in the air, drawn on a BoxMesh whose local -Z points
// along the sun. Brightest at the window end and fading toward the floor. Static on purpose:
// accessibility-motion.md rules out looping decoration.

uniform vec3 beam_color : source_color = vec3(1.0, 0.82, 0.68);
// Strength at the window end; additive, so keep it low.
uniform float intensity : hint_range(0.0, 1.0) = 0.2;
// Must match the BoxMesh size so the fades land on its faces.
uniform vec3 beam_size = vec3(2.6, 2.4, 8.0);
// Share of the half-width that fades out at each edge.
uniform float edge_softness : hint_range(0.05, 1.0) = 0.7;

varying vec3 local_pos;
varying vec3 local_normal;

void vertex() {
	local_pos = VERTEX;
	local_normal = NORMAL;
}

void fragment() {
	vec3 half_size = beam_size * 0.5;
	// 0 at the window end (+Z), 1 at the floor end (-Z).
	float along = clamp((half_size.z - local_pos.z) / beam_size.z, 0.0, 1.0);
	float length_fade = smoothstep(0.0, 0.06, along) * pow(1.0 - along, 1.6);
	// Each face lies on one edge of the box, so it only fades along the axis across it.
	vec2 across = abs(local_pos.xy) / half_size.xy;
	if (abs(local_normal.x) > 0.5) {
		across.x = 0.0;
	} else if (abs(local_normal.y) > 0.5) {
		across.y = 0.0;
	}
	float edge_fade = (1.0 - smoothstep(1.0 - edge_softness, 1.0, across.x))
		* (1.0 - smoothstep(1.0 - edge_softness, 1.0, across.y));
	// Additive blend ignores alpha, so the fade goes into the colour.
	ALBEDO = beam_color * intensity * length_fade * edge_fade;
}
