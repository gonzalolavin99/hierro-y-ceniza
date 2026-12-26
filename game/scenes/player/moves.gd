class_name PlayerMoves
extends RefCounted
## Repertorio de Kael. Cada movimiento se describe con datos; el estado Attack los ejecuta.
##
## anim:    animación de la biblioteca.
## from:    segundo de la animación en que empieza.
## windup:  segundos reales hasta el primer impacto (la animación se ajusta para coincidir).
## hits:    impactos, en segundos DE LA ANIMACIÓN: {at, damage, posture, guard_break?}.
## end:     segundo de la animación en que termina el movimiento.
## cancel:  desde qué segundo de la animación se puede cancelar con guardia o paso rápido.
## next:    movimiento al que encadena si se vuelve a pulsar ataque (combo).
## air:     se ejecuta en el aire (sin paso real; cae con gravedad).
##
## Impactos medidos con tests/clip_reach.gd: cuando la HOJA (o el pie) pasa por delante, no cuando la mano va más rápida.

const MOVES: Dictionary[StringName, Dictionary] = {
	# Combo ligero: tres tramos seguidos de un mismo combo a una mano.
	&"light_1": {"anim": &"combo_one_hand", "from": 0.72, "windup": 0.19, "end": 1.45, "cancel": 1.16, "next": &"light_2",
		"hits": [{"at": 1.08, "damage": 12.0, "posture": 10.0}]},
	&"light_2": {"anim": &"combo_one_hand", "from": 1.68, "windup": 0.18, "end": 2.35, "cancel": 2.11, "next": &"light_3",
		"hits": [{"at": 2.03, "damage": 12.0, "posture": 10.0}]},
	&"light_3": {"anim": &"combo_one_hand", "from": 2.62, "windup": 0.24, "end": 3.45, "cancel": 3.10,
		"hits": [{"at": 3.02, "damage": 18.0, "posture": 16.0}]},
	# Golpe pesado (RT): tajo descendente lento que castiga mucho la postura.
	&"heavy": {"anim": &"slash_c", "from": 0.15, "windup": 0.45, "end": 1.50, "cancel": 1.06,
		"hits": [{"at": 0.91, "damage": 26.0, "posture": 30.0}]},
	# Ataque a la carrera: estocada que aprovecha el impulso.
	&"run_attack": {"anim": &"slash_b", "from": 0.45, "windup": 0.2, "end": 1.18, "cancel": 0.88,
		"hits": [{"at": 0.77, "damage": 16.0, "posture": 14.0}]},
	# Contraataque justo después de un paso rápido.
	&"dodge_attack": {"anim": &"slash_a", "from": 0.42, "windup": 0.14, "end": 1.05, "cancel": 0.75,
		"hits": [{"at": 0.67, "damage": 14.0, "posture": 14.0}]},
	# Tajo descendente desde el aire.
	&"air_attack": {"anim": &"slash_c", "from": 0.45, "windup": 0.22, "end": 1.30, "cancel": 1.00, "air": true,
		"hits": [{"at": 0.90, "damage": 20.0, "posture": 24.0}]},
	# Patada (Y): poco daño, pero rompe la guardia y deja al rival expuesto.
	&"kick": {"anim": &"kick", "from": 0.25, "windup": 0.2, "end": 1.10, "cancel": 0.75,
		"hits": [{"at": 0.61, "damage": 4.0, "posture": 30.0, "guard_break": true}]},
	# Técnica "Torbellino" (LB + RB): giro completo con dos tajos.
	&"art_whirlwind": {"anim": &"spin", "from": 0.1, "windup": 0.3, "end": 1.60, "cancel": 1.30,
		"hits": [{"at": 0.40, "damage": 14.0, "posture": 14.0}, {"at": 1.14, "damage": 18.0, "posture": 20.0}]},
	# Técnica "Golpe de Martillo": salta hacia delante con la espada en alto y cae con un tajo vertical.
	# Lenta, pero acorta distancia y rompe mucha postura aunque el rival bloquee.
	&"art_hammer": {"anim": &"leap", "from": 0.3, "windup": 0.75, "end": 1.9, "cancel": 1.65,
		"hits": [{"at": 1.13, "damage": 20.0, "posture": 42.0}]},
	# Técnica "Ráfaga": tres tajos encadenados. Mucho daño a la vida, pero tarda en poder cancelarse.
	&"art_flurry": {"anim": &"combo_long", "from": 0.35, "windup": 0.28, "end": 2.95, "cancel": 2.8,
		"hits": [{"at": 0.86, "damage": 14.0, "posture": 10.0}, {"at": 1.76, "damage": 14.0, "posture": 10.0},
			{"at": 2.67, "damage": 18.0, "posture": 14.0}]},
}

## Margen (en segundos de animación) alrededor de cada impacto en que el arma hace daño.
const HIT_BEFORE: float = 0.05
const HIT_AFTER: float = 0.07
