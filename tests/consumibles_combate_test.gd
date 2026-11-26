extends SceneTree

var fallos := 0
var turno_terminado := false

func _initialize() -> void:
	ejecutar.call_deferred()

func comprobar(ok: bool, mensaje: String) -> void:
	if not ok: fallos += 1
	print("PASS " if ok else "FAIL ", mensaje)

func turno(arena: CombatArena, jugador: Battler) -> void:
	turno_terminado = await arena._procesar_turno_jugador(jugador)

func esperar_estado(arena: CombatArena, estado: int) -> void:
	for i in 180:
		await create_timer(0.01).timeout
		if arena._estado == estado and (estado != 1 or arena.menu_acciones.visible): return
	comprobar(false, "No se alcanzó el estado %d" % estado)

func ejecutar() -> void:
	var gs = root.get_node("GameState")
	gs.nueva_partida()
	gs.inventario.items.clear()
	var queso: InventoryItem = load("res://data/items/queso_nordico.tres")
	gs.inventario.agregar(queso, 3)
	var arena: CombatArena = load("res://scenes/combat/CombatArena.tscn").instantiate()
	arena.auto_iniciar_si_esta_vacio = false
	arena.sonido_cursor = null
	root.add_child(arena)
	arena.inicializar([arena.escena_battler_jugador_defecto], [arena.escena_battler_enemigo_defecto])
	var jugador: Battler = arena.aliados[0]
	comprobar(arena.usar_consumible_combate(queso.id, jugador) == 0, "Vida llena no consume")
	comprobar(arena.usar_consumible_combate(queso.id, arena.enemigos[0]) == 0, "No permite curar enemigos")
	jugador.hp = 0
	comprobar(arena.usar_consumible_combate(queso.id, jugador) == 0, "Comida no resucita")
	jugador.hp = jugador.stats.max_hp - 2
	comprobar(arena.usar_consumible_combate("inexistente", jugador) == 0, "Objeto ausente no gasta")
	var clave: InventoryItem = load("res://data/items/llave_antigua.tres")
	gs.inventario.agregar(clave)
	comprobar(arena.usar_consumible_combate(clave.id, jugador) == 0, "Objeto clave no se consume")
	turno(arena, jugador)
	await esperar_estado(arena, CombatArena.EstadoTurno.TURNO_JUGADOR)
	arena._confirmar_opcion_menu(arena._opciones_menu.find("objetos"))
	await process_frame
	await process_frame
	comprobar(arena._menu_objetos and not arena._opciones_menu.has(clave), "Submenú filtra objetos clave")
	var cancelar := InputEventAction.new()
	cancelar.action = "ui_cancel"
	cancelar.pressed = true
	arena._unhandled_input(cancelar)
	await process_frame
	await process_frame
	comprobar(not arena._menu_objetos and not turno_terminado, "Cancelar objetos vuelve al mismo turno")
	arena._confirmar_opcion_menu(arena._opciones_menu.find("objetos"))
	await process_frame
	await process_frame
	arena._confirmar_opcion_menu(0)
	await esperar_estado(arena, CombatArena.EstadoTurno.SELECCIONANDO_OBJETIVO)
	arena._unhandled_input(cancelar)
	await process_frame
	await process_frame
	comprobar(arena._menu_objetos and gs.inventario.obtener_cantidad(queso.id) == 3 and not turno_terminado, "Cancelar objetivo conserva cantidad y turno")
	arena._confirmar_opcion_menu(0)
	await esperar_estado(arena, CombatArena.EstadoTurno.SELECCIONANDO_OBJETIVO)
	var aceptar := InputEventAction.new()
	aceptar.action = "ui_accept"
	aceptar.pressed = true
	arena._unhandled_input(aceptar)
	for i in 150:
		await create_timer(0.01).timeout
		if turno_terminado: break
	comprobar(turno_terminado and arena._estado == CombatArena.EstadoTurno.ESPERANDO, "Confirmar resuelve exactamente el turno actual")
	comprobar(gs.inventario.obtener_cantidad(queso.id) == 2, "Confirmar consume solo una unidad")
	comprobar(jugador.hp == jugador.stats.max_hp and gs.hp_actual == jugador.hp, "Curación limitada al máximo y sincronizada con el mundo")
	jugador.hp -= 1
	gs.inventario.quitar(queso.id, 1)
	comprobar(arena.usar_consumible_combate(queso.id, jugador) == 1 and gs.inventario.obtener_cantidad(queso.id) == 0, "Última unidad se retira correctamente")
	arena._crear_menu_objetos()
	comprobar(arena._opciones_menu == ["volver"], "Inventario sin consumibles permite volver")
	for i in 5:
		var copia: InventoryItem = queso.duplicate()
		copia.id = "comida_%d" % i
		gs.inventario.agregar(copia)
	arena._crear_menu_objetos()
	comprobar(arena._opciones_menu.size() == 4 and arena._opciones_menu.has("siguiente"), "Lista larga paginada")
	arena._pagina_objetos = 2
	arena._crear_menu_objetos()
	comprobar(arena._opciones_menu.size() == 3, "Última página contiene el consumible restante")
	arena._crear_botones_acciones(jugador)
	arena._estado = CombatArena.EstadoTurno.TURNO_JUGADOR
	comprobar(arena._opciones_menu == ["atacar", "habilidades", "objetos", "huir"], "Orden de cuadrícula 2 por 2")
	var derecha := InputEventAction.new()
	derecha.action = "ui_right"
	derecha.pressed = true
	arena._unhandled_input(derecha)
	comprobar(arena._indice_menu_accion == 1, "Derecha selecciona Habilidades")
	var abajo := InputEventAction.new()
	abajo.action = "ui_down"
	abajo.pressed = true
	arena._unhandled_input(abajo)
	comprobar(arena._indice_menu_accion == 3, "Abajo conserva columna y selecciona Huir")
	arena._seleccion_menu_resultado = null
	arena._confirmar_opcion_menu(0)
	comprobar(arena._seleccion_menu_resultado == jugador.acciones[0], "Atacar ejecuta la acción básica existente")
	arena._seleccion_menu_resultado = null
	arena._crear_menu_habilidades()
	comprobar(arena._opciones_menu == ["volver"], "Sin habilidades permite volver")
	var habilidad := BattlerAction.new()
	habilidad.nombre = "Prueba habilidad"
	jugador.acciones.append(habilidad)
	arena._crear_menu_habilidades()
	comprobar(arena._opciones_menu[0] == habilidad, "Habilidades muestra técnicas adicionales sin duplicar golpe básico")
	arena._unhandled_input(cancelar)
	comprobar(arena._seleccion_menu_resultado == "volver", "Cancelar habilidades vuelve sin resolver turno")
	jugador.acciones.pop_back()
	if "--capture" in OS.get_cmdline_user_args():
		root.size = Vector2i(1280, 720)
		arena._crear_botones_acciones(jugador)
		arena.menu_acciones.show()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("TEMP").path_join("wotn_consumibles.png"))
	arena.queue_free()
	await process_frame
	print("FALLOS: ", fallos)
	quit(1 if fallos else 0)
