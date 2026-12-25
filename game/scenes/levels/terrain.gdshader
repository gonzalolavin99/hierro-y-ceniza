shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// El suelo y las laderas (Terrain, docs/21). El color del vértice reparte: R camino, G hierba, B nieve, A humedad; la roca sale
// sola donde la cuesta es fuerte. Los bordes entre una cosa y otra se rompen con la misma textura: nada de líneas rectas.

uniform sampler2D world : filter_linear_mipmap, repeat_enable;
uniform vec3 ground : source_color = vec3(0.3, 0.25, 0.2);
uniform vec3 path : source_color = vec3(0.4, 0.35, 0.28);
uniform vec3 grass : source_color = vec3(0.25, 0.28, 0.18);
uniform vec3 snow : source_color = vec3(0.6, 0.62, 0.64);
uniform vec3 rock : source_color = vec3(0.24, 0.26, 0.28);
// Dónde empieza la roca: 1 = llano.
uniform float rock_from = 0.80;
uniform float rock_full = 0.62;
// Altura desde la que hay nieve en las laderas.
uniform float snow_line = 66.0;

varying vec3 place;
varying vec3 face;

void vertex() {
	place = VERTEX;
	face = NORMAL;
}

vec3 tone(vec3 c) {
	return OUTPUT_IS_SRGB ? pow(c, vec3(2.2)) : c;
}

void fragment() {
	vec3 n = normalize(face);
	float cloud = texture(world, place.xz * 0.031).a;
	float mid = texture(world, place.xz * 0.11 + vec2(0.4, 0.7)).a;
	vec4 near = texture(world, place.xz * 0.38);
	vec4 fine = texture(world, place.xz * 0.9 + vec2(0.13, 0.37));
	float grit = near.b;
	float edge = (mid - 0.5) * 0.9 + (grit - 0.5) * 0.7;

	float path_k = smoothstep(0.38, 0.62, COLOR.r + edge * 0.55 * step(0.02, COLOR.r));
	float grass_k = smoothstep(0.35, 0.65, COLOR.g + edge * 0.9 * step(0.02, COLOR.g));
	float snow_k = smoothstep(0.35, 0.6, COLOR.b + edge * 0.6 * step(0.02, COLOR.b));

	vec3 color = tone(ground) * (0.72 + 0.55 * cloud) * (0.62 + 0.76 * grit);
	vec3 green = tone(grass) * (0.6 + 0.8 * fine.b) * mix(vec3(1.12, 1.0, 0.72), vec3(0.85, 1.0, 0.9), cloud);
	color = mix(color, green, grass_k);
	vec3 trod = tone(path) * (0.7 + 0.6 * grit) * (0.82 + 0.36 * mid);
	trod *= mix(1.0, 0.62, smoothstep(0.62, 0.8, fine.g));  // Piedras hundidas en el camino.
	trod *= mix(1.0, 0.78, smoothstep(0.80, 0.95, COLOR.r) * smoothstep(0.45, 0.6, near.a));  // Lo más pisado, más oscuro.
	color = mix(color, trod, path_k * (1.0 - 0.25 * snow_k));
	color *= mix(1.0, 0.55, COLOR.a);

	// Roca: vetas tumbadas y grietas, proyectadas desde el lado al que mira la cara.
	vec3 w = pow(abs(n), vec3(4.0));
	w /= w.x + w.y + w.z;
	vec2 bed = vec2(0.16, 0.34);
	float stone = texture(world, place.zy * bed).g * w.x + texture(world, place.xy * bed).g * w.z + texture(world, place.xz * 0.2).g * w.y;
	float crack = texture(world, place.zy * bed * 2.7).g * w.x + texture(world, place.xy * bed * 2.7).g * w.z + texture(world, place.xz * 0.6).g * w.y;
	float band = texture(world, vec2(place.y * 0.055 + cloud * 0.12, 0.5 + mid * 0.05)).a;
	// De lejos, vetas anchas y barrancas oscuras: que el monte no sea una duna.
	float massif = texture(world, vec2((place.x + place.z) * 0.013, place.y * 0.03)).g * 0.6 + texture(world, place.xz * 0.021).g * 0.4;
	massif = smoothstep(0.34, 0.66, massif);
	vec3 cliff = tone(rock) * (0.45 + 0.75 * stone + 0.45 * (crack - 0.5)) * mix(vec3(0.8, 0.82, 0.88), vec3(1.22, 1.14, 1.02), band) * (0.5 + 0.85 * massif);
	float steep = n.y + (stone - 0.5) * 0.22 + (mid - 0.5) * 0.12 + (massif - 0.5) * 0.16 * smoothstep(0.97, 0.85, n.y);
	float rock_k = 1.0 - smoothstep(rock_full, rock_from, steep);
	rock_k *= 1.0 - path_k * 0.7;
	cliff = mix(cliff, tone(grass) * 0.8, smoothstep(0.55, 0.85, n.y + grit * 0.2) * step(0.3, COLOR.g) * 0.6);
	color = mix(color, cliff, rock_k);
	color = mix(color, vec3(dot(color, vec3(0.3, 0.5, 0.2))) * vec3(1.02, 1.0, 0.95), 0.45 * smoothstep(0.98, 0.8, n.y) * (1.0 - path_k));  // En cuesta, tonos de monte.
	// La nieve se queda en lo que no es pared, repisas incluidas.
	snow_k = max(snow_k, smoothstep(snow_line, snow_line + 16.0, place.y + (cloud - 0.5) * 34.0) * (1.0 - path_k));
	float lies = smoothstep(0.42, 0.7, n.y + (stone - 0.5) * 0.35);
	vec3 white = tone(snow) * (0.86 + 0.22 * grit) * (0.9 + 0.2 * cloud);
	color = mix(color, white, snow_k * lies * (1.0 - path_k * 0.75));

	ALBEDO = OUTPUT_IS_SRGB ? pow(color, vec3(1.0 / 2.2)) : color;
	ROUGHNESS = mix(0.95, 0.55, COLOR.a);
	SPECULAR = 0.2;
	float detail = mix(mix(grit, fine.b, 0.4), stone * 0.6 + crack * 0.6, rock_k);
	vec3 dx = dFdx(VERTEX);
	vec3 dy = dFdy(VERTEX);
	vec3 rx = cross(dy, NORMAL);
	vec3 ry = cross(NORMAL, dx);
	float area = dot(dx, rx);
	vec3 slope = sign(area) * (dFdx(detail) * rx + dFdy(detail) * ry);
	NORMAL = normalize(abs(area) * NORMAL - slope * mix(0.05, 0.16, rock_k));
}
