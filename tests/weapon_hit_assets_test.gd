extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var frames: SpriteFrames = load("res://assets/sprites/vfx/weapon_hit_v1/frames.tres")
	var source := Image.load_from_file("res://assets/sprites/vfx/weapon_hit_v1/weapon_hit.png")
	assert(source.get_size() == Vector2i(512,256))
	var row := 0
	for clip in ["slash", "slash_diagonal", "thrust", "impact"]:
		assert(frames.get_frame_count(clip) == 8)
		assert(not frames.get_animation_loop(clip))
		var total := 0.0
		for i in 8:
			var texture: AtlasTexture = frames.get_frame_texture(clip, i)
			assert(texture.region == Rect2(i * 64, row * 64, 64, 64))
			var cell := source.get_region(Rect2i(texture.region))
			var bounds := cell.get_used_rect()
			if i == 7:
				assert(bounds.size == Vector2i.ZERO)
			else:
				assert(bounds.has_area())
				assert(bounds.position.x > 0 and bounds.position.y > 0 and bounds.end.x < 64 and bounds.end.y < 64)
			total += frames.get_frame_duration(clip,i) / frames.get_animation_speed(clip)
		assert(is_equal_approx(total, 0.32))
		row += 1
	var world := Node3D.new()
	root.add_child(world)
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.position = Vector3(0, 0, 5)
	camera.rotation.z = 0.15
	camera.make_current()
	var script = load("res://scripts/vfx/weapon_hit_vfx.gd")
	var effects: Array[Node] = []
	for clip in ["slash", "slash_diagonal", "thrust", "impact"]:
		var fx = script.emitir(world, Vector3(1, 1, 0), clip, 2.0, true, 2.0, Color("b9dad0"), true)
		assert(fx.sprite.frame == 2)
		assert(fx.sprite.flip_h and is_equal_approx(fx.sprite.pixel_size, 2.0/64.0))
		assert(fx.global_basis.is_equal_approx(camera.global_basis))
		effects.append(fx)
	var scene: Node3D = load("res://scenes/vfx/WeaponHit.tscn").instantiate()
	world.add_child(scene)
	assert(scene.get_node("Sprite").animation == &"slash")
	assert(load("res://scripts/combat/acciones/accion_arma.gd").can_instantiate())
	await create_timer(0.5).timeout
	for fx in effects: assert(not is_instance_valid(fx))
	assert(not is_instance_valid(scene))
	world.queue_free()
	var preview: Node2D = load("res://scenes/world/Tests/WeaponHitPreview.tscn").instantiate()
	root.size = Vector2i(680,600)
	root.add_child(preview)
	for child in preview.get_children():
		if child is AnimatedSprite2D:
			child.pause()
			child.frame = 3 if child.animation != &"impact" else 2
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://tests/weapon_hit_preview.png")
	print("WEAPON_HIT_TEST_OK: four clips, 32 frames, borders, timing, configuration, camera orientation and cleanup")
	quit()
