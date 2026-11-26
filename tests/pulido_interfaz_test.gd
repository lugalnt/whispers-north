extends SceneTree
var fallos := 0
func _initialize() -> void: run.call_deferred()
func check(ok:bool,msg:String)->void:
	if not ok: fallos += 1
	print("PASS " if ok else "FAIL ",msg)
func captura(nombre:String)->void:
	await process_frame
	await process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://"+nombre+".png")
func run() -> void:
	var gs = root.get_node("GameState")
	gs.nueva_partida()
	for id in ["espada_corta","mandoble_ruinas","chaleco_cuero"]:
		gs.inventario.agregar(load("res://data/items/"+id+".tres"),1)
	var menu: PauseMenu = load("res://scenes/ui/PauseMenu.tscn").instantiate()
	root.add_child(menu)
	menu.abrir_menu()
	menu.cambiar_pestana(PauseMenu.Pestana.EQUIPO)
	await captura("equipo_nuevo")
	check(menu.contenedor_principal.size == Vector2(960,600),"Marco de equipo fijo")
	var interaccion := InputEventAction.new()
	interaccion.action = &"interact"
	interaccion.pressed = true
	var opcion: ItemList = menu.vista_equipo.tarjetas[0].elegir
	opcion.select(0)
	opcion.item_selected.emit(0)
	check(gs.obtener_equipo(InventoryItem.Ranura.ARMA) == null, "Revisar el arma conserva el equipo")
	menu.vista_equipo._input(interaccion)
	var equipada: InventoryItem = gs.obtener_equipo(InventoryItem.Ranura.ARMA)
	check(equipada != null, "Confirmar equipa el arma seleccionada")
	opcion.select(1)
	opcion.item_selected.emit(1)
	check(gs.obtener_equipo(InventoryItem.Ranura.ARMA) == equipada, "Revisar la segunda arma conserva la primera")
	opcion.select(0)
	opcion.item_selected.emit(0)
	menu.vista_equipo._input(interaccion)
	check(gs.obtener_equipo(InventoryItem.Ranura.ARMA) == null, "Confirmar sin equipar quita el arma")
	menu.cambiar_pestana(PauseMenu.Pestana.INVENTARIO)
	for boton in menu._botones_slots:
		boton.grab_focus()
		check(not gs.inventario.obtener_item(menu._item_seleccionado_id).es_equipable(), "Inventario común muestra objetos sin ranura")
	await captura("inventario_fijo")
	check(menu.contenedor_principal.size == Vector2(960,600),"Cambiar contenido conserva tamaño")
	menu.cambiar_pestana(PauseMenu.Pestana.STATS)
	await captura("stats_fijos")
	check(menu.contenedor_principal.size == Vector2(960,600),"Estadísticas conservan tamaño")
	menu.cerrar_menu()
	menu.queue_free()
	await process_frame
	var pueblo: Node = load("res://scenes/world/World_Town.tscn").instantiate()
	check(not pueblo.has_node("Jarrito") and not pueblo.has_node("Jarrito2") and not pueblo.has_node("Jarrito3"),"Retirado combate triple del pueblo")
	check(pueblo.get_node("AmbientacionViva").has_node("OesteAmbientacion2"),"Ambientación cubre tres sectores oeste")
	pueblo.free()
	var cueva = load("res://scenes/world/World_Cave.tscn").instantiate()
	root.add_child(cueva)
	current_scene = cueva
	await create_timer(0.2).timeout
	var cofre = cueva.get_node("BotinEquipo")
	var item = cofre.item_recompensa
	gs.inventario.quitar(item.id,gs.inventario.obtener_cantidad(item.id))
	gs.inventario.agregar(item,item.cantidad_maxima)
	cofre.esta_abierto = true
	cofre._entregar_recompensas_cofre()
	check(not cofre.esta_abierto and int(gs.obtener_progreso(cofre.CLAVE,1)) == 1,"Cofre lleno permite reintentar")
	gs.inventario.quitar(item.id,item.cantidad_maxima)
	await cofre.abrir(cueva.get_active_player())
	check(cofre.esta_abierto and gs.inventario.obtener_cantidad(item.id) == 1,"Abrir cofre entrega chaleco")
	cofre._entregar_recompensas_cofre()
	check(gs.inventario.obtener_cantidad(item.id) == 1,"Cofre no duplica recompensa")
	var nuevo = load("res://scenes/world/World_Cave.tscn").instantiate()
	root.add_child(nuevo)
	check(nuevo.get_node("BotinEquipo").esta_abierto,"Cofre conserva estado al recargar")
	nuevo.queue_free()
	var pulso = load("res://scripts/vfx/pulso_vision.gd").new()
	cueva.add_child(pulso)
	pulso.activar()
	await create_timer(0.15).timeout
	check(pulso.filtro.color.a > 0,"Visión activa filtro tenue")
	await create_timer(0.8).timeout
	check(is_zero_approx(pulso.filtro.color.a),"Filtro se retira sin quedar acumulado")
	current_scene = null
	cueva.queue_free()
	await process_frame
	print("PULIDO FALLOS: ",fallos)
	quit(1 if fallos else 0)
