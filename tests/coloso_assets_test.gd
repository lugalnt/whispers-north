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
	for anim in ["idle","walk","charge","attack","hurt","defeat","attack_punch","attack_stomp","attack_rune"]:
		assert(frames.get_frame_count(anim)==8)
		assert(frames.get_animation_loop(anim)==(anim in ["idle","walk"]))
		for i in 8: assert(frames.get_frame_texture(anim,i).get_size()==Vector2(192,192))
	for clip in ["attack_punch","attack_stomp","attack_rune"]:
		var impact_frame: int = 4 if clip=="attack_punch" else 5
		var expected: float = {"attack_punch":0.54,"attack_stomp":0.70,"attack_rune":0.72}[clip]
		var t := 0.0
		for f in impact_frame: t += frames.get_frame_duration(clip,f)/frames.get_animation_speed(clip)
		assert(is_equal_approx(t,expected))
		var initial: AtlasTexture = frames.get_frame_texture(clip,0)
		var impact: AtlasTexture = frames.get_frame_texture(clip,impact_frame)
		assert(initial.region != impact.region)
	var boss = load("res://scenes/combat/battlers/BossRuinasBattler.tscn").instantiate()
	root.add_child(boss)
	assert(boss.anim_caminar == &"walk")
	assert(boss.acciones[0].get_script().resource_path.ends_with("accion_aplastamiento_mecanico.gd"))
	var contact := 0.0
	for i in 5: contact += frames.get_frame_duration("attack",i)/frames.get_animation_speed("attack")
	assert(is_equal_approx(contact,0.66))
	boss.free()
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tests/coloso_preview.png")
	print("COLOSO_OK: GLB/TSCN, siete clips, derrota/reset, 72 cuadros articulados 192x192")
	quit()
