class_name ShieldHolder
extends Node3D
## Lleva el escudo: sigue la mano izquierda, pero siempre de pie y mirando al frente del cuerpo (así tapa lo que el
## juego dice que tapa, sea cual sea la animación).

## Delante de la mano y algo más abajo.
const OFFSET: Vector3 = Vector3(0.04, -0.12, -0.14)

## Lo que asoma el delantal por delante de las caderas, y lo que mide el puño hasta la tabla.
const CLEAR: float = 0.31
const FIST: float = 0.075

var body: Mannequin
## Lo más que sube sobre las caderas (m): en los tajos a dos manos, la mano pasa de la cabeza y el escudo no debe seguirla.
var highest: float = INF
var in_hand: bool = false  # La mano llega a la agarradera; con el brazo caído, el escudo queda justo delante de la ropa.
var _hips: BoneAttachment3D
var _hand: BoneAttachment3D


func _ready() -> void:
	top_level = true
	_hand = body.bone_attachment(Bones.name(&"LeftHand"))
	_hips = body.bone_attachment(Bones.name(&"Hips"))


func _process(_delta: float) -> void:
	var turn: Basis = body.global_basis.orthonormalized()
	if in_hand:
		var hand: Vector3 = turn.inverse() * (_hand.global_position - _hips.global_position)
		hand.z = minf(hand.z - FIST, -CLEAR)
		hand.y = minf(hand.y, highest)
		global_transform = Transform3D(turn, _hips.global_position + turn * hand)
		return
	global_transform = Transform3D(turn, _hand.global_position + turn * OFFSET)
