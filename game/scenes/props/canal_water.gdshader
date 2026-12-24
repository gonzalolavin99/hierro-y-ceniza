shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// El agua de un canal: corre hacia +X con rizos y vetas de espuma. Opaca: el fondo no se ve y no cuesta casi nada.

uniform sampler2D world : filter_linear_mipmap, repeat_enable;
uniform vec4 water : source_color = vec4(0.2, 0.32, 0.36, 1.0);
uniform float flow = 1.6;

varying vec3 place;

void vertex() {
	place = VERTEX;
}

void fragment() {
	vec2 at = vec2(place.x - TIME * flow, place.z);
	float a = texture(world, at * vec2(0.09, 0.32)).a;
	float b = texture(world, (at + vec2(TIME * 0.5, 0.0)) * vec2(0.16, 0.55) + 0.37).g;
	float foam = smoothstep(0.62, 0.8, a * 0.6 + b * 0.5);
	vec3 base = OUTPUT_IS_SRGB ? pow(water.rgb, vec3(2.2)) : water.rgb;
	base = mix(base * (0.7 + b * 0.6), vec3(0.42, 0.46, 0.46), foam * 0.45);
	ALBEDO = OUTPUT_IS_SRGB ? pow(base, vec3(1.0 / 2.2)) : base;
	ROUGHNESS = 0.18 + foam * 0.5;
	SPECULAR = 0.6;
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4((a - 0.5) * 0.5, 0.0, (b - 0.5) * 0.5, 0.0)).xyz);
}
