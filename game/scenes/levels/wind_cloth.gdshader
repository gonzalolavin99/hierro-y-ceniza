shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
// Telas colgadas que mueve el viento (BlockBatch.cloth). UV.y = metros por debajo de donde cuelgan: arriba no se mueve. COLOR.a = cuánto la mueve.
uniform float strength = 0.11;

void vertex() {
	float phase = VERTEX.x * 0.9 + VERTEX.z * 1.3;
	float gust = 0.65 + 0.35 * sin(TIME * 0.45 + phase * 0.2);
	float wave = sin(TIME * 2.3 + phase - UV.y * 1.9) + 0.45 * sin(TIME * 4.1 + phase * 1.7 + UV.x * 3.0);
	VERTEX += NORMAL * wave * gust * strength * UV.y * COLOR.a;
}

void fragment() {
	ALBEDO = (OUTPUT_IS_SRGB ? COLOR.rgb : pow(COLOR.rgb, vec3(2.2))) * (0.94 + 0.06 * sin(UV.x * 14.0));
	ROUGHNESS = 1.0;
}
