extends SceneTree
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var escena = load("res://scenes/world/Tests/AmbientPreview.tscn").instantiate()
	root.add_child(escena)
	current_scene = escena
	await process_frame
	var ambiente = escena.get_node("AmbientSprites")
	assert(ambiente.elementos.size() == 17)
	var iniciales: Array[Vector3] = []
	for e in ambiente.elementos:
		iniciales.append(e.sprite.position)
	var luz = escena.get_node("Brazier/Resplandor")
	var energia: float = luz.light_energy
	await create_timer(0.3).timeout
	for i in range(ambiente.elementos.size()):
		assert(ambiente.elementos[i].sprite.position.distance_to(iniciales[i]) > 0.001)
	assert(absf(luz.light_energy - energia) > 0.001)
	paused = true
	var t: float = ambiente.tiempo
	await create_timer(0.1, true).timeout
	assert(ambiente.tiempo == t)
	paused = false
	for i in range(2000):
		ambiente._process(0.05)
		for e in ambiente.elementos:
			assert(e.sprite.position.is_finite())
			assert(e.sprite.position.y >= 0.0)
			assert(e.sprite.modulate.a >= 0.0 and e.sprite.modulate.a <= 1.0)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tests/ambient_preview.png")
	print("AMBIENT_OK: 17 sprites, movimiento, parpadeo, pausa y 100 s de ciclos")
	quit()
