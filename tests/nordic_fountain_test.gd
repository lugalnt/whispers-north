extends SceneTree

func _initialize() -> void: run.call_deferred()

func run() -> void:
	for path in ["res://assets/models/nordic_fountain/NordicFountain.tscn","res://assets/models/nordic_fountain/NordicFountain.glb"]:
		var model: Node3D = load(path).instantiate()
		root.add_child(model)
		assert(model.get_node("Streams").get_child_count()==8)
		assert(model.get_node("Droplets").get_child_count()==24)
		assert(model.get_node("Ripples").get_child_count()==16)
		var ap: AnimationPlayer = model.get_node("AnimationPlayer")
		assert(ap.has_animation("flow"))
		var anim := ap.get_animation("flow")
		assert(is_equal_approx(anim.length,1.6))
		if path.ends_with(".tscn"): assert(anim.loop_mode == Animation.LOOP_LINEAR)
		for i in anim.get_track_count():
			assert(model.has_node(NodePath(anim.track_get_path(i).get_concatenated_names())))
		ap.play("flow")
		ap.seek(0.1,true)
		var before: Vector3 = model.get_node("Droplets/Drop0_0_0").position
		ap.seek(0.7,true)
		assert(before.distance_to(model.get_node("Droplets/Drop0_0_0").position)>0.2)
		for mesh in model.find_children("*","MeshInstance3D",true,false):
			assert(mesh.mesh.get_faces().size()>0 and mesh.global_transform.is_finite())
		model.free()
	var preview: Node3D = load("res://scenes/world/Tests/NordicFountainPreview.tscn").instantiate()
	root.size = Vector2i(1100,760)
	root.add_child(preview)
	var fountain: Fountain = preview.get_node("Fountain")
	assert(is_equal_approx(fountain.get_node("CollisionShape3D").shape.radius,4.0))
	assert(fountain.get_node("Visual").scale == Vector3.ONE)
	var ap: AnimationPlayer = fountain.get_node("Visual/AnimationPlayer")
	await RenderingServer.frame_post_draw
	await create_timer(0.2).timeout
	fountain.animar_agua = false
	var frozen: Vector3 = fountain.get_node("Visual/Droplets/Drop0_0_0").position
	await create_timer(0.1).timeout
	assert(not ap.is_playing() and frozen.is_equal_approx(fountain.get_node("Visual/Droplets/Drop0_0_0").position))
	fountain.velocidad_flujo = 1.7
	fountain.animar_agua = true
	assert(ap.is_playing() and is_equal_approx(ap.speed_scale,1.7))
	await create_timer(0.2).timeout
	assert(not frozen.is_equal_approx(fountain.get_node("Visual/Droplets/Drop0_0_0").position))
	var another: Fountain = load("res://scenes/world/Entities/Fountain.tscn").instantiate()
	root.add_child(another)
	assert(another.get_node("Visual/Pool").material_override != fountain.get_node("Visual/Pool").material_override)
	another.free()
	await physics_frame
	var ray := PhysicsRayQueryParameters3D.create(Vector3(6,0.8,0),Vector3(0,0.8,0))
	var hit := fountain.get_world_3d().direct_space_state.intersect_ray(ray)
	assert(not hit.is_empty() and hit.collider == fountain)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://tests/nordic_fountain_preview.png")
	var town: Node3D = load("res://scenes/world/World_Town.tscn").instantiate()
	var placed: Fountain = town.get_node("Fountain")
	assert(placed.position.distance_to(Vector3(-7.1823196,0,11.616127))<0.001)
	assert(placed.get_node("Visual/Streams").get_child_count()==8)
	assert(is_equal_approx(placed.velocidad_flujo,0.6))
	town.free()
	preview.queue_free()
	await process_frame
	print("NORDIC_FOUNTAIN_TEST_OK: native/GLB, flow animation, pause/speed, independent materials, collision and town placement")
	quit()

