extends Node
## Herramienta: Frank de cerca, un gesto por foto, sobre fondo liso.
## OUT=<carpeta> [POSES=IDLE,WAVE] [VIEW=front|side|back|face] Godot --path game res://tests/frank_look_shot.tscn   (con ventana)

const VIEWS: Dictionary = {
	"front": [Vector3(-0.28, 0.22, -0.95), 0.17], "side": [Vector3(0.95, 0.24, -0.1), 0.17], "back": [Vector3(0.2, 0.3, 0.95), 0.17], "face": [Vector3(-0.1, 0.27, -0.46), 0.25],
}


func _ready() -> void:
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color(0.62, 0.61, 0.6)
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color(0.8, 0.82, 0.88)
	world.environment.ambient_light_energy = 0.55
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.8, PI + 0.6, 0.0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)
	var frank := Frank.new()
	var from: int = Time.get_ticks_msec()
	add_child(frank)
	print("Tri: hacer a Frank tarda %d ms" % (Time.get_ticks_msec() - from))
	frank.mode = Frank.Mode.GROUND
	frank.visible = true
	var cam := Camera3D.new()
	cam.fov = 28.0
	add_child(cam)
	var view: String = OS.get_environment("VIEW") if OS.has_environment("VIEW") else "front"
	cam.position = VIEWS[view][0]
	cam.look_at(Vector3(0.0, VIEWS[view][1], 0.0))
	cam.make_current()
	DebugOverlay.hide()
	await get_tree().create_timer(0.5).timeout
	print("Triángulos en pantalla: ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	var names: PackedStringArray = OS.get_environment("POSES").split(",") if OS.has_environment("POSES") else PackedStringArray(Frank.Pose.keys())
	for pose_name in names:
		frank.point_direction = Vector3(-0.7, 0.15, -0.6).normalized()
		frank.gesture(Frank.Pose[pose_name], 60.0)
		await get_tree().create_timer(1.0).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(OS.get_environment("OUT").path_join("%s_%s.jpg" % [pose_name.to_lower(), view]), 0.93)
	get_tree().quit()
