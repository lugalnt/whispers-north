extends SceneTree
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var mundo := Node3D.new()
	root.add_child(mundo)
	var cam := Camera3D.new()
	mundo.add_child(cam)
	cam.make_current()
	var ambiente = load("res://scripts/world/ambient_sprites.gd").new()
	ambiente.hojas = 0
	ambiente.libelulas = 0
	ambiente.aves = 2
	mundo.add_child(ambiente)
	ambiente.set_process(false)
	var casos := 0
	for giro in [0.0, PI]:
		cam.rotation.y = giro
		for direccion in [-1.0, 1.0]:
			for e in ambiente.elementos:
				e.direccion = direccion
				e.fase = 0.1
			ambiente.tiempo = 1.0
			ambiente._actualizar()
			var antes: Vector3 = ambiente.elementos[0].sprite.global_position
			ambiente.tiempo += 0.1
			ambiente._actualizar()
			var ave: Sprite3D = ambiente.elementos[0].sprite
			var desplazamiento := (ave.global_position - antes).dot(cam.global_basis.x)
			assert(ave.flip_h == (desplazamiento < 0.0), "Ave debe mirar hacia donde avanza en pantalla")
			casos += 1
	print("AVES: ",casos," orientaciones correctas")
	mundo.queue_free()
	await process_frame
	quit()
