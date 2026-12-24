class_name GroundWave
extends Node3D
## La onda que levanta un mazazo en el suelo (zapador): un anillo que se abre a ras de tierra. Se salta, como un barrido; no
## se puede parar. Lleva el filo rojo de los golpes peligrosos, y hiere una sola vez, al pasar por debajo de Kael.

const SPEED: float = 7.5
const START: float = 0.5
const BAND: float = 0.45
const DAMAGE: float = 14.0
const POSTURE: float = 24.0

var _owner: Enemy
var _reach: float
var _radius: float = START
var _done: bool = false
var _ring: MeshInstance3D
var _next_dust: float = START


static func spread(by: Enemy, at: Vector3, reach: float) -> GroundWave:
	var wave := GroundWave.new()
	wave._owner = by
	wave._reach = reach
	by.get_parent().add_child(wave)
	wave.global_position = at
	return wave


func _ready() -> void:
	add_to_group("ground_waves")
	var torus := TorusMesh.new()
	torus.inner_radius = 0.93
	torus.outer_radius = 1.0
	torus.rings = 40
	torus.ring_segments = 4
	var glow := StandardMaterial3D.new()
	glow.albedo_color = StylePalette.DANGER
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	torus.material = glow
	_ring = MeshInstance3D.new()
	_ring.mesh = torus
	_ring.position.y = 0.08
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_ring)


func _physics_process(delta: float) -> void:
	_radius += SPEED * delta
	if _radius >= _reach or not is_instance_valid(_owner):
		queue_free()
		return
	_ring.scale = Vector3(_radius, 1.0, _radius)
	if _radius >= _next_dust:
		_next_dust += 0.9
		var many: int = 7
		for i in many:
			var angle: float = TAU * i / many + _radius
			CombatFX.scuff(global_position + Vector3(cos(angle), 0.0, sin(angle)) * _radius, &"stone", 3)
	var player: Player = _owner.target
	if _done or player == null:
		return
	var gap: Vector3 = player.global_position - global_position
	if absf(Vector2(gap.x, gap.z).length() - _radius) > BAND:
		return
	if not player.is_on_floor() or absf(gap.y) > 0.8:
		return  # En el aire: pasa por debajo.
	var hit := HitData.create(_owner, DAMAGE * _owner.damage_scale, POSTURE, 0.0)
	hit.kind = HitData.Kind.SWEEP
	_done = player.receive_hit(hit) != HitData.Result.IGNORED
