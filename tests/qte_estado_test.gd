extends SceneTree
var fallos := 0
func _initialize() -> void: run.call_deferred()
func check(ok: bool, texto: String) -> void:
	if not ok: fallos += 1
	print("PASS " if ok else "FAIL ", texto)
func run() -> void:
	root.get_node("GameState").nueva_partida()
	check(AudioServer.get_bus_index("SFX") > 0, "Canal SFX disponible separado de Master")
	var arena: CombatArena = load("res://scenes/combat/CombatArena.tscn").instantiate()
	arena.auto_iniciar_si_esta_vacio = false
	root.add_child(arena)
	var jarrito = load("res://scenes/combat/battlers/JarritoBattler.tscn")
	arena.inicializar([arena.escena_battler_jugador_defecto], [jarrito,jarrito,jarrito])
	await process_frame
	var a: Battler = arena.aliados[0]
	var b: Battler = arena.enemigos[0]
	b.stats = b.stats.duplicate()
	b.stats.probabilidad_critico = 0
	var barra: ProgressBar = arena._paneles_hud[b].panel.find_child("BarraStun",true,false)
	check(barra != null and barra.value == 0, "Barra inicial al 0%")
	b.acumular_aturdimiento(3)
	check(barra.value == 50 and barra.get_node("Estado").text.contains("50%"), "Stun proporcional visible al 50%")
	b.acumular_aturdimiento(3)
	check(barra.value == 100 and barra.get_node("Estado").text.contains("Aturdido"), "Umbral muestra 100% y Aturdido")
	b.consumir_aturdimiento()
	check(barra.value == 0 and barra.get_node("Estado").text.contains("Inmune"), "Consumo reinicia barra e indica inmunidad")
	var hp := a.hp
	var resultado := arena.aplicar_impacto(b,a,10,3,false,true)
	check(resultado.danio == 4 and a.hp == hp-4 and a.aturdimiento == 0, "Bloqueo conserva 35% del daño redondeado sin stun")
	b.stats.probabilidad_critico = 1
	hp = a.hp
	resultado = arena.aplicar_impacto(b,a,10,3,false,true,true)
	check(resultado.danio == 0 and a.hp == hp and a.aturdimiento == 0, "Perfecto cancela incluso crítico y stun")
	var q: ComandoAccion = arena.comando
	q.set_process(false)
	for delta in [-0.23,-0.10,-0.02,0.02,0.05,0.07]:
		q._activo = true
		q._es_secuencia = false
		q._impacto = 0.68
		q._antes = 0.22
		q._despues = 0.06
		q._ventana_perfecta = 0.04
		q._t = q._impacto + delta
		check(q.en_ventana_perfecta() == (absf(delta) < 0.04), "Señal perfecta coincide con timing")
		var evento := InputEventAction.new()
		evento.action = &"interact"
		evento.pressed = true
		q._unhandled_input(evento)
		var esperado := ComandoAccion.Resultado.ANTICIPADO if delta < -0.22 else (ComandoAccion.Resultado.FALLO if delta > 0.06 else ComandoAccion.Resultado.EXITO)
		check(q._resultado == esperado and q.ultimo_perfecto == (absf(delta) < 0.04), "Timing y reinicio perfecto: %.2f s" % delta)
	for paquete in ["impactos_fisicos","acciones_rpg"]:
		var ruta: String = "res://assets/audio/" + paquete + "/"
		check(FileAccess.file_exists(ruta+"License.txt"), "Licencia conservada: "+paquete)
		for archivo in DirAccess.get_files_at(ruta+"Audio"):
			if archivo in ["golpe_puno.ogg","golpe_pesado.ogg","bloqueo_exitoso.ogg","bloqueo_perfecto.ogg","jarrito_rotura.ogg","corte_espada.ogg","jarrito_impacto.ogg","menu_cursor.ogg","inventario_abrir.ogg","inventario_cerrar.ogg","recoger_objeto.ogg","cofre_abrir.ogg"]:
				var sonido: AudioStream = load(ruta+"Audio/"+archivo)
				check(sonido != null and sonido.get_length() > 0, "Audio importado: "+archivo)
	if DisplayServer.get_name() != "headless":
		arena.camara.make_current()
		b.terminar_turno()
		b.acumular_aturdimiento(3)
		q._activo = true
		q._mostrar_indicador = true
		q._t = q._impacto
		q._texto_feedback = ""
		q._t_feedback = 0
		q._indicacion = "Bloquea al impacto"
		q._centro = arena.camara.unproject_position(a.global_position + Vector3.UP * 2.3)
		q._ajustar_centro()
		q.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://qte_estado_preview.png")
	q._activo = false
	await create_timer(1.0).timeout
	arena.queue_free()
	await process_frame
	print("QTE ESTADO FALLOS: ",fallos)
	quit(1 if fallos else 0)


