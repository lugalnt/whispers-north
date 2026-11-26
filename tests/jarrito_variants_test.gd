extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var scene = load("res://scenes/world/Tests/JarritoVariantsPreview.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	await create_timer(0.15).timeout
	scene.set_process(false)
	for model in scene.models:
		var ap: AnimationPlayer = model.get_node("AnimationPlayer")
		for name in ["Idle","Walk","Alert","Charge","Attack","Hurt","Defeat","Flame"]:
			assert(ap.has_animation(name))
			var a := ap.get_animation(name)
			for i in a.get_track_count():
				assert(model.has_node(a.track_get_path(i)))
			ap.play(name)
			ap.advance(a.length * 0.5)
			for mesh in model.find_children("*","MeshInstance3D",true,false):
				assert(mesh.transform.is_finite())
		ap.play("Idle")
		ap.seek(0.2,true)
	# Verify portable GLB exports independently of the native scenes.
	for variant in ["Escupidor","Kamikaze"]:
		var glb: Node3D = load("res://assets/creatures/Jarrito"+variant+"/model/Jarrito"+variant+".glb").instantiate()
		root.add_child(glb)
		var ap: AnimationPlayer = glb.get_node("AnimationPlayer")
		assert(ap.get_animation_list().size() >= 9)
		for clip in ["Attack","Hurt","Defeat"]:
			assert(ap.has_animation(clip))
			ap.play(clip)
			ap.advance(0.6)
		glb.free()
	for sprite in scene.sprites:
		for name in ["idle","attack","hurt","defeat"]:
			assert(sprite.sprite_frames.get_frame_count(name) == {"idle":4,"attack":6,"hurt":3,"defeat":6}[name])
			assert(sprite.sprite_frames.get_animation_loop(name) == (name == "idle"))
	var reference: SpriteFrames = load("res://data/combat/jarrito_frames.tres")
	for sprite in scene.sprites:
		for anim in ["idle","attack","hurt","defeat"]:
			assert(sprite.sprite_frames.get_animation_speed(anim) == reference.get_animation_speed(anim))
			for f in reference.get_frame_count(anim):
				assert(is_equal_approx(sprite.sprite_frames.get_frame_duration(anim,f),reference.get_frame_duration(anim,f)))
				assert(sprite.sprite_frames.get_frame_texture(anim,f).get_size() == Vector2(64,64))
		var first: AtlasTexture = sprite.sprite_frames.get_frame_texture("idle",0)
		var im := first.atlas.get_image()
		if im.is_compressed(): im.decompress()
		for frame in range(1,4):
			for y in range(29,62):
				for x in 64:
					var a := im.get_pixel(x,y)
					var lift: int = [0,2,1,0][frame]
					var b := im.get_pixel(frame*64+x,y-lift)
					assert(a.a == b.a)
					if a.a > 0.0: assert(a == b)
	assert(scene.sprites.size() == 2)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tests/jarrito_variants_preview.png")
	print("JARRITO_VARIANTS_OK: dos modelos, pistas válidas y 38 cuadros de sprite")
	quit()
