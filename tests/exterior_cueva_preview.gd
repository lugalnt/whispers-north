extends SceneTree
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var mundo = load("res://scenes/world/World_Town.tscn").instantiate()
	root.add_child(mundo)
	current_scene = mundo
	await create_timer(0.7).timeout
	var jugador = mundo.get_active_player()
	jugador.global_position = Vector3(46.3,1.1,4.3)
	jugador.is_interacting = true
	for n in mundo.find_children("*","Node",true,false):
		if n.get_script() and ("camera" in n.get_script().resource_path or "world_presentation" in n.get_script().resource_path):
			n.set_process(false)
	var cam: Camera3D = mundo.get_node("Cameras/Sector_BocaCueva")
	cam.make_current()
	await physics_frame
	var espacio = mundo.get_world_3d().direct_space_state
	var fallos := 0
	for z in [3.1,4.3,5.5]:
		var q := PhysicsRayQueryParameters3D.create(Vector3(47,1.2,z),Vector3(49.55,1.2,z))
		q.exclude = [jugador.get_rid()]
		var golpe = espacio.intersect_ray(q)
		if not golpe.is_empty():
			fallos += 1
			print("OBSTACULO ",golpe.collider.name)
	print("PASO LIBRE FALLOS: ",fallos)
	if DisplayServer.get_name() != "headless":
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://exterior_cueva.png")
		cam.position = Vector3(40,8,15)
		cam.look_at(Vector3(51,3,4.3))
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://exterior_cueva_general.png")
	mundo.queue_free()
	await process_frame
	quit(fallos)

