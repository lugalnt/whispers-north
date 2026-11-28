extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var frames: SpriteFrames = load("res://assets/sprites/player/weapon_attack_v1/frames.tres")
	var atlas: Texture2D = load("res://assets/sprites/player/weapon_attack_v1/finn_weapon_attack.png")
	assert(atlas.get_size() == Vector2(256,32))
	assert(frames.get_frame_count("weapon_swing") == 8)
	var duration := 0.0
	for i in 8:
		var tex: AtlasTexture = frames.get_frame_texture("weapon_swing",i)
		assert(tex.region == Rect2(i*32,0,32,32))
		var bounds := atlas.get_image().get_region(Rect2i(tex.region)).get_used_rect()
		assert(bounds.end.y == 32 and bounds.position.x > 0 and bounds.end.x < 32)
		if i < 4: duration += frames.get_frame_duration("weapon_swing",i)
	assert(is_equal_approx(duration,0.42))
	for clip in frames.get_animation_names(): assert(not frames.get_animation_loop(clip))
	var reference := load("res://scenes/player/player_32.tscn").instantiate() as Node
	assert(not reference.get_node("Sprite2_5D").sprite_frames.has_animation("weapon_swing"))
	reference.free()
	var preview: Node3D = load("res://scenes/world/Tests/FinnWeaponPreview.tscn").instantiate()
	preview.animar = false
	root.size = Vector2i(1100,460)
	root.add_child(preview)
	var fighter: Battler = preview.fighters[0]
	var sprite := fighter.visual as AnimatedSprite3D
	assert(sprite.sprite_frames.has_animation("punch_down_site"))
	assert(sprite.sprite_frames.has_animation("walk_side"))
	fighter.preparar_arma(0.12)
	await create_timer(0.25).timeout
	assert(sprite.animation == &"weapon_prepare" and sprite.frame == 3 and not sprite.is_playing())
	fighter.descargar_arma(true)
	assert(sprite.animation == &"weapon_release" and sprite.frame == 0)
	await fighter.esperar_animacion()
	assert(sprite.frame == 3)
	fighter.quedarse_quieto()
	assert(sprite.animation == &"walk_side")
	for i in 3:
		var actor: AnimatedSprite3D = preview.fighters[i].visual
		actor.play("weapon_swing")
		actor.pause()
		actor.frame = 4
		var held: Node3D = preview.grips[i]
		held.actualizar()
		assert(held.global_transform.is_finite())
		var before := held.global_position - actor.global_position
		actor.flip_h = true
		held.actualizar()
		var after := held.global_position - actor.global_position
		assert(is_equal_approx(before.x,-after.x) and is_equal_approx(before.y,after.y))
		actor.flip_h = false
		held.actualizar()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://tests/finn_weapon_preview.png")
	preview.queue_free()
	await process_frame
	print("FINN_WEAPON_TEST_OK: eight native frames, prepare/hold/release, original clips retained, three grips and mirrored hands")
	quit()
