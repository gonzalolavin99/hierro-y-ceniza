class_name ItemLore
extends RefCounted
## Descripciones de los objetos (inventario del menú de pausa). Cuentan la historia de lado, como en los
## souls: nunca la dicen entera. Guion en docs/11_GUION.md; todo cumple docs/04_GUIA_DE_CONTENIDO.md.
## kind: tipo que se muestra · text: descripción. Los "objetos clave" (documentos, llaves…) solo aparecen
## cuando Kael los tiene (Player.key_items); el resto, según lo que lleve.

const ITEMS: Dictionary[StringName, Dictionary] = {
	# --- Equipo y recuerdos (siempre) ---
	&"sword": {"name": "Espada del Regente", "kind": "Arma",
		"text": "Era del padre del Regente, que se la dio a Kael con las dos manos la mañana en que salió de la capital. Lleva su sello en la guarda. Está tan bien equilibrada que casi no se nota que uno la lleva."},
	&"lira_ribbon": {"name": "Cinta de Lira", "kind": "Recuerdo",
		"text": "Una cinta azul, descolorida por el sol y el sudor. Kael la lleva atada a la muñeca y nunca se la quita. Era de su hermana. No recuerda bien cuándo se la dio; prefiere no intentarlo."},
	&"bandage": {"name": "Vendaje", "kind": "Consumible",
		"text": "Lino hervido y bien enrollado. Lira hervía las vendas dos veces, y Kael también. En el cuartel se reían de él, hasta que veían cicatrizar las suyas. Uno cura casi la mitad de las heridas. Se reponen al descansar junto al fuego."},
	# --- Armas secundarias ---
	&"crossbow": {"name": "Ballesta de muñeca", "kind": "Arma secundaria",
		"text": "Ballesta pequeña atada al antebrazo, de los talleres del Regente. Sus virotes cortos hacen poco daño, pero uno a tiempo interrumpe al que se prepara para golpear. En los cordones aprendieron a temer su chasquido."},
	&"smoke": {"name": "Bomba de humo", "kind": "Arma secundaria",
		"text": "Ceniza de leña y salitre envueltos en tela encerada. Al romperse, el humo ciega y hace toser: durante unos instantes el enemigo no puede atacar ni defenderse. Fue un recurso de cazadores antes que de soldados."},
	&"powder": {"name": "Bomba de pólvora", "kind": "Arma secundaria",
		"text": "Pólvora negra prensada en barro cocido, con mecha corta. Rompe cualquier guardia, pero no distingue entre amigos: conviene estar lejos cuando estalla. En la capital decían que los rebeldes la usaban para volar puentes."},
	# --- Técnicas ---
	&"art_whirlwind": {"name": "Torbellino", "kind": "Técnica",
		"text": "Giro completo con la espada para quitarse de encima a quien rodea. Se enseña en los cuarteles del Regente a todos los reclutas. Kael lo aprendió antes de saber leer."},
	&"art_hammer": {"name": "Golpe de Martillo", "kind": "Técnica",
		"text": "Salto y tajo descendente con todo el peso del cuerpo. Los soldados de la frontera lo usaban para partir escudos… y puertas atrancadas. Bram lo daba con los puños. Kael lo aprendió desde el otro lado del golpe."},
	&"art_flurry": {"name": "Ráfaga", "kind": "Técnica",
		"text": "Serie de tajos rápidos que no dejan respirar. Contra alguien que se cubre, es una invitación a que conteste. Varga la usaba así: para ver quién perdía antes la paciencia."},
	# --- Objetos clave (se consiguen en la historia) ---
	&"varga_banner": {"name": "Estandarte de Varga", "kind": "Objeto clave",
		"text": "El Regente pidió sus estandartes. Este es de tela gris, sin emblema ni color: el mismo gris que se ataba en las puertas de los enfermos. Los soldados de Varga no defendían un señor. Defendían una línea que nadie debía cruzar. Venía atado con una cinta azul, vieja y descolorida, con el mismo nudo que la de Kael."},
	&"grey_cloth": {"name": "Tela gris", "kind": "Objeto clave",
		"text": "Se ataba en las puertas de las casas con enfermos de la Ceniza. Nadie recuerda quién ató la primera. Todos recuerdan la primera vez que la vieron en su calle."},
	&"ration_list": {"name": "Lista de raciones", "kind": "Objeto clave",
		"text": "«Casa del pozo: cuatro bocas. Pan y agua cada dos días, en la puerta. Que nadie entre. — V.»"},
	&"bram_key": {"name": "Llave del Carcelero", "kind": "Objeto clave",
		"text": "Una llave de hierro grande, gastada de tanto girar. Abre el portón de la fortaleza del Paso. Bram la llevaba colgada del cuello y dormía con ella en la mano. Quien la tenga decide si esa puerta se abre."},
	&"regent_letter": {"name": "Carta del Regente a Orme", "kind": "Objeto clave",
		"text": "«Maestro Orme: abra la presa y retire a sus hombres antes del invierno. La Corona sabrá agradecerlo en oro y en tierras. Si se niega, la Corona sabrá también qué hacer.» Lleva el sello del Regente. Está arrugada, como si alguien la hubiera querido tirar y no se hubiera atrevido."},
	&"orme_notebooks": {"name": "Cuadernos de Orme", "kind": "Objeto clave",
		"text": "Once cuadernos de tapas mojadas. Cada día, una línea: la fecha, el pozo y una palabra. «Limpia.» «Limpia.» «Turbia. Cerrado hoy.» «Limpia.» No falta ningún día en nueve años. La última hoja tiene la fecha de hoy y nada más."},
	&"letter_varga": {"name": "Primera carta del Regente", "kind": "Objeto clave",
		"text": "«Kael: sabía que podía contar contigo. El Paso está abierto, y esta noche dormiré mejor gracias a ti. Sé lo que te cuesta. Queda Ilse, en la montaña. Abrígate. — Malcor.» El papel huele a cera buena. No pregunta por nadie de la aldea."},
	&"pass_tablet": {"name": "Tablilla del Mirador", "kind": "Objeto clave",
		"text": "Una tabla escrita a cuchillo, de las que se clavan junto a un puente: «Quien suba, diez noches en la cabaña antes de cruzar. Leña y pan, a cuenta del pueblo. Nadie se salta la cuenta. Yo tampoco. — I.»"},
	&"refuge_count": {"name": "Cuenta de Alto Refugio", "kind": "Objeto clave",
		"text": "Una hoja con rayas, de cinco en cinco. «El invierno pasado, sesenta y dos. Este invierno, sesenta y dos.» Debajo, con otra letra: «Que no se entere nadie de abajo.»"},
	&"letter_ilse": {"name": "Segunda carta del Regente", "kind": "Objeto clave",
		"text": "«Kael: la montaña está abierta. Bien. Los carros ya suben. Sigue hasta el río y no te demores. — Malcor.» La tinta estaba seca hacía días: la escribieron antes de que Ilse cayera."},
	&"letter_orme": {"name": "Tercera carta del Regente", "kind": "Objeto clave",
		"text": "«Kael: ¿ha caído ya su estandarte? — Malcor.» Una línea en una hoja entera. Orme no tenía estandarte."},
	&"messenger_bag": {"name": "Bolsa de los mensajeros", "kind": "Objeto clave",
		"text": "Cuero bueno, con el sello del Regente. Ilse la guardaba sin quemarla. Dentro hay cuatro órdenes iguales: «Contad las bocas de las aldeas altas. Donde no haya fiebre, abrid el camino.» Ninguna dice para qué."},
	&"poacher_note": {"name": "Nota de los cazadores", "kind": "Objeto clave",
		"text": "«Monito de pelo rizado, cola larga: el palacio paga el doble por los raros. Que no se escape como el último. Volver en tres días con la jaula buena.» Debajo, con otra letra: «El palacio ya no compra. Dicen que en la capital hay fiebre.»"},
	&"capital_register": {"name": "Registro de la capital", "kind": "Objeto clave",
		"text": "Libro de defunciones del barrio del mercado. Una línea, con letra apretada: «Lira, hija de Doran. Fiebre gris. Dentro de las murallas.» La fecha es de un mes antes de que se cerrara el primer cordón."},
}

## Orden en el inventario.
const ORDER: Array[StringName] = [
	&"sword", &"lira_ribbon", &"bandage",
	&"crossbow", &"smoke", &"powder",
	&"art_whirlwind", &"art_hammer", &"art_flurry",
	&"varga_banner", &"poacher_note", &"grey_cloth", &"ration_list", &"bram_key", &"letter_varga", &"pass_tablet", &"refuge_count", &"messenger_bag", &"letter_ilse", &"regent_letter", &"orme_notebooks", &"letter_orme", &"capital_register",
]
const ALWAYS: Array[StringName] = [&"sword", &"lira_ribbon", &"bandage"]


## Objetos que lleva ahora `player`, en el orden del inventario.
static func owned(player: Player) -> Array[StringName]:
	var result: Array[StringName] = []
	for id: StringName in ORDER:
		if id in ALWAYS or id in PlayerTools.ORDER or id in player.arts.unlocked or id in player.key_items:
			result.append(id)
	return result


## Cuántos lleva (texto corto) o "" si no se cuenta.
static func count_text(player: Player, id: StringName) -> String:
	if id == &"bandage":
		return "%d / %d" % [player.bandages, player.max_bandages]
	if id in PlayerTools.ORDER:
		return "%d / %d" % [player.tools.ammo[id], PlayerTools.DATA[id]["max"]]
	return ""
