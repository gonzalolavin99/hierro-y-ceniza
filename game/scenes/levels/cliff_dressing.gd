class_name CliffDressing
extends RefCounted
## Una pared de roca de verdad (docs/21): estratos que se amontonan retranqueados, algún contrafuerte, moles detrás, cascajo
## al pie y lo que crece en las repisas (o la nieve que se posa). Solo de vista: lo que choca es recto (LevelLayout._cliff).


static func dress(l: LevelLayout, from: Vector3, to: Vector3, height: float, snowy: bool) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(from) ^ hash(to)
	var run: Vector3 = to - from
	var along: Vector3 = run.normalized()
	var across := Vector3(-along.z, 0.0, along.x)
	var yaw: float = atan2(-along.z, along.x)
	# `back`: hacia el monte. Cero si hay camino por los dos lados.
	var middle: Vector3 = (from + to) * 0.5
	var back: float = 0.0
	if l.terrain:
		var one: float = l.terrain.outside(middle.x + across.x * 3.0, middle.z + across.z * 3.0)
		var other: float = l.terrain.outside(middle.x - across.x * 3.0, middle.z - across.z * 3.0)
		back = signf(one - other) if absf(one - other) > 0.8 else 0.0
	var dip: float = rng.randf_range(-0.09, 0.09)  # Los estratos de una pared caen todos hacia el mismo lado.
	var base: Color = LevelLayout.CLIFF.lerp(StylePalette.STONE, rng.randf_range(0.0, 0.2))
	var at: float = rng.randf_range(0.2, 0.9)
	var next_mass: float = rng.randf_range(0.0, 3.0)
	while at < run.length():
		var wide: float = rng.randf_range(2.6, 4.8)
		var spot: Vector3 = from + along * at
		var swell: float = 0.8 + 0.22 * sin(at * 0.31 + from.x) + 0.14 * sin(at * 0.83 + from.z)
		var tall: float = height * clampf(swell + rng.randf_range(-0.14, 0.14), 0.55, 1.3)
		var kind: float = rng.randf()
		if kind < 0.62:
			_strata(l, rng, spot, across, back, yaw, dip, wide, tall, base, snowy)
		else:  # Un contrafuerte de una pieza.
			var turn := Basis(Vector3.UP, yaw + rng.randf_range(-0.22, 0.22)) * Basis(Vector3.BACK, dip + rng.randf_range(-0.07, 0.07))
			var size := Vector3(wide * 0.9, tall * 1.08 + 1.2, rng.randf_range(1.7, 2.3))
			_rock(l, spot + Vector3.DOWN * 1.2, size, turn, base.lightened(rng.randf_range(0.0, 0.1)), snowy)
		if at > next_mass and back != 0.0:
			next_mass = at + rng.randf_range(5.0, 9.0)
			var size := Vector3(rng.randf_range(5.0, 8.5), tall * rng.randf_range(1.15, 1.55) + 1.5, rng.randf_range(3.6, 5.0))
			_rock(l, spot + across * back * rng.randf_range(2.6, 3.4) + Vector3.DOWN * 1.5, size, Basis(Vector3.UP, yaw + rng.randf_range(-0.4, 0.4)) * Basis(Vector3.BACK, dip), base.darkened(0.06), snowy)
		_foot(l, rng, spot, along, across, back, wide, yaw, base, snowy)
		at += wide * rng.randf_range(0.6, 0.85)


static func _rock(l: LevelLayout, foot: Vector3, size: Vector3, turn: Basis, color: Color, snowy: bool) -> void:
	l._rock_mesh(foot, size, color, turn, RockMesh.Kind.SLAB)
	l._snow_on(foot, size, turn, RockMesh.Kind.SLAB, MountainDressing.SNOW_CAP if snowy else StylePalette.MOSS.darkened(0.12))


## Tres o cuatro bancos de piedra, cada uno algo más atrás y más estrecho que el de abajo.
static func _strata(l: LevelLayout, rng: RandomNumberGenerator, spot: Vector3, across: Vector3, back: float, yaw: float, dip: float, wide: float, tall: float, base: Color, snowy: bool) -> void:
	var layers: int = 3 if tall < 7.0 else 4
	var y: float = -1.0
	var share: float = (tall + 1.0) / layers
	for k in layers:
		var thick: float = share * rng.randf_range(0.85, 1.2)
		var turn := Basis(Vector3.UP, yaw + rng.randf_range(-0.16, 0.16)) * Basis(Vector3.BACK, dip + rng.randf_range(-0.04, 0.04))
		var size := Vector3(wide * rng.randf_range(0.92, 1.18), thick + 0.6, 2.5 - 0.28 * k)
		var foot: Vector3 = spot + across * back * (0.12 + 0.3 * k) + turn.x * rng.randf_range(-0.4, 0.4) + Vector3.UP * y
		_rock(l, foot, size, turn, base.lightened(rng.randf_range(0.0, 0.09) + 0.025 * k), snowy)
		y += thick
		if snowy or rng.randf() < 0.3:
			continue
		# En la repisa, por la cara de delante (o por las dos).
		for face: float in ([-back] if back != 0.0 else [-1.0, 1.0]):
			var ledge: Vector3 = foot + across * face * (size.z * 0.36) + turn.x * rng.randf_range(-0.35, 0.35) * wide + Vector3.UP * (thick + 0.42)
			var green: Color = StylePalette.MOSS.lerp(StylePalette.STRAW, rng.randf_range(0.0, 0.35)).lightened(rng.randf_range(0.0, 0.08))
			match rng.randi() % 4:
				0: l._plant_one(PlantMesh.Kind.BUSH, ledge + Vector3.DOWN * 0.15, rng.randf_range(0.5, 0.95), green, rng.randf() * TAU)
				1: l._plant_one(PlantMesh.Kind.TURF, ledge + Vector3.DOWN * 0.1, rng.randf_range(0.9, 1.5), green.lightened(0.06), rng.randf() * TAU, 1.5)
				_:
					var out: Vector3 = across * face
					l._plant_one(PlantMesh.Kind.IVY, ledge + out * 0.26 + Vector3.DOWN * 0.12, rng.randf_range(1.0, 1.7), green.darkened(0.12), atan2(out.x, out.z), rng.randf_range(0.8, 1.5))


## Al pie: cascajo caído, de mayor a menor, y hierba (o ventisquero) que tapa la juntura.
static func _foot(l: LevelLayout, rng: RandomNumberGenerator, spot: Vector3, along: Vector3, across: Vector3, back: float, wide: float, yaw: float, base: Color, snowy: bool) -> void:
	for face: float in ([-back] if back != 0.0 else [-1.0, 1.0]):
		for k in rng.randi_range(1, 3):
			var size: float = rng.randf_range(0.3, 1.0) / (1.0 + 0.4 * k)
			var foot: Vector3 = spot + along * wide * rng.randf_range(-0.5, 0.5) + across * face * (1.05 + 0.22 * k) + Vector3.DOWN * size * 0.25
			var turn := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.3, 0.3))
			var dims := Vector3(size * 1.4, size, size * 1.1)
			l._rock_mesh(foot, dims, base.lightened(rng.randf_range(0.0, 0.08)), turn)
			if snowy:
				l._snow_on(foot, dims, turn)
		if snowy:
			continue
		for k in 2:
			var at: Vector3 = spot + along * wide * rng.randf_range(-0.5, 0.5) + across * face * rng.randf_range(1.1, 1.7)
			var green: Color = StylePalette.MOSS.lerp(StylePalette.STRAW, rng.randf_range(0.05, 0.45)).lightened(0.05)
			if rng.randf() < 0.3:
				l._plant_one(PlantMesh.Kind.BUSH, at + Vector3.DOWN * 0.08, rng.randf_range(0.45, 0.85), green, rng.randf() * TAU)
			elif rng.randf() < 0.4:
				l._plant_one(PlantMesh.Kind.FERN, at, rng.randf_range(0.8, 1.3), green.lightened(0.05), rng.randf() * TAU)
			else:
				l._plant_one(PlantMesh.Kind.TURF, at, rng.randf_range(1.0, 1.5), green, rng.randf() * TAU, 1.5)
	if snowy:  # El ventisquero: que la pared no corte la nieve en línea recta.
		MountainDressing.drift(l, spot, Vector3(wide * rng.randf_range(1.2, 1.9), rng.randf_range(0.3, 0.75), 2.0 + rng.randf_range(1.0, 2.2)), yaw + rng.randf_range(-0.15, 0.15))
