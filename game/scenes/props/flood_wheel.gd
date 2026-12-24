class_name FloodWheel
extends SluiceWheel
## La rueda de un carril del patio (FloodLane): suelta el agua un rato, y luego se cierra sola.

var lane: FloodLane


func _ready() -> void:
	super()
	remove_from_group("sluice_wheels")  # No mueve ningún canal.


func _mark() -> Color:
	return lane.mark


func offers_interaction(player: Player) -> bool:
	return player != null and lane.can_open() and _near(player) and player.state_machine.current.name == &"Ground"


func turn() -> void:
	lane.open()
	Sfx.play(&"chain", global_position + Vector3.UP * HUB, -2.0)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_wheel, "rotation:z", _wheel.rotation.z + TAU, 0.9)


func _caption() -> String:
	return "  Soltar el agua"
