extends SceneTree

func _initialize() -> void: run.call_deferred()

func press(action: StringName, scene: Node) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	scene._input(event)

func run() -> void:
	var gs := root.get_node("GameState")
	gs.nueva_partida()
	var town: Node3D = load("res://scenes/world/World_Town.tscn").instantiate()
	root.add_child(town)
	current_scene = town
	root.size = Vector2i(1100,760)
	var scene: Node3D = town.get_node("TownArrival")
	scene.activar_al_acercarse = false
	scene.velocidad = 20.0
	await create_timer(0.8).timeout
	var hero: CharacterBody3D = town.get_active_player()
	var before: Vector3 = hero.global_position
	var camera := root.get_camera_3d()
	var coordinator := root.get_node("CoordinadorEncuentros")
	assert(scene.iniciar())
	var masked: Array = scene._arboles_ocultos.duplicate()
	assert(not masked.is_empty())
	for sprite in masked: assert(not sprite.visible)
	assert(not hero.visible and hero.is_interacting and not hero.is_physics_processing())
	assert(not coordinator.disponible(hero))
	var plaza_captured := false
	for i in 400:
		await process_frame
		if scene.plano == "caminar" and not plaza_captured:
			plaza_captured = true
			scene.set_process(false)
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://tests/town_arrival_plaza.png")
			scene.set_process(true)
		if scene.plano == "dialogo": break
	assert(scene.plano == "dialogo")
	assert(root.get_camera_3d() == scene.camara)
	scene.velocidad = 1
	await create_timer(0.2).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://tests/town_arrival_dialogue.png")
	press(&"interact",scene)
	assert(scene.plano == "presagio")
	scene.velocidad = 20
	for i in 400:
		await process_frame
		if scene.plano == "cueva":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://tests/town_arrival_cave.png")
			break
	for i in 400:
		await process_frame
		if not scene.activa: break
	assert(not scene.activa and gs.tiene_progreso(scene.FLAG))
	for sprite in masked: assert(sprite.visible)
	assert(hero.visible and not hero.is_interacting and hero.is_physics_processing())
	assert(Vector2(before.x,before.z).distance_to(Vector2(hero.global_position.x,hero.global_position.z))<0.1)
	assert(root.get_camera_3d() == camera)
	assert(not scene.iniciar())
	# Skip at every stage, preserving the exact player/camera state.
	for stage in ["entrada","agua","revelar","caminar","dialogo","presagio","cueva","regreso","salida"]:
		gs.progreso.erase(scene.FLAG)
		assert(scene.iniciar())
		scene._plano(stage)
		press(&"ui_cancel",scene)
		assert(not scene.activa and gs.tiene_progreso(scene.FLAG))
		for sprite in masked: assert(sprite.visible)
		assert(hero.visible and hero.is_physics_processing() and not hero.is_interacting)
		assert(root.get_camera_3d() == camera)
		await process_frame
	# Respect an existing activity and clean up when removed mid-scene.
	gs.progreso.erase(scene.FLAG)
	assert(coordinator.bloquear_actividad(town))
	assert(not scene.iniciar())
	coordinator.liberar_actividad(town)
	assert(scene.iniciar())
	scene.queue_free()
	await process_frame
	assert(not gs.tiene_progreso(&"cinematica.llegada_pueblo"))
	assert(hero.visible and hero.is_physics_processing() and not hero.is_interacting)
	assert(coordinator.disponible(hero))
	for sprite in masked: assert(sprite.visible)
	# The real proximity trigger starts once the player reaches the plaza.
	var automatic: Node3D = load("res://scenes/cinematics/TownArrival.tscn").instantiate()
	town.add_child(automatic)
	hero.global_position = town.get_node("Fountain").global_position+Vector3(-6,1.1,0)
	for i in 10:
		await process_frame
		if automatic.activa: break
	assert(automatic.activa)
	press(&"ui_cancel",automatic)
	await process_frame
	assert(not automatic.activa and gs.tiene_progreso(automatic.FLAG))
	var preview: Node = load("res://scenes/world/Tests/TownArrivalPreview.tscn").instantiate()
	assert(preview.get_node("Fountain") != null)
	preview.free()
	town.queue_free()
	await process_frame
	print("TOWN_ARRIVAL_TEST_OK: full sequence, dialog, camera, progress, nine skip stages, busy guard, interrupted cleanup and proximity trigger")
	quit()
