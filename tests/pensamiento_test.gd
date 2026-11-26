extends SceneTree
func _initialize() -> void: run.call_deferred()
func run() -> void:
	root.get_node("GameState").nueva_partida()
	var mundo = load("res://scenes/world/World.tscn").instantiate()
	root.add_child(mundo)
	current_scene = mundo
	await create_timer(0.3).timeout
	var salida
	for n in mundo.get_children():
		if n is WorldTransition and n.escena_destino.ends_with("World_Town.tscn"): salida = n
	var jugador = mundo.get_active_player()
	jugador.global_position = salida.global_position
	await create_timer(1.5).timeout
	assert(not salida._transicionando)
	assert(salida._pensamiento != null and salida._pensamiento._en_dialogo)
	assert(current_scene == mundo)
	print("PASS intento físico de salida muestra pensamiento y conserva zona")
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://pensamiento_encargo.png")
	quit()
