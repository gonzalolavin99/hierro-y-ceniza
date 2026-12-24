class_name RewardNotice
extends CanvasLayer
## Aviso de lo que deja un jefe al caer: el objeto y la técnica nueva, con el botón para usarla.
## Aparece en el centro, se lee unos segundos y se va solo.

const SECONDS: float = 6.0

var _text: String = ""


## Muestra el aviso como hijo de `parent` pasados `delay` segundos.
static func show_reward(parent: Node, key_item: StringName, art: StringName, delay: float) -> RewardNotice:
	var notice := RewardNotice.new()
	parent.add_child(notice)
	if art == &"":
		notice._start(ItemLore.ITEMS[key_item]["name"], "%s para leerla en el inventario" % InputSetup.label(&"pause"), delay)
		return notice
	notice._start("%s\nNueva técnica: %s" % [ItemLore.ITEMS[key_item]["name"], PlayerArts.NAMES[art]],
		"%s para cambiar de técnica · %s para usarla" % [InputSetup.label(&"art_next"), InputSetup.label(&"art")], delay)
	return notice


func text() -> String:
	return _text


func _start(title: String, hint: String, delay: float) -> void:
	layer = 6
	_text = title
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.offset_top = -210.0
	box.add_theme_constant_override("separation", 10)
	box.modulate.a = 0.0
	add_child(box)
	box.add_child(_label(title, 38, Color(0.95, 0.85, 0.6)))
	box.add_child(_label(hint, 22, Color(0.85, 0.83, 0.78)))
	var tween := create_tween()
	tween.tween_interval(delay)
	tween.tween_callback(func() -> void: Sfx.play(&"pickup", get_viewport().get_camera_3d().global_position if get_viewport().get_camera_3d() else Vector3.ZERO))
	tween.tween_property(box, "modulate:a", 1.0, 0.5)
	tween.tween_interval(SECONDS)
	tween.tween_property(box, "modulate:a", 0.0, 0.8)
	tween.tween_callback(queue_free)


func _label(content: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = content
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	label.add_theme_constant_override("outline_size", 8)
	return label
