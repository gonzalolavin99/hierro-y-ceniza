extends Node
## Prueba automática de cómo se dobla el cuerpo al recibir un golpe (docs/15 §G, 7c): siempre alejándose de quien
## pega, venga de donde venga y aunque Kael se gire hacia él; y tambaleo al romperse la postura.
## Ejecutar: Godot --headless --path game res://tests/lean_test.tscn

var _failures: int = 0


func _ready() -> void:
	add_child(load("res://scenes/levels/test_level.tscn").instantiate())
	await _wait(0.5)
	var player := get_tree().get_first_node_in_group("player") as Player
	for node in get_tree().get_nodes_in_group("enemies"):
		(node as Enemy).aggro_range = 0.0
	var body: Mannequin = player.body
	for side: Array in [["de frente", Vector3.FORWARD], ["por la derecha", Vector3.RIGHT], ["por la izquierda", Vector3.LEFT]]:
		player.snap_facing(Vector3.FORWARD)
		await _wait(0.5)
		body.flinch(side[1], 1.0)
		player.snap_facing(side[1])  # Como en el golpe: se encara mientras se dobla.
		await _wait(0.1)
		var away: float = body.global_basis.y.dot(-side[1])
		_check("Golpe %s: se dobla hacia el lado contrario (%.2f)" % [side[0], away], away > 0.08)
		await _wait(0.5)
		_check("…y se endereza", body.global_basis.y.dot(Vector3.UP) > 0.999)

	player.state_machine.transition_to(&"Stagger")
	var most: float = 0.0
	for i in 20:
		await get_tree().process_frame
		await _wait(0.03)
		most = maxf(most, body.global_basis.y.angle_to(Vector3.UP))
	_check("Con la postura rota se tambalea (%.2f rad)" % most, most > 0.05 and most < 0.3)
	await _wait(player.stagger_duration + 0.6)
	_check("…y al acabar queda derecho y con su talla", body.global_basis.y.dot(Vector3.UP) > 0.999 and is_equal_approx(body.scale.y, 1.0))
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
