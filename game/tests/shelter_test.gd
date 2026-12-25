extends Node
## Prueba automática de la gente de la Frontera (Acto IV, docs/20 §2, §6 y §7): en el Abrigo hablan cinco, una vez, y nadie se
## aparta de Kael; Dov está con los carros solo si Kael le habló de órdenes; el registro se lee, se guarda y no se repite.
## Ejecutar: Godot --headless --path game res://tests/shelter_test.tscn

var _failures: int = 0
var _player: Player


func _ready() -> void:
	SaveGame.path = "user://save_shelter_test.json"
	SaveGame.force_active = true
	SaveGame.erase()
	add_child(load("res://scenes/levels/frontier.tscn").instantiate())
	Story.mark_heard(StoryMarks.vow(&"end"))  # Con esta promesa, en la aldea se apartan de él.
	await get_tree().create_timer(0.6).timeout
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.aggro_range = 0.0
	_player = get_tree().get_first_node_in_group("player") as Player
	var folk := get_tree().get_first_node_in_group("shelter_folk") as ShelterFolk
	var talkers: Array = folk.people.filter(func(v: Villager) -> bool: return v.event != &"")
	_check("Doce personas; hablan cinco", folk.people.size() == 12 and talkers.size() == 5)
	_check("Nadie lleva tela gris de enfermo ni rojo", folk.people.all(func(v: Villager) -> bool: return v.robe != StylePalette.GREY_CLOTH and v.robe != StylePalette.RUST))
	var spaced: bool = true
	for a: Villager in folk.people:
		for b: Villager in folk.people:
			spaced = spaced and (a == b or a.global_position.distance_to(b.global_position) > 1.0)
	_check("Nadie está encima de otro", spaced)
	for villager: Villager in talkers:
		var home: Vector3 = villager.global_position
		await _go(home + villager.global_basis.z * 1.4)
		await get_tree().create_timer(0.7).timeout
		_check("%s habla y no se aparta" % villager.event, villager.has_spoken() and villager.global_position.distance_to(home) < 0.05)
		Voice.reset()
	var scribe: Villager = talkers.filter(func(v: Villager) -> bool: return v.event == &"shelter_scribe")[0]
	Story.mark_heard(StoryMarks.CAPITAL_REGISTER)
	_check("El escribano, con el libro encontrado, dice otra cosa", scribe.current_event() == &"shelter_scribe_after" and not scribe.has_spoken())
	Story.unmark(StoryMarks.CAPITAL_REGISTER)

	# Dov.
	var dov := get_tree().root.find_child("RoadDov", true, false) as StandingDov
	_check("Sin la verdad, Dov va con los carros", dov.visible)
	await _go(dov.global_position + Vector3(-2.0, 0.0, 1.0))
	await get_tree().create_timer(0.4).timeout
	_check("…y dice su frase", Story.heard(StoryMarks.villager(&"dov_front_orders")))
	Voice.reset()
	Story.mark_heard(StoryMarks.DOV_TRUTH)
	await get_tree().process_frame
	await get_tree().process_frame
	_check("Con la verdad, no", not dov.visible)

	# El registro.
	var register := get_tree().get_first_node_in_group("capital_register") as CapitalRegister
	await _go(register.to_global(RegisterScene.READER_AT))
	await get_tree().create_timer(0.3).timeout
	_check("Se ofrece mirarlo", register.offers_interaction(_player))
	var frank_before: bool = _player.frank != null and _player.frank.is_with_kael()
	register.read()
	await get_tree().create_timer(0.5).timeout
	_check("La escena empieza por la página", register.scene != null and register.scene.shot == &"book")
	register.scene._skip()
	await get_tree().create_timer(0.5).timeout
	_check("Saltada o no, se lo lleva", Story.heard(StoryMarks.CAPITAL_REGISTER) and StoryMarks.CAPITAL_REGISTER in _player.key_items)
	_check("Sirve de prueba para Aren", Endings.has_proof())
	_check("No se vuelve a ofrecer", not register.offers_interaction(_player) and not register.get_node("Book").visible)
	_check("Frank se queda callado", not frank_before or _player.frank.advisor.is_quiet())
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _go(at: Vector3) -> void:
	_player.global_position = at + Vector3.UP * 0.1
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	await get_tree().create_timer(0.3).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
