class_name StylePalette
extends RefCounted
## La paleta cerrada del juego (docs/16_GUIA_DE_ESTILO.md). Todo lo que se pinte sale de aquí: así el juego se
## ve coherente aunque los modelos vengan de sitios distintos (kits CC0 recoloreados).
## Grises de pizarra y ocres de ceniza como base; solo 3 acentos con significado:
## rojo óxido = peligro (ataques rojos, Varga) · naranja = fuego y lugar seguro · azul acero = el metal, el desvío.

const SLATE_DARK := Color("2e3236")   ## Sombras, rocas lejanas, hierro viejo.
const SLATE := Color("4a5057")        ## Muros de la fortaleza, rocas.
const STONE := Color("6e6a64")        ## Piedra de las casas, caminos empedrados.
const ASH := Color("9a958c")          ## Ceniza, polvo, cielo nublado.
const BONE := Color("bdb7aa")         ## Lana clara, papel, vendas, nieve sucia.
const STRAW := Color("9a8055")        ## Paja: muñecos de entrenar, pacas.
const GREY_CLOTH := Color("b9bdc1")   ## Solo la tela gris de la fiebre: tiene que leerse gris con luz cálida.
const EARTH := Color("5a4a3a")        ## Tierra, barro.
const WOOD := Color("6b4e34")         ## Madera de las casas, cajas, postes.
const MOSS := Color("4f5a40")         ## Verde apagado: el bosque.
const LEATHER := Color("3f3328")      ## Cuero, correas, botas.
const SKIN := Color("a67f63")          ## Piel curtida por el frío: caras y manos.
const RUST := Color("8e3b2a")         ## ACENTO: peligro, la capitana Varga, sangre seca.
const EMBER := Color("d9822b")        ## ACENTO: fuego, fogatas, farolillos (por aquí se sigue).
const STEEL := Color("6f8fa6")        ## ACENTO: metal de las armas, el destello del desvío.

## El rojo del aviso de peligro (el "!" y el destello). Nada más en el juego lo usa: se lee por contraste con todo.
const DANGER := Color(1.0, 0.12, 0.08)

const ALL: Dictionary = {
	"pizarra oscura": SLATE_DARK, "pizarra": SLATE, "piedra": STONE, "ceniza": ASH, "hueso": BONE, "tela gris": GREY_CLOTH, "paja": STRAW,
	"tierra": EARTH, "madera": WOOD, "musgo": MOSS, "cuero": LEATHER, "piel": SKIN,
	"óxido": RUST, "brasa": EMBER, "acero": STEEL,
}
## Los acentos: se usan poco, para que signifiquen algo.
const ACCENTS: Array[Color] = [RUST, EMBER, STEEL]

## Niebla y luz de cada zona del Paso de Hierro: [color de la niebla, densidad, color del sol].
const ZONES: Dictionary = {
	&"aldea": [Color("8f8a82"), 0.0055, Color("e8dcc8")],      # Gris, humo de la ropa ardiendo.
	&"bosque": [Color("6f7766"), 0.0115, Color("d8dcc4")],     # Verde apagado, más cerrado.
	&"fortaleza": [Color("7d8590"), 0.0042, Color("cfd8e2")],  # Fría, azulada; los braseros dan el calor.
	&"montana": [Color("a0a7ad"), 0.0046, Color("ecdfca")],     # Blanca y abierta: sol bajo y cálido, sombras frías.
	&"refugio": [Color("a9a69f"), 0.0042, Color("f2dcb8")],     # El pueblo sano: el sitio más claro y cálido del juego.
	&"atalaya": [Color("868e97"), 0.0095, Color("c5cfd9")],     # Más cerrada y sin sol: el sitio de Ilse.
	&"ciudad": [Color("a9a08e"), 0.0042, Color("ffe3b8")],      # La Ciudad del Río: tarde clara y húmeda.
	&"presa": [Color("8b969c"), 0.0048, Color("dcdfdc")],       # La presa: más fría, con el agua a los dos lados.
	&"frontera": [Color("8d8a86"), 0.0085, Color("dcd2c4")],    # La Frontera: llana, gris y callada; el final del camino.
	&"abrigo": [Color("a39c90"), 0.0065, Color("f0d9b4")],      # Dentro del fuerte: la luz más cálida del acto.
}

## El cielo de cada zona (MountainRing): [lo alto, nubes al sol, nubes en sombra, cuánto tapan (0–1), aire ante las cumbres (0–1), estrellas (0–1)].
const SKIES: Dictionary = {
	&"aldea": [Color("5f7186"), Color("e6d8c2"), Color("7f8088"), 0.55, 0.39, 0.0],
	&"bosque": [Color("64766f"), Color("d5d8c0"), Color("78807c"), 0.7, 0.50, 0.0],
	&"fortaleza": [Color("4d627d"), Color("d9dde2"), Color("6b7482"), 0.5, 0.32, 0.0],
	&"montana": [Color("4f6f97"), Color("f1e4cf"), Color("8892a0"), 0.38, 0.31, 0.0],
	&"refugio": [Color("5b7ba0"), Color("f6e3c2"), Color("9a9a9c"), 0.3, 0.30, 0.0],
	&"atalaya": [Color("57667a"), Color("c8d0d8"), Color("67717d"), 0.8, 0.46, 0.0],
	&"ciudad": [Color("5f86ab"), Color("ffe9c4"), Color("a49a90"), 0.36, 0.36, 0.0],
	&"presa": [Color("587891"), Color("e2e4e0"), Color("7f8a92"), 0.55, 0.39, 0.0],
	&"frontera": [Color("66717f"), Color("e0d2bd"), Color("7d7c80"), 0.6, 0.50, 0.0],
	&"abrigo": [Color("6b7887"), Color("f0dcb8"), Color("8c8680"), 0.45, 0.46, 0.0],
}


## Un material mate de la paleta.
static func material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.95
	return m


## ¿Es este color de la paleta? (para las pruebas de los assets que entren).
static func has(color: Color, tolerance: float = 0.02) -> bool:
	for key in ALL:
		var c: Color = ALL[key]
		if absf(c.r - color.r) <= tolerance and absf(c.g - color.g) <= tolerance and absf(c.b - color.b) <= tolerance:
			return true
	return false


## Cuánto se distinguen dos colores a la vista (distancia en OKLab: 0 = iguales; desde 0,1 ya se separan bien).
static func contrast(a: Color, b: Color) -> float:
	return _oklab(a).distance_to(_oklab(b))


static func _oklab(color: Color) -> Vector3:
	var c: Color = color.srgb_to_linear()
	var l: float = pow(0.4122 * c.r + 0.5363 * c.g + 0.0514 * c.b, 1.0 / 3.0)
	var m: float = pow(0.2119 * c.r + 0.6807 * c.g + 0.1074 * c.b, 1.0 / 3.0)
	var s: float = pow(0.0883 * c.r + 0.2817 * c.g + 0.63 * c.b, 1.0 / 3.0)
	return Vector3(0.2105 * l + 0.7936 * m - 0.0041 * s, 1.978 * l - 2.4286 * m + 0.4506 * s, 0.0259 * l + 0.7828 * m - 0.8087 * s)
