shader_type canvas_item;

// When disabled, only the four orthogonal neighbors contribute to the outline.
const bool OUTLINE_CORNERS = false;

uniform bool highlighted = false;
uniform vec4 outline_color : source_color = vec4(1.0);

varying vec4 icon_tint;
varying vec2 local_position;

void vertex() {
	icon_tint = COLOR;

	// Expand the quad by one pixel so there is room to draw outside the icon.
	VERTEX += UV * 2.0 - 1.0;
	local_position = VERTEX;
}

bool inside_icon(vec2 uv) {
	return uv.x >= 0.0 && uv.x < 1.0 && uv.y >= 0.0 && uv.y < 1.0;
}

void fragment() {
	vec2 uv = local_position * TEXTURE_PIXEL_SIZE;
	vec2 pixel = TEXTURE_PIXEL_SIZE;

	vec4 texture_color = vec4(0.0);
	if (inside_icon(uv)) {
		texture_color = texture(TEXTURE, uv);
	}

	vec4 result = texture_color * icon_tint;

	if (result.a <= 0.0 && highlighted) {
		bool outline = false;
		for (int x = -1; x <= 1 && !outline; x++) {
			for (int y = -1; y <= 1 && !outline; y++) {
				if (x == 0 && y == 0) {
					continue;
				}
				if (!OUTLINE_CORNERS && x != 0 && y != 0) {
					continue;
				}

				vec2 neighbor_uv = uv + vec2(float(x), float(y)) * pixel;
				if (inside_icon(neighbor_uv) && texture(TEXTURE, neighbor_uv).a > 0.5) {
					outline = true;
				}
			}
		}

		if (outline) {
			result = outline_color;
		}
	}

	if (result.a <= 0.0) {
		discard;
	}

	COLOR = result;
}
