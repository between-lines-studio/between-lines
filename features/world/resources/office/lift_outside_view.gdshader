shader_type spatial;
render_mode unshaded, cull_back, fog_disabled;
// The view through the lift car's window: sky, two layers of city blocks, the
// street and, below it, the ground. Flat, paper-like colors, no textures.
//
// `height` is how far the car is above the street, in metres. LiftRide moves it
// during the ride, so the view slides down while the car goes up and up while it
// goes down. Each layer moves at its own rate (far ones slower) for depth.

uniform float height = 0.0;

uniform vec3 sky_high : source_color = vec3(0.435, 0.659, 0.839);
uniform vec3 sky_low : source_color = vec3(0.722, 0.847, 0.910);
uniform vec3 far_blocks : source_color = vec3(0.549, 0.627, 0.706);
uniform vec3 near_blocks : source_color = vec3(0.353, 0.333, 0.388);
uniform vec3 lit_window : source_color = vec3(0.996, 0.835, 0.494);
uniform vec3 dark_window : source_color = vec3(0.243, 0.231, 0.282);
uniform vec3 street : source_color = vec3(0.373, 0.541, 0.333);
uniform vec3 soil : source_color = vec3(0.290, 0.204, 0.141);
uniform vec3 soil_band : source_color = vec3(0.235, 0.161, 0.110);
uniform vec3 outline : source_color = vec3(0.110, 0.080, 0.050);

// Metres of view per metre of quad, so a whole block or two fits in the window. The quad sits
// just behind the glass, so it also hides the open door leaves that slide past the car wall;
// the ride camera never moves, so the city still looks far away.
const float SCALE = 23.3;
const float SKY_TOP = 70.0;
const float FAR_RATE = 0.25;
const float NEAR_RATE = 0.6;
// How far below the middle of the quad the street is at height 0, so the
// ground floor looks out across the street with the curb just in view.
const float STREET_DROP = 10.0;

varying vec2 local_pos;

void vertex() {
	local_pos = VERTEX.xy;
}

float hash(float n) {
	return fract(sin(n * 127.1) * 43758.5453);
}

// Height of the block in a column of the given width, between low and high.
float block_top(float x, float width, float low, float high, float seed) {
	return mix(low, high, hash(floor(x / width) + seed));
}

// 1 on a lit window of the block face at (x, y), else 0.
float window_lit(vec2 p, vec2 cell, float seed) {
	vec2 id = floor(p / cell);
	vec2 f = fract(p / cell);
	float pane = step(0.25, f.x) * step(f.x, 0.75) * step(0.3, f.y) * step(f.y, 0.8);
	return pane * step(0.55, hash(id.x * 17.0 + id.y * 3.1 + seed));
}

// 1 on a window pane of the block face at (x, y), lit or not.
float window_pane(vec2 p, vec2 cell) {
	vec2 f = fract(p / cell);
	return step(0.25, f.x) * step(f.x, 0.75) * step(0.3, f.y) * step(f.y, 0.8);
}

void fragment() {
	float x = local_pos.x * SCALE;
	float y = local_pos.y * SCALE + STREET_DROP;

	// Sky.
	float sky_y = y + height * 0.1;
	vec3 color = mix(sky_low, sky_high, clamp(sky_y / SKY_TOP, 0.0, 1.0));

	// Far blocks.
	float far_y = y + height * FAR_RATE;
	float far_top = block_top(x, 3.0, 4.0, 26.0, 11.0);
	if (far_y < far_top) {
		color = far_blocks;
		color = mix(color, lit_window, 0.6 * window_lit(vec2(x, far_y), vec2(0.8, 1.2), 5.0));
		if (far_top - far_y < 0.15) {
			color = outline;
		}
	}

	// Near blocks, with a gap between them now and then.
	float near_y = y + height * NEAR_RATE;
	float near_column = floor(x / 5.0);
	float near_top = block_top(x, 5.0, 6.0, 52.0, 37.0);
	float edge = fract(x / 5.0);
	bool is_gap = hash(near_column + 71.0) < 0.2 || edge > 0.9;
	if (!is_gap && near_y < near_top) {
		vec2 p = vec2(x, near_y);
		vec2 cell = vec2(1.0, 1.5);
		color = near_blocks;
		color = mix(color, dark_window, window_pane(p, cell));
		color = mix(color, lit_window, window_lit(p, cell, near_column));
		if (near_top - near_y < 0.25 || edge < 0.03 || edge > 0.87) {
			color = outline;
		}
	}

	// Street, then the ground under it with darker bands.
	float ground_y = y + height;
	if (ground_y < 0.0) {
		color = street;
		if (ground_y < -0.6) {
			color = mod(floor(ground_y / 1.4), 2.0) == 0.0 ? soil : soil_band;
		}
		if (ground_y > -0.15) {
			color = outline;
		}
	}

	ALBEDO = color;
}
