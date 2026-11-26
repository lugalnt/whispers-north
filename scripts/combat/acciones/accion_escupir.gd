extends "res://scripts/combat/acciones/accion_embestida_jarrito.gd"

func ejecutar(origen: Battler, objetivos: Array[Battler], arena: Node) -> void:
	if objetivos.is_empty() or not origen.esta_vivo(): return
	var victima := objetivos[0]
	origen.mirar_hacia(victima.global_position.x)
	origen.reproducir(origen.anim_ataque)
	var ascua := MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = 0.14
	esfera.height = 0.28
	ascua.mesh = esfera
	var fuego := StandardMaterial3D.new()
	fuego.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fuego.albedo_color = Color(0.24, 0.51, 0.47)
	ascua.material_override = fuego
	arena.add_child(ascua)
	ascua.global_position = origen.global_position + Vector3.UP * origen.altura * 0.55
	ascua.hide()
	var vuelo := ascua.create_tween()
	vuelo.tween_interval(0.51)
	vuelo.tween_callback(ascua.show)
	vuelo.tween_property(ascua, "global_position", victima.global_position + Vector3.UP * victima.altura * 0.5, 0.55)
	await resolver_bloqueo(origen, victima, arena, 1.06)
	ascua.queue_free()
	origen.quedarse_quieto()
