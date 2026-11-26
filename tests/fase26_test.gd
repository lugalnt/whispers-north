extends SceneTree
var fallos := 0
var terminados := 0
var turno_listo := false
var continuar := false
func _initialize() -> void: run.call_deferred()
func check(ok: bool, detalle: String) -> void:
	if not ok: fallos += 1
	print("PASS " if ok else "FAIL ", detalle)
func semilla_resultado(arena: CombatArena, exito: bool) -> void:
	for i in range(1000):
		arena.azar_combate.seed = i
		if (arena.azar_combate.randf() < arena.probabilidad_huida()) == exito:
			arena.azar_combate.seed = i
			return
	assert(false)
func turno(arena: CombatArena, jugador: Battler) -> void:
	continuar = await arena._procesar_turno_jugador(jugador)
	turno_listo = true
func run() -> void:
	var gs = root.get_node("GameState")
	gs.nueva_partida()
	for grupo in [false, true]:
		var arena: CombatArena = load("res://scenes/combat/CombatArena.tscn").instantiate()
		arena.auto_iniciar_si_esta_vacio = false
		root.add_child(arena)
		var jarrito = load("res://scenes/combat/battlers/JarritoBattler.tscn")
		arena.inicializar([arena.escena_battler_jugador_defecto], [jarrito, jarrito, jarrito] if grupo else [jarrito])
		var a: Battler = arena.aliados[0]
		var b: Battler = arena.enemigos[0]
		a.stats.probabilidad_critico = 0.0
		b.stats = b.stats.duplicate()
		b.stats.probabilidad_critico = 0.0
		a.stats.velocidad = b.stats.velocidad
		check(arena.prioridad_iniciativa(a,b) and not arena.prioridad_iniciativa(b,a), "Empate da prioridad al aliado")
		if grupo:
			check(arena.prioridad_iniciativa(b,arena.enemigos[1]) and not arena.prioridad_iniciativa(arena.enemigos[1],b), "Empate enemigo estable por formación")
		var hp := b.hp
		var impacto := arena.aplicar_impacto(a,b,3,0,true)
		check(not impacto.critico and hp-b.hp == 3, "QTE no se confunde con crítico")
		a.stats.probabilidad_critico = 1.0
		impacto = arena.aplicar_impacto(a,b,4)
		check(impacto.critico and impacto.danio == 6, "Crítico configurable multiplica daño")
		a.stats.probabilidad_critico = 0.0
		hp = a.hp
		impacto = arena.aplicar_impacto(b,a,5,3,false,true)
		check(hp-a.hp == 2 and a.aturdimiento == 0, "Bloqueo reduce daño e impide stun")
		check(not b.acumular_aturdimiento(3) and b.acumular_aturdimiento(3), "Umbral acumula aturdimiento")
		check(b.consumir_aturdimiento() and not b.consumir_aturdimiento(), "Pierde una sola acción")
		check(not b.acumular_aturdimiento(99) and b.aturdimiento == 0, "Inmunidad impide encadenamiento")
		b.terminar_turno()
		check(b.acumular_aturdimiento(6), "Tras actuar vuelve a ser vulnerable")
		b.consumir_aturdimiento()
		b.terminar_turno()
		b.hp = 1
		impacto = arena.aplicar_impacto(a,b,10,6)
		check(impacto.danio == 1 and not b.aturdido, "Muerte limita daño y no acumula stun")
		# Restaurar para probar el turno real de huida fallida y posterior IA.
		b.hp = b.stats.max_hp
		b.visual.show()
		a.curar(999)
		arena.combate_terminado.connect(func(_resultado): terminados += 1)
		var eventos_antes := terminados
		var prob := arena.probabilidad_huida()
		semilla_resultado(arena,false)
		turno_listo = false
		turno(arena,a)
		for espera in range(240):
			if arena.menu_acciones.visible: break
			await create_timer(0.01).timeout
		await process_frame
		semilla_resultado(arena,false)
		arena._confirmar_opcion_menu(3)
		for i in range(400):
			if turno_listo: break
			await create_timer(0.01).timeout
		check(turno_listo and continuar and terminados == eventos_antes, "Huida fallida consume turno sin terminar encuentro")
		check(arena.probabilidad_huida() > prob, "Probabilidad aumenta tras fallo")
		hp = a.hp
		await arena._procesar_turno_ia(b)
		check(a.hp < hp, "Enemigo actúa después de huida fallida")
		arena.permitir_huida = false
		arena._crear_botones_acciones(a)
		arena._seleccion_menu_resultado = null
		arena._confirmar_opcion_menu(3)
		check(arena.probabilidad_huida() == 0 and arena._seleccion_menu_resultado == null, "Huida bloqueada visible y sin gastar turno")
		check(arena._botones_menu[3].text.contains("bloqueada"), "Botón avisa bloqueo")
		arena.permitir_huida = true
		semilla_resultado(arena,true)
		check(await arena._intentar_huida(), "Huida acertada devuelve éxito")
		check(terminados == eventos_antes+1, "Huida emite un único cierre")
		if grupo and DisplayServer.get_name() != "headless":
			arena.camara.make_current()
			arena._crear_botones_acciones(a)
			arena.menu_acciones.show()
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://fase26_hud.png")
		await create_timer(1.2).timeout
		arena.queue_free()
		await process_frame
	var boss: Battler = load("res://scenes/combat/battlers/BossRuinasBattler.tscn").instantiate()
	check(boss.umbral_aturdimiento == 12, "Jefe tiene resistencia mayor")
	boss.free()
	var bosque: Node = load("res://scenes/world/World_ForestRuins.tscn").instantiate()
	check(not bosque.get_node("JefeRuinas/Guardian_Jefe/EncuentroCombate").permitir_huida, "Encuentro del jefe bloquea huida")
	bosque.free()
	print("FASE26 FALLOS: ",fallos)
	quit(1 if fallos else 0)
