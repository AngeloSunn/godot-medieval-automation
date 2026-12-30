shader_type canvas_item;

// Each column of the sheet shows the water about one pixel lower than the one before. This picks
// the column for each pixel, so that the surface slopes from the middle of a cell to its borders.
// The tile set must not use texture padding, because that moves the columns apart.

const vec2 TILE = vec2(48.0, 32.0);
const float STEPS_PER_UNIT = 255.0;

// A pixel per cell: the step at its right, lower, left and upper border.
uniform sampler2D borders : filter_nearest;
uniform vec2 first_cell;
uniform float finest = 0.1;

varying vec2 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 exact = UV / TEXTURE_PIXEL_SIZE;
	vec2 pixel = floor(exact);
	float middle = floor(pixel.x / TILE.x);
	vec2 corner = place - mod(exact, TILE);
	vec2 cell = floor(vec2(corner.y / TILE.y + corner.x / TILE.x, corner.y / TILE.y - corner.x / TILE.x) + 0.5);
	vec4 step_at = texelFetch(borders, ivec2(cell - first_cell), 0) * STEPS_PER_UNIT * finest;
	vec2 inside = (mod(pixel, TILE) + 0.5) / TILE - 0.5;
	vec2 way = vec2(inside.y + inside.x, inside.y - inside.x) * 2.0;
	float column = middle;
	column += max(way.x, 0.0) * (step_at.r - middle) + max(way.y, 0.0) * (step_at.g - middle);
	column += max(-way.x, 0.0) * (step_at.b - middle) + max(-way.y, 0.0) * (step_at.a - middle);
	pixel.x += (floor(column + 0.5) - middle) * TILE.x;
	COLOR = texture(TEXTURE, (pixel + 0.5) * TEXTURE_PIXEL_SIZE);
}
