extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	for interior in ["res://scenes/world/World_House.tscn", "res://scenes/world/World_Cave.tscn"]:
		var room: Node = load(interior).instantiate()
		assert(room.find_child("AmbientacionViva", true, false) == null)
		room.free()
	var paths := ["res://scenes/world/World.tscn", "res://scenes/world/World_Town.tscn", "res://scenes/world/World_ForestRuins.tscn", "res://scenes/combat/CombatArena.tscn"]
	var expected := [128, 116, 205, 24]
	for index in paths.size():
		var packed := load(paths[index]) as PackedScene
		assert(packed != null)
		var scene := packed.instantiate()
		# Validar la configuración real sin disparar gameplay ni encuentros.
		var environment: Node3D = scene.get_node("AmbientacionViva")
		scene.remove_child(environment)
		scene.free()
		root.add_child(environment)
		if index == 3:
			environment.position.y = 200.0
		await process_frame
		var total := 0
		for volume in environment.get_children():
			total += volume.elementos.size()
			for element in volume.elementos:
				assert(element.sprite.shaded)
				assert(element.sprite.texture.get_size().x > 0)
				assert(element.sprite.global_position.y >= environment.position.y)
		assert(total == expected[index], str(total))
		environment.queue_free()
		await process_frame
	print("AMBIENT_MAPS_OK: cuatro escenas, 473 elementos, iluminación y altura local de arena")
	if DisplayServer.get_name() != "headless":
		var town: Node3D = load(paths[0]).instantiate()
		root.add_child(town)
		current_scene = town
		await create_timer(2.0).timeout
		var camera := Camera3D.new()
		root.add_child(camera)
		camera.position = Vector3(-48, 65, 85)
		camera.look_at(Vector3(0, 0, 10), Vector3.UP)
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = 100
		camera.make_current()
		await create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://bush_overview.png")
		town.queue_free()
		await process_frame
	quit()

