shader_type canvas_item;

// The meadow, pixel by pixel. Each pixel gets one flat colour of the palette. Large patches come
// from noise, everything else from what is there: water, woods and worn ground.

const vec2 HALF_TILE = vec2(24.0, 16.0);

uniform vec4 meadow : source_color;
uniform vec4 meadow_deep : source_color;
uniform vec4 meadow_light : source_color;
uniform vec4 lush : source_color;
uniform vec4 wood_floor : source_color;
uniform vec4 wood_floor_deep : source_color;
uniform vec4 earth : source_color;
uniform vec4 earth_deep : source_color;
uniform vec4 earth_light : source_color;
uniform vec4 earth_rim : source_color;

// Red: how near water is. Green: how deep in a wood. Blue: how worn the ground is.
uniform sampler2D land : filter_linear, repeat_disable;
uniform vec2 first_cell;
uniform vec2 size_in_cells = vec2(1.0);
// The size of the patches, in cells.
uniform float patch_size = 5.0;

varying vec2 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

vec2 direction(ivec2 corner, int seed) {
	uint h = uint(corner.x + 5000) * 374761393u + uint(corner.y + 5000) * 668265263u + uint(seed) * 2147483647u;
	h = (h ^ (h >> 13u)) * 1274126177u;
	float angle = float((h ^ (h >> 16u)) & 1023u) / 1024.0 * TAU;
	return vec2(cos(angle), sin(angle));
}

// About -0.7 to 0.7.
float noise(vec2 at, int seed) {
	ivec2 corner = ivec2(floor(at));
	vec2 f = fract(at);
	vec2 ease = f * f * (3.0 - 2.0 * f);
	float a = dot(direction(corner, seed), f);
	float b = dot(direction(corner + ivec2(1, 0), seed), f - vec2(1.0, 0.0));
	float c = dot(direction(corner + ivec2(0, 1), seed), f - vec2(0.0, 1.0));
	float d = dot(direction(corner + ivec2(1, 1), seed), f - vec2(1.0, 1.0));
	return mix(mix(a, b, ease.x), mix(c, d, ease.x), ease.y);
}

vec2 cell_at(vec2 pixel) {
	float across = (pixel.x + 0.5) / HALF_TILE.x - 1.0;
	float down = (pixel.y + 0.5) / HALF_TILE.y;
	return vec2(down + across, down - across) / 2.0;
}

vec3 land_at(vec2 cell) {
	return texture(land, (cell - first_cell) / size_in_cells).rgb;
}

float wear_at(vec2 pixel) {
	vec2 cell = cell_at(pixel);
	return land_at(cell).b + noise(cell * 1.3, 5) * 0.22 + noise(cell * 5.0, 6) * 0.1;
}

void fragment() {
	vec2 pixel = floor(place);
	vec2 cell = cell_at(pixel);
	vec3 near = land_at(cell);
	float ragged = noise(cell * 6.0, 1) * 0.05;
	float wide = noise(cell / patch_size, 2) + noise(cell / patch_size * 2.7, 3) * 0.4 + ragged;
	float other = noise(cell / patch_size * 1.3 + 40.0, 4) + noise(cell / patch_size * 3.1, 7) * 0.4 + ragged;
	vec3 colour = meadow.rgb;
	if (wide > 0.17) {
		colour = meadow_deep.rgb;
	} else if (other > 0.26) {
		colour = meadow_light.rgb;
	}
	float wet = near.r + wide * 0.5 + ragged * 2.0;
	if (wet > 0.62) {
		colour = lush.rgb;
	}
	float wood = near.g + other * 0.45 + ragged * 2.0;
	if (wood > 0.72) {
		colour = wood_floor_deep.rgb;
	} else if (wood > 0.42) {
		colour = wood_floor.rgb;
	}
	float wear = wear_at(pixel);
	if (wear > 0.5) {
		float blotch = noise(cell * 2.2, 8) + noise(cell * 6.0, 9) * 0.5;
		colour = blotch > 0.2 ? earth_light.rgb : (blotch < -0.2 ? earth_deep.rgb : earth.rgb);
		// The far edge of a trail lies a little deeper than the grass behind it.
		if (wear_at(pixel - vec2(0.0, 1.0)) <= 0.5) {
			colour = earth_rim.rgb;
		}
	}
	COLOR = vec4(colour, 1.0);
}
