class_name Villager
extends Node3D
## Aldeano (Paso 4.2): gente de la aldea que cuenta lo que pasa sin explicarlo. No pelea y no es un enemigo:
## no está en el grupo "enemies" (no se fija, ni lo ven las bombas ni Squad), no tiene Hurtbox (los tajos lo
## atraviesan) y tiene colisión para no atravesarlo. Cuando Kael pasa a menos de TALK_RANGE dice su frase una
## sola vez (Story "villager_<evento>", se guarda); tras vencer a Varga dice otra, también una vez (evento
## "<evento>_after", paso 4.5). Antes de Varga, la niña y la madre dicen además una frase según la promesa
## del prólogo (paso 4.6). La cabeza lo sigue con la mirada (como mucho 60°).
## Gestos (#29): la barrendera barre (la escoba se balancea siempre) y la madre tapa los ojos de su hija cuando
## Kael está cerca (`cover_eyes_of`).
## El anciano está sentado ante la hoguera (`gesture` = &"sit"; se levanta si se aparta) y el hombre del camino mira a lo
## lejos con la mano en la frente (&"gaze") hasta que Kael se acerca.
## Con la promesa «Acabaré con ellos» se apartan hasta DODGE_DISTANCE cuando Kael pasa a menos de DODGE_RANGE y
## vuelven a más de RETURN_RANGE (#41); la hija copia a la madre. Solo visual, no se guarda.
## Susto (#46): si un enemigo entra en alerta a ≤ SCARE_RANGE (señal Events.enemy_alerted), se encoge y aparta la mirada SCARE_TIME s.
## Se construye en código, con bloques de colores de StylePalette (el arte llega en el paso 7).

## Distancia en el suelo a la que habla.
const TALK_RANGE: float = 4.0
## Si Kael se queda con él tantos segundos después de su frase, añade algo ("<evento>_more"); y si sigue ahí, le habla a Frank (FrankChat).
const LINGER: float = 2.5
## Distancia a la que gira la cabeza hacia Kael.
const LOOK_RANGE: float = 7.0
## Giro máximo de la cabeza (unos 60°).
const HEAD_TURN_MAX: float = 1.05
const HEAD_TURN_SPEED: float = 4.0
## Altura de la colisión, igual para todos (Kael salta 1,5 m: así no se queda de pie sobre una cabeza).
const BODY_HEIGHT: float = 1.9
## Hoja del dibujo: en alto (mirándola) y bajada (paso 4.6, si Kael prometió «Acabaré con ellos»).
const PAPER_UP: Vector3 = Vector3(0.0, 0.85, 0.3)
const PAPER_DOWN: Vector3 = Vector3(0.0, 0.5, 0.24)
## Escoba (gesto de barrer, #29): balanceo de lado a lado alrededor de las manos.
const BROOM_SWING: float = 0.35  # rad, a cada lado
const BROOM_PERIOD: float = 1.2  # s por ciclo completo
## Punta de arriba del palo (donde lo agarra): misma posición que tenía el palo fijo.
const BROOM_GRIP: Vector3 = Vector3(0.32, 1.26, 0.40)
const BROOM_TILT: float = 0.35
## Tapar los ojos (#29): hombro y mano en reposo (en local, se multiplican por size; x lleva el signo del lado de la hija).
const SHOULDER: Vector3 = Vector3(0.2, 1.25, 0.0)
const HAND_REST: Vector3 = Vector3(0.24, 0.75, 0.08)
## Largo del brazo, del hombro a la mano.
const ARM: float = 0.56
const HAND_SPEED: float = 1.5  # m/s
## Sentado: cuánto baja el cuerpo (lo que sobra queda bajo el suelo) y altura de las rodillas.
const SIT_DROP: float = 0.45
const KNEE: float = 0.46
const SIT_SPEED: float = 2.0  # fracción por segundo (medio segundo en levantarse)
## Mirar a lo lejos: la mano en la frente (respecto a la cabeza) y el barrido lento de la mirada.
const BROW: Vector3 = Vector3(0.05, 0.1, 0.17)
## Lo mismo para la mano de FolkArm: atravesada sobre las cejas.
const SHADE_AT: Vector3 = Vector3(0.035, 0.158, 0.155)
const GAZE_SWING: float = 0.45  # rad, a cada lado
const GAZE_PERIOD: float = 9.0  # s
## Apartarse (#41, solo si Kael prometió «Acabaré con ellos»; también tras Varga). Distancias en el suelo.
const DODGE_RANGE: float = 1.8    # Kael más cerca que esto: se aparta
const RETURN_RANGE: float = 4.0   # Kael más lejos que esto: vuelve a su sitio
const DODGE_DISTANCE: float = 0.6 # cuánto se aparta como mucho
const DODGE_SPEED: float = 1.5    # m/s
## Radio de la colisión y holgura contra los muros.
const BODY_RADIUS: float = 0.3
const WALL_MARGIN: float = 0.05
## Susto (#46): si un enemigo entra en alerta a esta distancia, el aldeano se encoge y aparta la mirada.
const SCARE_RANGE: float = 12.0
## Segundos que dura el susto sin nuevas alertas.
const SCARE_TIME: float = 4.0
## Cuánto se encoge el cuerpo (escala vertical: 1 = normal).
const SCARE_SQUASH: float = 0.12
const SCARE_SPEED: float = 3.0  # fracción de encogido por segundo (≈0,3 s en bajar)

## Evento en VoiceLines.LINES[&"villager"]. Vacío = no habla.
@export var event: StringName = &""
@export var robe: Color = StylePalette.EARTH
## Bufanda de lana (la gente de la montaña). Transparente = no lleva.
@export var scarf: Color = Color.TRANSPARENT
## Escala de lo que se ve (la colisión no cambia).
@export var size: float = 1.0
## Marca de la historia que cambia lo que dice (evento "<evento>_after"). La de la aldea del Paso es la de Varga.
@export var after: StringName = VargaArena.DEFEATED_FLAG
## Se aparta de Kael siempre, sea cual sea la promesa del prólogo (la gente de la Ciudad del Río).
@export var shy: bool = false
## No se aparta nunca, haya prometido lo que haya prometido (el Abrigo de Aren).
@export var bold: bool = false
## Lo que pregunta cuando cae Orme y el agua baja turbia (Acto III), en lugar de lo demás. Vacío = nada.
@export var asks: StringName = &""
## Objeto que lleva: &"broom", &"drawing", &"bucket", &"ledger" o vacío.
@export var prop: StringName = &""
## Gesto cotidiano: &"sit", &"gaze" o vacío.
@export var gesture: StringName = &""

## Quién es (VillagerMesh): vacío = se deduce de lo que cuenta, lo que lleva y su tamaño.
@export var guise: StringName = &""

var _player: Player
## Para que cada uno tenga siempre la misma cara.
var _lingered: float = 0.0
var _seed: int = 0
var _head: Node3D
var _paper: MeshInstance3D
var _broom: Node3D
var _broom_time: float = 0.0
## Aldeano al que tapa los ojos (solo la madre). null = no hace el gesto.
var _covered: Villager
var _legs: Node3D
var _sit: float = 0.0  # 1 = sentado, 0 = de pie
var _gaze_time: float = 0.0
var _arm: Node3D
var _fore: Node3D
var _elbow: MeshInstance3D
var _hand: Node3D  # El centro de la palma.
var _limb: FolkArm  # El brazo con la calidad del elenco; null = el sencillo (_arm, _fore, _elbow).
var _shoulder: Vector3
var _hand_rest: Vector3
var _hand_pos: Vector3
## Sitio original (global) y desplazamiento actual en el suelo (#41).
var _home: Vector3
var _dodge: Vector3 = Vector3.ZERO
var _dodge_goal: Vector3 = Vector3.ZERO
## La hija: copia el desplazamiento de su madre en vez de calcular el suyo. null = se mueve sola.
var _leader: Villager
var _wall: StaticBody3D
var _body: MeshInstance3D  # el cuerpo, para encogerlo
var _scare_left: float = 0.0  # s de susto restantes (0 = tranquilo)
var _scare_from: Vector3  # dónde estaba el enemigo (se guarda la posición, no el nodo: puede morir)
var _cower: float = 0.0  # 0 = de pie, 1 = encogido del todo


func _ready() -> void:
	add_to_group("villagers")
	_build()
	FarDetail.limit(self, FarDetail.PROPS)
	_home = global_position
	Story.changed.connect(_sync)
	Events.enemy_alerted.connect(_on_enemy_alerted)
	_sync.call_deferred()


## Evento que toca ahora: tras vencer a Varga, el de "después" (<evento>_after). Vacío = no habla.
func current_event() -> StringName:
	if event == &"":
		return &""
	if asks != &"" and Story.heard(StoryMarks.BOSS_ORME):
		return asks
	if Story.heard(after):
		return StringName("%s_after" % event)
	return event


func story_flag() -> StringName:
	return StoryMarks.villager(current_event())


## ¿Ya dijo la frase que toca ahora (o no tiene)?
func has_spoken() -> bool:
	return current_event() == &"" or Story.heard(story_flag())


## Promesa del prólogo: "stop", "end" o "" (sin elegir / partida antigua).
static func vow() -> String:
	if Story.heard(StoryMarks.VOW_STOP):
		return "stop"
	if Story.heard(StoryMarks.VOW_END):
		return "end"
	return ""


## Frase extra según la promesa (paso 4.6): solo antes de Varga y después de la 1.ª frase. Vacío = no hay.
func vow_event() -> StringName:
	if event == &"" or vow() == "" or Story.heard(VargaArena.DEFEATED_FLAG):
		return &""
	if not Story.heard(StoryMarks.villager(event)):
		return &""
	var e := StringName("%s_vow_%s" % [event, vow()])
	return e if VoiceLines.LINES[&"villager"].has(e) else &""


## Lo que añade si Kael se queda a escuchar. Vacío = no hay.
func more_event() -> StringName:
	var e := StringName("%s_more" % current_event())
	return e if VoiceLines.LINES[&"villager"].has(e) else &""


func vow_flag() -> StringName:
	return StoryMarks.villager_vow(event)


## ¿Baja el dibujo? (la niña, tras su 1.ª frase, si Kael prometió acabar con ellos).
func _drawing_lowered() -> bool:
	return vow() == "end" and Story.heard(StoryMarks.villager(event))


## La madre tapa los ojos de su hija cuando Kael está cerca (#29). Lo llama el nivel con las dos ya en el árbol.
func cover_eyes_of(other: Villager) -> void:
	_covered = other
	other._leader = self
	_build_arm(-1.0 if to_local(other.global_position).x < 0.0 else 1.0)


## El cuerpo en una sola malla: faldón, torso, manto sobre los hombros, cordón y las mangas de `sleeves` (−1 izquierda,
## 1 derecha) con las manos juntas delante. La manga que falta es la del brazo que gesticula (_build_arm).
func _sew(sleeves: Array) -> void:
	_body.mesh = VillagerMesh.body(guise, robe, scarf, sleeves, size, 0.725, _seed)


static func _tube(top: float, bottom: float, height: float) -> CylinderMesh:
	var tube := CylinderMesh.new()
	tube.top_radius = top
	tube.bottom_radius = bottom
	tube.height = height
	tube.radial_segments = 9
	tube.rings = 1
	return tube


## Un brazo con su mano, que _place_arm estira del hombro a _hand_pos.
func _build_arm(side: float) -> void:
	_sew([-side])
	if FolkBody.has(guise):
		_limb = FolkBody.arm(guise, robe, side, size, 0.725, _seed)
		_body.add_child(_limb)
		_hand = Node3D.new()
		add_child(_hand)
		_hand_rest = _body.transform * _limb.rest_palm()
		_hand_pos = _hand_rest
		_place_arm()
		return
	_shoulder = Vector3(SHOULDER.x * side, SHOULDER.y, SHOULDER.z) * size
	_hand_rest = Vector3(HAND_REST.x * side, HAND_REST.y, HAND_REST.z) * size
	_hand_pos = _hand_rest
	_arm = Node3D.new()
	add_child(_arm)
	_box(_arm, _tube(0.05, 0.062, 1.0), robe, Vector3(0.0, 0.0, -0.5)).rotation.x = -PI * 0.5
	_fore = Node3D.new()
	add_child(_fore)
	_box(_fore, _tube(0.044, 0.056, 1.0), robe, Vector3(0.0, 0.0, -0.5)).rotation.x = -PI * 0.5
	var elbow := SphereMesh.new()
	elbow.radius = 0.055
	elbow.height = 0.11
	elbow.radial_segments = 8
	elbow.rings = 4
	_elbow = _box(self, elbow, robe, _hand_pos)
	var hand := CapsuleMesh.new()
	hand.radius = 0.042
	hand.height = 0.12
	hand.radial_segments = 8
	hand.rings = 2
	var skins := RandomNumberGenerator.new()
	skins.seed = _seed
	_hand = _box(self, hand, VillagerMesh.SKINS[skins.randi() % VillagerMesh.SKINS.size()], _hand_pos)
	_place_arm()


## Delante de la cara de la hija, un poco arriba (los ojos). Sigue a su cabeza, que también mira a Kael.
func _cover_point() -> Vector3:
	var h: Node3D = _covered._head
	var at: Vector3 = h.global_position + h.global_basis.z * (0.12 * _covered.size + 0.04) \
			+ Vector3.UP * (0.02 if _limb == null else 0.085) * _covered.size
	return to_local(at)


## Pone la mano en _hand_pos y dobla el brazo: el codo sale hacia fuera y abajo lo que sobre de largo.
func _place_arm() -> void:
	_hand.position = _hand_pos
	if _limb != null:
		_limb.reach(_body.transform.affine_inverse() * _hand_pos, gesture == &"gaze")
		return
	var reach: float = _shoulder.distance_to(_hand_pos)
	if reach < 0.01:
		return
	var half: float = maxf(ARM * size, reach) * 0.5
	var way: Vector3 = (_hand_pos - _shoulder) / reach
	var out := Vector3(signf(_shoulder.x) * 0.8, -0.6, 0.0)
	out = (out - way * out.dot(way)).normalized()
	var elbow: Vector3 = (_shoulder + _hand_pos) * 0.5 + out * sqrt(maxf(half * half - reach * reach * 0.25, 0.0))
	_elbow.position = elbow
	_stretch(_arm, _shoulder, elbow)
	_hand.basis = _stretch(_fore, elbow, _hand_pos)


## Lleva una pieza de un metro (hacia −Z) de `from` a `to`. Devuelve hacia dónde mira.
static func _stretch(piece: Node3D, from: Vector3, to: Vector3) -> Basis:
	var dir: Vector3 = to - from
	var length: float = maxf(dir.length(), 0.01)
	# Si cuelga casi vertical, looking_at falla con up = UP: se usa otro eje.
	var b := Basis.looking_at(dir, Vector3.UP if absf(dir.y / length) < 0.95 else Vector3.BACK)
	piece.transform = Transform3D(b.scaled_local(Vector3(1.0, 1.0, length)), from)
	return b


## ¿Se aparta de Kael? Solo con la promesa «Acabaré con ellos» (#41; guion: «se apartan a su paso»).
static func wants_dodge() -> bool:
	return vow() == "end"


## Cuánto puede apartarse en la dirección `dir` (normalizada, plana) sin meterse en un muro.
## La madre mira también por su hija, para que ninguna entre en una casa.
func free_distance(dir: Vector3) -> float:
	var exclude: Array[RID] = [_wall.get_rid()]
	if _covered != null:
		exclude.append(_covered._wall.get_rid())
	var reach: float = _ray_reach(_home, dir, exclude)
	if _covered != null:
		reach = minf(reach, _ray_reach(_covered._home, dir, exclude))
	return reach


## Un rayo corto desde `start` en la dirección `dir` contra el mundo (capa 1; Kael está en la 2).
func _ray_reach(start: Vector3, dir: Vector3, exclude: Array[RID]) -> float:
	var from: Vector3 = start + Vector3.UP * BODY_HEIGHT * 0.5
	var to: Vector3 = from + dir * (DODGE_DISTANCE + BODY_RADIUS + WALL_MARGIN)
	var query := PhysicsRayQueryParameters3D.create(from, to, 1, exclude)
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return DODGE_DISTANCE
	return minf(DODGE_DISTANCE, maxf(0.0, from.distance_to(hit.position) - BODY_RADIUS - WALL_MARGIN))


func _physics_process(delta: float) -> void:
	if _leader != null and is_instance_valid(_leader):
		# La hija sigue a su madre: mismo desplazamiento, así no se separan.
		global_position = _home + _leader._dodge
		return
	_dodge_goal = _dodge_target()
	_dodge = _dodge.move_toward(_dodge_goal, DODGE_SPEED * delta)
	global_position = _home + _dodge


## Lo mueve quien lo hace caminar (LazaretPeople): su sitio pasa a ser `at` (mundo).
func walk_to(at: Vector3, facing: float) -> void:
	_home = at
	rotation.y = facing


## Se inclina un momento, como quien se quita el gorro.
func salute() -> void:
	var tween := create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "rotation:x", 0.2, 0.7)
	tween.tween_interval(1.6)
	tween.tween_property(self, "rotation:x", 0.0, 0.9)


func set_solid(solid: bool) -> void:
	_wall.collision_layer = 1 if solid else 0


## Hacia dónde apartarse ahora. Entre DODGE_RANGE y RETURN_RANGE se queda donde iba (sin temblar en el borde).
func _dodge_target() -> Vector3:
	if bold or not (shy or wants_dodge()) or _player == null or not is_instance_valid(_player) or _player.is_dead():
		return Vector3.ZERO
	var d: Vector3 = _player.global_position - global_position
	var flat := Vector2(d.x, d.z)
	if absf(d.y) >= 2.0 or flat.length() > RETURN_RANGE:
		return Vector3.ZERO
	if flat.length() >= DODGE_RANGE or flat.length() < 0.05:
		return _dodge_goal
	var away := Vector3(-flat.x, 0.0, -flat.y).normalized()
	return away * free_distance(away)


## Un enemigo entró en alerta (#46): si está cerca, el aldeano se asusta (o se renueva el susto).
func _on_enemy_alerted(enemy: Node3D) -> void:
	if enemy == null or not is_instance_valid(enemy) or not is_inside_tree():
		return
	if enemy.global_position.distance_to(global_position) > SCARE_RANGE:
		return
	_scare_from = enemy.global_position
	_scare_left = SCARE_TIME


## ¿Está asustado ahora?
func is_scared() -> bool:
	return _scare_left > 0.0


func _sync() -> void:
	_player = get_tree().get_first_node_in_group("player") as Player


func _process(delta: float) -> void:
	# La escoba se mueve siempre, también sin Kael.
	if _broom != null:
		_broom_time = fmod(_broom_time + delta, BROOM_PERIOD)
		_broom.rotation.z = BROOM_SWING * sin(_broom_time * TAU / BROOM_PERIOD)
	# Susto (#46): cuenta atrás y encogerse / volver poco a poco.
	_scare_left = maxf(_scare_left - delta, 0.0)
	_cower = move_toward(_cower, 1.0 if is_scared() else 0.0, SCARE_SPEED * delta)
	var squash: float = 1.0 - SCARE_SQUASH * _cower
	if gesture == &"sit":
		_sit = move_toward(_sit, 1.0 if _dodge.is_zero_approx() and _dodge_goal.is_zero_approx() else 0.0, SIT_SPEED * delta)
		_legs.scale = Vector3(1.0, 1.0, maxf(_sit, 0.01))
		_legs.visible = _sit > 0.05
	var drop: float = SIT_DROP * size * _sit
	_body.scale.y = squash
	_body.position.y = 0.725 * size * squash - drop  # De pie, los pies siguen en el suelo
	_head.position.y = 1.6 * size - 1.45 * size * SCARE_SQUASH * _cower - drop  # la cabeza baja con el cuerpo
	if _player == null or not is_instance_valid(_player):
		return
	var d: Vector3 = _player.global_position - global_position
	var flat: float = Vector2(d.x, d.z).length()
	var near: bool = absf(d.y) < 2.0
	# La cabeza mira a Kael (la cara está en +Z local).
	var target: float = 0.0
	if is_scared():
		# Aparta la mirada del enemigo (la cara está en +Z local).
		var away: Vector3 = global_basis.inverse() * (global_position - _scare_from)
		target = clampf(atan2(away.x, away.z), -HEAD_TURN_MAX, HEAD_TURN_MAX)
	elif flat <= LOOK_RANGE and near:
		var local: Vector3 = global_basis.inverse() * d
		target = clampf(atan2(local.x, local.z), -HEAD_TURN_MAX, HEAD_TURN_MAX)
	elif gesture == &"gaze":
		_gaze_time = fmod(_gaze_time + delta, GAZE_PERIOD)
		target = GAZE_SWING * sin(_gaze_time * TAU / GAZE_PERIOD)
	_head.rotation.y = move_toward(_head.rotation.y, target, HEAD_TURN_SPEED * delta)
	if gesture == &"gaze":
		var shade: bool = not is_scared() and (flat > LOOK_RANGE or not near)
		_hand_pos = _hand_pos.move_toward(_head.transform * ((SHADE_AT if _limb != null else BROW) * size) if shade else _hand_rest, HAND_SPEED * delta)
		_place_arm()
	if _covered != null:
		# Misma condición que girar la cabeza: sube la mano si Kael está cerca, baja si se aleja.
		var cover: bool = flat <= LOOK_RANGE and near and is_instance_valid(_covered)
		var goal: Vector3 = _cover_point() if cover else _hand_rest
		_hand_pos = _hand_pos.move_toward(goal, HAND_SPEED * delta)
		_place_arm()
	if _paper != null:
		_paper.position = (PAPER_DOWN if _drawing_lowered() else PAPER_UP) * size
	if flat > TALK_RANGE or not near or _player.is_dead():
		return
	if get_tree().get_first_node_in_group("cutscene") != null:
		return
	# Primero la frase que toca (antes o después de Varga); luego, si hay, la de la promesa del prólogo.
	var say_event: StringName = &""
	var flag: StringName = &""
	if not has_spoken():
		say_event = current_event()
		flag = story_flag()
	elif vow_event() != &"" and not Story.heard(vow_flag()):
		say_event = vow_event()
		flag = vow_flag()
	elif more_event() != &"" and not Story.heard(StoryMarks.villager(more_event())):
		_lingered += delta  # Solo cuenta el rato callado que Kael pasa a su lado.
		if _lingered < LINGER or Voice.anyone_speaking() or is_scared():
			return
		say_event = more_event()
		flag = StoryMarks.villager(say_event)
	elif FrankChat.can_begin(current_event(), _player) and not is_scared():
		# Ya no tiene más que decirle a Kael: se fija en Frank.
		_lingered += delta
		if _lingered >= LINGER and not Voice.anyone_speaking():
			_lingered = 0.0
			FrankChat.begin(current_event(), _player, global_position + Vector3.UP * 1.5 * size)
		return
	else:
		return
	# Si no hay voz libre (habla el narrador u otro aldeano), no se marca y se reintenta al fotograma siguiente.
	if Voice.say(&"villager", say_event, global_position + Vector3.UP * 1.6):
		Story.mark_heard(flag)
		_lingered = -Voice.last_seconds
		SaveGame.save(_player)


func _box(parent: Node3D, mesh: PrimitiveMesh, color: Color, at: Vector3) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	mesh.material = Surface.painted(color, Surface.Kind.LEATHER if Surface.worn(color) == Surface.Kind.LEATHER else Surface.Kind.CLOTH)
	m.mesh = mesh
	m.position = at
	parent.add_child(m)
	return m


func _build() -> void:
	_seed = absi(hash("%s %s %s %.2f" % [event, robe.to_html(), scarf.to_html(), size])) % 100000
	if guise == &"":
		guise = VillagerMesh.guess(event, prop, gesture, size, _seed)
	_body = MeshInstance3D.new()
	_body.position.y = 0.725 * size
	add_child(_body)
	_sew([-1.0, 1.0] if gesture != &"gaze" else [-1.0])
	_head = Node3D.new()
	_head.position = Vector3(0.0, 1.6 * size, 0.0)
	add_child(_head)
	var face := MeshInstance3D.new()
	face.mesh = VillagerMesh.head(guise, robe, scarf, size, _seed)
	face.position.y = -0.128 * size if not FolkBody.has(guise) else 0.0
	_head.add_child(face)
	if gesture == &"sit":
		_sit = 1.0
		_legs = Node3D.new()
		add_child(_legs)
		for side: float in [-1.0, 1.0]:
			var thigh := CapsuleMesh.new()  # Los muslos y las canillas, bajo la túnica.
			thigh.radius = 0.095 * size
			thigh.height = 0.56 * size
			thigh.radial_segments = 10
			thigh.rings = 3
			_box(_legs, thigh, robe, Vector3(0.11 * side, KNEE, 0.3) * size).rotation.x = PI * 0.5
			var shin := _tube(0.085 * size, 0.1 * size, KNEE * size)
			_box(_legs, shin, robe.darkened(0.2), Vector3(0.12 * side, KNEE * 0.5, 0.5) * size)
	elif gesture == &"gaze":
		_build_arm(1.0)
	if prop == &"broom":
		_broom = Node3D.new()
		_broom.position = BROOM_GRIP
		_broom.rotation.x = BROOM_TILT
		add_child(_broom)
		var stick := CylinderMesh.new()
		stick.top_radius = 0.025
		stick.bottom_radius = 0.025
		stick.height = 1.3
		_box(_broom, stick, StylePalette.WOOD, Vector3(0.0, -0.65, 0.0))
		for i in 3:  # El manojo: tres mazos de ramas atados al palo.
			var brush := _tube(0.022, 0.07, 0.2)
			_box(_broom, brush, StylePalette.EARTH if i != 1 else StylePalette.STRAW.darkened(0.25), Vector3((i - 1) * 0.05, -1.24, 0.0)).rotation.z = (i - 1) * 0.22
		_box(_broom, _tube(0.036, 0.04, 0.05), StylePalette.LEATHER, Vector3(0.0, -1.15, 0.0))
	elif prop == &"drawing":
		var paper := BoxMesh.new()
		paper.size = Vector3(0.24, 0.17, 0.01)
		_paper = _box(self, paper, StylePalette.ASH, PAPER_UP * size)
	elif prop == &"bucket":
		_build_bucket()
	elif prop == &"ledger":  # Un libro de cuentas abierto, y la pluma.
		for side: float in [-1.0, 1.0]:
			var page := BoxMesh.new()
			page.size = Vector3(0.17, 0.02, 0.23)
			_box(self, page, StylePalette.BONE, Vector3(0.085 * side, 1.02, 0.33) * size).rotation = Vector3(0.45, 0.0, 0.12 * side)
		var cover := BoxMesh.new()
		cover.size = Vector3(0.37, 0.015, 0.25)
		_box(self, cover, StylePalette.LEATHER, Vector3(0.0, 1.0, 0.33) * size).rotation.x = 0.45
	# Colisión (capa 1, mundo): no gira con la cabeza.
	_wall = StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = BODY_RADIUS
	capsule.height = BODY_HEIGHT
	shape.shape = capsule
	shape.position.y = BODY_HEIGHT * 0.5
	_wall.add_child(shape)
	add_child(_wall)


## El cubo del agua, colgando de las manos.
func _build_bucket() -> void:
	var at := Vector3(0.0, 0.74, 0.34) * size
	var pail := CylinderMesh.new()
	pail.top_radius = 0.15
	pail.bottom_radius = 0.115
	pail.height = 0.26
	pail.radial_segments = 10
	pail.rings = 1
	_box(self, pail, StylePalette.WOOD, at)
	var hoop := TorusMesh.new()
	hoop.inner_radius = 0.135
	hoop.outer_radius = 0.155
	hoop.rings = 12
	hoop.ring_segments = 4
	_box(self, hoop, StylePalette.SLATE_DARK, at + Vector3.UP * 0.07)
	for side: float in [-1.0, 1.0]:
		var rope := CylinderMesh.new()
		rope.top_radius = 0.01
		rope.bottom_radius = 0.01
		rope.height = 0.27
		rope.radial_segments = 5
		_box(self, rope, StylePalette.STRAW, at + Vector3(side * 0.07, 0.24, 0.0)).rotation.z = side * 0.55
