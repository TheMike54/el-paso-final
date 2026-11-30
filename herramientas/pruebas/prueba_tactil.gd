extends "res://herramientas/pruebas/prueba_base.gd"
# Prueba de los controles tactiles sin pantalla: crea la capa, le pasa toques y arrastres
# simulados y revisa que acciones del InputMap quedan presionadas y con que fuerza. Deja en
# "casos" y "fallos" el resultado para controles_tactiles.guion. No sustituye la prueba en el
# telefono: no mira si los botones se ven bien ni si el pulgar los alcanza.
const ESCENA_CONTROLES: PackedScene = preload("res://nucleo/controles_tactiles.tscn")
const ESCENA_JUGADOR: PackedScene = preload("res://nucleo/jugador.tscn")
const MOVIMIENTOS: Array[StringName] = [&"mover_izquierda", &"mover_derecha", &"mover_arriba", &"mover_abajo"]

# Los controles vivos: cambian cuando la prueba simula un cambio de sala.
var _controles: ControlesTactiles


func _ready() -> void:
	# Atacar pide la pluma (el arma), como Impulso pide su habilidad.
	Partida.reiniciar()
	Partida.habilidades.append(&"pluma")
	var capa: CanvasLayer = ESCENA_CONTROLES.instantiate() as CanvasLayer
	add_child(capa)
	var c: ControlesTactiles = capa.get_node(^"Controles") as ControlesTactiles
	_controles = c
	var corto: float = minf(c.size.x, c.size.y)
	var radio_joystick: float = ControlesTactiles.RADIO_JOYSTICK * corto
	var origen: Vector2 = Vector2(0.12, 0.7) * c.size
	_datos_por_boton()
	_boton_saltar(c)
	_joystick(c, origen, radio_joystick)
	_dos_dedos(c, origen)
	_dos_dedos_en_un_boton(c)
	_centro_de_la_pantalla(c)
	_dedo_sin_soltar(c, origen, radio_joystick)
	_perder_el_foco(c, origen, radio_joystick)
	_toque_cancelado(c)
	_boton_atras(c)
	_boton_mapa(c)
	await _boton_impulso(c)
	_teclado(c, origen, radio_joystick)
	_dedos_al_cambiar_de_sala(origen, radio_joystick)
	await _paso_por_el_menu(origen, radio_joystick)
	await _visibles_al_entrar()
	await _con_menu_abierto(_controles, origen, radio_joystick)
	await _al_abrirse_un_menu(_controles, origen, radio_joystick)
	_resumen()


# Los arreglos paralelos de los botones van por indice: uno de menos y el boton nuevo se indexa fuera de rango.
func _datos_por_boton() -> void:
	var n: int = ControlesTactiles.ACCIONES.size()
	_caso("un dato por boton: etiquetas, centros, anclas y radios tan largos como las acciones",
			ControlesTactiles.ETIQUETAS.size() == n and ControlesTactiles.CENTROS.size() == n
			and ControlesTactiles.ANCLAS.size() == n and ControlesTactiles.RADIOS.size() == n)


func _boton_saltar(c: ControlesTactiles) -> void:
	_tocar(c, 0, c.centro(&"saltar"), true)
	_caso("tocar Saltar presiona saltar", Input.is_action_pressed(&"saltar"))
	_caso("tocar Saltar no presiona otra accion", not Input.is_action_pressed(&"atacar"))
	_tocar(c, 0, c.centro(&"saltar"), false)
	_caso("soltar Saltar suelta saltar", not Input.is_action_pressed(&"saltar"))


func _joystick(c: ControlesTactiles, origen: Vector2, radio_joystick: float) -> void:
	_tocar(c, 1, origen, true)
	_caso("tocar la zona del joystick no mueve todavia", _ninguna_movida())
	_arrastrar(c, 1, origen + Vector2(0.6 * radio_joystick, 0.0))
	_caso("arrastrar a la derecha da mover_derecha con fuerza 0,6", absf(Input.get_action_strength(&"mover_derecha") - 0.6) < 0.01)
	_caso("arrastrar a la derecha no da mover_izquierda", not Input.is_action_pressed(&"mover_izquierda"))
	_arrastrar(c, 1, origen + Vector2(-3.0 * radio_joystick, 0.0))
	_caso("arrastrar lejos a la izquierda da fuerza 1", is_equal_approx(Input.get_action_strength(&"mover_izquierda"), 1.0))
	_caso("al cambiar de lado se suelta mover_derecha", not Input.is_action_pressed(&"mover_derecha"))
	_arrastrar(c, 1, origen + Vector2(0.1 * radio_joystick, 0.0))
	_caso("dentro de la zona muerta no hay movimiento", _ninguna_movida())
	_arrastrar(c, 1, origen + Vector2(0.0, -radio_joystick))
	_caso("arrastrar hacia arriba da mover_arriba", Input.is_action_pressed(&"mover_arriba"))
	_caso("arrastrar hacia arriba da tambien interactuar", Input.is_action_pressed(&"interactuar"))


# El dedo 1 sigue apoyado donde lo dejo _joystick.
func _dos_dedos(c: ControlesTactiles, origen: Vector2) -> void:
	_tocar(c, 2, c.centro(&"atacar"), true)
	_caso("con el joystick en uso, otro dedo presiona atacar", Input.is_action_pressed(&"atacar"))
	_caso("el segundo dedo no suelta el joystick", Input.is_action_pressed(&"mover_arriba"))
	_tocar(c, 1, origen, false)
	_caso("soltar el joystick suelta el movimiento", _ninguna_movida())
	_caso("soltar el joystick no suelta atacar", Input.is_action_pressed(&"atacar"))
	_tocar(c, 2, c.centro(&"atacar"), false)


# Con dos dedos sobre el mismo boton, la accion sigue hasta que se levanta el ultimo.
func _dos_dedos_en_un_boton(c: ControlesTactiles) -> void:
	_tocar(c, 25, c.centro(&"saltar"), true)
	_tocar(c, 26, c.centro(&"saltar"), true)
	_tocar(c, 25, c.centro(&"saltar"), false)
	_caso("soltar un dedo no suelta el boton que otro dedo sigue tocando", Input.is_action_pressed(&"saltar"))
	_tocar(c, 26, c.centro(&"saltar"), false)
	_caso("soltar el ultimo dedo del boton lo suelta", not Input.is_action_pressed(&"saltar"))


func _centro_de_la_pantalla(c: ControlesTactiles) -> void:
	_tocar(c, 3, c.size / 2.0, true)
	_caso("tocar el centro de la pantalla no presiona nada", not Input.is_action_pressed(&"saltar") and not Input.is_action_pressed(&"atacar") and _ninguna_movida())
	_tocar(c, 3, c.size / 2.0, false)


# Un dedo que vuelve a llegar sin haberse soltado (se perdio su soltar) suelta antes lo que tenia.
func _dedo_sin_soltar(c: ControlesTactiles, origen: Vector2, radio_joystick: float) -> void:
	_tocar(c, 20, c.centro(&"saltar"), true)
	_tocar(c, 20, c.centro(&"atacar"), true)
	_caso("un dedo que vuelve a tocar sin soltarse suelta el boton de antes", not Input.is_action_pressed(&"saltar"))
	_caso("un dedo que vuelve a tocar sin soltarse presiona el boton nuevo", Input.is_action_pressed(&"atacar"))
	_tocar(c, 20, c.centro(&"atacar"), false)
	_caso("al soltar ese dedo no queda ningun boton presionado", not Input.is_action_pressed(&"saltar") and not Input.is_action_pressed(&"atacar"))
	_tocar(c, 21, origen, true)
	_arrastrar(c, 21, origen + Vector2(0.8 * radio_joystick, 0.0))
	var origen_nuevo: Vector2 = origen + Vector2(0.8 * radio_joystick, 0.0)
	_tocar(c, 21, origen_nuevo, true)
	_caso("el dedo del joystick que vuelve a tocar sin soltarse empieza quieto", _ninguna_movida())
	_arrastrar(c, 21, origen_nuevo + Vector2(-0.6 * radio_joystick, 0.0))
	_caso("el joystick se mide desde donde volvio a tocar el dedo", absf(Input.get_action_strength(&"mover_izquierda") - 0.6) < 0.01)
	_tocar(c, 21, origen_nuevo, false)


# Al perder el foco o pausarse la app no llega el soltar de los dedos: se suelta todo.
func _perder_el_foco(c: ControlesTactiles, origen: Vector2, radio_joystick: float) -> void:
	for que: int in [Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT, Node.NOTIFICATION_APPLICATION_FOCUS_OUT, Node.NOTIFICATION_APPLICATION_PAUSED]:
		_tocar(c, 22, c.centro(&"saltar"), true)
		_tocar(c, 23, origen, true)
		_arrastrar(c, 23, origen + Vector2(radio_joystick, 0.0))
		c.notification(que)
		_caso("la notificacion %d suelta botones y joystick" % que, not Input.is_action_pressed(&"saltar") and _ninguna_movida()
				and ControlesTactiles._dedo_joystick == -1 and ControlesTactiles._dedos_en_botones.is_empty())
		_tocar(c, 22, c.centro(&"saltar"), false)
		_tocar(c, 23, origen, false)


# Un toque cancelado suelta (en Godot 4.7.2, poner canceled en true deja pressed en false).
func _toque_cancelado(c: ControlesTactiles) -> void:
	_tocar(c, 24, c.centro(&"saltar"), true)
	c.procesar(_cancelado(24, c.centro(&"saltar")))
	_caso("un toque cancelado suelta el boton", not Input.is_action_pressed(&"saltar"))


func _boton_atras(c: ControlesTactiles) -> void:
	var atras: InputEventKey = InputEventKey.new()
	atras.keycode = KEY_BACK
	atras.pressed = true
	c.procesar(atras)
	_caso("el boton Atras de Android no oculta los controles", c.visible)


# El boton del mapa: de pie manda mapa; sentado en un banco manda inventario, y suelta lo que mando.
func _boton_mapa(c: ControlesTactiles) -> void:
	_caso("ya no hay boton Mochila", not ControlesTactiles.ACCIONES.has(&"mochila"))
	_tocar(c, 12, c.centro(&"mapa"), true)
	_caso("de pie, el boton del mapa presiona mapa y no inventario", Input.is_action_pressed(&"mapa") and not Input.is_action_pressed(&"inventario"))
	_tocar(c, 12, c.centro(&"mapa"), false)
	var jugador: Jugador = ESCENA_JUGADOR.instantiate() as Jugador
	jugador.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(jugador)
	jugador.descansando = true
	_tocar(c, 12, c.centro(&"mapa"), true)
	_caso("sentado, el boton del mapa presiona inventario y no mapa", Input.is_action_pressed(&"inventario") and not Input.is_action_pressed(&"mapa"))
	# Si se levanta con el dedo encima, al soltar se suelta inventario, que fue lo que presiono.
	jugador.descansando = false
	_tocar(c, 12, c.centro(&"mapa"), false)
	_caso("soltar el boton suelta la accion que presiono aunque el jugador ya no este sentado", not Input.is_action_pressed(&"inventario") and not Input.is_action_pressed(&"mapa"))
	jugador.free()


# El boton Impulso existe solo con la habilidad impulso; los controles la revisan cada cuadro. Termina con la habilidad
# puesta, que _teclado usa.
func _boton_impulso(c: ControlesTactiles) -> void:
	Partida.reiniciar()
	await get_tree().process_frame
	_tocar(c, 10, c.centro(&"impulso"), true)
	_caso("sin la habilidad, tocar Impulso no presiona impulso", not Input.is_action_pressed(&"impulso"))
	_tocar(c, 10, c.centro(&"impulso"), false)
	_tocar(c, 11, c.centro(&"atacar"), true)
	_caso("sin la pluma, tocar Atacar no presiona atacar", not Input.is_action_pressed(&"atacar"))
	_tocar(c, 11, c.centro(&"atacar"), false)
	Partida.habilidades.append(&"impulso")
	Eventos.habilidad_obtenida.emit(&"impulso")
	await get_tree().process_frame
	_tocar(c, 10, c.centro(&"impulso"), true)
	_caso("con la habilidad, tocar Impulso presiona impulso", Input.is_action_pressed(&"impulso"))
	Partida.reiniciar()
	await get_tree().process_frame
	_caso("al perder la habilidad con el dedo encima se suelta impulso", not Input.is_action_pressed(&"impulso"))
	_tocar(c, 10, c.centro(&"impulso"), false)
	Partida.habilidades.append(&"impulso")
	await get_tree().process_frame


func _teclado(c: ControlesTactiles, origen: Vector2, radio_joystick: float) -> void:
	_tocar(c, 4, c.centro(&"impulso"), true)
	var tecla: InputEventKey = InputEventKey.new()
	tecla.physical_keycode = KEY_D
	tecla.pressed = true
	c.procesar(tecla)
	_caso("una tecla oculta los controles", not c.visible)
	_caso("ocultar los controles suelta lo presionado", not Input.is_action_pressed(&"impulso"))
	# Levantar el dedo que quedo apoyado tambien es el dedo: los muestra.
	_tocar(c, 4, c.centro(&"impulso"), false)
	_caso("levantar el dedo que quedo apoyado los vuelve a mostrar", c.visible)
	c.procesar(tecla)
	_tocar(c, 5, c.size / 2.0, true)
	_caso("tocar la pantalla los vuelve a mostrar", c.visible)
	_tocar(c, 5, c.size / 2.0, false)

	# Una accion que sostiene el teclado (Input la marca antes de pasar el evento a los controles).
	Input.action_press(&"mover_izquierda")
	_tocar(c, 6, origen, true)
	_arrastrar(c, 6, origen + Vector2(0.6 * radio_joystick, 0.0))
	_tocar(c, 6, origen, false)
	_caso("soltar el joystick no suelta lo que sostiene el teclado", Input.is_action_pressed(&"mover_izquierda"))
	c.procesar(tecla)
	_caso("ocultar los controles no suelta lo que sostiene el teclado", Input.is_action_pressed(&"mover_izquierda"))
	Input.action_release(&"mover_izquierda")


# Cambio de sala o reaparicion con un dedo en la pantalla: los controles de la sala se van y
# llegan otros, como al morir (docs/errores/2026-10-06-dedo-perdido-al-cambiar-de-sala.md).
func _dedos_al_cambiar_de_sala(origen: Vector2, radio_joystick: float) -> void:
	_tocar(_controles, 7, origen, true)
	_arrastrar(_controles, 7, origen + Vector2(-radio_joystick, 0.0))
	_tocar(_controles, 8, _controles.centro(&"atacar"), true)
	_controles = _cambiar_de_sala(_controles.get_parent() as CanvasLayer)
	_caso("el dedo que sigue en el joystick al cambiar de sala sigue moviendo", Input.is_action_pressed(&"mover_izquierda"))
	_tocar(_controles, 7, origen, false)
	_caso("soltar ese dedo en los controles nuevos suelta el movimiento", _ninguna_movida())
	_tocar(_controles, 8, _controles.centro(&"atacar"), false)
	_caso("soltar un boton en los controles nuevos lo suelta", not Input.is_action_pressed(&"atacar"))


# Si entre una sala y otra pasa mucho (el menu), el dedo ya no esta: se suelta todo al llegar.
func _paso_por_el_menu(origen: Vector2, radio_joystick: float) -> void:
	_tocar(_controles, 9, origen, true)
	_arrastrar(_controles, 9, origen + Vector2(radio_joystick, 0.0))
	var vieja: Node = _controles.get_parent()
	remove_child(vieja)
	vieja.free()
	for i: int in range(ControlesTactiles.CUADROS_CAMBIO_DE_SALA + 2):
		await get_tree().process_frame
	var nueva: CanvasLayer = ESCENA_CONTROLES.instantiate() as CanvasLayer
	add_child(nueva)
	_controles = nueva.get_node(^"Controles") as ControlesTactiles
	_caso("tras pasar por el menu no queda movimiento presionado", _ninguna_movida())


# Al entrar a una sala: en headless no hay pantalla tactil y los controles nacen ocultos siempre; emular el toque con
# el raton hace que Godot la de por disponible, como en el telefono. Con el dedo como ultimo uso se ven (asi se ve
# que la prueba mide); con el control como ultimo uso, no.
func _visibles_al_entrar() -> void:
	var emulaba: bool = Input.emulate_touch_from_mouse
	Input.emulate_touch_from_mouse = true
	await _usar(false)
	_controles = _cambiar_de_sala(_controles.get_parent() as CanvasLayer)
	_caso("con pantalla tactil y el dedo como ultimo uso, al entrar a una sala se ven", _controles.visible)
	await _usar(true)
	_controles = _cambiar_de_sala(_controles.get_parent() as CanvasLayer)
	_caso("con el control como ultimo uso, al entrar a una sala no se ven", UltimaEntrada.con_control() and not _controles.visible)
	await _usar(false)
	Input.emulate_touch_from_mouse = emulaba


# Con un menu abierto (el arbol detenido) solo Pausa y Mapa toman un dedo nuevo (cierran el menu); los botones de
# juego y el joystick no. Soltar sigue, y al detenerse el arbol se suelta lo que habia. process_frame llega antes del
# _process del cuadro: por eso dos esperas, antes de tocar nada con el menu abierto.
func _con_menu_abierto(c: ControlesTactiles, origen: Vector2, radio_joystick: float) -> void:
	_tocar(c, 30, c.centro(&"saltar"), true)
	get_tree().paused = true
	_tocar(c, 30, c.centro(&"saltar"), false)
	_caso("con un menu abierto, levantar un dedo que ya estaba suelta su boton", not Input.is_action_pressed(&"saltar"))
	await _esperar_cuadros(2)
	_tocar(c, 31, c.centro(&"pausa"), true)
	_caso("con un menu abierto, tocar Pausa presiona pausa", Input.is_action_pressed(&"pausa"))
	_tocar(c, 31, c.centro(&"pausa"), false)
	_tocar(c, 36, c.centro(&"mapa"), true)
	_caso("con un menu abierto, tocar Mapa presiona mapa", Input.is_action_pressed(&"mapa"))
	_tocar(c, 36, c.centro(&"mapa"), false)
	_tocar(c, 32, c.centro(&"saltar"), true)
	_caso("con un menu abierto, tocar Saltar no presiona saltar", not Input.is_action_pressed(&"saltar"))
	_tocar(c, 32, c.centro(&"saltar"), false)
	_tocar(c, 37, origen, true)
	_arrastrar(c, 37, origen + Vector2(radio_joystick, 0.0))
	_caso("con un menu abierto, el joystick no toma un dedo nuevo", ControlesTactiles._dedo_joystick == -1 and _ninguna_movida())
	_tocar(c, 37, origen, false)
	get_tree().paused = false
	await _esperar_cuadros(2)


# El dedo que toco Pausa para abrir el menu: al detenerse el arbol se suelta con lo demas y levantarlo no hace nada.
func _al_abrirse_un_menu(c: ControlesTactiles, origen: Vector2, radio_joystick: float) -> void:
	_tocar(c, 38, c.centro(&"pausa"), true)
	_tocar(c, 33, c.centro(&"saltar"), true)
	_tocar(c, 34, origen, true)
	_arrastrar(c, 34, origen + Vector2(radio_joystick, 0.0))
	get_tree().paused = true
	await _esperar_cuadros(2)
	_caso("al abrirse un menu se sueltan el boton y el joystick que estaban apoyados", not Input.is_action_pressed(&"saltar")
			and _ninguna_movida() and ControlesTactiles._dedo_joystick == -1 and ControlesTactiles._dedos_en_botones.is_empty())
	_tocar(c, 38, c.centro(&"pausa"), false)
	_caso("levantar el dedo que toco Pausa con el menu ya abierto no presiona nada", not Input.is_action_pressed(&"pausa")
			and ControlesTactiles._dedos_en_botones.is_empty())
	_tocar(c, 33, c.centro(&"saltar"), false)
	_tocar(c, 34, origen, false)
	get_tree().paused = false
	await _esperar_cuadros(2)
	_tocar(c, 35, c.centro(&"saltar"), true)
	_caso("al cerrar el menu, tocar Saltar vuelve a presionar saltar", not get_tree().paused and Input.is_action_pressed(&"saltar"))
	_tocar(c, 35, c.centro(&"saltar"), false)


# Quita la capa de controles y pone otra en el mismo cuadro, como hace una sala nueva.
func _cambiar_de_sala(capa: CanvasLayer) -> ControlesTactiles:
	remove_child(capa)
	capa.free()
	var nueva: CanvasLayer = ESCENA_CONTROLES.instantiate() as CanvasLayer
	add_child(nueva)
	return nueva.get_node(^"Controles") as ControlesTactiles


func _tocar(c: ControlesTactiles, dedo: int, posicion: Vector2, presionado: bool) -> void:
	var toque: InputEventScreenTouch = InputEventScreenTouch.new()
	toque.index = dedo
	toque.position = posicion
	toque.pressed = presionado
	c.procesar(toque)


func _cancelado(dedo: int, posicion: Vector2) -> InputEventScreenTouch:
	var toque: InputEventScreenTouch = InputEventScreenTouch.new()
	toque.index = dedo
	toque.position = posicion
	toque.canceled = true
	return toque


func _arrastrar(c: ControlesTactiles, dedo: int, posicion: Vector2) -> void:
	var arrastre: InputEventScreenDrag = InputEventScreenDrag.new()
	arrastre.index = dedo
	arrastre.position = posicion
	c.procesar(arrastre)


func _ninguna_movida() -> bool:
	for accion: StringName in MOVIMIENTOS:
		if Input.is_action_pressed(accion):
			return false
	return true


# Imprime "controles_tactiles", como su guion, y no el nombre del archivo.
func _nombre() -> String:
	return "controles_tactiles"
