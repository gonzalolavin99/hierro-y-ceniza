class_name Snare
extends Area3D
## Cepo de hierro en el suelo (la mecánica del Acto II, docs/18 §3). Al que lo pisa lo sujeta un momento y le hace
## algo de daño; nunca mata por sí solo. Se salta, se cruza con la voltereta o el paso rápido, se rodea, o se desarma
## de un tajo. También atrapa a los enemigos: a los que no saben que está ahí, y al trampero si lo empujan encima.
## - Colocado en el nivel: vuelve a estar montado al descansar o morir.
## - Dejado en combate (`temporary`): tarda ARM_TIME en montarse y desaparece al reiniciar el mundo.

enum Phase { ARMING, SET, SPRUNG }

const RADIUS: float = 0.42
const ARM_TIME: float = 0.7
const DAMAGE: float = 14.0
const ENEMY_DAMAGE: float = 16.0
const ENEMY_POSTURE: float = 32.0
## Quien sabe dónde está solo cae si lo empujan con esta fuerza (m/s).
const SHOVE: float = 1.2
## Cada cuánto brilla, para que se vea a tiempo.
const GLINT_EVERY: float = 2.4

@export var temporary: bool = false

static var _jaw_mesh: ArrayMesh
static var _plate_mesh: CylinderMesh

var state: Phase = Phase.SET
var _left: float = 0.0
var _glint_left: float = 0.0
var _jaws: Array[Node3D] = []
var _iron: StandardMaterial3D
var _hurtbox: Hurtbox


## Deja uno en combate, apoyado en el suelo bajo `at`. Devuelve null si ahí no hay suelo.
static func drop(parent: Node3D, at: Vector3) -> Snare:
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.8, at + Vector3.DOWN * 1.0, 1)
	var hit: Dictionary = parent.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	var snare := Snare.new()
	snare.temporary = true
	parent.add_child(snare)
	snare.global_position = hit["position"]
	return snare


func _ready() -> void:
	add_to_group("snares")
	collision_layer = 0
	collision_mask = 2 | 4  # Los cuerpos de Kael y de los enemigos.
	monitorable = false
	var shape := CollisionShape3D.new()
	var disc := CylinderShape3D.new()
	disc.radius = RADIUS
	disc.height = 0.24
	shape.shape = disc
	shape.position.y = 0.12
	add_child(shape)
	# Para desarmarlo de un tajo. Bajo, para no parar los virotes que van a un enemigo.
	_hurtbox = Hurtbox.new()
	_hurtbox.target = self
	_hurtbox.collision_layer = 16
	_hurtbox.collision_mask = 0
	var reach := CollisionShape3D.new()
	var box := CylinderShape3D.new()
	box.radius = RADIUS
	box.height = 0.8
	reach.shape = box
	reach.position.y = 0.4
	_hurtbox.add_child(reach)
	add_child(_hurtbox)
	_build()
	_glint_left = randf_range(0.2, GLINT_EVERY)
	_set_state(Phase.ARMING if temporary else Phase.SET)


func is_armed() -> bool:
	return state == Phase.SET


func _physics_process(delta: float) -> void:
	match state:
		Phase.ARMING:
			_left -= delta
			if _left <= 0.0:
				_set_state(Phase.SET)
		Phase.SET:
			_glint(delta)
			for body in get_overlapping_bodies():
				if _catches(body):
					_snap(body)
					return


## Un golpe de Kael lo desarma. No cuenta como golpe a nadie.
func receive_hit(hit: HitData) -> int:
	if state != Phase.SPRUNG and hit.attacker is Player:
		Sfx.play(&"snare_snap", global_position, -4.0)
		CombatFX.sparks(global_position + Vector3.UP * 0.15, 8, 3.0)
		_set_state(Phase.SPRUNG)
	return HitData.Result.IGNORED


## Al descansar o morir Kael.
func on_world_reset() -> void:
	if temporary:
		queue_free()
	else:
		_set_state(Phase.SET)


func _catches(body: Node3D) -> bool:
	var player := body as Player
	if player:
		return player.is_on_floor() and not player.invulnerable and not player.is_dead() \
				and player.state_machine.current.name not in [&"Scripted", &"Rest", &"Deathblow", &"Snared"]
	var enemy := body as Enemy
	if enemy == null or enemy.is_dead() or not enemy.is_on_floor() or enemy.evading:
		return false
	if enemy.state_name() in [&"Broken", &"Rally", &"Scripted"]:
		return false
	return not enemy.knows_snares or enemy.push.length() >= SHOVE


func _snap(body: Node3D) -> void:
	_set_state(Phase.SPRUNG)
	Sfx.play(&"snare_snap", global_position)
	CombatFX.sparks(global_position + Vector3.UP * 0.2, 10, 3.5)
	if body is Player:
		(body as Player).receive_snare(DAMAGE)
	else:
		(body as Enemy).receive_snare(ENEMY_DAMAGE, ENEMY_POSTURE)


func _set_state(new_state: Phase) -> void:
	state = new_state
	_left = ARM_TIME
	_hurtbox.set_deferred("monitorable", state != Phase.SPRUNG)
	# Montado: las dos quijadas abiertas, casi planas. Saltado: cerradas hacia arriba.
	var open: float = [0.8, 0.22, 1.45][state]
	for i in _jaws.size():
		_jaws[i].rotation.x = open
	_iron.albedo_color = StylePalette.SLATE_DARK.darkened(0.35) if state != Phase.SPRUNG else StylePalette.SLATE


## Un destello corto cada pocos segundos: el cepo siempre se puede ver.
func _glint(delta: float) -> void:
	_glint_left -= delta
	if _glint_left <= 0.0:
		_glint_left = GLINT_EVERY
	_iron.emission_energy_multiplier = 1.6 * maxf(1.0 - _glint_left / 0.35, 0.0) if _glint_left < 0.35 else 0.0


## En bloques: un plato y dos medias lunas con dientes. Cada pieza es una sola malla, compartida por todos los cepos.
func _build() -> void:
	_iron = StandardMaterial3D.new()
	_iron.metallic = 0.3
	_iron.roughness = 0.5
	_iron.emission_enabled = true
	_iron.emission = StylePalette.STEEL.lightened(0.4)
	_iron.emission_energy_multiplier = 0.0
	if _jaw_mesh == null:
		_plate_mesh = CylinderMesh.new()
		_plate_mesh.top_radius = 0.16
		_plate_mesh.bottom_radius = 0.16
		_plate_mesh.height = 0.03
		_jaw_mesh = _build_jaw()
	_mesh(self, _plate_mesh, Vector3(0.0, 0.03, 0.0))
	for side in 2:
		var turn := Node3D.new()
		turn.rotation.y = PI * side
		turn.position.y = 0.03
		add_child(turn)
		var jaw := Node3D.new()
		turn.add_child(jaw)
		_jaws.append(jaw)
		_mesh(jaw, _jaw_mesh, Vector3.ZERO)


## Media luna en el plano XZ, delante del eje de giro (X).
static func _build_jaw() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps: int = 7
	var bar := BoxMesh.new()
	bar.size = Vector3(0.06, 0.05, PI * RADIUS / steps)
	var tooth := CylinderMesh.new()
	tooth.top_radius = 0.0
	tooth.bottom_radius = 0.03
	tooth.height = 0.13
	tooth.radial_segments = 4
	tooth.rings = 0
	for i in steps:
		var angle: float = PI * (i + 0.5) / steps
		var at := Vector3(cos(angle), 0.0, -sin(angle)) * (RADIUS - 0.04)
		tool.append_from(bar, 0, Transform3D(Basis(Vector3.UP, angle), at))
		tool.append_from(tooth, 0, Transform3D(Basis(), at + Vector3.UP * 0.07))
	return tool.commit()


func _mesh(parent: Node3D, mesh: Mesh, at: Vector3) -> void:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = _iron
	node.position = at
	parent.add_child(node)
