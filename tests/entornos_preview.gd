extends SceneTree
func _initialize() -> void: run.call_deferred()
func foto(nombre: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://" + nombre + ".png")
func run() -> void:
	for tipo in ["bosque", "cueva", "ruinas", "pueblo", "casa"]:
		var arena = load("res://scenes/combat/CombatArena.tscn").instantiate()
		arena.auto_iniciar_si_esta_vacio = false
		root.add_child(arena)
		preload("res://scripts/combat/entorno_arena.gd").aplicar(arena,tipo)
		arena.inicializar([arena.escena_battler_jugador_defecto],[load("res://scenes/combat/battlers/JarritoBattler.tscn")])
		arena.camara.make_current()
		await foto("arena_"+tipo)
		assert(arena.get_node("Escenario/EntornoLocal").get_child_count() >= 19)
		print("PASS arena ",tipo)
		arena.queue_free()
		await process_frame
	var mundo = load("res://scenes/world/World.tscn").instantiate()
	root.add_child(mundo)
	current_scene = mundo
	await create_timer(0.4).timeout
	await foto("casa_finn_nueva")
	mundo.queue_free()
	await process_frame
	quit()
