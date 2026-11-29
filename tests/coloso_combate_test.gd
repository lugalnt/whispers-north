extends SceneTree
var fallos := 0
var comprobaciones := 0
var tiempo_total := 0.0

func _initialize() -> void:
	run.call_deferred()

func _process(delta: float) -> bool:
	tiempo_total += delta
	if tiempo_total > 150.0:
		push_error("Tiempo límite de integración del Coloso")
		quit(2)
	return false

func check(ok: bool, texto: String) -> void:
	comprobaciones += 1
	if not ok: fallos += 1
	print("PASS " if ok else "FAIL ", texto)

func pulsar(arena: CombatArena, modo: String) -> void:
	var q: ComandoAccion = arena.comando
	for i in 600:
		if q.esta_activo(): break
		await physics_frame
	check(q.esta_activo(), "Se abre el QTE: " + modo)
	if not q.esta_activo(): return
	if modo == "fallo": return
	var adelanto: float = 0.1 if modo == "bloqueo" else 0.02
	if modo != "anticipado":
		while q.esta_activo() and q._t < q._impacto - adelanto:
			await physics_frame
	var evento := InputEventAction.new()
	evento.action = &"interact"
	evento.pressed = true
	q._unhandled_input(evento)

func defender(arena: CombatArena, modos: Array) -> void:
	for modo in modos:
		await pulsar(arena, modo)
		while arena.comando.esta_activo():
			await physics_frame

func run() -> void:
	root.get_node("GameState").nueva_partida()
	var arena: CombatArena = load("res://scenes/combat/CombatArena.tscn").instantiate()
	arena.auto_iniciar_si_esta_vacio = false
	root.add_child(arena)
	var escena_jugador: PackedScene = arena.escena_battler_jugador_defecto
	arena.inicializar([escena_jugador, escena_jugador, escena_jugador], [load("res://scenes/combat/battlers/BossRuinasBattler.tscn")])
	var boss: Battler = arena.enemigos[0]
	var jugador: Battler = arena.aliados[0]
	var segundo: Battler = arena.aliados[1]
	arena.aliados[2].hp = 0
	check(boss.acciones.size() == 4, "Cuatro ataques disponibles en el battler real")
	var frames: SpriteFrames = (boss.visual as AnimatedSprite3D).sprite_frames
	for i in 4:
		var accion = boss.acciones[i]
		var contacto := 0.0
		for f in (4 if i == 1 else 5):
			contacto += frames.get_frame_duration(accion.animacion, f) / frames.get_animation_speed(accion.animacion)
		check(is_equal_approx(contacto, accion.tiempo_impacto), accion.nombre + ": contacto/emisión coincide con el atlas")
		var casos := [["fallo"], ["bloqueo"], ["perfecto"], ["anticipado"]]
		if accion.doble_impacto:
			casos = [["fallo","fallo"], ["bloqueo","bloqueo"], ["perfecto","perfecto"],
				["anticipado","anticipado"], ["fallo","perfecto"], ["perfecto","fallo"]]
		for modos in casos:
			jugador.curar(999)
			segundo.curar(999)
			var hp: int = jugador.hp
			var hp_segundo: int = segundo.hp
			var objetivos: Array[Battler] = [jugador]
			if i == 2: objetivos.append(segundo)
			defender(arena, modos)
			await accion.ejecutar(boss, objetivos, arena)
			var total := BattlerAction.calcular_danio(boss, jugador, accion.poder)
			var esperado := 0
			for indice in modos.size():
				var golpe := total
				if modos.size() == 2:
					golpe = ceili(total * 0.5) if indice == 0 else maxi(1, floori(total * 0.5))
				if modos[indice] == "perfecto" or (modos[indice] == "bloqueo" and accion.esquivable): golpe = 0
				elif modos[indice] == "bloqueo": golpe = maxi(1, roundi(golpe * 0.35))
				esperado += golpe
			check(hp - jugador.hp == esperado, accion.nombre + ": daño correcto en " + str(modos))
			check(hp_segundo - segundo.hp == (esperado if i == 2 else 0), "Solo se dañan los objetivos del ataque")
			check(not arena.comando.esta_activo() and boss.global_position.is_equal_approx(boss.posicion_base) and boss.visual.animation == &"idle", "Termina el QTE y vuelve a base/reposo")
			check(arena.comando.resuelto.get_connections().is_empty(), "Sin conexiones de esquive acumuladas")
			check(arena.get_node_or_null("ProyectilRunico") == null and arena.get_node_or_null("OndaColoso") == null, "Efectos temporales liberados")
	# Ejercitar la selección real de IA, incluyendo el ataque de área y un aliado muerto.
	boss.inicializar_stats()
	for indice in [1, 2, 3, 0]:
		jugador.curar(999)
		segundo.curar(999)
		var total: int = jugador.hp + segundo.hp
		await arena._procesar_turno_ia(boss)
		var danio: int = BattlerAction.calcular_danio(boss, jugador, boss.acciones[indice].poder)
		check(total - jugador.hp - segundo.hp == danio * (2 if indice == 2 else 1), "Turno IA usa el patrón y alcance correcto: " + boss.acciones[indice].nombre)
		check(arena.aliados[2].hp == 0, "IA ignora aliados caídos")
	check(boss.elegir_accion_ia(arena.azar_combate) == boss.acciones[1], "El ciclo vuelve al puñetazo sin repetir aplastamientos")
	boss.inicializar_stats()
	boss.acumular_aturdimiento(12)
	check(boss.consumir_aturdimiento() and boss.elegir_accion_ia(arena.azar_combate) == boss.acciones[1], "Aturdir no consume pasos del patrón")
	var otro: Battler = load("res://scenes/combat/battlers/BossRuinasBattler.tscn").instantiate()
	root.add_child(otro)
	check(otro.elegir_accion_ia(arena.azar_combate) == otro.acciones[1], "Cada Coloso conserva un patrón independiente")
	otro.free()
	boss.recibir_danio(boss.hp)
	await create_timer(1.6).timeout
	boss.quedarse_quieto()
	check(not boss.reproducir(&"attack_punch") and boss.visual.animation == &"defeat" and boss.visual.frame == 7, "La derrota conserva los escombros sin reactivar ataques")
	arena.queue_free()
	await process_frame
	print("COLOSO_COMBATE: %d comprobaciones, %d fallos" % [comprobaciones, fallos])
	quit(1 if fallos else 0)
