extends Node
## Prueba automática de los datos de ataque (game/data/attacks/): todos cargan, tienen tajos con números lógicos, y
## todos los que piden los enemigos existen (un nombre mal escrito dejaría a un enemigo dando el tajo simple).
## Ejecutar: Godot --headless --path game res://tests/attack_data_test.tscn

const ENEMY_DIR: String = "res://scenes/enemies/"
## El agarre se escribe así en los repertorios y se elige aparte (EnemyMind); también es un archivo.
const FIXED: Array[StringName] = [&"single", &"grab", &"sweep", &"lunge", &"quick", &"spear_thrust", &"kick_push", &"counter"]

var _failures: int = 0


func _ready() -> void:
	var names: Array[StringName] = AttackPattern.all_names()
	_check("Hay ataques (%d)" % names.size(), names.size() >= 23)
	for id in names:
		var bad: String = _problem(AttackPattern.find(id))
		if bad != "":
			_check("%s: %s" % [id, bad], false)
	var missing: Array[String] = []
	for id in FIXED + EnemyMind.NORMAL + EnemyMind.DANGER:
		if not AttackPattern.has(id):
			missing.append(String(id))
	var enemies: int = 0
	for file in ResourceLoader.list_directory(ENEMY_DIR):
		if not file.ends_with(".tscn"):
			continue
		var enemy := (load(ENEMY_DIR + file) as PackedScene).instantiate() as Enemy
		enemies += 1
		if enemy.fight_style != &"" and not FightStyle.STYLES.has(enemy.fight_style):
			missing.append("%s → estilo %s" % [file, enemy.fight_style])
		for id in enemy.moveset + enemy.danger_moveset + enemy.ranged_patterns + enemy.evade_counters + [enemy.counter_pattern]:
			if not AttackPattern.has(id):
				missing.append("%s → %s" % [file, id])
		enemy.free()
	for key in ["moveset", "ranged_patterns"]:
		for id in VargaArena.PHASE_2[key]:
			if not AttackPattern.has(id):
				missing.append("Varga, fase 2 → %s" % id)
	for key in ["moveset", "danger_moveset", "ranged_patterns", "evade_counters"]:
		for id in IlseArena.PHASE_2[key]:
			if not AttackPattern.has(id):
				missing.append("Ilse, fase 2 → %s" % id)
	for id in BramYard.PHASE_2["moveset"]:
		if not AttackPattern.has(id):
			missing.append("Bram, fase 2 → %s" % id)
	_check("Todos los ataques que usan los %d enemigos existen %s" % [enemies, missing], enemies >= 6 and missing.is_empty())
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


## Qué tiene mal este ataque ("" = nada).
func _problem(data: AttackPattern) -> String:
	if data == null or data.swings.is_empty():
		return "no tiene tajos"
	if data.hold_swing >= data.swings.size():
		return "retrasa un tajo que no existe"
	if data.can_hold() and (data.hold_seconds <= 0.0 or not data.swings[data.hold_swing].can_be_delayed()):
		return "su versión retrasada no puede retrasarse"
	if data.follow != &"" and (not AttackPattern.has(data.follow) or data.follow_chance <= 0.0):
		return "encadena con un ataque que no existe, o nunca"
	for s in data.swings:
		if s.windup <= 0.0 or s.active <= 0.0 or s.after < 0.0:
			return "tiempos imposibles"
		if s.impact <= s.from:
			return "el impacto va antes del comienzo de la animación"
		if s.is_danger() and s.windup < 0.7:
			return "un ataque rojo avisa menos de 0,7 s"
	return ""


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
