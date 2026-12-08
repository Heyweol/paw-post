shader_type spatial;

uniform vec4 base_color : source_color = vec4(0.24, 0.52, 0.33, 1.0);
uniform vec4 stripe_color : source_color = vec4(0.18, 0.42, 0.26, 1.0);
uniform float stripes_per_unit = 3.0;
uniform float offset = 0.0;

varying float world_x;

void vertex() {
	world_x = (MODEL_MATRIX * vec4(VERTEX, 1.0)).x;
}

void fragment() {
	float f = fract((world_x - offset) * stripes_per_unit);
	float s = smoothstep(0.42, 0.5, f) * (1.0 - smoothstep(0.92, 1.0, f));
	float edge = smoothstep(0.0, 0.06, UV.y) * smoothstep(0.0, 0.06, 1.0 - UV.y);
	ALBEDO = mix(stripe_color.rgb * 0.8, mix(base_color.rgb, stripe_color.rgb, s), edge);
	ROUGHNESS = 0.85;
}
