shader_type spatial;
render_mode cull_disabled;
// Lona de una tienda con un farol dentro (LitTent): brilla más cerca de la luz y se apaga con `lit`.

uniform vec3 canvas : source_color = vec3(0.6, 0.55, 0.45);
uniform vec3 glow : source_color = vec3(0.95, 0.55, 0.22);
uniform float lit = 1.0;

varying vec3 spot;

void vertex() {
	spot = VERTEX;
}

void fragment() {
	// Costuras de los paños y arrugas de la lona.
	float seam = smoothstep(0.035, 0.0, abs(fract(spot.z * 0.62 + 0.5) - 0.5) / 0.62);
	float fold = 0.5 + 0.5 * sin(spot.z * 7.0 + spot.y * 2.3 + sin(spot.y * 5.0));
	float near = exp(-dot(spot - vec3(0.0, 1.3, 0.2), spot - vec3(0.0, 1.3, 0.2)) * 0.17);
	ALBEDO = canvas * (0.84 + 0.16 * fold) * (1.0 - 0.3 * seam);
	ROUGHNESS = 1.0;
	EMISSION = glow * lit * near * (0.8 + 0.2 * fold) * (1.0 - 0.55 * seam) * (FRONT_FACING ? 1.15 : 1.0);
}
