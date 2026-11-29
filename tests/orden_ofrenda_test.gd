extends SceneTree
const Q = preload("res://scripts/world/encargo_ofrenda.gd")
func _initialize() -> void: run.call_deferred()
func terminar(q: Node) -> void:
	q.charla._recurso_generado_cache = DialogueResource.new()
	q._terminar()
func salida(zona: Node, destino: String) -> WorldTransition:
	for n in zona.find_children("*", "Area3D", true, false):
		if n is WorldTransition and n.escena_destino.ends_with(destino): return n
	return null
func run() -> void:
	var gs = root.get_node("GameState")
	gs.nueva_partida()
	var pueblo = load("res://scenes/world/World_Town.tscn").instantiate()
	root.add_child(pueblo)
	current_scene = pueblo
	await process_frame
	var npc = pueblo.get_node("Npc_Util/EncargoOfrenda")
	assert(not salida(pueblo,"World_Cave.tscn").puede_cruzar())
	terminar(npc)
	assert(salida(pueblo,"World_Cave.tscn").puede_cruzar())
	assert(not gs.tiene_accion("barrida_vortice"))
	print("PASS cueva bloqueada hasta recibir misión")
	pueblo.queue_free()
	await process_frame
	var cueva = load("res://scenes/world/World_Cave.tscn").instantiate()
	root.add_child(cueva)
	current_scene = cueva
	await process_frame
	var altar = cueva.get_node("AltarOfrenda/EncargoOfrenda")
	var guardias = cueva.get_node("GuardiasOfrenda")
	assert(guardias.get_node("JarritoA")._miembros_encuentro().size() == 2)
	terminar(altar)
	assert(not gs.tiene_progreso(Q.COLOCADA))
	var encuentro = guardias.get_node("JarritoA/EncuentroCombate")
	encuentro.huida.emit()
	encuentro.derrota.emit()
	assert(not gs.tiene_progreso(Q.GUARDIAS))
	encuentro.victoria.emit()
	terminar(altar)
	assert(gs.tiene_progreso(Q.COLOCADA))
	assert(not gs.tiene_accion("barrida_vortice"))
	assert(not salida(cueva,"World_ForestRuins.tscn").puede_cruzar())
	print("PASS encuentro doble; solo victoria habilita ofrenda; colocar no abre bosque ni habilidad")
	for n in guardias.get_children(): n.set_physics_process(false)
	if DisplayServer.get_name() != "headless":
		cueva.get_active_player().global_position = Vector3(42,0.1,0)
		await create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://brasero_mitad.png")
	pueblo = load("res://scenes/world/World_Town.tscn").instantiate()
	root.add_child(pueblo)
	current_scene = pueblo
	await process_frame
	npc = pueblo.get_node("Npc_Util/EncargoOfrenda")
	terminar(npc)
	assert(gs.tiene_progreso(Q.ENTREGADO) and gs.tiene_accion("barrida_vortice"))
	assert(not salida(cueva,"World_ForestRuins.tscn").puede_cruzar())
	gs.marcar_progreso(&"habilidad.vision")
	assert(salida(cueva,"World_ForestRuins.tscn").puede_cruzar())
	terminar(npc)
	assert(gs.acciones_desbloqueadas.count("barrida_vortice") == 1)
	print("PASS el regreso concede Barrida y la visión abre el paso al bosque")
	cueva.queue_free()
	pueblo.queue_free()
	await process_frame
	cueva = load("res://scenes/world/World_Cave.tscn").instantiate()
	root.add_child(cueva)
	current_scene = cueva
	await process_frame
	await process_frame
	assert(not cueva.has_node("GuardiasOfrenda"))
	assert(salida(cueva,"World_ForestRuins.tscn").puede_cruzar())
	print("PASS regreso a cueva conserva derrota y desbloqueo")
	gs.nueva_partida()
	assert(not gs.tiene_progreso(Q.ENTREGADO) and not gs.tiene_progreso(Q.GUARDIAS))
	cueva.queue_free()
	await process_frame
	quit()


