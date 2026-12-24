class_name ShieldHolder
extends Node3D
## Lleva el escudo: sigue la mano izquierda, pero siempre de pie y mirando al frente del cuerpo (así tapa lo que el
## juego dice que tapa, sea cual sea la animación).

## Delante de la mano y algo más abajo.
const OFFSET: Vector3 = Vector3(0.04, -0.12, -0.14)

var body: Mannequin
var _hand: BoneAttachment3D


func _ready() -> void:
	top_level = true
	_hand = body.bone_attachment(Bones.name(&"LeftHand"))


func _process(_delta: float) -> void:
	var turn: Basis = body.global_basis.orthonormalized()
	global_transform = Transform3D(turn, _hand.global_position + turn * OFFSET)
