extends SceneTree
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var gs = root.get_node("GameState")
	gs.nueva_partida()
	var mundo = load("res://scenes/world/World.tscn").instantiate()
	root.add_child(mundo)
	current_scene = mundo
	await create_timer(0.3).timeout
	var salida
	for n in mundo.get_children():
		if n is WorldTransition and n.escena_destino.ends_with("World_Town.tscn"): salida = n
	assert(salida != null and not salida.puede_cruzar())
	gs.marcar_progreso(&"encargo.troncos.recogido")
	assert(not salida.puede_cruzar())
	gs.marcar_progreso(&"encargo.troncos.entregado")
	assert(salida.puede_cruzar())
	print("PASS acceso exige entrega, no recogida")
	var guardian = mundo.get_node("EncargoTroncos/Guardian")
	var jugador = mundo.get_active_player()
	jugador.velocity = Vector3.ZERO
	jugador.global_position = mundo.get_node("EncargoTroncos/Troncos").global_position + Vector3(0, 0.4, 1)
	var inicial: Vector3 = guardian.global_position
	await create_timer(0.5).timeout
	assert(guardian.global_position.distance_to(inicial) < 0.2)
	gs.marcar_progreso(&"encargo.troncos.recibido")
	gs.marcar_progreso(&"encargo.troncos.recogido", false)
	var encargo = guardian.get_parent()
	encargo.charla._recurso_generado_cache = DialogueResource.new()
	encargo._recoger()
	for i in 180:
		await physics_frame
		if guardian.global_position.distance_to(inicial) > 0.2: break
	assert(guardian.global_position.distance_to(inicial) > 0.2, "El guardián no persigue")
	assert(guardian.volumen_deteccion_db == -3.0)
	guardian.set_physics_process(false)
	print("PASS persecución real del guardián y volumen")
	var menu = mundo.find_child("PauseMenu", true, false)
	assert(menu != null)
	menu.cambiar_pestana(PauseMenu.Pestana.HABILIDADES)
	assert("Aún" in menu.vista_habilidades.detalle.text)
	gs.marcar_progreso(&"habilidad.vision")
	gs.desbloquear_accion("barrida_vortice")
	menu.cambiar_pestana(PauseMenu.Pestana.HABILIDADES)
	assert(menu.vista_habilidades.botones.size() == 2)
	menu.vista_habilidades.botones[1].grab_focus()
	assert("Barrida" in menu.vista_habilidades.detalle.text)
	print("PASS habilidades vacías y aprendidas")
	menu.abrir_menu()
	menu.cambiar_pestana(PauseMenu.Pestana.HABILIDADES)
	await process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://habilidades_menu.png")
	menu.cerrar_menu()
	current_scene = null
	mundo.queue_free()
	await process_frame
	var cueva = load("res://scenes/world/World_Cave.tscn").instantiate()
	root.add_child(cueva)
	current_scene = cueva
	await process_frame
	assert(cueva.get_node("FarolCofre").position.distance_to(cueva.get_node("BotinEquipo").position) < 2)
	print("PASS farol junto al cofre")

	var pc = cueva.get_active_player()
	pc.global_position = Vector3(16, 0.5, 0)
	await create_timer(0.3).timeout
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://farol_cofre.png")
	cueva.queue_free()
	await process_frame

	var pueblo = load("res://scenes/world/World_Town.tscn").instantiate()
	root.add_child(pueblo)
	current_scene = pueblo
	await create_timer(0.3).timeout
	var limites = pueblo.get_node("LimitesMundo")
	var total := 0
	var sureste := 0
	var contorno: Rect2 = limites.regiones[0]
	for rect in limites.regiones: contorno = contorno.merge(rect)
	for n in limites.get_children():
		if n is Sprite3D:
			total += 1
			assert(not limites.contiene(Vector2(n.global_position.x, n.global_position.z)))
			if n.global_position.x > contorno.get_center().x and n.global_position.z > contorno.get_center().y: sureste += 1
	assert(total > 0 and sureste > 0)
	print("PASS límites: %d árboles, %d al sureste, todos fuera del área transitable" % [total, sureste])
	var cam := Camera3D.new()
	pueblo.add_child(cam)
	cam.global_position = Vector3(contorno.end.x + 18, 26, contorno.end.y + 22)
	cam.look_at(Vector3(contorno.end.x - 8, 0.5, contorno.end.y - 8))
	cam.make_current()
	for n in pueblo.get_children():
		if n.get_script() and n.get_script().resource_path.ends_with("world_presentation.gd"): n.set_process(false)
	await process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://limite_sureste.png")
	pueblo.queue_free()
	await process_frame
	quit()

