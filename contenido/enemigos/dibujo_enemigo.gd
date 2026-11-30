extends AnimatedSprite2D
# Dibujo de un enemigo con arte: va como hijo del Enemigo y es su animacion. Su comportamiento pide el dibujo de cada
# estado con animar(); este nodo pone encima el golpe unos ticks y, al vencerlo, deja la muerte, que se desvanece.
# La muerte es un Sprite2D suelto en la sala porque el Enemigo se libera en el mismo tick en que muere.

const GOLPE: StringName = &"golpe"
const TICKS_GOLPE: int = 10
const TICKS_MUERTE: int = 45

## Dibujo de la muerte, en el mismo lugar que el del enemigo; vacio, nada.
@export var muerte: Texture2D = null

## Ticks que le quedan al dibujo del golpe; publico para la prueba.
var ticks_golpe: int = 0

@onready var _enemigo: Enemigo = get_parent() as Enemigo


func _ready() -> void:
	# Despues del comportamiento, que pide su dibujo cada tick.
	process_physics_priority = 10
	if _enemigo != null:
		# El Golpeable del Enemigo se conoce en el _ready del Enemigo, que corre despues del de sus hijos.
		_enemigo.ready.connect(_conectar)


func _physics_process(_delta: float) -> void:
	if ticks_golpe <= 0 or Congelado.activo():
		return
	ticks_golpe -= 1
	if animation != GOLPE:
		play(GOLPE)


func _conectar() -> void:
	if _enemigo.is_queued_for_deletion():
		return
	_enemigo.golpeable.golpeado.connect(_al_golpear)
	_enemigo.vencido.connect(_al_vencer)


func _al_golpear(_atacante: Node2D, _dano: int) -> void:
	ticks_golpe = TICKS_GOLPE


# Puede llegar dentro de una senal de fisica: se agrega diferido, como el botin. El Tween es de la sala y en ticks.
func _al_vencer() -> void:
	var sala: Node2D = _enemigo.get_parent() as Node2D
	if muerte == null or sala == null:
		return
	var restos: Sprite2D = Sprite2D.new()
	restos.name = "Restos"
	restos.texture = muerte
	restos.centered = centered
	restos.offset = offset
	restos.scale = scale
	restos.z_index = _enemigo.z_index
	restos.position = sala.to_local(global_position)
	sala.add_child.call_deferred(restos)
	var desvanecer: Tween = sala.create_tween().bind_node(restos).set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	desvanecer.tween_property(restos, ^"modulate:a", 0.0, float(TICKS_MUERTE) / Engine.physics_ticks_per_second)
	desvanecer.tween_callback(restos.queue_free)
