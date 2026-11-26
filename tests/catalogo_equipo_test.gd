extends SceneTree
var fallos := 0
func _initialize() -> void: ejecutar.call_deferred()
func comprobar(ok: bool, texto: String) -> void:
	if not ok: fallos += 1
	print("PASS " if ok else "FAIL ", texto)
func ejecutar() -> void:
	var gs = root.get_node("GameState")
	gs.nueva_partida()
	ItemDatabase.inicializar()
	var espada: InventoryItem = ItemDatabase.obtener_item("espada_corta")
	var chaleco: InventoryItem = ItemDatabase.obtener_item("chaleco_cuero")
	comprobar(not ItemDatabase.tiene_item("arco_cazador"), "Arco retirado del catálogo")
	comprobar(chaleco != null and chaleco.icono != null and chaleco.ranura == InventoryItem.Ranura.ARMADURA, "Armadura registrada con icono")
	gs.agregar_item(espada)
	gs.agregar_item(chaleco)
	gs.equipar(espada.id)
	gs.equipar(chaleco.id)
	comprobar(gs.stats.ataque == gs.stats_base.ataque + 2 and gs.stats.defensa == gs.stats_base.defensa + 2, "Espada y chaleco combinan bonos")
	var mundo := Node3D.new()
	root.add_child(mundo)
	var pickup: ItemPickup3D = load("res://scenes/world/Entities/ItemPickup.tscn").instantiate()
	pickup.item = chaleco
	pickup.id_progreso = &"test.botin.chaleco"
	pickup.sfx_recoger = null
	pickup.mostrar_texto_flotante = false
	mundo.add_child(pickup)
	pickup.recoger()
	comprobar(not gs.progreso.has(pickup.id_progreso) and pickup.cantidad == 1, "Inventario lleno conserva botín sin reclamar")
	gs.inventario.quitar(chaleco.id)
	pickup.recoger()
	comprobar(gs.obtener_progreso(&"test.botin.chaleco", -1) == 0 and gs.inventario.obtener_cantidad(chaleco.id) == 1, "Recogida registra cantidad restante")
	var repetido: ItemPickup3D = load("res://scenes/world/Entities/ItemPickup.tscn").instantiate()
	repetido.item = chaleco
	repetido.id_progreso = &"test.botin.chaleco"
	mundo.add_child(repetido)
	comprobar(repetido.is_queued_for_deletion(), "Reinstanciar no duplica el botín")
	for ruta in ["World_Cave", "World_ForestRuins"]:
		var escena: Node = load("res://scenes/world/" + ruta + ".tscn").instantiate()
		comprobar(escena.get_node("BotinEquipo").item.es_equipable() if ruta == "World_Cave" else not escena.has_node("BotinEquipo"), "Botín correcto en " + ruta)
		escena.free()
	await create_timer(0.8).timeout
	mundo.queue_free()
	gs.nueva_partida()
	comprobar(not gs.progreso.has(&"test.botin.chaleco"), "Nueva partida restaura disponibilidad")
	await process_frame
	print("FALLOS: ", fallos)
	quit(1 if fallos else 0)
