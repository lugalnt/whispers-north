extends SceneTree
var fallos := 0
func _initialize() -> void: run.call_deferred()
func check(ok:bool,msg:String)->void:
	if not ok: fallos += 1
	print("PASS " if ok else "FAIL ",msg)
func run() -> void:
	var d = root.get_node("DirectorAudio")
	var coord = root.get_node("CoordinadorEncuentros")
	check(AudioServer.get_bus_index("Music") >= 0 and AudioServer.get_bus_index("MusicWorld") >= 0 and AudioServer.get_bus_index("MusicCombat") >= 0,"Canales musicales disponibles")
	var stream: AudioStream = load("res://assets/audio/music/peritune/glistening_ripples.ogg")
	var p := AudioStreamPlayer.new()
	p.stream = stream
	root.add_child(p)
	p.play()
	d.registrar_musica_mundo(p)
	await create_timer(0.15).timeout
	var posicion := p.get_playback_position()
	coord.encuentro_reservado.emit(root)
	check(d.en_combate and p.stream_paused,"Reserva pausa música de exploración")
	await create_timer(0.15).timeout
	check(absf(p.get_playback_position()-posicion)<0.1,"Pausa conserva posición musical")
	coord.encuentro_liberado.emit(false,"")
	check(not p.stream_paused and not d.en_combate,"Victoria/huida/derrota restauran música al liberar encuentro")
	p.stream_paused = true
	coord.encuentro_reservado.emit(root)
	coord.encuentro_liberado.emit(true,"cancelado")
	check(p.stream_paused,"Cancelación respeta pausa previa del reproductor")
	p.stream_paused = false
	coord.encuentro_reservado.emit(root)
	p.queue_free()
	await process_frame
	coord.encuentro_liberado.emit(true,"cambio de escena")
	check(d.pausados.is_empty(),"Salir de mapa limpia referencias sin revivir música eliminada")
	check(d.permitir("alerta_prueba",0.4) and not d.permitir("alerta_prueba",0.4),"Alertas simultáneas del trío se agrupan")
	var a: AudioStreamPlayer = d.reproducir(stream,0,0,"duplicado",0.4)
	check(a != null and d.reproducir(stream,0,0,"duplicado",0.4) == null,"Intervalo evita duplicados del mismo efecto")
	d.max_efectos = 2
	var b: AudioStreamPlayer = d.reproducir(stream,0,0,"adorno",0)
	check(b != null and d.reproducir(stream,0,0,"otro",0) == null,"Límite rechaza adornos adicionales")
	var importante: AudioStreamPlayer = d.reproducir(stream,3,0,"bloqueo",0)
	check(importante != null and (a.is_queued_for_deletion() or b.is_queued_for_deletion()),"QTE prioritario sustituye adorno al saturar")
	for e in d.efectos:
		if is_instance_valid(e.player): e.player.queue_free()
	d.efectos.clear()
	d.max_efectos = 12
	await process_frame
	for zona in ["World_House","World","World_Town","World_Cave","World_ForestRuins"]:
		var mapa: Node = load("res://scenes/world/"+zona+".tscn").instantiate()
		var musica = mapa.get_node_or_null("MusicaZona")
		if zona == "World_Cave":
			check(musica != null and musica.stream.resource_path == "res://assets/audio/music/peritune/rainwalk.ogg" and mapa.get_node("ResonanciaAltar").sonido != null, "Rainwalk acompaña el ambiente del altar")
		else:
			check(musica != null and musica.stream != null and musica.bus == &"MusicWorld", "Perfil editable de música: "+zona)
		mapa.free()
	var nuevo := AudioStreamPlayer.new()
	nuevo.set_script(load("res://scripts/world/musica_zona.gd"))
	nuevo.stream = stream
	coord.encuentro_reservado.emit(root)
	root.add_child(nuevo)
	check(nuevo.stream_paused,"Música creada durante transición no invade combate")
	coord.encuentro_liberado.emit(true,"cancelación")
	check(not nuevo.stream_paused and nuevo.stream.loop,"Restauración y bucle configurados sin mutar recurso original")
	nuevo.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	print("AUDIO FALLOS: ",fallos)
	quit(1 if fallos else 0)
