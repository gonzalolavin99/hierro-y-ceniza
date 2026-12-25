shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;
// Matas de hierba (Greenery): se mecen por arriba con el viento. El color va en cada mata.

varying float high;

void vertex() {
	high = VERTEX.y;
	vec3 at = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float gust = sin(TIME * 1.7 + at.x * 0.35 + at.z * 0.22) + 0.5 * sin(TIME * 3.9 + at.x * 1.3);
	VERTEX.x += gust * 0.05 * high * high * 4.0;
	NORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	vec3 c = COLOR.rgb * mix(0.9, 1.35, clamp(high * 2.2, 0.0, 1.0));
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c, vec3(2.2));
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);  // Con la luz del suelo, por los dos lados.
	ROUGHNESS = 1.0;
}
