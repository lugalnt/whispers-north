extends SceneTree
var fallos := 0
func _initialize() -> void: run.call_deferred()
func comprobar(ok: bool, msg: String) -> void:
	if not ok: fallos += 1
	print("PASS " if ok else "FAIL ",msg)
func run() -> void:
	comprobar(AudioServer.get_bus_index("Ambiente") >= 0,"Canal ambiental disponible")
	for zona in ["World_House","World","World_Town","World_Cave","World_ForestRuins"]:
		var mundo = load("res://scenes/world/"+zona+".tscn").instantiate()
		root.add_child(mundo)
		current_scene = mundo
		await create_timer(0.2).timeout
		var capas = get_nodes_in_group("ambiente_sonoro")
		comprobar(not capas.is_empty(),zona+" tiene ambiente")
		for c in capas:
			comprobar(c.canales.size() == 2 and c.duracion > 0,c.name+" audio válido")
			c._reservar(null)
			comprobar(c.bloqueado and (not c.canales[0].playing or c.canales[0].stream_paused),c.name+" pausa en combate")
			c._liberar(false,"")
			comprobar(not c.canales[0].stream_paused,c.name+" restaura al salir")
			c.set_process(false)
			if c.intervalo.y <= 0:
				c.edad = c.duracion-c.fundido-0.01
				var anterior: int = c.actual
				c._process(0.02)
				comprobar(c.actual != anterior and c.canales[c.actual].playing,c.name+" cruza el bucle")
			else:
				c.espera = 0
				c._process(0.02)
				comprobar(c.canales[0].playing and c.espera > c.duracion,c.name+" evento espaciado")
			if c.radio_local > 0:
				c.jugador = mundo.get_active_player()
				c.jugador.global_position = c.global_position+Vector3(100,0,0)
				c.edad = c.fundido
				c._process(0.01)
				comprobar(c.canales[c.actual].volume_db < -60,c.name+" se atenúa a distancia")
		current_scene = null
		mundo.queue_free()
		await process_frame
		await process_frame
		comprobar(get_nodes_in_group("ambiente_sonoro").is_empty(),zona+" limpia sonidos al salir")
	print("AMBIENTE FALLOS: ",fallos)
	quit(1 if fallos else 0)
