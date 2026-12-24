shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// La misma superficie, para lo que se ve por los dos lados (capas, cintas).
#include "res://scripts/systems/surface.gdshaderinc"
