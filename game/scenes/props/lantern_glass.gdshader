shader_type spatial;
render_mode unshaded, shadows_disabled;
// Los cristales de un farol (LevelLayout._lantern): la llama se adivina dentro, viva, y el cristal se apaga hacia los cantos.

varying vec3 spot;
varying float beat;

void vertex() {
	spot = VERTEX;
	vec3 at = MODEL_MATRIX[3].xyz;
	float t = TIME + at.x * 1.7 + at.z * 0.9;
	beat = 0.9 + 0.07 * sin(t * 8.3) + 0.05 * sin(t * 17.9);
}

void fragment() {
	float flat_x = abs(spot.x) > abs(spot.z) ? spot.z : spot.x;
	vec2 p = vec2(flat_x / 0.085, (spot.y + 0.045) / 0.15);
	float wide = p.y > 0.0 ? 1.0 - 0.45 * p.y : 1.0;
	float core = exp(-(p.x * p.x / (wide * wide) * 2.6 + p.y * p.y * 1.5)) * beat;
	vec3 c = mix(vec3(0.34, 0.12, 0.03), vec3(0.98, 0.5, 0.14), smoothstep(0.02, 0.5, core));
	c = mix(c, vec3(1.0, 0.88, 0.58), smoothstep(0.55, 0.95, core));
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c, vec3(2.2));
}
