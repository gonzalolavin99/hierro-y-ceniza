// La superficie de todo lo que se pinta con colores en los vértices (docs/16 §6): personas, ropa y escenarios. El color sale
// del vértice y COLOR.a dice de qué está hecho (Surface.Kind); encima, el dibujo de la tela, el cuero, la madera… con su
// relieve y manchas grandes de uso. Sin costuras: la imagen se proyecta desde el lado al que mira cada cara.

uniform sampler2D worn : filter_linear_mipmap, repeat_enable;
uniform sampler2D world : filter_linear_mipmap, repeat_enable;
// En los cuerpos con huesos la posición ya está movida: se usa la de reposo, guardada en UV.
uniform bool on_body = false;
// Para mallas sin color en los vértices: el color y de qué es (−1: lo dice el vértice).
uniform vec4 tint : source_color = vec4(1.0);
uniform int fixed_kind = -1;

const int KINDS = 14;
//                                  liso  tela  cuero piel  pelo  metal mad.| mad.- piedra tierra nieve musgo rulos sillares
const float SCALE[KINDS] = float[](1.0,  7.0,  5.2,  3.4,  4.6,  3.2,  0.8,  0.8,  0.42,  0.38, 0.3,  0.55, 9.0, 0.42);
const float TINT[KINDS] = float[](0.0,  0.42, 0.5,  0.09, 0.9,  0.22, 0.75, 0.75, 0.62,  0.6,  0.12, 0.85, 1.0, 0.55);
const float DIRT[KINDS] = float[](0.0,  0.34, 0.45, 0.16, 0.26, 0.42, 0.4,  0.4,  0.42,  0.45, 0.1,  0.5,  0.35, 0.4);
const float BUMP[KINDS] = float[](0.0,  0.62, 0.8,  0.08, 0.9,  0.22, 0.9,  0.9,  1.3,   1.0,  0.35, 1.0,  1.0, 1.2);
const float ROUGH[KINDS] = float[](0.6, 0.95, 0.62, 0.55, 0.6,  0.42, 0.88, 0.88, 0.93,  1.0,  0.75, 1.0,  0.85, 0.92);

varying flat int kind;
varying vec3 place;
varying vec3 face;

void vertex() {
	kind = fixed_kind >= 0 ? fixed_kind : int(round(COLOR.a * 16.0));
	if (kind >= KINDS) {
		kind = 0;
	}
	place = on_body ? vec3(UV, 0.0) : VERTEX;
	face = NORMAL;
}

vec4 channel(int k) {
	if (k == 1 || k == 6 || k == 7) return vec4(1.0, 0.0, 0.0, 0.0);
	if (k == 2 || k == 8 || k == 3 || k == 13) return vec4(0.0, 1.0, 0.0, 0.0);
	if (k == 4 || k == 12 || k == 9 || k == 10 || k == 11) return vec4(0.0, 0.0, 1.0, 0.0);
	return vec4(0.0, 0.0, 0.0, 1.0);
}

void fragment() {
	vec3 base = pow(COLOR.rgb, vec3(2.2)) * (OUTPUT_IS_SRGB ? pow(tint.rgb, vec3(2.2)) : tint.rgb);
	if (kind == 0) {
		ALBEDO = OUTPUT_IS_SRGB ? pow(base, vec3(1.0 / 2.2)) : base;
		ROUGHNESS = 0.6;
	} else {
		vec2 at = place.xy;
		if (!on_body) {
			vec3 side = abs(face);
			at = side.y > max(side.x, side.z) ? place.xz : (side.x > side.z ? place.zy : place.xy);
		}
		vec2 uv = at * SCALE[kind];
		if (kind == 7) {
			uv = uv.yx;
		}
		vec4 pick = channel(kind);
		bool of_world = kind >= 6 && kind != 12;
		float detail = of_world ? dot(texture(world, uv), pick) : dot(texture(worn, uv), pick);
		float cloud = texture(world, at * (of_world ? 0.08 : 0.9) + vec2(0.37, 0.11)).a;
		if (kind == 13) {  // Muros de sillares: hiladas a matajunta, cada piedra de un tono; de lejos, las juntas se borran.
			vec2 block = at / vec2(0.98, 0.44);
			block.x += 0.5 * mod(floor(block.y), 2.0) + (cloud - 0.5) * 0.12;
			vec2 inside = abs(fract(block) - 0.5) * vec2(0.98, 0.44);
			float edge = min(0.49 - inside.x, 0.22 - inside.y);
			float near = clamp(1.4 - fwidth(at.x + at.y) * 14.0, 0.0, 1.0);
			float joint = (1.0 - smoothstep(0.008, 0.032, edge)) * near;
			float own = fract(sin(dot(floor(block), vec2(12.9898, 78.233))) * 43758.5453);
			detail = mix(detail, 0.12, joint * 0.85) + (own - 0.5) * 0.16 * near;
		}
		float shade = 1.0 + (detail - 0.5) * 2.0 * TINT[kind] + (cloud - 0.5) * 2.0 * DIRT[kind];
		vec3 color = base * clamp(shade, 0.25, 1.9);
		if (kind == 1 || kind == 12) {  // El lino y la lana clara no son papel: el sol no los quema.
			color *= mix(1.0, 0.62, smoothstep(0.28, 0.7, base.g));
		}
		if (kind == 5) {  // El hierro, gastado donde brilla y con algo de óxido viejo en las manchas.
			float old = smoothstep(0.56, 0.78, cloud);
			color = mix(color, base * vec3(1.05, 0.72, 0.5), old * 0.55);
			METALLIC = 0.55 * (1.0 - old);
		} else if (kind == 3) {  // La piel, más rojiza a manchas.
			color *= mix(vec3(1.0), vec3(1.08, 0.93, 0.9), smoothstep(0.45, 0.7, cloud));
		} else if (on_body && (kind == 1 || kind == 2)) {  // Barro del camino en los bajos.
			color = mix(color, vec3(0.075, 0.055, 0.04), smoothstep(0.62, 0.05, place.y) * smoothstep(0.34, 0.66, cloud) * 0.7);
		}
		ALBEDO = OUTPUT_IS_SRGB ? pow(color, vec3(1.0 / 2.2)) : color;
		ROUGHNESS = clamp(ROUGH[kind] - (detail - 0.5) * 0.35, 0.2, 1.0);
		if (on_body) {  // La pelusa del paño y del pelo coge la luz por el canto: separa a la gente del fondo.
			RIM = kind == 1 || kind == 4 ? 0.13 : 0.06;
			RIM_TINT = 0.5;
		}
		SPECULAR = kind == 1 || kind >= 8 ? 0.2 : 0.42;
		// Relieve sin otra textura: lo que cambia el dibujo de un píxel al de al lado.
		vec3 dx = dFdx(VERTEX);
		vec3 dy = dFdy(VERTEX);
		float hx = dFdx(detail);
		float hy = dFdy(detail);
		vec3 rx = cross(dy, NORMAL);
		vec3 ry = cross(NORMAL, dx);
		float area = dot(dx, rx);
		vec3 slope = sign(area) * (hx * rx + hy * ry);
		float depth = BUMP[kind] * 0.03 / SCALE[kind];
		NORMAL = normalize(abs(area) * NORMAL - slope * depth);
	}
}
