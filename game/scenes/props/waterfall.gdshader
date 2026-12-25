shader_type spatial;
render_mode cull_disabled, depth_draw_never, shadows_disabled, specular_disabled;
// Una cascada (Waterfall): hilos de agua que caen cada vez más deprisa y se rompen en espuma. UV.y va de 0 (arriba) a 1.

uniform sampler2D world : filter_linear_mipmap, repeat_enable;
uniform float tall = 10.0;
uniform float wide = 3.0;

void fragment() {
	float fall = sqrt(UV.y + 0.05);
	vec2 at = vec2(UV.x * wide * 0.32, fall * tall * 0.12 - TIME * 0.42);
	float threads = texture(world, at).g * 0.6 + texture(world, at * vec2(2.7, 1.6) + vec2(0.4, -TIME * 0.2)).b * 0.4;
	float edge = smoothstep(0.0, 0.22, UV.x) * smoothstep(1.0, 0.78, UV.x);
	float foam = smoothstep(0.35, 0.66, threads + 0.16 * UV.y);
	vec3 c = mix(vec3(0.36, 0.46, 0.52), vec3(0.9, 0.93, 0.95), foam);
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c, vec3(2.2));
	ALPHA = clamp(edge * (0.5 + 0.6 * foam) * smoothstep(0.0, 0.04, UV.y), 0.0, 0.96);
	ROUGHNESS = 0.7;
}
