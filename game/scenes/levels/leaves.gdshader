shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;
// Hojas (Greenery): arbustos, helechos, flores, hiedra y copas. Se mecen según lo lejos que estén del pie, con su luz propia
// por los dos lados. El color va en cada planta y los tonos, en los vértices.

uniform float sway = 0.03;

void vertex() {
	vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float loose = min(length(VERTEX), 2.5);
	float gust = sin(TIME * 1.5 + at.x * 0.4 + at.z * 0.3) + 0.6 * sin(TIME * 4.1 + at.x * 2.3 + at.y * 1.7);
	VERTEX.xz += gust * sway * loose;
}

void fragment() {
	vec3 c = OUTPUT_IS_SRGB ? COLOR.rgb : pow(COLOR.rgb, vec3(2.2));
	ALBEDO = c;
	BACKLIGHT = c * 0.35;
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;  // La luz que le toca por fuera, se mire por donde se mire.
	ROUGHNESS = 1.0;
}
