extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var frames: SpriteFrames = load("res://assets/sprites/player/defense_v1/frames.tres")
	var texture: Texture2D = load("res://assets/sprites/player/defense_v1/finn_defense.png")
	assert(texture.get_size() == Vector2(256,64))
	var atlas := texture.get_image()
	for row in 2:
		var clip := "block" if row == 0 else "jump"
		assert(frames.get_frame_count(clip)==8 and not frames.get_animation_loop(clip))
		var duration := 0.0
		for i in 8:
			var tex: AtlasTexture = frames.get_frame_texture(clip,i)
			assert(tex.region == Rect2(i*32,row*32,32,32))
			var bounds := atlas.get_region(Rect2i(tex.region)).get_used_rect()
			assert(bounds.end.y == 32 and bounds.position.x > 0 and bounds.end.x < 32)
			duration += frames.get_frame_duration(clip,i)/frames.get_animation_speed(clip)
		assert(is_equal_approx(duration,0.52 if row==0 else 0.62))
	for y in 64:
		for x in 256: assert(atlas.get_pixel(x,y).a in [0.0,1.0])
	var preview: Node3D = load("res://scenes/world/Tests/FinnDefensePreview.tscn").instantiate()
	preview.animar = false
	root.size = Vector2i(900,560)
	root.add_child(preview)
	var guard: Battler = preview.fighters[0]
	var jumper: Battler = preview.fighters[1]
	for clip in ["walk_side","punch_down_site","weapon_swing","block","jump"]:
		assert(guard.visual.sprite_frames.has_animation(clip))
	await RenderingServer.frame_post_draw
	await process_frame
	guard.animar_bloqueo(false)
	jumper.animar_esquive()
	await create_timer(0.24).timeout
	assert(guard.visual.animation == &"block")
	assert(is_equal_approx(guard.visual.position.y,guard._pos_visual.y))
	assert(jumper.visual.animation == &"jump" and jumper.visual.frame in [3,4])
	assert(jumper.visual.position.y > jumper._pos_visual.y + 1.0)
	assert(jumper.visual.scale.is_equal_approx(jumper.escala_base()))
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://tests/finn_defense_preview.png")
	await create_timer(0.48).timeout
	assert(guard.visual.animation == &"walk_side" and jumper.visual.animation == &"walk_side")
	assert(jumper.visual.position.is_equal_approx(jumper._pos_visual))
	# Interrupt a jump with a weapon preparation; stale timers must not restore idle.
	jumper.animar_esquive()
	await create_timer(0.16).timeout
	jumper.preparar_arma(1.0)
	assert(jumper.visual.position.is_equal_approx(jumper._pos_visual))
	await create_timer(0.55).timeout
	assert(jumper.visual.animation == &"weapon_prepare")
	jumper.quedarse_quieto()
	guard.animar_bloqueo()
	assert(guard.visual.frame == 2)
	await create_timer(0.47).timeout
	assert(guard.visual.animation == &"walk_side")
	# Verify centralized damage integration for both ordinary and perfect guards.
	var arena: CombatArena = load("res://scenes/combat/CombatArena.tscn").instantiate()
	arena.auto_iniciar_si_esta_vacio = false
	root.add_child(arena)
	arena.inicializar([load("res://scenes/combat/battlers/PlayerBattler.tscn")],[load("res://scenes/combat/battlers/JarritoBattler.tscn")])
	var hero: Battler = arena.aliados[0]
	var enemy: Battler = arena.enemigos[0]
	enemy.stats.probabilidad_critico = 0.0
	var hp := hero.hp
	arena.aplicar_impacto(enemy,hero,10,0,false,true,false)
	assert(hero.hp == hp-4 and hero.visual.animation == &"block" and hero.visual.frame == 2)
	await create_timer(0.48).timeout
	hp = hero.hp
	arena.aplicar_impacto(enemy,hero,10,0,false,true,true)
	assert(hero.hp == hp and hero.visual.animation == &"block")
	await create_timer(0.48).timeout
	arena.aplicar_impacto(enemy,hero,1)
	assert(hero.visual.animation != &"block")
	var original: Node = load("res://scenes/player/player_32.tscn").instantiate()
	assert(not original.get_node("Sprite2_5D").sprite_frames.has_animation("block"))
	original.free()
	arena.queue_free()
	preview.queue_free()
	await process_frame
	print("FINN_DEFENSE_TEST_OK: 16 frames, timings, ground/air poses, landing, interruption, block/perfect damage and unchanged field sprite")
	quit()
