extends SceneTree
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var escena = load("res://scenes/world/Tests/CaveAmbientPreview.tscn").instantiate()
	root.add_child(escena)
	current_scene = escena
	await process_frame
	var ambiente = escena.get_node("CaveAmbientSprites")
	ambiente.set_process(false)
	assert(ambiente.elementos.size() == 34)
	var vistos := [false, false, false, false]
	var movidos := [false, false, false, false]
	for i in range(2400):
		var anteriores: Array[Vector3] = []
		for e in ambiente.elementos:
			anteriores.append(e.sprite.position)
		ambiente._process(0.05)
		for j in range(ambiente.elementos.size()):
			var e = ambiente.elementos[j]
			assert(e.sprite.position.is_finite())
			assert(e.sprite.position.y >= 0.0)
			assert(e.sprite.modulate.a >= 0.0 and e.sprite.modulate.a <= 1.0)
			if e.sprite.modulate.a > 0.05:
				vistos[e.tipo] = true
				if e.sprite.position.distance_to(anteriores[j]) > 0.00001:
					movidos[e.tipo] = true
	assert(not vistos.has(false) and not movidos.has(false))
	ambiente.set_process(true)
	paused = true
	var t: float = ambiente.tiempo
	await create_timer(0.1, true).timeout
	assert(ambiente.tiempo == t)
	paused = false
	await create_timer(0.1).timeout
	assert(ambiente.tiempo > t)
	print("CAVE_AMBIENT_OK: 34 sprites, cuatro tipos visibles en movimiento, pausa y 120 segundos de ciclos")
	quit()
