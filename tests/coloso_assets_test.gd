extends SceneTree
func _initialize(): run.call_deferred()
func run():
	var scene = load("res://scenes/world/Tests/ColosoPreview.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.set_process(false)
	for extension in ["tscn","glb"]:
		var model = load("res://assets/creatures/Coloso/model/Coloso."+extension).instantiate()
		root.add_child(model)
		var player: AnimationPlayer = model.get_node("AnimationPlayer")
		for clip in ["Idle","Walk","Alert","Charge","Attack","Hurt","Defeat"]:
			assert(player.has_animation(clip))
			var a := player.get_animation(clip)
			for i in a.get_track_count(): assert(model.has_node(a.track_get_path(i)))
			player.play(clip)
			player.advance(0.5)
			for mesh in model.find_children("*","MeshInstance3D",true,false): assert(mesh.transform.is_finite())
		player.play("Defeat")
		player.advance(1.2)
		assert(model.get_node("Rig").scale.x < 0.01)
		assert(model.get_node("Escombro0").scale.x > 0.9)
		player.play("Idle")
		player.advance(0.0)
		assert(model.get_node("Rig").scale.x > 0.9)
		assert(model.get_node("Escombro0").scale.x < 0.01)
		model.free()
	var frames: SpriteFrames = scene.get_node("Sprite").sprite_frames
	for anim in ["idle","attack","hurt","defeat"]:
		assert(frames.get_frame_count(anim)==6)
		assert(frames.get_animation_loop(anim)==(anim=="idle"))
		for i in 6: assert(frames.get_frame_texture(anim,i).get_size()==Vector2(128,128))
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tests/coloso_preview.png")
	print("COLOSO_OK: GLB/TSCN, siete clips, derrota/reset, 24 cuadros 128x128")
	quit()
