extends RefCounted

# Dos copias alternas: un fallo al escribir conserva el último guardado completo.
const RUTAS := ["user://finn_1.save", "user://finn_2.save"]
const ESTADISTICAS := ["max_hp", "ataque", "defensa", "velocidad", "probabilidad_critico", "multiplicador_critico"]

static func _leer(ruta: String, gs: Node) -> Dictionary:
	if not FileAccess.file_exists(ruta):
		return {}
	var archivo := FileAccess.open(ruta, FileAccess.READ)
	if not archivo or archivo.get_length() > 4 * 1024 * 1024:
		return {}
	var datos = archivo.get_var(false)
	if not datos is Dictionary or datos.get("version") != 1:
		return {}
	for clave in ["turno", "nivel", "exp", "umbral", "hp"]:
		if not datos.get(clave) is int or datos[clave] < 0:
			return {}
	if datos.nivel < 1 or datos.exp >= datos.umbral or datos.turno < 1:
		return {}
	for clave in ["zona", "camara", "retorno", "marcador_retorno", "camara_retorno"]:
		if not datos.get(clave) is String:
			return {}
	if not gs.es_zona_de_aventura(datos.zona) or not gs.es_zona_de_aventura(datos.retorno):
		return {}
	if not datos.get("posicion") is Vector3 or not datos.posicion.is_finite():
		return {}
	if not datos.get("rata") is bool or not datos.get("variante32") is bool:
		return {}
	for clave in ["base", "equipo", "inventario", "progreso"]:
		if not datos.get(clave) is Dictionary:
			return {}
	for clave in ESTADISTICAS:
		if typeof(datos.base.get(clave)) not in [TYPE_INT, TYPE_FLOAT]:
			return {}
	if datos.base.max_hp < 1 or datos.hp > datos.base.max_hp or not datos.get("acciones") is Array:
		return {}
	for accion in datos.acciones:
		if not accion is String: return {}
	for id in datos.inventario:
		if not id is String or not datos.inventario[id] is int or datos.inventario[id] < 1:
			return {}
	for ranura in gs.equipo:
		if not datos.equipo.get(ranura) is String: return {}
	return datos

static func ultima(gs: Node) -> Dictionary:
	var a := _leer(RUTAS[0], gs)
	var b := _leer(RUTAS[1], gs)
	return a if a.get("turno", 0) >= b.get("turno", 0) else b

static func guardar(gs: Node, mundo: Node) -> Error:
	if not mundo or not gs.es_zona_de_aventura(mundo.scene_file_path) or not mundo.has_method("get_active_player"):
		return ERR_UNAVAILABLE
	var finn: CharacterBody3D = mundo.get_active_player()
	var cam: Camera3D = mundo.get_viewport().get_camera_3d()
	if not finn or not cam or finn.is_interacting or gs.hay_transicion_pendiente() or gs.get_node("/root/CoordinadorEncuentros").ocupado():
		return ERR_BUSY
	var inventario := {}
	for id in gs.inventario.items:
		inventario[id] = gs.inventario.obtener_cantidad(id)
	var base := {}
	for campo in ESTADISTICAS:
		base[campo] = gs.stats_base.get(campo)
	var turno := int(ultima(gs).get("turno", 0)) + 1
	var ruta: String = RUTAS[(turno - 1) % 2]
	var datos := {
		"version": 1, "turno": turno, "zona": mundo.scene_file_path, "posicion": finn.global_position,
		"camara": str(cam.name), "variante32": finn.name == &"Player32",
		"rata": finn.get_children().any(func(n): return n.is_in_group("rat") or n.name.begins_with("Rat")),
		"nivel": gs.nivel, "exp": gs.exp_actual, "umbral": gs.exp_para_siguiente_nivel,
		"hp": gs.hp_actual, "base": base, "inventario": inventario, "equipo": gs.equipo,
		"acciones": gs.acciones_desbloqueadas, "progreso": gs.progreso,
		"retorno": gs.ruta_retorno_escena, "marcador_retorno": gs.ruta_retorno_marcador, "camara_retorno": gs.ruta_retorno_camara
	}
	var archivo := FileAccess.open(ruta + ".tmp", FileAccess.WRITE)
	if not archivo: return FileAccess.get_open_error()
	archivo.store_var(datos, false)
	archivo.flush()
	var error := archivo.get_error()
	archivo.close()
	if error != OK or _leer(ruta + ".tmp", gs).is_empty(): return ERR_FILE_CANT_WRITE
	return DirAccess.rename_absolute(ruta + ".tmp", ruta)

static func continuar(gs: Node) -> Error:
	var datos := ultima(gs)
	if datos.is_empty(): return ERR_FILE_CORRUPT
	var escena := load(datos.zona) as PackedScene
	if not escena: return ERR_CANT_OPEN
	var error := gs.get_tree().change_scene_to_packed(escena)
	if error != OK: return error
	gs.nueva_partida()
	gs.progreso = datos.progreso
	gs.nivel = datos.nivel
	gs.exp_actual = datos.exp
	gs.exp_para_siguiente_nivel = datos.umbral
	gs.inventario.items.clear()
	for id in datos.inventario:
		var item := ItemDatabase.obtener_item(id)
		if item: gs.inventario.agregar(item, datos.inventario[id])
	for campo in ESTADISTICAS:
		gs.stats_base.set(campo, datos.base[campo])
	for ranura in gs.equipo:
		var item: InventoryItem = gs.inventario.obtener_item(datos.equipo[ranura])
		gs.equipo[ranura] = item.id if item and item.ranura == ranura else ""
	gs.acciones_desbloqueadas.assign(datos.acciones)
	gs._recalcular_equipo()
	gs.actualizar_hp(datos.hp)
	gs.tiene_rata = datos.rata
	gs.usar_personaje_32 = datos.variante32
	gs.guardar_retorno_escena(datos.retorno, datos.marcador_retorno, datos.camara_retorno)
	gs.preparar_transicion(gs.SPAWN_GUARDADO, datos.posicion, datos.camara)
	gs.inventario.inventario_actualizado.emit()
	return OK
