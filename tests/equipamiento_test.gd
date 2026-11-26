extends SceneTree
var fallos := 0
func _initialize() -> void:
	ejecutar.call_deferred()
func comprobar(ok: bool, texto: String) -> void:
	if not ok: fallos += 1
	print("PASS " if ok else "FAIL ", texto)
func ejecutar() -> void:
	var gs = root.get_node("GameState")
	gs.nueva_partida()
	var base: BattlerStats = gs.stats.duplicate()
	var espada: InventoryItem = load("res://data/items/espada_corta.tres")
	var hacha: InventoryItem = load("res://data/items/hacha_lenador.tres")
	var armadura := InventoryItem.new()
	armadura.id = "armadura_prueba"
	armadura.ranura = InventoryItem.Ranura.ARMADURA
	armadura.bonus_defensa = 2
	comprobar(not gs.equipar(espada.id), "No se equipa un objeto no poseído")
	for item in [espada, hacha, armadura]: gs.agregar_item(item)
	comprobar(gs.equipar(espada.id) and gs.stats.ataque == base.ataque + 2, "Espada aplica bono")
	for i in 5: gs.equipar(espada.id)
	comprobar(gs.stats.ataque == base.ataque + 2 and gs.inventario.obtener_cantidad(espada.id) == 1, "Reequipar no acumula ni consume")
	comprobar(gs.comparar_equipo(hacha) == Vector3i(1, 0, -1), "Comparación muestra diferencia entre armas")
	gs.equipar(hacha.id)
	comprobar(gs.stats.ataque == base.ataque + 3 and gs.stats.velocidad == base.velocidad - 1, "Cambio sustituye bono anterior")
	gs.equipar(armadura.id)
	comprobar(gs.stats.defensa == base.defensa + 2 and gs.esta_equipado(hacha.id), "Arma y armadura tienen ranuras independientes")
	gs.aumentar_ataque(1)
	gs.desequipar(InventoryItem.Ranura.ARMA)
	comprobar(gs.stats.ataque == base.ataque + 1, "Desequipar conserva mejora permanente")
	gs.agregar_exp(50)
	gs.desequipar(InventoryItem.Ranura.ARMADURA)
	comprobar(gs.stats.defensa == base.defensa + 1 and gs.stats.ataque == base.ataque + 2, "Subir nivel equipado no duplica bonos")
	gs.equipar(espada.id)
	gs.inventario.quitar(espada.id)
	comprobar(not gs.esta_equipado(espada.id) and gs.stats.ataque == base.ataque + 2, "Retirar última unidad limpia ranura y bonos")
	comprobar(not gs.equipar("queso_nordico"), "Consumibles no se equipan")
	gs.equipar(hacha.id)
	var arena: CombatArena = load("res://scenes/combat/CombatArena.tscn").instantiate()
	arena.auto_iniciar_si_esta_vacio = false
	root.add_child(arena)
	arena.inicializar([arena.escena_battler_jugador_defecto], [arena.escena_battler_enemigo_defecto])
	comprobar(arena.aliados[0].stats.ataque == gs.stats.ataque and arena.aliados[0].stats.velocidad == gs.stats.velocidad, "Combate recibe atributos efectivos")
	arena.queue_free()
	await process_frame
	var menu: PauseMenu = load("res://scenes/ui/PauseMenu.tscn").instantiate()
	root.add_child(menu)
	menu.abrir_menu()
	menu.cambiar_pestana(PauseMenu.Pestana.EQUIPO)
	var tarjeta: Dictionary = menu.vista_equipo.tarjetas[0]
	comprobar(hacha.nombre in tarjeta.nombre.text, "UI identifica el arma en uso")
	tarjeta.elegir.select(0)
	tarjeta.elegir.item_selected.emit(0)
	comprobar(gs.esta_equipado(hacha.id), "Revisar sin equipar conserva el arma")
	tarjeta.confirmar.pressed.emit()
	comprobar(not gs.esta_equipado(hacha.id), "Confirmar desequipa el arma")
	if "--capture" in OS.get_cmdline_user_args():
		for i in 12: await process_frame
		menu._ajustar_panel()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("TEMP").path_join("wotn_equipo.png"))
	menu.cerrar_menu()
	menu.queue_free()
	gs.nueva_partida()
	comprobar(gs.obtener_equipo(1) == null and gs.obtener_equipo(2) == null and gs.stats.ataque == base.ataque, "Nueva partida reinicia equipo y bonos")
	await process_frame
	print("FALLOS: ", fallos)
	quit(1 if fallos else 0)
