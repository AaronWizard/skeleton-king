shader_type canvas_item;
uniform float dissolve : hint_range(0.0, 1.0) = 0.0;

const float bayer_values[] = {
	0.0 / 16.0,
	8.0 / 16.0,
	2.0 / 16.0,
	10.0 / 16.0,
	12.0 / 16.0,
	4.0 / 16.0,
	14.0 / 16.0,
	6.0 / 16.0,
	3.0 / 16.0,
	11.0 / 16.0,
	1.0 / 16.0,
	9.0 / 16.0,
	15.0 / 16.0,
	7.0 / 16.0,
	13.0 / 16.0
};
const float default_bayer_value = 5.0 / 16.0;

float bayer4(vec2 pos) {
	int x = int(mod(pos.x, 4.0));
	int y = int(mod(pos.y, 4.0));
	int i = x + (y * 4);
	if ((i >= 0) && (i < bayer_values.length())) {
		return bayer_values[i];
	}
	else {
		return default_bayer_value;
	}
}

void fragment() {
	vec2 tex_px = floor(UV / TEXTURE_PIXEL_SIZE);
	float thr = bayer4(tex_px);
	if (thr < dissolve) {
		discard;
	}

	COLOR = texture(TEXTURE, UV);
}
