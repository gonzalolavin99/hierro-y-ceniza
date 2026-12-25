class_name GameInfo
extends RefCounted
## Datos del juego que no cambian durante la partida: versión (se ve en el menú principal; los probadores la
## apuntan al avisar de un fallo) y escenas principales.

## Versión: 0.<hito>.<entrega dentro del hito>. Subirla en cada `.exe` que se dé a probar.
const VERSION: String = "0.9.4"
const TITLE: String = "Hierro y Ceniza"
## La partida (el Paso de Hierro). La escena que arranca el juego es el menú principal (project.godot).
const GAME_SCENE: String = "res://scenes/levels/iron_pass.tscn"
## Los niveles de la partida, uno por acto: el nombre que se guarda (el de su escena) y su ruta.
const LEVELS: Dictionary[StringName, String] = {
	&"iron_pass": GAME_SCENE,
	&"high_mountain": "res://scenes/levels/high_mountain.tscn",
	&"river_city": "res://scenes/levels/river_city.tscn",
	&"frontier": "res://scenes/levels/frontier.tscn",
}
## Cómo se llama cada nivel en pantalla.
const LEVEL_TITLES: Dictionary[StringName, String] = {
	&"iron_pass": "El Paso de Hierro",
	&"high_mountain": "La Montaña Alta",
	&"river_city": "La Ciudad del Río",
	&"frontier": "La Frontera",
}
const MENU_SCENE: String = "res://scenes/ui/main_menu.tscn"
## Tras cualquiera de los dos finales; al acabar vuelven al menú.
const CREDITS_SCENE: String = "res://scenes/ui/credits.tscn"



## ¿Es un nivel de la partida? (el patio de pruebas y el menú, no)
static func is_level(scene_path: String) -> bool:
	return scene_path in LEVELS.values()


## El nombre de un nivel por su ruta (vacío si no es de la partida).
static func level_title(scene_path: String) -> String:
	var id: Variant = LEVELS.find_key(scene_path)
	return LEVEL_TITLES.get(id, "") if id != null else ""
