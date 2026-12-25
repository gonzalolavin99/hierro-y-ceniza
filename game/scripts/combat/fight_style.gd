class_name FightStyle
extends RefCounted
## Cómo se mueve cada uno mientras espera su momento (Enemy.fight_style). Antes, delante de Kael, todos se quedaban
## clavados hasta atacar; ahora se reconoce a cada uno por los pies: el bandido no para, el del escudo entra recto, el
## lancero guarda la punta, Varga ronda. No cambia cuándo atacan ni cuánto pegan.
##
## gap: a qué distancia le gusta esperar (m) · side: m/s de lado · drift: m/s para corregir la distancia · beat: cuánto dura
## cada paso (s) · rest: probabilidad de que el siguiente paso sea quedarse quieto (nunca dos seguidos) · bob: entra y sale (m).

const STYLES: Dictionary[StringName, Dictionary] = {
	&"soldier": {"gap": 2.0, "side": 0.6, "drift": 1.1, "beat": Vector2(0.5, 1.0), "rest": 0.25, "bob": 0.0},  # Pasos de instrucción.
	&"restless": {"gap": 2.05, "side": 2.0, "drift": 2.2, "beat": Vector2(0.25, 0.55), "rest": 0.1, "bob": 0.35},  # Bandido, trampero.
	&"spear": {"gap": 2.75, "side": 0.8, "drift": 1.7, "beat": Vector2(0.6, 1.1), "rest": 0.3, "bob": 0.0},  # La punta, siempre entre los dos.
	&"wall": {"gap": 1.7, "side": 0.3, "drift": 0.9, "beat": Vector2(0.8, 1.4), "rest": 0.35, "bob": 0.0},  # Escudo: entra recto, despacio.
	&"veteran": {"gap": 1.9, "side": 0.75, "drift": 1.3, "beat": Vector2(0.7, 1.2), "rest": 0.45, "bob": 0.0},  # Ni un paso de más.
	&"timid": {"gap": 2.15, "side": 0.8, "drift": 1.5, "beat": Vector2(0.3, 0.7), "rest": 0.3, "bob": 0.15},  # El chico, el corneta: echados atrás.
	&"heavy": {"gap": 2.4, "side": 0.35, "drift": 0.8, "beat": Vector2(0.9, 1.5), "rest": 0.5, "bob": 0.0},  # La maza pesa.
	&"prowl": {"gap": 2.1, "side": 2.4, "drift": 2.6, "beat": Vector2(0.5, 1.1), "rest": 0.05, "bob": 0.3},  # Varga ronda.
	&"hunter": {"gap": 0.0, "side": 1.6, "drift": 0.0, "beat": Vector2(0.6, 1.2), "rest": 0.25, "bob": 0.0},  # Tiradores: de lado, sin dejar de apuntar.
	&"general": {"gap": 2.0, "side": 0.9, "drift": 1.4, "beat": Vector2(0.9, 1.6), "rest": 0.4, "bob": 0.0},  # Aren mide.
	&"duelist": {"gap": 2.1, "side": 1.7, "drift": 2.2, "beat": Vector2(0.5, 1.0), "rest": 0.15, "bob": 0.2},  # Aren, sin escudo.
}
## Una espera más larga que esta no es de la pelea (pruebas, escenas): se queda quieto.
const LONGEST: float = 5.0
## Diferencia con su distancia que ya no corrige.
const SLACK: float = 0.2
## Suavidad de los pasos (m/s²).
const EASE: float = 9.0

var _side: float = 0.0
var _resting: bool = false
var _left: float = 0.0
var _clock: float = 0.0


## Velocidad que quiere en este fotograma (en el mundo). `away`: de Kael hacia él; `reach`: hasta dónde llega su ataque.
func step(style: StringName, away: Vector3, distance: float, reach: float, delta: float) -> Vector3:
	if not STYLES.has(style):
		return Vector3.ZERO
	var s: Dictionary = STYLES[style]
	_clock += delta
	_left -= delta
	if _left <= 0.0:
		_left = randf_range(s["beat"].x, s["beat"].y)
		var rested: bool = _resting
		_resting = not rested and randf() < s["rest"]  # Nunca dos descansos seguidos: parecería que se ha quedado clavado.
		if _resting:
			_side = 0.0
		else:  # Casi siempre cambia de lado: ir y venir, no dar vueltas.
			_side = (-signf(_side) if _side != 0.0 and randf() < 0.7 else (1.0 if randf() < 0.5 else -1.0))
	var move: Vector3 = away.cross(Vector3.UP) * _side * float(s["side"])
	if s["drift"] > 0.0:
		var gap: float = minf(float(s["gap"]) + sin(_clock * 4.0) * float(s["bob"]), reach * 0.88)
		var off: float = gap - distance
		if absf(off) > SLACK:
			move += away * signf(off) * minf(absf(off) * 2.5, float(s["drift"]))
	return move
