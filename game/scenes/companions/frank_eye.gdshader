shader_type spatial;
render_mode diffuse_burley;
// El ojo de Frank, como en su lámina: la pupila grande, el iris ámbar con rayitas, más claro por abajo, y el borde oscuro.

varying vec3 place;

void vertex() {
	place = VERTEX;
}

void fragment() {
	float far = length(place.xy);
	float angle = atan(place.y, place.x);
	float rays = 0.5 + 0.5 * sin(angle * 31.0 + sin(angle * 7.0) * 2.0);
	vec3 amber = mix(vec3(0.1, 0.028, 0.006), vec3(0.36, 0.125, 0.022), clamp(0.55 - place.y * 0.75, 0.0, 1.0));
	amber *= 0.8 + rays * 0.35;
	float soft = fwidth(far) + 0.03;
	vec3 color = mix(vec3(0.006, 0.004, 0.004), amber, smoothstep(0.6 - soft, 0.6 + soft, far));
	color *= 1.0 - 0.88 * smoothstep(0.78, 0.98, far);
	color *= 1.0 - 0.8 * smoothstep(0.3, 0.95, place.y);  // La sombra del párpado.
	if (place.z > -0.05) {
		color = vec3(0.02, 0.012, 0.01);
	}
	ALBEDO = OUTPUT_IS_SRGB ? pow(color, vec3(1.0 / 2.2)) : color;
	ROUGHNESS = 0.12;
	SPECULAR = 0.7;
}
