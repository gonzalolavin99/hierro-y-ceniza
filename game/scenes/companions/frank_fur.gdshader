shader_type spatial;
render_mode cull_back, diffuse_burley, specular_disabled;
// El pelaje de Frank: varias capas finas encima de la piel (FrankFur), cada una con menos pelo que la de abajo. El dibujo de los
// mechones se retuerce de una capa a otra: por eso se ve rizado. COLOR.a = altura de la capa (0 = la piel). UV y UV2.x = el
// punto de la piel del que nace.

uniform float density = 230.0;  // Mechones por metro.
uniform float curl = 0.62;      // Cuánto se retuercen (en mechones).

uniform sampler2D face : source_color, filter_linear_mipmap, repeat_disable;  // La cara, de su lámina (tools/gen_frank_face.py).

varying vec3 root;
varying vec3 out_way;

void vertex() {
	root = vec3(UV, UV2.x);
	out_way = NORMAL;
}

float random(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

void fragment() {
	float high = COLOR.a;
	// Girado: si las celdas van con los ejes, la barriga parece una tela a cuadros.
	const mat3 ASKEW = mat3(vec3(0.36, 0.48, -0.8), vec3(-0.8, 0.6, 0.0), vec3(0.48, 0.64, 0.6));
	vec3 q = ASKEW * root * density;
	vec3 up = ASKEW * normalize(out_way);
	vec3 side = normalize(cross(up, abs(up.y) < 0.9 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0)));
	float phase = sin(root.x * 71.0) * 2.0 + sin(root.y * 83.0) * 2.0 + sin(root.z * 67.0) * 2.0;
	float turn = high * 7.5 + phase;
	q += (side * cos(turn) + cross(up, side) * sin(turn)) * curl * high;
	vec3 cell = floor(q);
	float own = random(cell);
	vec3 off = fract(q) - 0.5 - (vec3(own, random(cell + 7.0), random(cell + 13.0)) - 0.5) * 0.45;
	off -= up * dot(off, up);
	float width = 0.62 * (1.0 - high * 0.72) * (0.75 + own * 0.5);
	float pixel = fwidth(q.x) + fwidth(q.y) + fwidth(q.z);
	if (high > 0.01) {
		// De lejos los mechones son más finos que un píxel: solo queda el bulto.
		if (pixel > 1.6 ? high > 0.62 : length(off) > width) {
			discard;
		}
	}
	vec3 base = pow(COLOR.rgb, vec3(2.2));
	float shade = mix(0.38, 1.22, high) * mix(1.0, 0.78 + own * 0.44, clamp(2.0 - pixel, 0.0, 1.0));
	bool painted = UV2.y > 1.5;  // La cabeza lleva la cara de la lámina por delante.
	if (painted) {
		vec2 sheet = vec2(276.0 - root.x / 0.000462, 188.0 - (root.y - 0.003) / 0.000462);
		float inside = 1.0 - smoothstep(0.72, 1.0, length((sheet - vec2(276.0, 218.0)) / vec2(118.0, 104.0)));
		inside *= smoothstep(-0.012, -0.028, root.z);
		vec3 drawn = texture(face, (sheet - vec2(150.0, 110.0)) / vec2(252.0, 210.0)).rgb;
		base = mix(base, drawn * 0.72, inside);
		shade = mix(shade, mix(0.92, 1.12, high), inside);
	}
	if (UV2.y < 0.5) {  // Sin pelo: cara y manos.
		shade = 1.0;
	}
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	base *= shade * (1.0 + edge * 0.5);
	ALBEDO = OUTPUT_IS_SRGB ? pow(base, vec3(1.0 / 2.2)) : base;
	ROUGHNESS = 0.95;
}
