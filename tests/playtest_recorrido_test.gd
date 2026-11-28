extends SceneTree
## Regresiones del playtest de PC. Usa las zonas y la arena de la demo.
var fallos := 0

func _initialize() -> void:
	probar.call_deferred()

func comprobar(ok: bool, mensaje: String) -> void:
	if not ok: fallos += 1
	print("PASS " if ok else "FAIL ", mensaje)

func cuadros(n: int) -> void:
	for i in n: await physics_frame

func probar_mando() -> void:
	var arena: CombatArena = load("res://scenes/combat/CombatArena.tscn").instantiate()
	arena.auto_iniciar_si_esta_vacio = false
	root.add_child(arena)
	arena.inicializar([arena.escena_battler_jugador_defecto], [arena.escena_battler_enemigo_defecto])
	arena._procesar_turno_jugador(arena.aliados[0])
	await cuadros(100)
	var derecha := InputEventJoypadMotion.new()
	derecha.axis = JOY_AXIS_LEFT_X
	derecha.axis_value = 0.35
	root.push_input(derecha)
	comprobar(arena._indice_menu_accion == 0, "La deriva de la palanca no mueve el cursor")
	derecha.axis_value = 0.85
	root.push_input(derecha)
	var abajo := InputEventJoypadMotion.new()
	abajo.axis = JOY_AXIS_LEFT_Y
	abajo.axis_value = 0.75
	root.push_input(abajo)
	comprobar(arena._indice_menu_accion == 1, "Inclinar a la derecha mueve una columna sin salto diagonal")
	abajo.axis_value = 0
	root.push_input(abajo)
	derecha.axis_value = 0
	root.push_input(derecha)
	derecha.axis_value = -0.85
	root.push_input(derecha)
	comprobar(arena._indice_menu_accion == 0, "La palanca vuelve a Atacar después de centrarse")
	var aceptar := InputEventAction.new()
	aceptar.action = &"interact"
	aceptar.pressed = true
	root.push_input(aceptar)
	await cuadros(4)
	comprobar(arena._estado == CombatArena.EstadoTurno.SELECCIONANDO_OBJETIVO, "Atacar espera confirmación del objetivo")
	for entrada in InputMap.action_get_events(&"ui_cancel"):
		if entrada is InputEventJoypadButton:
			var volver: InputEventJoypadButton = entrada.duplicate()
			volver.pressed = true
			root.push_input(volver)
			break
	await cuadros(4)
	comprobar(arena._estado == CombatArena.EstadoTurno.TURNO_JUGADOR and arena.menu_acciones.visible and arena.enemigos[0].hp == arena.enemigos[0].stats.max_hp, "Cancelar en el mando devuelve el menú sin ejecutar el ataque")
	arena.aliados[0].hp -= 1
	arena._confirmar_opcion_menu(arena._opciones_menu.find("objetos"))
	await cuadros(4)
	arena._confirmar_opcion_menu(0)
	await cuadros(4)
	root.push_input(aceptar)
	await cuadros(110)
	arena.queue_free()
	await cuadros(2)

func andar_hasta(destino: String, accion: StringName) -> bool:
	Input.action_press(accion)
	for i in 200:
		await physics_frame
		if current_scene and current_scene.scene_file_path == destino:
			Input.action_release(accion)
			await cuadros(60)
			return true
	Input.action_release(accion)
	return false

func probar() -> void:
	var gs = root.get_node("GameState")
	gs.nueva_partida()
	await probar_mando()
	gs.marcar_progreso(&"encargo.ofrenda.recibido")
	gs.preparar_transicion("Llegada_DesdeCueva", Vector3.ZERO, "Camera12")
	change_scene_to_file(gs.ESCENA_PUEBLO)
	await scene_changed
	await cuadros(60)
	var acceso: Camera3D = current_scene.get_node("Cameras/Camera12")
	var anterior: Camera3D = current_scene.get_node("Cameras/Camera11")
	var caminante: CharacterBody3D = current_scene.get_active_player()
	caminante.global_position = Vector3(37.5, 1.1, 4.2)
	anterior.make_current()
	Input.action_press(&"move_right")
	var hubo_paneo := false
	for i in 75:
		await physics_frame
		if absf(acceso.h_offset) > 0.01:
			hubo_paneo = true
	Input.action_release(&"move_right")
	await cuadros(30)
	comprobar(hubo_paneo and is_zero_approx(acceso.h_offset), "El paneo de las minas termina en el encuadre fijo")
	comprobar(await andar_hasta(gs.ESCENA_CUEVA, &"move_right"), "Entrar en la cueva caminando desde el pueblo")
	comprobar(await andar_hasta(gs.ESCENA_PUEBLO, &"move_left"), "Volver caminando por la boca oeste antes de completar la ofrenda")
	comprobar(root.get_node_or_null("TransitionCanvas") == null, "Ambos fundidos liberan su cortina")
	change_scene_to_file(gs.ESCENA_VECINDAD)
	await scene_changed
	var cofre = current_scene.get_node("Chest")
	var jugador: CharacterBody3D = current_scene.get_active_player()
	for i in 12: cofre.abrir(jugador)
	await cuadros(120)
	reload_current_scene()
	await scene_changed
	cofre = current_scene.get_node("Chest")
	jugador = current_scene.get_active_player()
	await cofre.abrir(jugador)
	comprobar(cofre.esta_abierto and gs.inventario.obtener_cantidad("espada_corta") == 1, "El cofre conserva una sola entrega tras pulsaciones repetidas y recarga")

	var encuentro := EncuentroCombate.new()
	current_scene.add_child(encuentro)
	var gestor = root.get_node("CoordinadorEncuentros")
	encuentro.combate_iniciado.connect(func():
		var arena: CombatArena = gestor.activa.arena
		arena.enemigos[0].hp = 0
		arena.aliados[0].hp = 0)
	var xp: int = gs.exp_actual
	var resultado := await encuentro.iniciar_combate(jugador)
	comprobar(resultado == CombatArena.ResultadoCombate.DERROTA and gs.exp_actual == xp, "Doble KO termina en derrota sin experiencia")
	await cuadros(150)
	var casa := current_scene
	comprobar(casa != null and casa.scene_file_path == gs.ESCENA_CASA, "La derrota lleva a casa")
	comprobar(gs.hp_actual == gs.stats.max_hp and gs.inventario.obtener_cantidad("espada_corta") == 1 and gs.tiene_progreso(&"encargo.ofrenda.recibido"), "Despierta con salud completa y conserva objetos y misión")
	if casa != null and casa.scene_file_path == gs.ESCENA_CASA:
		var aceptar := InputEventAction.new()
		aceptar.action = &"ui_accept"
		aceptar.pressed = true
		for i in 35:
			if not casa.get_active_player().is_interacting: break
			root.push_input(aceptar)
			await cuadros(4)
		gs.actualizar_hp(1)
		var cama = casa.get_node("Cuarto/Cama/Descanso")
		cama.iniciar_dialogo(casa.get_active_player())
		await cuadros(5)
		for i in 35:
			if not cama._en_dialogo: break
			root.push_input(aceptar)
			await cuadros(4)
		comprobar(gs.hp_actual == gs.stats.max_hp, "Descansar en la cama cura a Finn")
	if current_scene: current_scene.queue_free()
	await cuadros(3)
	print("RESULTADO PLAYTEST: ", fallos, " fallos")
	quit(1 if fallos else 0)
