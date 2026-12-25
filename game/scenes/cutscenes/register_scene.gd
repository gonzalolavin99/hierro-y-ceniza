class_name RegisterScene
extends LevelCutscene
## Kael lee el registro de la capital (Acto IV, docs/20 §6). Dos frases y mucho silencio. No hay pregunta: se lo lleva.
## Planos: book, kael, still.

const READER_AT: Vector3 = Vector3(1.15, 0.0, 0.0)
## Hacia qué lado queda la página de Lira.
const LIRA_PAGE: float = 0.12

var _register: CapitalRegister


func setup(register: CapitalRegister, player: Player) -> void:
	_register = register
	_player = player


func _begin() -> void:
	_cast.add(&"kael_scene", _player.body)
	var spot: Vector3 = _register.to_global(READER_AT)
	_player.global_position = Vector3(spot.x, _player.global_position.y, spot.z)
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	_player.snap_facing(_register.global_position - _player.global_position)
	_player.body.look_at_point(_register.global_position)


func _run() -> void:
	var at: Vector3 = _register.global_position + Vector3(0.0, 0.13, -LIRA_PAGE)
	shot = &"book"
	_place(at + Vector3(0.42, 0.62, 0.0), at)
	_push(at + Vector3(0.24, 0.4, 0.0), 9.0)
	if not await _wait(2.2) or not await _line(&"kael_scene", &"register_1", 1.2):
		return
	shot = &"kael"
	_close_up(_player.body, 1.6, 1.3)
	if not await _wait(1.4) or not await _line(&"kael_scene", &"register_2", 1.6):
		return
	# De lejos: él solo, de pie ante el carro. Nadie dice nada.
	shot = &"still"
	var kael: Vector3 = _player.global_position
	_place(kael + Vector3(3.6, 1.5, -3.4), kael + Vector3(-0.5, 0.9, 0.0))
	_push(kael + Vector3(4.6, 1.8, -4.4), 6.0)
	if await _wait(3.6):
		_finish()


func _end() -> void:
	_register.take()
	SaveGame.save(_player)
