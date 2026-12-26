shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Las cumbres lejanas (MountainRing): roca a vetas, bosque abajo y nieve arriba, con su lado de sol y su lado de sombra. El
// aire de en medio (haze) se las va comiendo con la distancia y por abajo: así hay cordillera detrás de cordillera.

uniform sampler2D world : filter_linear_mipmap, repeat_enable;
uniform vec3 haze : source_color = vec3(0.6, 0.6, 0.6);
uniform vec3 light : source_color = vec3(1.0, 0.93, 0.82);
uniform vec3 rock : source_color = vec3(0.30, 0.32, 0.36);
uniform vec3 wood : source_color = vec3(0.20, 0.25, 0.21);
uniform vec3 snow : source_color = vec3(0.86, 0.88, 0.92);
uniform float snow_line = 150.0;
uniform float air = 0.55;
uniform vec3 sun_way = vec3(-0.433, 0.5, 0.75);

varying vec3 place;
varying vec3 face;
varying float far;

void vertex() {
	place = VERTEX;
	face = NORMAL;
	far = COLOR.r;
}

vec3 tone(vec3 c) {
	return OUTPUT_IS_SRGB ? pow(c, vec3(2.2)) : c;
}

void fragment() {
	vec2 round_at = vec2(atan(place.z, place.x) * 90.0, place.y);
	vec4 a = texture(world, round_at * vec2(0.021, 0.012));
	vec4 b = texture(world, round_at * vec2(0.006, 0.0045) + vec2(0.3, 0.6));
	vec4 c = texture(world, place.xz * 0.011);
	vec3 n = normalize(face + vec3(a.g - 0.5, 0.0, c.g - 0.5) * 0.9 + vec3(b.a - 0.5, 0.0, a.a - 0.5) * 0.8);
	float sun = clamp(dot(n, normalize(sun_way)) * 1.15 + 0.12, 0.0, 1.0);
	vec3 color = tone(rock) * (0.35 + 1.1 * smoothstep(0.3, 0.7, a.g)) * (0.7 + 0.6 * smoothstep(0.35, 0.65, b.g));
	float low = smoothstep(snow_line * 0.62, snow_line * 0.25, place.y + (b.a - 0.5) * 70.0);
	color = mix(color, tone(wood) * (0.6 + 0.8 * a.b), low * smoothstep(0.35, 0.6, n.y));
	float lies = smoothstep(0.36, 0.62, n.y + (a.g - 0.5) * 0.5) * smoothstep(snow_line - 25.0, snow_line + 35.0, place.y + (b.a - 0.5) * 90.0);
	color = mix(color, tone(snow), lies);
	color *= mix(vec3(0.36, 0.43, 0.57), tone(light) * 1.12, sun);
	// Están a más de medio kilómetro: siempre más claras que los montes de delante; si no, parecen flotar.
	float veil = clamp(0.3 + air * mix(0.6, 1.0, far) + 0.42 * smoothstep(170.0, 0.0, place.y), 0.0, 0.97);
	color = mix(color, tone(haze), veil);
	ALBEDO = OUTPUT_IS_SRGB ? pow(color, vec3(1.0 / 2.2)) : color;
}
