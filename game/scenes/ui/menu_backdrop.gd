class_name MenuBackdrop
extends Control
## Fondo del menú principal: el Paso de Hierro al anochecer, en siluetas (cordilleras, la fortaleza, pinos), y abajo a
## un lado la fogata del anciano que cuenta la historia. Todo dibujado en código, en 2D: no carga el nivel y va fluido
## en cualquier PC. Lo único que se mueve es el fuego, su luz y las chispas.

const SKY_TOP := Color("1a1d22")
const SKY_LOW := Color("57504a")
const SIZE := Vector2(1920.0, 1080.0)
const FIRE_AT := Vector2(330.0, 962.0)
const SPARKS: int = 14

var _time: float = 0.0
var _live: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	_live = Control.new()
	_live.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_live.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_live.draw.connect(_draw_live)
	add_child(_live)
	resized.connect(queue_redraw)


func _process(delta: float) -> void:
	_time += delta
	_live.queue_redraw()


## Dibuja como si la pantalla fuera de 1920×1080 y la llena (recorta lo que sobre por arriba o los lados).
func _fit(canvas: Control) -> void:
	var zoom: float = maxf(size.x / SIZE.x, size.y / SIZE.y)
	canvas.draw_set_transform(Vector2(0.0, size.y - SIZE.y * zoom), 0.0, Vector2.ONE * zoom)


func _draw() -> void:
	_fit(self)
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(SIZE.x, 0), Vector2(SIZE.x, 800), Vector2(0, 800)]),
			PackedColorArray([SKY_TOP, SKY_TOP, SKY_LOW, SKY_LOW]))
	_ridge(5, 560.0, 190.0, 11, Color("484643"))
	_ridge(8, 660.0, 150.0, 14, Color("3a3b3b"))
	_fortress(Vector2(1390.0, 650.0), Color("303235"))
	_ridge(3, 780.0, 90.0, 17, Color("2a2d2f"))
	_pines(12, 850.0, 60, 0.55, Color("222526"))
	_pines(4, 935.0, 34, 1.0, Color("1a1c1d"))
	draw_rect(Rect2(0.0, 925.0, SIZE.x, 155.0), Color("151617"))
	draw_colored_polygon(_oval(Vector2(330.0, 1010.0), Vector2(620.0, 95.0)), Color("151617"))


func _ridge(noise_seed: int, base: float, height: float, peaks: int, color: Color) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = noise_seed
	var line := PackedVector2Array([Vector2(-60.0, SIZE.y)])
	for i in peaks * 2 + 1:
		var x: float = -60.0 + (SIZE.x + 120.0) * i / (peaks * 2) + rng.randf_range(-25.0, 25.0)
		line.append(Vector2(x, base - height * rng.randf_range(0.55, 1.0) * (1.0 if i % 2 == 0 else 0.35)))
	line.append(Vector2(SIZE.x + 120.0, SIZE.y))
	draw_colored_polygon(line, color)


## La fortaleza de Varga, arriba en el paso, con dos luces.
func _fortress(at: Vector2, color: Color) -> void:
	draw_rect(Rect2(at + Vector2(-190.0, -70.0), Vector2(380.0, 260.0)), color)
	for tower: Vector3 in [Vector3(-205.0, 120.0, 56.0), Vector3(-20.0, 165.0, 74.0), Vector3(155.0, 130.0, 58.0)]:
		draw_rect(Rect2(at + Vector2(tower.x, -tower.y), Vector2(tower.z, 320.0)), color)
		for i in 3:
			draw_rect(Rect2(at + Vector2(tower.x + i * tower.z * 0.38, -tower.y - 13.0), Vector2(tower.z * 0.24, 14.0)), color)
	for i in 13:
		draw_rect(Rect2(at + Vector2(-190.0 + i * 30.0, -81.0), Vector2(16.0, 12.0)), color)
	for lit: Vector2 in [Vector2(12.0, -118.0), Vector2(-182.0, -78.0)]:
		draw_rect(Rect2(at + lit, Vector2(7.0, 13.0)), Color(StylePalette.EMBER, 0.75))


func _pines(noise_seed: int, base: float, count: int, zoom: float, color: Color) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = noise_seed
	for i in count:
		var x: float = SIZE.x * (i + rng.randf_range(-0.4, 0.4)) / count
		var tall: float = rng.randf_range(90.0, 190.0) * zoom
		var foot := Vector2(x, base + rng.randf_range(0.0, 26.0))
		for level in 4:
			var low: Vector2 = foot + Vector2(0.0, -tall * 0.2 * level)
			var half: float = tall * (0.23 - 0.045 * level)
			draw_colored_polygon(PackedVector2Array([low + Vector2(-half, 0.0), low + Vector2(half, 0.0), low + Vector2(0.0, -tall * 0.4)]), color)
	draw_rect(Rect2(0.0, base, SIZE.x, SIZE.y - base), color)


# --- Lo que se mueve: la fogata y su luz ----------------------------------

func _draw_live() -> void:
	_fit(_live)
	var flicker: float = 0.86 + 0.09 * sin(_time * 9.0) + 0.05 * sin(_time * 21.0 + 1.0)
	for ring in 9:  # Luz en el aire: óvalos cada vez más grandes y tenues.
		var k: float = (ring + 1) / 9.0
		_live.draw_colored_polygon(_oval(FIRE_AT + Vector2(0.0, -20.0), Vector2(560.0, 330.0) * k * lerpf(1.0, flicker, 0.4)), Color(StylePalette.EMBER, 0.028 * flicker))
	_live.draw_line(FIRE_AT + Vector2(118.0, 16.0), FIRE_AT + Vector2(262.0, 16.0), Color("2a1f17"), 28.0)  # El tronco donde sentarse, vacío.
	var log_color := Color("231b15")
	_live.draw_line(FIRE_AT + Vector2(-46.0, 14.0), FIRE_AT + Vector2(40.0, 2.0), log_color, 13.0)
	_live.draw_line(FIRE_AT + Vector2(46.0, 14.0), FIRE_AT + Vector2(-38.0, 2.0), log_color.lightened(0.06), 12.0)
	for flame: Array in [[0.0, 74.0, 27.0, 7.0], [-17.0, 50.0, 17.0, 9.5], [17.0, 56.0, 18.0, 8.2]]:
		var sway: float = sin(_time * flame[3] + flame[0]) * 7.0
		var tall: float = flame[1] * (0.85 + 0.2 * sin(_time * flame[3] * 1.3 + flame[0] * 2.0))
		_flame(FIRE_AT + Vector2(flame[0], 4.0), flame[2], tall, sway, StylePalette.EMBER)
		_flame(FIRE_AT + Vector2(flame[0], 4.0), flame[2] * 0.5, tall * 0.55, sway * 0.5, Color("f2bd6b"))
	for i in SPARKS:
		var life: float = fposmod(_time * (0.16 + 0.013 * i) + i * 0.37, 1.0)
		var at: Vector2 = FIRE_AT + Vector2(sin(i * 5.1) * 20.0 + sin(_time * 0.9 + i) * 16.0 * life + 46.0 * life, -40.0 - 270.0 * life)
		_live.draw_circle(at, 2.3 * (1.0 - life * 0.6), Color(StylePalette.EMBER.lightened(0.2), 0.85 * (1.0 - life)))


func _flame(foot: Vector2, half: float, tall: float, sway: float, color: Color) -> void:
	_live.draw_colored_polygon(PackedVector2Array([foot + Vector2(-half * 0.7, 0.0), foot + Vector2(-half, -tall * 0.3),
			foot + Vector2(-half * 0.45 + sway * 0.5, -tall * 0.68), foot + Vector2(sway, -tall),
			foot + Vector2(half * 0.5 + sway * 0.5, -tall * 0.62), foot + Vector2(half, -tall * 0.28), foot + Vector2(half * 0.7, 0.0)]), color)


static func _oval(center: Vector2, radii: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 40:
		points.append(center + Vector2(cos(i * TAU / 40.0), sin(i * TAU / 40.0)) * radii)
	return points
