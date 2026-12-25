shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never;
// Una lengua de fuego: un plano que mira siempre a la cámara (de pie), con el borde comido por ruido que sube.
uniform float seed = 0.0;
uniform float speed = 1.6;
uniform float calm = 1.0; // Cuánto la mueve el aire: 1 en una hoguera, casi nada en una vela.

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	vec3 to = CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz;
	vec3 side = normalize(vec3(to.z, 0.0001, -to.x));
	float tall = length(MODEL_MATRIX[1].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(side, 0.0), vec4(0.0, tall, 0.0, 0.0), vec4(cross(side, vec3(0.0, 1.0, 0.0)), 0.0), MODEL_MATRIX[3]);
}

void fragment() {
	float up = 1.0 - UV.y;
	float t = TIME * speed + seed * 7.3;
	float big = noise(vec2(UV.x * 2.6 + seed * 3.1, up * 1.7 - t));
	float small = noise(vec2(UV.x * 7.0 - seed, up * 5.0 - t * 2.1));
	float x = (UV.x - 0.5) + ((big - 0.5) * up * 0.62 + (small - 0.5) * up * 0.16) * calm;
	float wide = 0.4 * pow(1.0 - up, 0.75) * smoothstep(-0.12, 0.16, up);
	float body = wide * (0.72 + 0.5 * mix(0.5, small, calm)) - abs(x);
	float heat = clamp(body / 0.24, 0.0, 1.0);
	ALBEDO = mix(vec3(0.95, 0.24, 0.03), mix(vec3(1.0, 0.52, 0.1), vec3(1.0, 0.86, 0.5), smoothstep(0.55, 1.0, heat * (1.15 - up * 0.6))), smoothstep(0.0, 0.5, heat));
	ALPHA = smoothstep(0.0, 0.07, body) * (0.9 - 0.45 * up);
}
