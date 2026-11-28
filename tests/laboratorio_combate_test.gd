extends SceneTree
var fallos := 0
func _initialize() -> void: ejecutar.call_deferred()
func comprobar(ok: bool, texto: String) -> void:
	if not ok: fallos += 1
	print("PASS " if ok else "FAIL ", texto)
func ejecutar() -> void:
	var gs = root.get_node("GameState")
	gs.nueva_partida()
	var original: Dictionary = gs.inventario.items.duplicate(true)
	var lab = load("res://scenes/combat/tests/LaboratorioCombate.tscn").instantiate()
	root.add_child(lab)
	current_scene = lab
	await process_frame
	comprobar(gs.inventario.obtener_cantidad("espada_corta") == 1 and gs.inventario.obtener_cantidad("mandoble_ruinas") == 1, "Carga todas las armas del catálogo")
	gs.equipar("espada_corta")
	var gestor = root.get_node("CoordinadorEncuentros")
	for tipo in ["Individual", "Grupo", "Coloso"]:
		await create_timer(3.2).timeout
		if tipo == "Coloso":
			for boton in lab._panel.find_children("*", "Button", true, false):
				if boton.text == "Jefe · Coloso de las Ruinas":
					boton.pressed.emit()
					break
		else:
			lab.iniciar_prueba(tipo == "Grupo")
		for i in 200:
			await create_timer(0.02).timeout
			if gestor.ocupado() and is_instance_valid(gestor.activa.arena) and gestor.activa.fase == 1: break
		var activo: bool = gestor.ocupado() and is_instance_valid(gestor.activa.arena)
		comprobar(activo, "Inicia encuentro real")
		if activo:
			comprobar(gestor.activa.arena.enemigos.size() == (3 if tipo == "Grupo" else 1), "Formación correcta: " + tipo)
			if tipo == "Coloso":
				comprobar(gestor.activa.arena.enemigos[0].nombre == "Coloso de las Ruinas" and not lab._encuentro.permitir_huida, "Jefe real y huida bloqueada")
			var pista := "ancient_gust.ogg" if tipo == "Coloso" else "frosylva.ogg"
			var musica: AudioStreamPlayer = gestor.activa.arena.reproductor_musica
			comprobar(musica.playing and musica.stream.resource_path.get_file() == pista and musica.stream.loop, "Música en bucle: " + tipo)
			comprobar(gestor.activa.arena.aliados[0].stats.ataque == gs.stats.ataque, "Equipo aplicado en la arena")
			lab._encuentro.cancelar_combate("test")
			await create_timer(0.1).timeout
		comprobar(not lab._ocupado and lab._panel.visible, "Regresa al selector sin bloquearse")
	if "--capture" in OS.get_cmdline_user_args():
		for i in 10: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("TEMP").path_join("wotn_laboratorio.png"))
	lab.queue_free()
	await process_frame
	comprobar(gs.inventario.obtener_cantidad("espada_corta") == 0 and gs.inventario.items.size() == original.size() and gs.obtener_equipo(1) == null, "Salir restaura inventario y equipo originales")
	print("FALLOS: ", fallos)
	quit(1 if fallos else 0)

