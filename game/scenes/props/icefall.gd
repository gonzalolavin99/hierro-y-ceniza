class_name Icefall
extends RefCounted
## Una cascada helada: carámbanos gruesos y apretados que cuelgan de un borde, unos delante de otros, azules por dentro.


## Cuelga de `top` (el centro del borde), `wide` × `tall` m, mirando hacia `out`.
static func hang(l: LevelLayout, top: Vector3, out: Vector3, wide: float, tall: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(top)
	var lean: float = 0.38  # La pared del barranco baja abierta: el hielo va pegado a ella.
	var side: Vector3 = out.cross(Vector3.UP).normalized()
	for i in int(wide * 5.0):
		var x: float = rng.randf_range(-0.5, 0.5)
		var long: float = tall * rng.randf_range(0.5, 1.0) * (1.0 - 1.1 * absf(x))
		var thick: float = rng.randf_range(0.22, 0.55)
		var cone := CylinderMesh.new()
		cone.top_radius = thick
		cone.bottom_radius = thick * 0.12
		cone.height = long
		cone.radial_segments = 6
		cone.rings = 1
		var tone: Color = Color("9fb6c4").lerp(Color("d5dfe6"), rng.randf())
		l._batch.add(cone, Transform3D(Basis(side, lean + rng.randf_range(-0.03, 0.03)) * Basis(Vector3.UP, rng.randf() * TAU), top + side * x * wide + out * rng.randf_range(0.0, 0.7) + Basis(side, lean) * Vector3.DOWN * long * 0.48), tone)
	MountainDressing.drift(l, top + Vector3.DOWN * 0.1, Vector3(wide * 1.15, 0.5, 1.8), atan2(-side.z, side.x))
