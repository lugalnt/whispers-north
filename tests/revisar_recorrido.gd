extends SceneTree
func _initialize() -> void: run.call_deferred()
func foto(n: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://"+n+".png")
func run() -> void:
	var mundo = load("res://scenes/world/World.tscn").instantiate()
	root.add_child(mundo)
	current_scene = mundo
	await create_timer(0.3).timeout
	var p = mundo.get_active_player()
	p.set_physics_process(false)
	for nodo in mundo.get_children():
		if nodo.get_script() and nodo.get_script().resource_path.ends_with("world_presentation.gd"): nodo.set_process(false)
	assert(not mundo.has_node("Jarrito"))
	var sw = mundo.get_node("SwitchC_1_2")
	for x in [-10.0,0.0,10.0]:
		p.global_position = Vector3(x,0.6,sw.get_node("CollisionShape3D").global_position.z)
		for frame in range(4): await physics_frame
		assert(sw.overlaps_body(p), "Switch sin cobertura lateral")
		p.global_position = Vector3(x,0.6,7)
		mundo._aplicar_camara_por_lado(p,sw,mundo.get_node("Camera1"),mundo.get_node("Camera2"))
		assert(mundo.get_node("Camera2").current)
		p.global_position.z = 3
		mundo._aplicar_camara_por_lado(p,sw,mundo.get_node("Camera1"),mundo.get_node("Camera2"))
		assert(mundo.get_node("Camera1").current)
	print("PASS switch ambos lados a tres anchos y guardián único")
	p.global_position = Vector3(28,0.6,34)
	mundo.get_node("Camera4").make_current()
	await foto("claro_corregido")
	p.global_position = Vector3(15,0.6,24)
	mundo.get_node("Camera3").make_current()
	await foto("sendero_corregido")
	current_scene = null
	mundo.queue_free()
	await process_frame
	var arena = load("res://scenes/combat/CombatArena.tscn").instantiate()
	arena.auto_iniciar_si_esta_vacio = false
	root.add_child(arena)
	arena.inicializar([arena.escena_battler_jugador_defecto],[load("res://scenes/combat/battlers/JarritoGuardian.tscn")])
	arena.camara.make_current()
	arena.banner_turno.text = "Ahora bloquea al impacto. El destello dorado indica un bloqueo perfecto sin daño."
	arena.banner_turno.show()
	arena.banner_turno.modulate.a = 1.0
	await foto("tutorial_legible")
	arena.queue_free()
	await process_frame
	quit()

