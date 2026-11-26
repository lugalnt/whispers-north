extends SceneTree

const CUEVA = preload("res://scenes/world/World_Cave.tscn")

func _initialize() -> void:
	probar.call_deferred()

func esperar_fisica() -> void:
	for i in 5:
		await physics_frame

func contacto(zona: Node3D, desde: Vector3, hasta: Vector3) -> Dictionary:
	var consulta := PhysicsRayQueryParameters3D.create(desde, hasta, 1)
	return zona.get_world_3d().direct_space_state.intersect_ray(consulta)

func probar() -> void:
	var gs = root.get_node("GameState")
	gs.nueva_partida()
	var zona = CUEVA.instantiate()
	root.add_child(zona)
	current_scene = zona
	await esperar_fisica()
	var pasaje = zona.get_node("PasajeVelado")
	var fin := Vector3(23, 1, -8)
	var inicio := Vector3(23, 1, -1)
	assert(not contacto(zona, inicio, fin).is_empty())
	assert(pasaje.revelar().is_empty())
	assert(not pasaje.get_node("Refugio").visible)
	var jugador = zona.get_node("Player32")
	var vision = jugador.get_children().filter(func(n): return n.get_script() == preload("res://scripts/player/vision_exploracion.gd"))[0]
	var evento := InputEventAction.new()
	evento.pressed = true
	jugador.global_position = Vector3(5, 1, -1)
	evento.action = &"interact"
	vision._unhandled_input(evento)
	evento.action = &"vision_magica"
	vision._unhandled_input(evento)
	assert(not pasaje.get_node("Refugio").visible)
	jugador.global_position = Vector3(22, 1, -1)
	vision._unhandled_input(evento)
	await esperar_fisica()
	assert(pasaje.get_node("Refugio").visible)
	assert(contacto(zona, inicio, fin).is_empty())
	for z in [-3.5, -3.7, -6.0, -9.0]:
		assert(not contacto(zona, Vector3(23,1,z),Vector3(23,-1,z)).is_empty())
	var cofre = pasaje.get_node("Refugio/Cofre")
	var pan = cofre.item_recompensa
	gs.agregar_item(pan, pan.cantidad_maxima)
	await cofre.abrir(jugador)
	assert(not cofre.esta_abierto)
	gs.inventario.quitar(pan.id, 2)
	await cofre.abrir(jugador)
	assert(cofre.esta_abierto and gs.inventario.obtener_cantidad(pan.id) == pan.cantidad_maxima - 1)
	zona.queue_free()
	await process_frame
	zona = CUEVA.instantiate()
	root.add_child(zona)
	await esperar_fisica()
	assert(zona.get_node("PasajeVelado/Refugio/Cofre").esta_abierto)
	assert(contacto(zona, inicio, fin).is_empty())
	zona.queue_free()
	await process_frame
	gs.nueva_partida()
	zona = CUEVA.instantiate()
	root.add_child(zona)
	await esperar_fisica()
	assert(not contacto(zona, inicio, fin).is_empty())
	assert(not zona.get_node("PasajeVelado/Refugio/Cofre").esta_abierto)
	print("PASAJE_OK")
	quit()
