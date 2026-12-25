shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, shadows_disabled, fog_disabled;
// El cielo (SkyDome): del horizonte, del color de la niebla, a lo alto; el resplandor del sol y dos capas de nubes que
// pasan despacio, con el canto encendido por donde da la luz. Va siempre alrededor de la cámara.

uniform sampler2D world : filter_linear_mipmap, repeat_enable;
uniform vec3 horizon : source_color = vec3(0.6, 0.58, 0.54);
uniform vec3 zenith : source_color = vec3(0.32, 0.37, 0.44);
uniform vec3 lit : source_color = vec3(0.92, 0.86, 0.78);
uniform vec3 shade : source_color = vec3(0.45, 0.46, 0.5);
// Cuánto cielo tapan las nubes (0–1), y cuánto se ven las estrellas.
uniform float cover = 0.5;
uniform float stars = 0.0;
uniform vec3 sun_way = vec3(-0.433, 0.5, 0.75);

varying vec3 way;

void vertex() {
	way = VERTEX;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD + VERTEX, 1.0)).xyz;
}

vec3 tone(vec3 c) {
	return OUTPUT_IS_SRGB ? pow(c, vec3(2.2)) : c;
}

float puff(vec2 at) {
	float big = texture(world, at).a;
	float mid = texture(world, at * 2.7 + vec2(0.31, 0.12)).a;
	float small = texture(world, at * 7.3 + vec2(0.7, 0.4)).a;
	return big * 0.55 + mid * 0.3 + small * 0.15;
}

void fragment() {
	vec3 d = normalize(way);
	float up = max(d.y, 0.0);
	float toward = max(dot(d, normalize(sun_way)), 0.0);
	vec3 color = mix(tone(horizon), tone(zenith), 1.0 - exp(-up * 3.2));
	color += tone(lit) * (pow(toward, 5.0) * 0.16 + pow(toward, 60.0) * 0.3) * (1.0 - stars);
	vec2 star = d.xz / (up + 0.35) * 34.0;
	float spark = fract(sin(dot(floor(star), vec2(12.9898, 78.233))) * 43758.5453);
	color += stars * smoothstep(0.985, 1.0, spark) * smoothstep(0.32, 0.05, length(fract(star) - 0.5)) * smoothstep(0.03, 0.25, up);
	// Las nubes se ven más juntas cuanto más cerca del horizonte.
	vec2 at = d.xz / (up + 0.16);
	vec2 wind = vec2(TIME * 0.0011, TIME * 0.0006);
	float body = puff(at * 0.055 + wind);
	float toward_sun = puff(at * 0.055 + wind + normalize(sun_way.xz) * 0.018);
	float edge = mix(0.66, 0.36, cover);
	float cloud = smoothstep(edge, edge + 0.13, body);
	float thick = smoothstep(edge, edge + 0.3, body);
	vec3 tint = mix(tone(lit), tone(shade), clamp(thick * 0.75 + (toward_sun - body) * 5.0 + 0.1, 0.0, 1.0));
	float high = smoothstep(0.45, 0.8, texture(world, at * vec2(0.03, 0.11) + wind * 2.0).a) * 0.3;
	color = mix(color, tone(lit), high * (1.0 - stars * 0.8) * smoothstep(0.05, 0.4, up));
	color = mix(color, tint, cloud * smoothstep(0.02, 0.22, up) * 0.92);
	color = mix(tone(horizon), color, smoothstep(-0.02, 0.16, d.y));
	ALBEDO = OUTPUT_IS_SRGB ? pow(color, vec3(1.0 / 2.2)) : color;
}
