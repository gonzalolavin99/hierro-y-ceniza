extends Node
## Prueba automática de los canales de sonido y el ambiente (Cimientos, revisión del estudio): existen los 4
## canales; cada sonido va al suyo; la música y el ambiente bajan solos mientras alguien habla y luego vuelven;
## los efectos no cortan uno que sigue sonando ni repiten la misma variante dos veces seguidas; en el Paso de
## Hierro sopla el viento, suena el arroyo y cantan pájaros lejanos (no en el duelo con un jefe) y crepita la hoguera de la ropa de la aldea.
## Ejecutar: Godot --headless --path game res://tests/audio_mix_test.tscn

var _failures: int = 0


func _ready() -> void:
	for bus: StringName in AudioMix.ALL:
		_check("Existe el canal %s" % bus, AudioMix.bus_index(bus) > 0)
	_check("Los efectos van al canal Efectos", Sfx._pool.all(func(p: AudioStreamPlayer3D) -> bool: return p.bus == AudioMix.SFX))
	_check("Las voces van al canal Voz", Voice._pool.all(func(p: AudioStreamPlayer3D) -> bool: return p.bus == AudioMix.VOICE) and Voice._narrator.bus == AudioMix.VOICE)

	add_child(load("res://scenes/levels/iron_pass.tscn").instantiate())
	await _wait(1.0)
	var arena := VargaArena.of(get_tree())
	_check("La música del duelo va al canal Música", arena._music.all(func(p: AudioStreamPlayer) -> bool: return p.bus == AudioMix.MUSIC))

	# Ducking: el narrador habla → música y ambiente bajan; al callar, vuelven.
	Voice.always_speak = true
	Voice.say(&"narrator", &"story_pass_village")
	await _wait(0.6)
	var low: float = AudioMix.volume(AudioMix.MUSIC)
	_check("Mientras habla, la música baja (%.1f dB)" % low, low <= AudioMix.DUCK_DB + 0.5)
	_check("…y el ambiente también (%.1f dB)" % AudioMix.volume(AudioMix.AMBIENT), AudioMix.volume(AudioMix.AMBIENT) <= AudioMix.DUCK_DB + 0.5)
	Voice.reset()
	await _wait(1.5)
	_check("Al callar vuelven (%.1f dB)" % AudioMix.volume(AudioMix.MUSIC), AudioMix.volume(AudioMix.MUSIC) > -0.5 and AudioMix.volume(AudioMix.AMBIENT) > -0.5)

	# Efectos: sin repetir variante y sin cortar uno que suena.
	var repeats: int = 0
	var last: AudioStream
	for i in 12:
		Sfx.play(&"deflect", Vector3.ZERO)
		var current: AudioStream = Sfx._last_variant[&"deflect"]
		if current == last:
			repeats += 1
		last = current
	_check("Doce desvíos seguidos sin repetir la misma variante dos veces (%d repeticiones)" % repeats, repeats == 0)
	_check("Los choques tienen 5 variantes cada uno", [&"deflect", &"block", &"hit"].all(func(s: StringName) -> bool: return Sfx._streams[s].size() == 5))
	var busy: int = Sfx._pool.filter(func(p: AudioStreamPlayer3D) -> bool: return p.playing).size()
	_check("Cada sonido usó un reproductor libre (%d sonando de 12)" % busy, busy >= 12)

	# Ambiente.
	var ambience := get_tree().get_first_node_in_group("ambience") as Ambience
	_check("El Paso tiene ambiente", ambience != null)
	if ambience:
		_check("Sopla el viento, en bucle y en el canal Ambiente", ambience.wind.playing and ambience.wind.bus == AudioMix.AMBIENT
				and (ambience.wind.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD)
		var rivers: int = ambience.get_children().filter(func(n: Node) -> bool: return n is AudioStreamPlayer3D and n.playing).size()
		_check("Suena el arroyo (%d puntos)" % rivers, rivers >= 3 + ambience.murmurs.size())
		_check("Se oye hablar bajo en %d casas de la aldea, solo de cerca" % ambience.murmurs.size(), ambience.murmurs.size() >= 3
				and ambience.murmurs.all(func(m: AudioStreamPlayer3D) -> bool: return m.playing and m.bus == AudioMix.AMBIENT and m.max_distance <= 20.0))
		var sentry: Enemy
		for node in get_tree().get_nodes_in_group("enemies"):
			if (node as Enemy).global_position.distance_to(Relief.to_world(Vector3(9, 0, 55))) < 1.0:
				sentry = node
		sentry.alert()
		_check("Un soldado da la alarma: silba", Sfx._pool.any(func(p: AudioStreamPlayer3D) -> bool: return p.playing and p.stream in Sfx._streams[&"whistle"]))
		await _wait(0.8)
		_check("…y en las casas se callan", ambience.murmurs.all(func(m: AudioStreamPlayer3D) -> bool: return m.volume_db <= Ambience.SILENT_DB + 0.1))
		_check("En la aldea no se oye la fortaleza", ambience.fortress.volume_db <= Ambience.SILENT_DB + 0.1)
		var windows: Array[Node] = get_tree().get_nodes_in_group("lit_windows")
		_check("…y apagan las velas de las ventanas (%d)" % windows.size(), windows.size() == 6 and windows.all(func(w: Node) -> bool: return (w as LitWindow).level <= 0.0))
		ambience._hush_left = 0.0
		await _wait(2.5)
		_check("Pasado el susto vuelven a hablar", ambience.murmurs.all(func(m: AudioStreamPlayer3D) -> bool: return m.volume_db >= Ambience.MURMUR_DB - 0.1))
		_check("…y las encienden", windows.all(func(w: Node) -> bool: return (w as LitWindow).level >= 1.0))
		_check("Canta un pájaro lejos", ambience.sing() and ambience._bird_player.global_position.distance_to(get_tree().get_first_node_in_group("player").global_position) >= 18.0)
		_check("Suena la música de exploración, suave y en el canal Música", ambience.explore.playing and ambience.explore.bus == AudioMix.MUSIC and ambience.explore.volume_db < -8.0)
		_check("Sin peligro, la capa de tensión calla (%.0f dB)" % ambience.tension.volume_db, ambience.tension.volume_db <= Ambience.SILENT_DB + 1.0)
		var cloth_fire := find_child("ClothFireSound", true, false) as AudioStreamPlayer3D  # El nivel es hijo de la prueba.
		_check("La hoguera de la ropa crepita, en bucle y en el canal Ambiente", cloth_fire != null and cloth_fire.playing and cloth_fire.bus == AudioMix.AMBIENT and (cloth_fire.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD)
		_check("…y solo se oye cerca (%.0f m) de la hoguera" % (cloth_fire.max_distance if cloth_fire else 0.0), cloth_fire != null and cloth_fire.max_distance <= 20.0 and Vector2(cloth_fire.global_position.x, cloth_fire.global_position.z).distance_to(Vector2(IronPassLayout.CLOTH_FIRE_AT.x, IronPassLayout.CLOTH_FIRE_AT.z)) < 0.5)
		ambience.hold_silence(2.6)
		await _wait(2.4)
		_check("En silencio callan la música (%.0f dB) y las casas" % ambience.explore.volume_db, ambience.explore.volume_db < -50.0 and ambience.murmurs.all(func(m: AudioStreamPlayer3D) -> bool: return m.volume_db < -50.0))
		await _wait(2.6)
		_check("…y al pasar, vuelven", ambience.explore.volume_db >= Ambience.EXPLORE_DB - 0.1)
		# Un soldado ve a Kael de cerca: entra la tensión.
		var player := get_tree().get_first_node_in_group("player") as Player
		var soldier: Enemy
		for node in get_tree().get_nodes_in_group("enemies"):
			if (node as Enemy).display_name == "Soldado de práctica":
				soldier = node
		player.set_spawn(soldier.global_position + Vector3(0, 0, 5), 180.0)
		player.respawn()
		await _wait(2.5)
		_check("Un enemigo te descubre cerca: entra la capa de tensión (%.0f dB)" % ambience.tension.volume_db, ambience.in_danger() and ambience.tension.volume_db > -20.0)
		_check("…en el mismo punto del compás que la exploración", absf(ambience.tension.get_playback_position() - ambience.explore.get_playback_position()) < 0.15)
		player.set_spawn(Relief.to_world(Vector3(0.0, 4.1, -90.0)), 0.0)
		player.respawn()
		await _wait(2.0)
		_check("Arriba se oye la fortaleza, en bucle y en el canal Ambiente (%.0f dB)" % ambience.fortress.volume_db, ambience.fortress.playing and ambience.fortress.volume_db > -20.0 and ambience.fortress.bus == AudioMix.AMBIENT)
		var before: int = ambience.birds_sung
		arena.start_fight()
		ambience._bird_left = 0.0
		await _wait(0.3)
		_check("En el duelo con un jefe no cantan pájaros", ambience.birds_sung == before)
		await _wait(2.0)
		_check("…y calla la música de exploración (la pone el jefe)", ambience.explore.volume_db < -40.0)
		_check("…y la fortaleza", ambience.fortress.volume_db < -40.0)
	if ambience:
		await _places(ambience)
	Voice.always_speak = false
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1


## Cada zona suena a lo suyo (docs/21 §C).
func _places(ambience: Ambience) -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	_check("Hay sonidos lejanos para todas las zonas del juego", StylePalette.ZONES.keys().all(func(z: StringName) -> bool: return Ambience.FAR.has(z) and Ambience.ECHO.has(z)))
	_check("…y todos tienen su archivo", ambience._far_streams.keys().all(func(s: StringName) -> bool: return ambience._far_streams[s].size() >= 3))
	_check("En el pueblo sano no se oye toser a nadie", not Ambience.FAR[&"refugio"].any(func(e: Array) -> bool: return e[0] == &"cough"))
	_check("Suena una ráfaga lejos, por el canal Ambiente", ambience.play_far(&"gust", -15.0, Vector2(16, 30)) and ambience.far_heard.get(&"gust", 0) >= 1 and ambience._far_players[0].bus == AudioMix.AMBIENT)
	_check("Con Orme caído, en la ciudad calla el martillo", not ambience._is_quiet(&"ciudad", &"hammer"))
	Story.mark_heard(StoryMarks.BOSS_ORME)
	_check("…y ya no trabaja nadie", ambience._is_quiet(&"ciudad", &"hammer") and not ambience._is_quiet(&"ciudad", &"door"))
	Story.unmark(StoryMarks.BOSS_ORME)
	_check("Todos los efectos con volumen tienen archivo", Sfx.VOLUMES.keys().all(func(s: StringName) -> bool: return not Sfx._streams[s].is_empty()))
	# El corazón: solo con poca vida.
	var heart: Heartbeat
	for child in player.get_children():
		if child is Heartbeat:
			heart = child
	player.restore()
	await _wait(0.3)
	var calm: int = heart.beats
	await _wait(1.0)
	_check("Con la vida llena no se oye el corazón", heart.beats == calm)
	player.health.current = player.health.max_health * 0.15
	await _wait(1.4)
	_check("Con poca vida, late (%d)" % (heart.beats - calm), heart.beats > calm)
	player.restore()
