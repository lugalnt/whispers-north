extends SceneTree
const Q = preload("res://scripts/world/encargo_troncos.gd")
var fallos := 0
func _initialize() -> void: run.call_deferred()
func check(ok: bool, msg: String) -> void:
	if not ok: fallos += 1
	print("PASS " if ok else "FAIL ",msg)
func run() -> void:
	var gs = root.get_node("GameState")
	gs.nueva_partida()
	var casa = load("res://scenes/world/World_House.tscn").instantiate()
	root.add_child(casa)
	current_scene = casa
	await process_frame
	check(casa.padre.lineas_rapidas[0].contains("troncos"),"Erland presenta el encargo")
	casa.padre._recurso_generado_cache = DialogueResource.new()
	casa._terminar_charla()
	check(gs.tiene_progreso(Q.RECIBIDO),"Conversación activa encargo")
	current_scene = null
	casa.queue_free()
	await process_frame
	var mundo = load("res://scenes/world/World.tscn").instantiate()
	root.add_child(mundo)
	current_scene = mundo
	await create_timer(0.3).timeout
	var q = mundo.get_node("EncargoTroncos")
	var encuentro = q.guardian.get_node("EncuentroCombate")
	var b = encuentro.enemigos[0].instantiate()
	check(encuentro.enemigos.size() == 1 and b.stats.max_hp == 10 and b.stats.ataque == 3,"Guardián solitario de iniciación")
	b.free()
	check(not q.guardian.combate_habilitado, "El jarrón espera junto a los troncos")
	q.charla._recurso_generado_cache = DialogueResource.new()
	q._recoger()
	check(gs.tiene_progreso(Q.DESPIERTO) and q.guardian.combate_habilitado, "Tocar la leña despierta al guardián")
	check(not gs.tiene_progreso(Q.RECOGIDO),"No recoge antes de vencer")
	encuentro.huida.emit()
	encuentro.derrota.emit()
	encuentro.combate_cancelado.emit("prueba")
	check(not gs.tiene_progreso(Q.GUARDIAN),"Huida derrota y cancelación no conceden victoria")
	encuentro.victoria.emit()
	check(gs.tiene_progreso(Q.GUARDIAN),"Victoria habilita recogida")
	q.charla._recurso_generado_cache = DialogueResource.new()
	q._recoger()
	check(gs.tiene_progreso(Q.RECOGIDO) and not q.get_node("Troncos").visible,"Una interacción recoge todo el montón")
	if DisplayServer.get_name() != "headless":
		q.get_node("Troncos").show()
		var cam := Camera3D.new()
		mundo.add_child(cam)
		cam.position = Vector3(-9,7,-4)
		cam.look_at(Vector3(2,0.5,-9))
		cam.make_current()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://troncos_preview.png")
	current_scene = null
	mundo.queue_free()
	await process_frame
	casa = load("res://scenes/world/World_House.tscn").instantiate()
	root.add_child(casa)
	current_scene = casa
	await process_frame
	check(casa.padre.lineas_rapidas[0].begins_with("Finn: ¡Papá!"),"Erland reconoce recogida tras cambiar mapa")
	casa.padre._recurso_generado_cache = DialogueResource.new()
	casa._terminar_charla()
	check(gs.tiene_progreso(Q.ENTREGADO),"Entrega completa el encargo")
	casa.padre._recurso_generado_cache = DialogueResource.new()
	casa._terminar_charla()
	check(casa.padre.lineas_rapidas[0].contains("Gracias"),"Repetir conversación no reinicia encargo")
	gs.nueva_partida()
	check(not gs.tiene_progreso(Q.RECIBIDO) and not gs.tiene_progreso(Q.GUARDIAN) and not gs.tiene_progreso(Q.RECOGIDO) and not gs.tiene_progreso(Q.ENTREGADO),"Nueva partida reinicia los cuatro estados")
	current_scene = null
	casa.queue_free()
	await process_frame
	print("TRONCOS FALLOS: ",fallos)
	quit(1 if fallos else 0)
