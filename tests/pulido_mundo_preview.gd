extends SceneTree
func _initialize() -> void: run.call_deferred()
func run() -> void:
	for dato in [["World_Town",Vector3(-17,13,28),Vector3(-27,0,5),"jardineras"],["World_ForestRuins",Vector3(64,15,77),Vector3(70,0,61),"suelo_ruinas"],["World_Cave",Vector3(13,5,10),Vector3(16,0.5,1.5),"chaleco_cueva"]]:
		var mundo = load("res://scenes/world/"+dato[0]+".tscn").instantiate()
		root.add_child(mundo)
		current_scene = mundo
		await create_timer(0.7).timeout
		for n in mundo.find_children("*","Node",true,false):
			if n.get_script() and ("camera" in n.get_script().resource_path or "world_presentation" in n.get_script().resource_path): n.set_process(false)
		var jugador = mundo.get_active_player()
		jugador.set_physics_process(false)
		jugador.global_position = dato[2]+Vector3(-2,0.1,0)
		var cam := Camera3D.new()
		mundo.add_child(cam)
		cam.global_position = dato[1]
		cam.look_at(dato[2])
		cam.make_current()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://"+dato[3]+".png")
		current_scene = null
		mundo.queue_free()
		await process_frame
		await process_frame
	await create_timer(0.5).timeout
	quit()
