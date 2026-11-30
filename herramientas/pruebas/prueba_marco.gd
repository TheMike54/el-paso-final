extends "res://herramientas/pruebas/prueba_base.gd"
# Prueba del marco de menus: en que pagina abre de pie y sentado, el ciclo con las acciones, con la barra y con las
# flechas laterales (toque, zona de toque, nada bajo ellas y cuatro proporciones con recorte), que cierre
# con pausa, Atras, Volver y la misma accion sin abrir la pausa, que detenga el juego, tres paginas sin el bloque mapa,
# que LB o mapa_rapido sostenidos al cerrar no muestren el mapa rapido, la pagina Inventario, la pausa con Configuracion
# encima, que salir de la app con una pantalla encima no abra la pausa, que Salir al menu guarde y los botones del
# control. Deja casos y fallos para marco.guion.

const ESCENA_JUGADOR: PackedScene = preload("res://nucleo/jugador.tscn")
const ESCENA_PAUSA: PackedScene = preload("res://nucleo/pausa.tscn")
const MAPA: String = "res://mapa/pantalla_mapa.tscn"
const RUTA: String = "user://prueba_marco.json"
# Ticks para que el cambio de escena al menu termine.
const TICKS_CAMBIO: int = 30


# Arma las piezas en el orden de una sala. El ciclo va tambien con los botones de la barra; LB o mapa_rapido, al
# cerrar el marco o la pausa; los botones del control, en la barra y en Continuar.
func _ready() -> void:
	_aislar_partida(RUTA)
	var jugador: Jugador = ESCENA_JUGADOR.instantiate() as Jugador
	jugador.name = "Jugador"
	jugador.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(jugador)
	var pausa: Pausa = ESCENA_PAUSA.instantiate() as Pausa
	add_child(pausa)
	var marco: MarcoMenus = MarcoMenus.new()
	marco.name = &"Marco"
	add_child(marco)
	var inventario: PaginaInventario = PaginaInventario.new()
	add_child(inventario)
	var amuletos: PantallaAmuletos = PantallaAmuletos.new()
	amuletos.name = "Amuletos"
	add_child(amuletos)
	var utiles: PantallaUtiles = PantallaUtiles.new()
	utiles.name = "Utiles"
	add_child(utiles)

	# Sin el bloque mapa.
	_caso("sin Mapa el ciclo es Inventario, Amuletos y Utiles", marco.ids() == ([&"inventario", &"amuletos", &"utiles"] as Array[StringName]))
	await _presionar(&"mapa")
	_caso("sin la pagina Mapa, mapa no abre el marco", not marco.abierta and not get_tree().paused)
	var mapa: PantallaMapa = (load(MAPA) as PackedScene).instantiate() as PantallaMapa
	add_child(mapa)
	_caso("con Mapa el ciclo es Inventario, Amuletos, Utiles y Mapa", marco.ids() == ([&"inventario", &"amuletos", &"utiles", &"mapa"] as Array[StringName]))

	# De pie.
	await _presionar(&"inventario")
	_caso("de pie, inventario abre en Inventario y detiene el juego", marco.abierta and marco.pagina == &"inventario" and inventario.visible and get_tree().paused and not pausa.abierta)
	await _presionar(&"pagina_siguiente")
	_caso("pagina_siguiente pasa a Amuletos y oculta Inventario", marco.pagina == &"amuletos" and amuletos.visible and not inventario.visible)
	await _presionar(&"pagina_siguiente")
	_caso("pagina_siguiente pasa a Utiles y oculta Amuletos", marco.pagina == &"utiles" and utiles.visible and not amuletos.visible)
	await _presionar(&"pagina_anterior")
	_caso("pagina_anterior vuelve de Utiles a Amuletos", marco.pagina == &"amuletos" and amuletos.visible and not utiles.visible)
	await _presionar(&"pagina_anterior")
	await _presionar(&"pagina_anterior")
	_caso("pagina_anterior da la vuelta del primero al ultimo", marco.pagina == &"mapa" and mapa.abierta and not amuletos.visible)
	var titulo: Label = marco.get_node(^"Barra/Titulo") as Label
	var anterior: Button = marco.get_node(^"Barra/Anterior") as Button
	var siguiente: Button = marco.get_node(^"Barra/Siguiente") as Button
	_caso("la barra nombra la pagina y sus vecinas, sin flechas en el texto", titulo.text == "Mapa" and anterior.text == "Útiles" and siguiente.text == "Inventario")
	siguiente.pressed.emit()
	_caso("tocar la vecina de la barra cambia de pagina", marco.pagina == &"inventario" and not mapa.abierta)

	# Flechas laterales: un toque real (presionar y soltar en su centro) cambia de pagina, encima de cada pagina.
	var flecha_anterior: FlechaPagina = marco.get_node(^"FlechaAnterior") as FlechaPagina
	var flecha_siguiente: FlechaPagina = marco.get_node(^"FlechaSiguiente") as FlechaPagina
	_caso("hay una flecha a cada lado, a la vista y sin tomar el foco", flecha_anterior.is_visible_in_tree() and flecha_siguiente.is_visible_in_tree() and flecha_anterior.focus_mode == Control.FOCUS_NONE and flecha_siguiente.focus_mode == Control.FOCUS_NONE)
	var vista: Vector2 = get_viewport().get_visible_rect().size
	var segura: Rect2 = DisposicionControles.area_segura(vista)
	_caso("cada flecha ocupa su zona de toque en la vista", flecha_anterior.get_global_rect().is_equal_approx(MarcoMenus.rect_flecha(vista, segura, -1)) and flecha_siguiente.get_global_rect().is_equal_approx(MarcoMenus.rect_flecha(vista, segura, 1)))
	await _tocar(flecha_siguiente)
	var tras_siguiente: StringName = marco.pagina
	await _tocar(flecha_anterior)
	await _tocar(flecha_anterior)
	_caso("tocar las flechas cambia de pagina y da la vuelta (siguiente: %s, dos anteriores: %s)" % [tras_siguiente, marco.pagina], tras_siguiente == &"amuletos" and marco.pagina == &"mapa")
	var pisan: PackedStringArray = []
	for i: int in range(marco.ids().size()):
		await _esperar_cuadros(2)
		pisan.append_array(_bajo_flechas(marco, [flecha_anterior, flecha_siguiente] as Array[Control]))
		marco.cambiar(1)
	_caso("ningun boton ni lista de las paginas queda bajo una flecha (%s)" % ", ".join(pisan), pisan.is_empty())
	# Proporciones 4:3, 16:9, 2:1 y 22:9 con un recorte de 40 px a la izquierda y 24 a la derecha.
	var malas: PackedStringArray = []
	for prueba: Vector2 in [Vector2(1280, 960), Vector2(1280, 720), Vector2(1440, 720), Vector2(1760, 720)]:
		var recorte: Rect2 = Rect2(Vector2(40.0, 0.0), prueba - Vector2(64.0, 0.0))
		if not _flechas_bien(prueba, recorte):
			malas.append("%dx%d" % [int(prueba.x), int(prueba.y)])
	_caso("en cada proporcion las flechas caben en el area segura, a media altura, bajo la barra y fuera del contenido (mal: %s)" % ", ".join(malas), malas.is_empty())
	marco.cerrar()
	marco.abrir(&"inventario")
	await _presionar(&"inventario")
	_caso("inventario otra vez lo cierra y el juego sigue", not marco.abierta and not inventario.visible and not get_tree().paused)
	await _presionar(&"mapa")
	_caso("mapa abre en Mapa", marco.abierta and marco.pagina == &"mapa" and mapa.abierta and mapa.visible)
	await _presionar(&"pausa")
	_caso("pausa lo cierra sin abrir la pausa", not marco.abierta and not mapa.visible and not pausa.abierta and not get_tree().paused)
	await _presionar(&"mapa")
	await _presionar(&"volver")
	_caso("volver (B) lo cierra sin abrir la pausa", not marco.abierta and not pausa.abierta and not get_tree().paused)
	# Salir de la app con una pantalla encima no abre la pausa detras. Primero el modal: el marco bloquea el tick en que
	# se cierra.
	var modal: ModalPausa = ModalPausa.new()
	add_child(modal)
	_caso("perder el foco o pasar a segundo plano con un modal abierto no abre la pausa", not _pausa_al_salir_de_la_app(pausa))
	modal.free()
	await _presionar(&"inventario")
	var en_marco: bool = marco.abierta
	var con_pausa: bool = _pausa_al_salir_de_la_app(pausa)
	_caso("perder el foco o pasar a segundo plano con el marco abierto lo deja abierto sin abrir la pausa", en_marco and marco.abierta and get_tree().paused and not con_pausa)
	marco.cerrar()
	await _esperar(2)
	var antes: PackedStringArray = _procesados_antes_que(jugador, [pausa] as Array[Node])
	_caso("el marco y la Pausa van despues del jugador (antes: %s)" % ", ".join(antes), antes.is_empty())

	# LB es mapa_rapido y pagina_anterior. Sostenido con el juego andando muestra el mapa rapido (asi se ve que la
	# prueba mide); sostenido al cerrar el marco, no debe mostrarlo.
	_sostener_boton(JOY_BUTTON_LEFT_SHOULDER, true)
	await _esperar(4)
	var mide: bool = mapa.rapido
	_sostener_boton(JOY_BUTTON_LEFT_SHOULDER, false)
	await _esperar(2)
	_caso("sin el marco, LB sostenido muestra el mapa rapido y soltarlo lo quita", mide and not mapa.rapido)
	await _presionar(&"inventario")
	_sostener_boton(JOY_BUTTON_LEFT_SHOULDER, true)
	await _esperar(2)
	await _presionar(&"volver")
	await _esperar(4)
	var rapido: bool = mapa.rapido
	_sostener_boton(JOY_BUTTON_LEFT_SHOULDER, false)
	await _esperar(2)
	_caso("cerrar el marco con LB sostenido no muestra el mapa rapido", not marco.abierta and not rapido)
	# Con el mapa rapido a la vista, mapa abre el marco en Mapa; cerrarlo sin soltar LB no vuelve a mostrarlo.
	_sostener_boton(JOY_BUTTON_LEFT_SHOULDER, true)
	await _esperar(4)
	var armado: bool = mapa.rapido
	await _presionar(&"mapa")
	var en_mapa: bool = marco.abierta and marco.pagina == &"mapa" and mapa.abierta
	await _presionar(&"volver")
	await _esperar(4)
	rapido = mapa.rapido
	_sostener_boton(JOY_BUTTON_LEFT_SHOULDER, false)
	await _esperar(2)
	_caso("con el mapa rapido, mapa abre el marco en Mapa y cerrarlo sin soltar LB no lo muestra", armado and en_mapa and not marco.abierta and not rapido)
	# La Pausa: cerrarla con mapa_rapido sostenido no lo muestra.
	await _presionar(&"pausa")
	var pausada: bool = pausa.abierta
	Input.action_press(&"mapa_rapido")
	await _esperar(2)
	await _presionar(&"pausa")
	await _esperar(4)
	rapido = mapa.rapido
	_caso("cerrar la Pausa con mapa_rapido sostenido no muestra el mapa rapido", pausada and not pausa.abierta and not get_tree().paused and not rapido)
	# Soltar y volver a pulsar con el juego andando si lo muestra.
	Input.action_release(&"mapa_rapido")
	await _esperar(2)
	Input.action_press(&"mapa_rapido")
	await _esperar(4)
	rapido = mapa.rapido
	_caso("tras soltar, volver a pulsar mapa_rapido si muestra el mapa rapido", rapido)
	# La sala crea otra PantallaMapa al cruzar una puerta: con mapa_rapido sostenido, la nueva lo sigue mostrando.
	var otra: PantallaMapa = (load(MAPA) as PackedScene).instantiate() as PantallaMapa
	add_child(otra)
	await _esperar(2)
	var sigue: bool = otra.rapido
	otra.free()
	Input.action_release(&"mapa_rapido")
	await _esperar(2)
	_caso("una PantallaMapa nueva, como al cruzar una puerta, con mapa_rapido sostenido lo sigue mostrando", sigue and not mapa.rapido)

	# Sentado.
	jugador.descansando = true
	await _presionar(&"inventario")
	_caso("sentado, inventario abre en Amuletos", marco.abierta and marco.pagina == &"amuletos" and amuletos.visible)
	get_tree().root.propagate_notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_caso("Atras lo cierra sin abrir la pausa", not marco.abierta and not pausa.abierta and not get_tree().paused)
	marco.abrir(&"inventario")
	(marco.get_node(^"Barra/Volver") as Button).pressed.emit()
	_caso("Volver de la barra lo cierra", not marco.abierta and not get_tree().paused)
	jugador.descansando = false

	# Con la pausa abierta no se abre.
	pausa.abrir()
	await _presionar(&"mapa")
	await _presionar(&"inventario")
	_caso("con la pausa abierta ni mapa ni inventario lo abren", not marco.abierta and pausa.abierta)
	pausa.cerrar()

	# La pausa: Continuar, Configuracion y Salir al menu; Configuracion encima, sin Desarrollador.
	var opciones: Node = pausa.get_node(^"Panel/Opciones")
	var nombres: Array[String] = []
	for hijo: Node in opciones.get_children():
		if hijo is Button:
			nombres.append(String(hijo.name))
	_caso("la pausa tiene Continuar, Configuracion y Salir al menu", nombres == (["Continuar", "Configuracion", "SalirAlMenu"] as Array[String]))
	pausa.abrir()
	(opciones.get_node(^"Configuracion") as Button).pressed.emit()
	var config: Configuracion = pausa.configuracion
	var panel_pausa: Control = pausa.get_node(^"Panel") as Control
	_caso("Configuracion de la pausa se abre encima con el juego detenido", config != null and config.is_visible_in_tree() and not panel_pausa.visible and get_tree().paused)
	_caso("dentro de la partida aparece Avanzado, con Desarrollador", (config.get_node(^"Lista/Desplazable/Centro/Opciones/Avanzado") as Control).visible and (config.get_node(^"PanelAvanzado/Desplazable/Centro/Grupos/Desarrollo/ModoDesarrollador") as Control).visible)
	(config.get_node(^"Lista/Desplazable/Centro/Opciones/Controles") as Button).pressed.emit()
	_caso("Botones tactiles abre el editor encima de Configuracion", pausa.editor != null and (pausa.editor.get_parent() as CanvasLayer).layer > Pausa.CAPA_CONFIGURACION and not config.visible)
	_caso("con el editor abierto no queda el fondo negro de Configuracion: se ve la sala", not (pausa.get_node(^"CapaConfiguracion/Fondo") as Control).visible)
	pausa.editor.cancelar()
	await get_tree().process_frame
	_caso("cancelar el editor vuelve a Configuracion", pausa.editor == null and config.is_visible_in_tree())
	get_tree().root.propagate_notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	_caso("Atras en Configuracion vuelve a la pausa con el foco en Configuracion", not config.is_visible_in_tree() and panel_pausa.visible and pausa.abierta and get_viewport().gui_get_focus_owner() == opciones.get_node(^"Configuracion"))
	(opciones.get_node(^"Configuracion") as Button).pressed.emit()
	await _presionar(&"pausa")
	_caso("pausa en Configuracion vuelve a la pausa sin cerrarla", not config.is_visible_in_tree() and panel_pausa.visible and pausa.abierta and get_tree().paused)
	# Una foto como la que toma la pausa con pantalla (en headless no la toma): cerrar la suelta con su textura.
	var foto: Image = Image.create_empty(16, 9, false, Image.FORMAT_RGBA8)
	foto.fill(Color.GRAY)
	config.foto = foto
	(config.get_node(^"Lista/Desplazable/Centro/Opciones/Brillo") as Button).pressed.emit()
	var con_foto: bool = config.brillo_con_foto()
	config.atras()
	config.atras()
	pausa.cerrar()
	_caso("cerrar la pausa suelta la foto y su textura", con_foto and config.foto == null and not config.brillo_con_foto())

	# Lo que muestra Inventario.
	Partida.monedas = 120
	Partida.habilidades.append_array([&"pluma", &"impulso"] as Array[StringName])
	marco.abrir(&"inventario")
	_caso("Inventario muestra vida, PejeCoins, arma y habilidades sin repetir el arma", inventario.valores["Vida"] == "4 de 4" and inventario.valores["PejeCoins"] == "120" and inventario.valores["Arma"] == "La Pluma"
			and inventario.simbolos.keys().map(func(h: StringName) -> String: return SimboloHabilidad.nombre_de(h)) == ["Impulso"])
	_caso("sin nada perdido dice Nada", inventario.valores["Lo perdido"] == "Nada")
	marco.cerrar()
	_caso("lo perdido dice cuanto y en que zona, sin el id de la sala", PaginaInventario.perdido({"sala": "prueba_1", "x": 10.0, "y": 20.0, "monto": 30.0}) == "30 PejeCoins en %s" % Sala.nombre_de("prueba_1") and not PaginaInventario.perdido({"sala": "prueba_1", "monto": 30}).contains("prueba_1") and PaginaInventario.perdido({"monto": 0}) == "Nada")

	# Botones del control: Volver en la barra, L1 y R1 en las flechas laterales (no en las vecinas) y volver en Continuar.
	var iconos: Array[IconoBoton] = _iconos(marco)
	var en_flechas: int = _iconos(flecha_anterior).size() + _iconos(flecha_siguiente).size()
	var en_vecinas: int = _iconos(anterior).size() + _iconos(siguiente).size()
	var continuar: Array[IconoBoton] = _iconos(pausa.get_node(^"Panel/Opciones/Continuar"))
	await _usar(true)
	_caso("con el control se ven Volver y L1 y R1 en las flechas (no en las vecinas), y Continuar el de volver", iconos.size() == 3 and en_flechas == 2 and en_vecinas == 0 and _iconos_en(iconos, true) and continuar.size() == 1 and _iconos_en(continuar, true))
	# En Utiles las vecinas son Amuletos y Mapa; comprobar tambien el ancho con control.
	marco.abrir(&"utiles")
	await _esperar_cuadros(2)
	var boton_siguiente: Control = marco.get_node(^"Barra/Siguiente") as Control
	var orilla: float = boton_siguiente.get_viewport_rect().size.x - Tema.MARGEN_LATERAL
	_caso("con el control la barra cabe: Siguiente no pasa del margen derecho", boton_siguiente.visible and boton_siguiente.get_global_rect().end.x <= orilla + 0.5)
	marco.cerrar()
	await _usar(false)
	_caso("tras un toque no se muestran botones del control", _iconos_en(iconos, false) and _iconos_en(continuar, false))

	for nodo: Node in [mapa, utiles, amuletos, inventario, marco, pausa, jugador]:
		nodo.free()
	get_tree().paused = false
	await _salir_al_menu()
	_restaurar_partida()
	_resumen()


# Si la pausa se abre con los avisos que Godot da al perder el foco o pasar a segundo plano; la deja cerrada.
func _pausa_al_salir_de_la_app(pausa: Pausa) -> bool:
	var se_abrio: bool = false
	for que: int in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		get_tree().root.propagate_notification(que)
		if pausa.abierta:
			se_abrio = true
			pausa.cerrar()
	return se_abrio


# Salir al menu desde la pausa guarda lo obtenido. La pausa va en la raiz como escena actual para que el cambio de
# escena la libere a ella y no a esta prueba; al final el menu se suelta y la prueba vuelve a ser la escena actual.
func _salir_al_menu() -> void:
	var pausa: Pausa = ESCENA_PAUSA.instantiate() as Pausa
	get_tree().root.add_child(pausa)
	get_tree().current_scene = pausa
	_borrar_archivos(RUTA)
	Partida.monedas = 77
	pausa.abrir()
	await _esperar(2)
	var sin_guardar: bool = not FileAccess.file_exists(RUTA)
	(pausa.get_node(^"Panel/Opciones/SalirAlMenu") as Button).pressed.emit()
	await _esperar(TICKS_CAMBIO)
	var escena: Node = get_tree().current_scene
	_caso("Salir al menu quita la pausa y abre el menu", escena is MenuPrincipal and not get_tree().paused)
	get_tree().current_scene = self
	if escena != null and escena != self:
		escena.free()
	var leida: Guardado.Resultado = Guardado.cargar(RUTA)
	_caso("pausar no guarda y Salir al menu guarda lo obtenido", sin_guardar and leida.estado == Guardado.Estado.VALIDA and Guardado.entero(leida.partida["monedas"], 0) == 77)


# Un toque con el mouse en el centro del control, en coordenadas de la vista: presionar y soltar.
func _tocar(control: Control) -> void:
	var centro: Vector2 = control.get_global_rect().get_center()
	for oprimido: bool in [true, false]:
		var evento: InputEventMouseButton = InputEventMouseButton.new()
		evento.button_index = MOUSE_BUTTON_LEFT
		evento.pressed = oprimido
		evento.position = centro
		evento.global_position = centro
		get_viewport().push_input(evento, true)
		await get_tree().process_frame


# Botones y listas a la vista que se cruzan con una flecha: el toque caeria en la flecha.
func _bajo_flechas(marco: MarcoMenus, flechas: Array[Control]) -> PackedStringArray:
	var nombres: PackedStringArray = []
	for nodo: Node in get_tree().get_nodes_in_group(MarcoMenus.GRUPO_PAGINAS):
		for hijo: Node in nodo.find_children("*", "", true, false):
			var control: Control = hijo as Control
			if control == null or not control.is_visible_in_tree():
				continue
			if not (control is BaseButton or control is ScrollContainer) or marco.is_ancestor_of(control):
				continue
			for flecha: Control in flechas:
				if control.get_global_rect().intersects(flecha.get_global_rect()):
					nombres.append("%s/%s" % [marco.pagina, control.name])
	return nombres


# Las dos flechas y el area del contenido en una vista con su area segura.
func _flechas_bien(vista: Vector2, segura: Rect2) -> bool:
	var izquierda: Rect2 = MarcoMenus.rect_flecha(vista, segura, -1)
	var derecha: Rect2 = MarcoMenus.rect_flecha(vista, segura, 1)
	var contenido: Rect2 = MarcoMenus.area_contenido(vista, segura)
	var tamano: Vector2 = Vector2(MarcoMenus.ANCHO_FLECHA, MarcoMenus.ALTO_FLECHA)
	return (segura.encloses(izquierda) and segura.encloses(derecha)
			and izquierda.size.is_equal_approx(tamano) and derecha.size.is_equal_approx(tamano)
			and is_equal_approx(izquierda.position.x, segura.position.x) and is_equal_approx(derecha.end.x, segura.end.x)
			and is_equal_approx(izquierda.get_center().y, vista.y / 2.0) and izquierda.position.y >= MarcoMenus.ALTO_BARRA
			and not izquierda.intersects(derecha) and contenido.position.y >= MarcoMenus.ALTO_BARRA
			and not contenido.intersects(izquierda) and not contenido.intersects(derecha) and segura.encloses(contenido))
