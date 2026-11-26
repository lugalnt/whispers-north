extends SceneTree
func _initialize() -> void: ejecutar.call_deferred()
func ejecutar() -> void:
	root.size = Vector2i(1000, 650)
	var fondo := ColorRect.new()
	fondo.color = Color("283c43")
	fondo.size = Vector2(1000, 650)
	root.add_child(fondo)
	var acciones: Array[StringName] = [&"move_up", &"move_right", &"move_down", &"move_left", &"interact"]
	for fila in 5:
		var qte := ComandoAccion.new()
		root.add_child(qte)
		qte.set_process(false)
		qte._centro = Vector2(500, 110 + fila * 105)
		qte._impacto = 1.0
		qte._antes = 0.2
		if fila < 2:
			qte._activo = true
			qte._t = 0.45 if fila == 0 else 0.9
			qte._es_secuencia = fila == 1
			qte._secuencia_acciones = acciones
			qte._indice_secuencia = 1
		else:
			qte._resultado = fila - 2
			qte._texto_feedback = ["¡Bien!", "¡Fallo!", "¡Muy pronto!"][fila - 2]
			qte._t_feedback = qte.duracion_feedback
		qte.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("TEMP").path_join("wotn_qte_texturas.png"))
	quit()
