extends BattlerAction
func _init() -> void:
	nombre = "Analizar"
	descripcion = "Visión mágica: revela resistencia al stun y consejos del enemigo. El siguiente golpe de Finn contra esa criatura gana 30 puntos porcentuales de crítico. Consume un turno."
	objetivo = Objetivo.ENEMIGO
func ejecutar(_origen: Battler, objetivos: Array[Battler], arena: Node) -> void:
	if objetivos.is_empty() or not objetivos[0].esta_vivo(): return
	var b: Battler = objetivos[0]
	var gs = arena.get_node("/root/GameState")
	if not gs.tiene_progreso(&"habilidad.vision"): return
	if b.id_analisis == &"" or b.pista_analisis.is_empty():
		await arena.mostrar_mensaje("No percibes una debilidad especial en este enemigo.",2.0)
		return
	var pulso := preload("res://scripts/vfx/pulso_vision.gd").new()
	arena.add_child(pulso)
	pulso.activar()
	var informe: String = "%s · Stun: %d\n%s" % [b.nombre,b.umbral_aturdimiento,b.pista_analisis]
	gs.marcar_progreso(StringName("vision.enemigo."+str(b.id_analisis)))
	gs.marcar_progreso(StringName("informe.enemigo."+str(b.id_analisis)),informe)
	b.debilidad_analizada = true
	informe += "\nTu próximo golpe contra esta criatura tiene +30 puntos de crítico."
	b.destello(Color(0.5,0.9,1))
	await arena.mostrar_mensaje(informe,4.0)
	pulso.queue_free()
