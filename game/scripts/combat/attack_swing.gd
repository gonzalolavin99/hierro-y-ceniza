class_name AttackSwing
extends Resource
## Un tajo dentro de un ataque de enemigo (ver AttackPattern): preparación (aviso), tajo activo y pausa.

@export_group("Ritmo")
## Segundos de preparación: el aviso que ve el jugador.
@export var windup: float = 0.6
## Segundos en que el arma hiere.
@export var active: float = 0.14
## Pausa tras el tajo (en el último, el momento de castigar).
@export var after: float = 0.6
## Fracción de la preparación en que sigue girando hacia Kael (1 = toda). Los gigantes dejan de girar antes.
@export_range(0.0, 1.0) var track: float = 1.0

@export_group("Animación")
@export var anim: StringName = &"slash_c"
## Segundo de la animación en que empieza, y segundo del impacto dentro de ella.
@export var from: float = 0.0
@export var impact: float = 0.5

## Serie de posturas por código en lugar de una animación (BramMoves).
@export var moves: StringName = &""

@export_group("Golpe")
## Normal, o peligroso (aviso rojo: no se bloquea ni se desvía): barrido, estocada o agarre.
@export var danger: HitData.Kind = HitData.Kind.NORMAL
## Daño y postura. −1 = los de siempre (EnemyAttackState.DAMAGE, POSTURE_DAMAGE y DANGER_DAMAGE).
@export var damage: float = -1.0
@export var posture: float = -1.0
## Tramo sin golpe (solo movimiento).
@export var no_hit: bool = false
## Golpe con todo el peso: quien lo recibe sale despedido.
@export var heavy: bool = false
## Zona que hiere: tamaño y centro delante del enemigo (−Z = hacia donde mira). Tamaño 0 = la de su escena.
@export var hit_size: Vector3 = Vector3.ZERO
@export var hit_offset: Vector3 = Vector3.ZERO
## La zona es redonda (diámetro = hit_size.x, alto = hit_size.y): golpes en círculo.
@export var hit_round: bool = false
## Golpe con cadena (enemigos con EnemyChain): 1 = barrido en círculo, 2 = grillete lanzado al frente.
@export_enum("No", "Barrido", "Grillete") var chain: int = 0
## Si hiere a Kael, lo arrastra hasta dejarlo a los pies del enemigo.
@export var pull: bool = false
## Golpea el suelo: polvo, temblor y un golpe sordo en el centro de la zona que hiere.
@export var slam: bool = false
## Si no alcanza a nadie, el arma se queda clavada estos segundos: expuesto (la postura le sube el doble).
@export var stuck: float = 0.0
## Si da en el suelo sin alcanzar a nadie, levanta una onda que llega a estos metros: se salta (GroundWave).
@export var wave: float = 0.0
## Lanza N cuchillos en abanico en vez de tajar.
@export var throw: int = 0
## Dispara N flechas en abanico (arqueras). Con peligro "barrido" van rasantes: se saltan.
@export var arrows: int = 0
## Deja un cepo donde está al empezar (tramperos; Enemy.max_snares).
@export var snare: bool = false

@export_group("Movimiento")
## Se lanza hacia Kael al final de la preparación.
@export var lunge: bool = false
## Salta hacia Kael y cae con el tajo.
@export var leap: bool = false
## Salto hacia atrás.
@export var hop: bool = false


## ¿Es un ataque peligroso (aviso rojo)?
func is_danger() -> bool:
	return danger != HitData.Kind.NORMAL


## Los saltos, lanzamientos y ataques rojos nunca se retrasan: su aviso tiene que ser fiable.
func can_be_delayed() -> bool:
	return not is_danger() and not leap and not hop and throw == 0 and arrows == 0
