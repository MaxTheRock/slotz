shader_type canvas_item;

uniform float bow : hint_range(-0.5, 0.5, 0.001) = 0.0;
uniform float edge_bend : hint_range(-0.5, 0.5, 0.001) = 0.0;
uniform float wrap : hint_range(0.0, 1.0, 0.001) = 0.0;

void fragment() {
	float y = UV.y * 2.0 - 1.0;

	float squeezed = asin(clamp(y, -0.999, 0.999)) / 1.5708;
	float sy = mix(y, squeezed, wrap) * 0.5 + 0.5;

	float sx = UV.x - bow * (1.0 - y * y) - edge_bend * y * y;

	vec2 sample_uv = vec2(sx, sy);
	vec4 col = texture(TEXTURE, sample_uv);

	if (sample_uv.x < 0.0 || sample_uv.x > 1.0) {
		col.a = 0.0;
	}
	COLOR = col;
}