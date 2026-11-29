extends SceneTree
var fallos := 0
var turno_fin := false
func _initialize() -> void: run.call_deferred()
func check(ok: bool, msg: String) -> void:
	if not ok: fallos += 1
	print("PASS " if ok else "FAIL ",msg)
func turno(arena: CombatArena) -> void:
	await arena._procesar_turno_jugador(arena.aliados[0])
	turno_fin = true
func tecla(arena: CombatArena, accion: StringName) -> void:
	var e := InputEventAction.new()
	e.action = accion
	e.pressed = true
	arena._unhandled_input(e)
func run() -> void:
	var gs = root.get_node("GameState")
	gs.nueva_partida()
	check(InputMap.action_get_events("vision_magica").size() == 2,"Visión configurada con teclado y mando")
	gs.marcar_progreso(&"encargo.ofrenda.entregado")
	var cueva = load("res://scenes/world/World_Cave.tscn").instantiate()
	root.add_child(cueva)
	current_scene = cueva
	await process_frame
	var p = cueva.get_node("Player32")
	var vision = p.get_children().filter(func(n): return n.get_script() == load("res://scripts/player/vision_exploracion.gd"))[0]
	var entrada = cueva.get_node("RunaVisionEntrada")
	var pista = cueva.get_node("PistaVisionChaleco")
	check(entrada.revelar().is_empty(),"Sin habilidad no descubre pistas")
	p.global_position = Vector3(5,1,0)
	var interactuar := InputEventAction.new()
	interactuar.action = &"interact"
	interactuar.pressed = true
	p.is_interacting = true
	vision._process(0.1)
	vision._unhandled_input(interactuar)
	check(not gs.tiene_progreso(&"habilidad.vision"),"Interacción bloquea aprendizaje y pulso")
	p.is_interacting = false
	vision._process(0.1)
	check(not gs.tiene_progreso(&"habilidad.vision"),"Acercarse a la runa no desbloquea visión")
	p.global_position = Vector3(30,1,0)
	vision._unhandled_input(interactuar)
	check(not gs.tiene_progreso(&"habilidad.vision"),"Interactuar lejos no desbloquea visión")
	p.global_position = Vector3(5,1,0)
	vision._unhandled_input(interactuar)
	var eco: InteraccionDialogo = entrada.get_child(-1)
	check(eco._en_dialogo and not gs.tiene_progreso(&"habilidad.vision"), "La piedra inicia la absorción")
	for i in 100:
		if not is_instance_valid(eco) or not eco._en_dialogo: break
		for globo in cueva.get_children():
			if globo is NordicDialogueBalloon:
				var aceptar := InputEventAction.new()
				aceptar.action = &"ui_accept"
				aceptar.pressed = true
				globo._unhandled_input(aceptar)
		await process_frame
	check(gs.tiene_progreso(&"habilidad.vision"),"La absorción completa desbloquea visión")
	var e := InputEventAction.new()
	e.action = &"vision_magica"
	e.pressed = true
	vision._unhandled_input(e)
	check(gs.tiene_progreso(&"vision.cueva.entrada") and not gs.tiene_progreso(&"vision.cueva.refugio"),"Pulso descubre solo puntos cercanos")
	p.global_position = Vector3(14,1,0)
	vision._unhandled_input(e)
	check(gs.tiene_progreso(&"vision.cueva.refugio"),"Segunda pista se descubre al acercarse")
	var total: int = gs.progreso.size()
	vision._unhandled_input(e)
	check(gs.progreso.size() == total,"Repetir visión no duplica descubrimientos")
	if DisplayServer.get_name() != "headless":
		cueva.get_node("Cameras/Camera1").make_current()
		p.global_position = Vector3(5,1,0)
		vision._process(0.1)
		vision._unhandled_input(e)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://vision_cueva.png")
	current_scene = null
	cueva.queue_free()
	await process_frame
	cueva = load("res://scenes/world/World_Cave.tscn").instantiate()
	root.add_child(cueva)
	check(gs.tiene_progreso(&"vision.cueva.refugio"),"Descubrimiento conservado al recargar zona")
	cueva.queue_free()
	await process_frame
	var arena: CombatArena = load("res://scenes/combat/CombatArena.tscn").instantiate()
	arena.auto_iniciar_si_esta_vacio = false
	root.add_child(arena)
	var jarrito = load("res://scenes/combat/battlers/JarritoBattler.tscn")
	arena.inicializar([arena.escena_battler_jugador_defecto],[jarrito,jarrito,jarrito])
	check(arena.aliados[0].acciones.any(func(a): return a.nombre == "Analizar"),"Habilidad aparece en combate tras aprendizaje")
	check(arena.enemigos[0].id_analisis == &"jarrito","Enemigo tiene ficha configurada estable")
	turno(arena)
	for i in range(300):
		if arena.menu_acciones.visible: break
		await create_timer(0.01).timeout
	arena._confirmar_opcion_menu(1)
	await process_frame
	arena._confirmar_opcion_menu(0)
	await process_frame
	tecla(arena,&"ui_cancel")
	await process_frame
	check(not turno_fin and not gs.tiene_progreso(&"vision.enemigo.jarrito"),"Cancelar objetivo no descubre ni gasta turno")
	arena._confirmar_opcion_menu(0)
	await process_frame
	tecla(arena,&"interact")
	for i in range(600):
		if turno_fin: break
		await create_timer(0.01).timeout
	check(turno_fin and gs.tiene_progreso(&"vision.enemigo.jarrito"),"Analizar registra ficha y termina el turno")
	check(arena.enemigos[0].hp == arena.enemigos[0].stats.max_hp,"Analizar no causa daño")
	arena.queue_free()
	await process_frame
	gs.nueva_partida()
	check(not gs.tiene_progreso(&"habilidad.vision") and not gs.tiene_progreso(&"vision.cueva.entrada") and not gs.tiene_progreso(&"vision.enemigo.jarrito"),"Nueva partida reinicia habilidad y descubrimientos")
	print("VISION FALLOS: ",fallos)
	quit(1 if fallos else 0)
