shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// The soft cool-white glow of a photocopier's scan glass, drawn on a PlaneMesh: a bright
// rounded core that fades out to the plane's edges. Static on purpose: accessibility-motion.md
// rules out looping decoration.

uniform vec3 glow_color : source_color = vec3(0.92, 0.97, 0.9);
// Additive, so keep it low.
uniform float intensity : hint_range(0.0, 2.0) = 0.35;
// Half-size of the bright core as a share of the plane, per axis.
uniform vec2 core = vec2(0.36, 0.3);

void fragment() {
	vec2 offset = abs(UV - 0.5);
	// Rounded-rectangle distance from the core, 0 inside it.
	float dist = length(max(offset - core, 0.0)) / max(0.5 - max(core.x, core.y), 0.001);
	float glow = 1.0 - smoothstep(0.0, 1.0, dist);
	ALBEDO = glow_color * intensity * glow * glow;
}
