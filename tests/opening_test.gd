extends SceneTree
var seen: Array[String] = []
func _initialize() -> void: run.call_deferred()

func run() -> void:
	root.size = Vector2i(1152,720)
	var gs := root.get_node("GameState")
	gs.nueva_partida()
	var opening: Node3D = load("res://scenes/cinematics/Opening.tscn").instantiate()
	opening.iniciar_juego_al_terminar = false
	root.add_child(opening)
	current_scene = opening
	opening.set_process(false)
	assert(opening.sombras.size()==5)
	assert(opening.arboles.size()==56)
	assert(opening.arboles.any(func(tree): return tree.position.z>0))
	assert(opening.arboles.any(func(tree): return tree.position.z<0))
	assert(opening.finn.sprite_frames.has_animation("interact_up"))
	assert(opening.cuarto.find_children("*","Area3D",true,false).is_empty())
	assert(opening.entrada.name=="DreamCaveEntrance")
	assert(opening.dormido.texture.get_size()==Vector2(256,64))
	assert(opening.dormido.texture_filter==BaseMaterial3D.TEXTURE_FILTER_NEAREST)
	assert(opening.erland_pasos.size()==8)
	assert(opening.erland_pasos[0].region.size==Vector2(32,32))
	assert(opening.casa_finn.scene_file_path=="res://scenes/world/Entities/CasaFinn.tscn")
	assert(opening.DURACIONES[2]>=7.0)
	assert(opening.motor.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD)
	assert(opening.musica.bus=="Music" and opening.musica_sueno.bus=="Music")
	# Wheel rotation survives rendering; distance and suspension change between samples.
	opening._cambiar_plano(0)
	opening.tiempo=1.0
	opening._muestrear(0.2)
	var first_car: Vector3=opening.coche.position
	var first_wheel: float=opening.ruedas[0].rotation.z
	opening.tiempo=3.0
	opening._muestrear(0.6)
	assert(opening.coche.position.x>first_car.x)
	assert(opening.ruedas[0].rotation.z<first_wheel)
	assert(opening.ruedas[0].billboard==BaseMaterial3D.BILLBOARD_DISABLED)
	# All four physical crates remain accounted for through pickup, carry and lowering.
	opening._cambiar_plano(3)
	for step in 101:
		var sample := step/100.0
		opening.tiempo=sample*opening.DURACIONES[3]
		opening._muestrear(sample)
		for actor: Node3D in [opening.finn,opening.erland]:
			assert(not Rect2(-8.1,4.2,7.3,2.1).has_point(Vector2(actor.position.x,actor.position.z)),"Route crossed the car")
		var count := 0
		for box: Node3D in opening.equipaje+opening.entregadas+[opening.carga_finn,opening.carga_erland]:
			if box.visible: count+=1
		assert(count==4,"A moving box vanished or duplicated")
		for i in [2,3]:
			assert(not opening.equipaje[i].visible or opening.equipaje[i-2].visible,"Upper roof crate has no support")
			assert(not opening.entregadas[i].visible or opening.entregadas[i-2].visible,"Upper delivered crate has no support")
	var delivery_end: Vector3=opening.finn.position
	var father_delivery_end: Vector3=opening.erland.position
	opening._cambiar_plano(4)
	assert(opening.finn.position.is_equal_approx(delivery_end))
	assert(opening.erland.position.is_equal_approx(father_delivery_end))
	opening._cambiar_plano(2)
	opening._muestrear(1)
	var exit_end: Vector3=opening.finn.position
	var father_exit_end: Vector3=opening.erland.position
	opening._cambiar_plano(3)
	assert(opening.finn.position.is_equal_approx(exit_end))
	assert(opening.erland.position.is_equal_approx(father_exit_end))
	opening._cambiar_plano(7)
	opening._muestrear(0)
	var black_start: Vector3 = opening.finn.position
	opening._muestrear(1)
	assert(opening.finn.position.x>black_start.x)
	assert(opening.finn.animation==&"walk_side" and not opening.finn.flip_h)
	opening._cambiar_plano(8)
	assert(opening.finn.position.x==192)
	opening._muestrear(1)
	assert(not opening.entrada.visible,"Cave must appear AFTER the forest")
	opening._cambiar_plano(10)
	var cave_frames := {}
	for step in 41:
		opening._muestrear(step/40.0)
		cave_frames[opening.finn.frame]=true
		assert(is_equal_approx(opening.finn.position.y,0.96))
		assert(opening.sombra_finn.visible)
	assert(cave_frames.size()==4,"Cave approach must visibly walk through all four poses")
	# Deterministic samples exercise the transformations and render key story beats.
	for index in [0,1,2,3,4,6,7,8,9,10,11,12,14]:
		opening._cambiar_plano(index)
		var sample := 0.75 if index==3 else 0.55
		opening.tiempo = opening.DURACIONES[index]*sample
		opening._muestrear(sample)
		await process_frame
		await RenderingServer.frame_post_draw
		if "--capture" in OS.get_cmdline_user_args():
			root.get_texture().get_image().save_png("res://tests/opening_%s.png"%opening.plano)
		if index==7:
			assert(opening.camara.projection==Camera3D.PROJECTION_ORTHOGONAL)
			for tree in opening.arboles: assert(not tree.visible)
			assert(not opening.entrada.visible)
		if index==8:
			assert(opening.arboles[0].visible)
			assert(not opening.arboles[13].visible)
		if index==9:
			assert(opening.entrada.visible)
			assert(opening.destellos.all(func(spark): return spark.visible))
		if index==3:
			assert(opening.carga_finn.visible and opening.carga_erland.visible)
			assert(opening.entregadas[0].visible)
	# Skip is safe in every shot, consumes mapped input, silences audio, no progression in preview.
	for i in opening.PLANOS.size():
		opening.activa = true
		opening._cambiar_plano(i)
		var event := InputEventAction.new()
		event.action = &"ui_cancel"
		event.pressed = true
		opening._input(event)
		assert(not opening.activa)
		assert(not opening.motor.playing and not opening.atmosfera.playing)
		assert(not opening.musica.playing and not opening.musica_sueno.playing)
	assert(not gs.tiene_progreso(opening.FLAG))
	# Run the actual timed state machine through every shot, then hand control to the house.
	opening.activa = true
	opening.iniciar_juego_al_terminar = true
	opening.velocidad = 25
	opening.plano_cambiado.connect(func(p: String): seen.append(p))
	opening._cambiar_plano(0)
	opening.set_process(true)
	var deadline := Time.get_ticks_msec()+15000
	while is_instance_valid(opening) and Time.get_ticks_msec()<deadline:
		await create_timer(0.05).timeout
	assert(not is_instance_valid(opening),"Opening did not finish")
	assert(seen.size()==16)
	await create_timer(0.8).timeout
	assert(current_scene.scene_file_path==gs.ESCENA_CASA)
	var player: CharacterBody3D = current_scene.get_active_player()
	assert(player.visible and player.is_physics_processing() and not player.is_interacting)
	assert(player.global_position.distance_to(current_scene.get_node("Cuarto/Llegada_Cama").global_position)<0.25)
	assert(gs.tiene_progreso(&"cinematica.introduccion"))
	assert(not gs.tiene_progreso(gs.PROGRESO_TUTORIAL_DIARIO))
	assert(not gs.hay_transicion_pendiente())
	# A fresh game clears the flag; skipping the real scene also reaches playable house.
	change_scene_to_file("res://scenes/ui/MainMenu.tscn")
	await process_frame
	await process_frame
	current_scene._ir_a_juego()
	await process_frame
	await process_frame
	assert(current_scene.scene_file_path=="res://scenes/cinematics/Opening.tscn")
	assert(not gs.tiene_progreso(&"cinematica.introduccion"))
	current_scene.finalizar(true)
	await process_frame
	await process_frame
	await create_timer(0.8).timeout
	assert(current_scene.scene_file_path==gs.ESCENA_CASA)
	assert(not current_scene.get_active_player().is_interacting)
	print("OPENING TEST PASSED: 16 timed shots, all skips, wheels, 101 cargo samples, rightward walk, two-sided forest, cave sparkles, music and playable house")
	quit()
