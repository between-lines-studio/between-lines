shader_type spatial;
render_mode unshaded, cull_back, fog_disabled;
// The view through the lift car's window: sky with a sun and clouds, a hazy skyline, two layers
// of city blocks, the street with its trees and lamps and, below it, the ground. Flat,
// paper-like colors with dark keylines, no textures.
//
// `height` is how far the car is above the street, in metres. LiftRide moves it
// during the ride, so the view slides down while the car goes up and up while it
// goes down. Each layer moves at its own rate (far ones slower) for depth.

uniform float height = 0.0;
// Sideways cloud drift in metres per second. Off by default: the UI guide
// (accessibility-motion.md) rules out looping decoration, and the ride must stay still
// with reduce_motion, which this shader cannot see.
uniform float cloud_drift = 0.0;

uniform vec3 sky_high : source_color = vec3(0.435, 0.659, 0.839);
uniform vec3 sky_low : source_color = vec3(0.722, 0.847, 0.910);
uniform vec3 sun : source_color = vec3(1.0, 0.925, 0.690);
uniform vec3 cloud : source_color = vec3(0.973, 0.965, 0.937);
uniform vec3 cloud_shade : source_color = vec3(0.835, 0.867, 0.910);
uniform vec3 haze_blocks : source_color = vec3(0.635, 0.737, 0.816);
uniform vec3 far_blocks : source_color = vec3(0.549, 0.627, 0.706);
uniform vec3 near_blocks : source_color = vec3(0.353, 0.333, 0.388);
uniform vec3 ledge : source_color = vec3(0.553, 0.529, 0.573);
uniform vec3 lit_window : source_color = vec3(0.996, 0.835, 0.494);
uniform vec3 dark_window : source_color = vec3(0.243, 0.231, 0.282);
uniform vec3 glass : source_color = vec3(0.616, 0.769, 0.835);
uniform vec3 awning_a : source_color = vec3(0.808, 0.361, 0.294);
uniform vec3 awning_b : source_color = vec3(0.275, 0.541, 0.580);
uniform vec3 paving : source_color = vec3(0.663, 0.643, 0.604);
uniform vec3 trunk : source_color = vec3(0.420, 0.302, 0.208);
uniform vec3 street : source_color = vec3(0.373, 0.541, 0.333);
uniform vec3 soil : source_color = vec3(0.290, 0.204, 0.141);
uniform vec3 soil_band : source_color = vec3(0.235, 0.161, 0.110);
uniform vec3 outline : source_color = vec3(0.110, 0.080, 0.050);

// Metres of view per metre of quad, so a whole block or two fits in the window. The quad sits
// just behind the glass, so it also hides the open door leaves that slide past the car wall;
// the ride camera never moves, so the city still looks far away.
const float SCALE = 23.3;
const float SKY_TOP = 70.0;
const float SKY_RATE = 0.1;
const float CLOUD_RATE = 0.15;
const float HAZE_RATE = 0.12;
const float FAR_RATE = 0.25;
const float NEAR_RATE = 0.6;
const vec2 CLOUD_CELL = vec2(16.0, 9.0);
const float STOREY = 3.0;
// How far below the middle of the quad the street is at height 0, so the
// ground floor looks out across the street with the curb just in view.
const float STREET_DROP = 10.0;

varying vec2 local_pos;

void vertex() {
	local_pos = VERTEX.xy;
}

// Sin-free hash: fract(sin(n * 127.1) * 43758.5) loses float precision on large n, so the
// city came out different from one GPU or shader build to the next.
float hash(float n) {
	n = fract(n * 0.1031);
	n *= n + 33.33;
	n *= n + n;
	return fract(n);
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

float sd_box(vec2 p, vec2 center, vec2 half_size) {
	vec2 d = abs(p - center) - half_size;
	return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

float sd_circle(vec2 p, vec2 center, float radius) {
	return length(p - center) - radius;
}

// Fills the shape with signed distance d, keylining its rim of the given width.
void paint(inout vec3 color, float d, vec3 fill, float rim) {
	if (d < 0.0) {
		color = d > -rim ? outline : fill;
	}
}

// One window pane: warm or cool when lit, some with a blind half drawn, else dark.
vec3 pane_color(float seed, float lit_share, float fy, vec3 body) {
	if (hash(seed) >= lit_share) {
		return dark_window;
	}
	vec3 lit = hash(seed + 3.7) < 0.3 ? mix(lit_window, glass, 0.7) : lit_window;
	return hash(seed + 5.3) < 0.35 && fy > 1.9 ? mix(lit, body, 0.45) : lit;
}

// Ground floor of a near block: two shop windows, a door and a striped awning.
vec3 storefront(float lx, float fy, float column, vec3 body) {
	if (fy > 2.35 && lx > 0.15 && lx < 4.35) {
		if (fy < 2.47 || fy > 2.88) {
			return outline;
		}
		vec3 stripe = hash(column + 43.0) < 0.5 ? awning_a : awning_b;
		return mod(floor(lx / 0.5), 2.0) == 0.0 ? stripe : cloud;
	}
	if (fy < 0.15) {
		return outline;
	}
	bool in_shop = (lx > 0.35 && lx < 1.7) || (lx > 2.8 && lx < 4.15);
	bool in_door = lx > 2.0 && lx < 2.5;
	if ((in_shop && fy < 2.2) || (in_door && fy < 2.0)) {
		bool frame = fy < 0.25 || (in_shop && fy > 2.1) || (in_door && fy > 1.9)
				|| abs(lx - 1.025) > 0.575 && abs(lx - 3.475) > 0.575 && abs(lx - 2.25) > 0.15;
		if (frame) {
			return outline;
		}
		if (in_door) {
			return dark_window;
		}
		return hash(column + 47.0) < 0.5 ? mix(glass, lit_window, 0.4) : glass;
	}
	return body;
}

// The face of a near block at (lx, ny): storefront, then storeys of ledges and windows.
vec3 facade(float lx, float ny, float column, vec3 body) {
	float storey = floor(ny / STOREY);
	float fy = ny - storey * STOREY;
	// Below the street line (it shows on the low floors, as near blocks lag the street) the wall
	// stays plain.
	if (storey < 0.0) {
		return body;
	}
	if (storey == 0.0) {
		return storefront(lx, fy, column, body);
	}
	// Ledge along each floor line, with a keyline shadow under it.
	if (fy < 0.1) {
		return outline;
	}
	if (fy < 0.3) {
		return ledge;
	}
	float lit_share = mix(0.2, 0.65, hash(column + 31.0));
	if (hash(column + 29.0) < 0.35) {
		// Ribbon window across the whole floor, split by mullions.
		if (lx < 0.3 || lx > 4.2 || fy < 0.9 || fy > 2.4) {
			return body;
		}
		float pane = floor((lx - 0.3) / 0.75);
		if (lx < 0.4 || lx > 4.1 || fy < 1.0 || fy > 2.3 || lx - 0.3 - pane * 0.75 < 0.1) {
			return outline;
		}
		return pane_color(column * 13.0 + storey * 7.1 + pane * 1.7, lit_share, fy, body);
	}
	// Three framed windows, each with a mullion down the middle.
	float cell = floor(lx / 1.5);
	float cx = lx - cell * 1.5;
	if (cx < 0.3 || cx > 1.2 || fy < 0.7 || fy > 2.5) {
		return body;
	}
	if (cx < 0.4 || cx > 1.1 || fy < 0.8 || fy > 2.4 || abs(cx - 0.75) < 0.05) {
		return outline;
	}
	return pane_color(column * 13.0 + storey * 7.1 + cell * 1.7, lit_share, fy, body);
}

// The whole view at one point of the quad.
vec3 view_at(vec2 p, float time) {
	float x = p.x * SCALE;
	float y = p.y * SCALE + STREET_DROP;

	// Sky, with a paper sun and its soft glow.
	float sky_y = y + height * SKY_RATE;
	vec3 color = mix(sky_low, sky_high, clamp(sky_y / SKY_TOP, 0.0, 1.0));
	float sun_d = sd_circle(vec2(x, sky_y), vec2(6.5, 21.0), 1.8);
	color = mix(color, sun, 0.45 * (1.0 - smoothstep(0.0, 8.0, sun_d)));
	paint(color, sun_d, sun, 0.12);

	// Clouds, at most one per cell and never crossing its edge, shaded underneath.
	vec2 cp = vec2(x + time * cloud_drift, y + height * CLOUD_RATE);
	vec2 cc = floor(cp / CLOUD_CELL);
	float ch = cc.x * 7.3 + cc.y * 13.7;
	if (cc.y >= 1.0 && hash(ch) < 0.55) {
		float s = mix(0.7, 1.1, hash(ch + 5.0));
		vec2 centre = vec2(mix(4.5, 11.5, hash(ch + 31.0)), mix(2.5, 5.0, hash(ch + 17.0)));
		vec2 q = (cp - cc * CLOUD_CELL - centre) / s;
		float d = min(
				sd_circle(q, vec2(0.0, 0.6), 1.6),
				min(sd_circle(q, vec2(-1.8, 0.0), 1.1), sd_circle(q, vec2(1.9, 0.1), 1.2)));
		paint(color, max(d, -0.4 - q.y) * s, q.y < 0.2 ? cloud_shade : cloud, 0.12);
	}

	// Hazy skyline far behind, with a spire now and then; no keylines, it is far away.
	float haze_y = y + height * HAZE_RATE;
	float hcol = floor(x / 2.2);
	float haze_d = haze_y - mix(5.0, 20.0, hash(hcol + 211.0));
	if (hash(hcol + 223.0) > 0.8) {
		haze_d = min(haze_d, max(abs(x - hcol * 2.2 - 1.1) - 0.2, haze_d - 7.0));
	}
	if (haze_d < 0.0) {
		color = haze_blocks;
	}

	// Far blocks, some taller, some with a stepped top or an antenna.
	float far_y = y + height * FAR_RATE;
	float fcol = floor(x / 3.0);
	float flx = x - fcol * 3.0;
	float far_top = block_top(x, 3.0, 4.0, 26.0, 11.0);
	if (hash(fcol + 101.0) > 0.75) {
		far_top = mix(28.0, 42.0, hash(fcol + 103.0));
	}
	float far_body = far_y - far_top;
	float far_d = far_body;
	if (hash(fcol + 107.0) < 0.35) {
		far_d = min(far_d, max(abs(flx - 1.5) - 0.8, far_body - 1.8));
	}
	if (hash(fcol + 109.0) > 0.7) {
		far_d = min(far_d, max(abs(flx - 1.5) - 0.06, far_body - 3.5));
	}
	if (far_d < 0.0) {
		color = far_blocks;
		if (far_body < 0.0) {
			color = mix(color, lit_window, 0.6 * window_lit(vec2(x, far_y), vec2(0.8, 1.2), 5.0));
		}
		if (far_d > -0.15 || flx < 0.1) {
			color = outline;
		}
	}

	// Near blocks, with a gap between them now and then and gear on the roofs.
	float near_y = y + height * NEAR_RATE;
	float ncol = floor(x / 5.0);
	float lx = x - ncol * 5.0;
	float near_top = block_top(x, 5.0, 6.0, 52.0, 37.0);
	if (hash(ncol + 80.0) > 0.8) {
		near_top = mix(60.0, 96.0, hash(ncol + 13.0));
	}
	if (hash(ncol + 85.0) >= 0.2) {
		vec2 r = vec2(lx, near_y - near_top);
		float body_d = max(abs(lx - 2.25) - 2.25, r.y);
		float roof = hash(ncol + 53.0);
		float gear = 1e5;
		float beacon = 1e5;
		if (roof < 0.3) {
			// Stepped top.
			gear = max(abs(lx - 2.25) - 1.3, r.y - 2.6);
		} else if (roof < 0.55) {
			// Water tower on legs, with a cone roof.
			float tx = mix(1.0, 3.5, hash(ncol + 59.0));
			float tank = sd_box(r, vec2(tx, 2.2), vec2(0.6, 0.75));
			float cone = max(abs(lx - tx) - 0.7 * (4.0 - r.y), max(r.y - 4.0, 2.95 - r.y));
			float legs = max(abs(abs(lx - tx) - 0.45) - 0.07, max(r.y - 1.5, -r.y));
			gear = min(min(tank, cone), legs);
		} else if (roof < 0.75) {
			// Antenna mast on a plant room, with a red beacon.
			beacon = sd_circle(r, vec2(2.25, 5.1), 0.25);
			float mast = max(abs(lx - 2.25) - 0.08, r.y - 5.0);
			gear = min(min(mast, beacon), sd_box(r, vec2(2.25, 0.0), vec2(0.5, 0.45)));
		} else {
			// Two air-con units.
			gear = min(sd_box(r, vec2(1.0, 0.0), vec2(0.45, 0.6)), sd_box(r, vec2(3.3, 0.0), vec2(0.4, 0.5)));
		}
		float d = min(body_d, gear);
		if (d < 0.0) {
			vec3 body = near_blocks * mix(0.85, 1.2, hash(ncol + 7.0));
			color = body;
			if (body_d < 0.0) {
				// Parapet along the roof edge, keylined under it.
				if (r.y > -0.45) {
					color = ledge;
				} else if (r.y > -0.55) {
					color = outline;
				} else {
					color = facade(lx, near_y, ncol, body);
				}
			}
			if (beacon < -0.08) {
				color = awning_a;
			}
			if (d > -0.15) {
				color = outline;
			}
		}
	}

	// Trees and lamp posts along the pavement, nearest of all.
	float ground_y = y + height;
	if (ground_y > 0.0 && ground_y < 6.0) {
		vec2 g = vec2(x - floor(x / 9.0) * 9.0, ground_y);
		float tree = hash(floor(x / 9.0) + 131.0);
		if (tree > 0.25) {
			float tx = 2.0 + tree;
			paint(color, sd_box(g, vec2(tx, 1.2), vec2(0.15, 1.2)), trunk, 0.1);
			float canopy = min(
					sd_circle(g, vec2(tx, 3.4), 1.4),
					min(sd_circle(g, vec2(tx - 0.95, 2.7), 0.95), sd_circle(g, vec2(tx + 0.95, 2.8), 1.0)));
			paint(color, canopy, ground_y < 2.8 ? street * 0.82 : street, 0.15);
		}
		float pole = max(abs(g.x - 7.0) - 0.07, ground_y - 4.4);
		paint(color, min(pole, sd_box(g, vec2(7.35, 4.35), vec2(0.35, 0.07))), outline, 0.1);
		paint(color, sd_box(g, vec2(7.7, 4.2), vec2(0.28, 0.12)), lit_window, 0.08);
	}

	// Kerb, paving, a strip of grass, then the ground with darker bands, pebbles and pipes.
	if (ground_y < 0.0) {
		if (ground_y > -0.15) {
			color = outline;
		} else if (ground_y > -0.55) {
			color = fract(x / 1.5) < 0.07 ? mix(paving, outline, 0.5) : paving;
		} else if (ground_y > -0.9) {
			color = street;
		} else {
			color = mod(floor(ground_y / 1.4), 2.0) == 0.0 ? soil : soil_band;
			vec2 pc = floor(vec2(x / 2.0, ground_y / 1.4));
			float ph = hash(pc.x * 7.7 + pc.y * 3.3 + 400.0);
			vec2 pebble = (pc + vec2(mix(0.25, 0.75, hash(ph + 1.0)), mix(0.3, 0.7, hash(ph + 9.1))))
					* vec2(2.0, 1.4);
			if (ph > 0.55 && length((vec2(x, ground_y) - pebble) / vec2(0.3, 0.18)) < 1.0) {
				color = mix(soil, paving, 0.35);
			}
			float pipe = abs(ground_y + 8.7) - 0.3;
			if (pipe < 0.0) {
				color = pipe > -0.1 || fract(x / 4.0) < 0.05 ? outline : ledge;
			}
			float cable = abs(ground_y + 17.0) - 0.2;
			if (cable < 0.0) {
				color = cable > -0.08 ? outline : dark_window;
			}
		}
	}

	return color;
}

// Averages four points inside each pixel, so the keylines have smooth edges.
void fragment() {
	vec2 dx = dFdx(local_pos);
	vec2 dy = dFdy(local_pos);
	ALBEDO = 0.25 * (
			view_at(local_pos + 0.125 * dx + 0.375 * dy, TIME)
			+ view_at(local_pos - 0.375 * dx + 0.125 * dy, TIME)
			+ view_at(local_pos - 0.125 * dx - 0.375 * dy, TIME)
			+ view_at(local_pos + 0.375 * dx - 0.125 * dy, TIME));
}
