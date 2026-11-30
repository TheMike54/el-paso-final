extends "res://herramientas/pruebas/prueba_base.gd"
# Prueba del dibujo de los enemigos de Las Raices (contenido/enemigos/dibujo_enemigo.gd): el dibujo de cada estado, el
# golpe unos ticks y el de la muerte, que queda suelto y se va. Instancia las tres escenas sin sala ni jugador y les
# cambia el estado a mano. Deja casos y fallos para dibujo_enemigo.guion.

const DibujoEnemigo = preload("res://contenido/enemigos/dibujo_enemigo.gd")
const Cucaracha = preload("res://contenido/enemigos/cucaracha/cucaracha.gd")
const Polilla = preload("res://contenido/enemigos/polilla/polilla.gd")
const Hongo = preload("res://contenido/enemigos/hongo_escupidor/hongo_escupidor.gd")
const ESCENAS: Dictionary[StringName, String] = {
	&"cucaracha": "res://contenido/enemigos/cucaracha/cucaracha.tscn",
	&"polilla": "res://contenido/enemigos/polilla/polilla.tscn",
	&"hongo_escupidor": "res://contenido/enemigos/hongo_escupidor/hongo_escupidor.tscn",
}

var _sala: Node2D = null


func _ready() -> void:
	Congelado.reiniciar()
	_sala = Node2D.new()
	add_child(_sala)
	for nombre: StringName in ESCENAS:
		await _golpe_y_muerte(nombre)
	await _estados_cucaracha()
	await _estados_polilla()
	await _estados_hongo()
	Congelado.reiniciar()
	_resumen()


func _crear(nombre: StringName) -> Enemigo:
	var enemigo: Enemigo = (load(ESCENAS[nombre]) as PackedScene).instantiate() as Enemigo
	enemigo.id = nombre
	_sala.add_child(enemigo)
	return enemigo


func _restos() -> Sprite2D:
	return _sala.get_node_or_null(^"Restos") as Sprite2D


func _golpe_y_muerte(nombre: StringName) -> void:
	var enemigo: Enemigo = _crear(nombre)
	var dibujo: DibujoEnemigo = enemigo.animacion as Object as DibujoEnemigo
	_caso("%s: lleva su dibujo" % nombre, dibujo != null and dibujo.muerte != null)
	await _esperar(2)
	_caso("%s: sin golpe no toca golpe" % nombre, dibujo.animation != DibujoEnemigo.GOLPE)
	enemigo.golpeable.golpeado.emit(_atacante(), 1)
	await _esperar(3)
	_caso("%s: con un golpe toca golpe" % nombre, dibujo.animation == DibujoEnemigo.GOLPE)
	var quedan: int = dibujo.ticks_golpe
	Congelado.pedir(4)
	await _esperar(3)
	_caso("%s: el congelado no gasta el golpe" % nombre, dibujo.ticks_golpe == quedan)
	await _esperar(DibujoEnemigo.TICKS_GOLPE + 6)
	_caso("%s: despues del golpe vuelve al de su estado" % nombre, dibujo.animation != DibujoEnemigo.GOLPE)
	var textura: Texture2D = dibujo.muerte
	enemigo.golpeable.golpeado.emit(_atacante(), 99)
	await _esperar(3)
	var restos: Sprite2D = _restos()
	_caso("%s: al vencerlo queda su dibujo de muerte" % nombre, restos != null and restos.texture == textura)
	_caso("%s: el enemigo ya no esta" % nombre, not is_instance_valid(enemigo))
	await _esperar(DibujoEnemigo.TICKS_MUERTE + 10)
	_caso("%s: el dibujo de muerte se va" % nombre, _restos() == null)


func _estados_cucaracha() -> void:
	var enemigo: Enemigo = _crear(&"cucaracha")
	var c: Cucaracha = enemigo.get_node(^"Comportamiento") as Object as Cucaracha
	await _esperar(2)
	_caso("cucaracha: caminando toca caminar", enemigo.animacion.animation == &"caminar")
	c.estado = Cucaracha.Estado.RECUPERANDO
	c.set(&"_ticks", 30)
	await _esperar(2)
	_caso("cucaracha: al recuperarse toca recuperarse", enemigo.animacion.animation == &"recuperarse")
	enemigo.queue_free()
	await _esperar(2)


func _estados_polilla() -> void:
	var enemigo: Enemigo = _crear(&"polilla")
	var p: Polilla = enemigo.get_node(^"Comportamiento") as Object as Polilla
	await _esperar(2)
	_caso("polilla: zumbando toca quieto", enemigo.animacion.animation == Enemigo.ANIM_QUIETO)
	p.despertar()
	await _esperar(2)
	_caso("polilla: persiguiendo toca perseguir", enemigo.animacion.animation == &"perseguir")
	enemigo.queue_free()
	await _esperar(2)


func _estados_hongo() -> void:
	var enemigo: Enemigo = _crear(&"hongo_escupidor")
	var h: Hongo = enemigo.get_node(^"Comportamiento") as Object as Hongo
	await _esperar(2)
	_caso("hongo: abierto toca quieto", enemigo.animacion.animation == Enemigo.ANIM_QUIETO)
	h.set(&"_ticks", 60)
	h.estado = Hongo.Estado.AVISANDO
	await _esperar(2)
	_caso("hongo: avisando toca aviso", enemigo.animacion.animation == &"aviso")
	h.estado = Hongo.Estado.CERRADO
	await _esperar(2)
	_caso("hongo: cerrado toca cerrado", enemigo.animacion.animation == &"cerrado")
	h.estado = Hongo.Estado.ABIERTO
	h.set(&"_ticks_lanzar", 8)
	await _esperar(2)
	_caso("hongo: al escupir toca lanzar", enemigo.animacion.animation == &"lanzar")
	var espora: ProyectilEnemigo = ProyectilEnemigo.crear_disparo(Vector2.RIGHT, 1, true)
	h.call(&"_dibujar_espora", espora)
	var imagen: Sprite2D = null
	for hijo: Node in espora.get_children():
		if hijo is Sprite2D:
			imagen = hijo as Sprite2D
	_caso("hongo: la espora lleva su imagen", imagen != null and imagen.texture == Hongo.TEXTURA_ESPORA)
	espora.free()
	enemigo.queue_free()
	await _esperar(2)


# Quien pega: un punto a la izquierda del enemigo.
func _atacante() -> Node2D:
	if not _sala.has_node(^"Atacante"):
		var atacante: Node2D = Node2D.new()
		atacante.name = "Atacante"
		atacante.position = Vector2(-100.0, 0.0)
		_sala.add_child(atacante)
	return _sala.get_node(^"Atacante") as Node2D
