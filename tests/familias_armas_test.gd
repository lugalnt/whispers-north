extends SceneTree
var fallos := 0
var terminado := false
func _initialize() -> void: ejecutar.call_deferred()
func comprobar(ok: bool, texto: String) -> void:
	if not ok: fallos += 1
	print("PASS " if ok else "FAIL ", texto)
func atacar(accion: BattlerAction, jugador: Battler, enemigo: Battler, arena: CombatArena) -> void:
	await accion.ejecutar(jugador, [enemigo], arena)
	terminado = true
func ejecutar() -> void:
	var gs = root.get_node("GameState")
	gs.nueva_partida()
	for grupo in [false, true]:
		for id in ["espada_corta", "mandoble_ruinas"]:
			gs.agregar_item(id)
			gs.equipar(id)
			var arena: CombatArena = load("res://scenes/combat/CombatArena.tscn").instantiate()
			arena.auto_iniciar_si_esta_vacio = false
			root.add_child(arena)
			var jarrito = load("res://scenes/combat/battlers/JarritoBattler.tscn")
			arena.inicializar([arena.escena_battler_jugador_defecto], [jarrito, jarrito, jarrito] if grupo else [jarrito])
			var jugador: Battler = arena.aliados[0]
			jugador.stats.probabilidad_critico = 0.0
			var enemigo: Battler = arena.enemigos[0]
			enemigo.stats = enemigo.stats.duplicate()
			enemigo.stats.max_hp = 100
			enemigo.hp = 100
			var accion = jugador.acciones[0]
			comprobar(accion.get_script().resource_path.ends_with("accion_arma.gd"), id + " selecciona ataque equipado")
			var base: Vector3 = jugador.global_position
			terminado = false
			atacar(accion, jugador, enemigo, arena)
			var qtes := 0
			var pulsado := false
			for i in 1200:
				await create_timer(0.01).timeout
				if arena.comando.esta_activo():
					if not pulsado and arena.comando._t >= arena.comando._impacto - 0.03:
						qtes += 1
						pulsado = true
						if grupo:
							var evento := InputEventAction.new()
							evento.action = "interact"
							evento.pressed = true
							arena.comando._unhandled_input(evento)
				else: pulsado = false
				if terminado: break
			comprobar(terminado, "Acción termina sin bloqueo")
			comprobar(qtes == accion.numero_impactos(), "Número de ventanas %d esperado %d" % [qtes, accion.numero_impactos()])
			comprobar(100 - enemigo.hp == accion.danio_impacto(jugador, enemigo, grupo) * accion.numero_impactos(), "Daño %d esperado %d; QTE " % [100 - enemigo.hp, accion.danio_impacto(jugador, enemigo, grupo) * accion.numero_impactos()] + ("acertado" if grupo else "fallado"))
			comprobar(jugador.global_position.distance_to(base) < 0.01, "Regresa a posición base")
			if grupo: comprobar(arena.enemigos[1].hp == arena.enemigos[1].stats.max_hp, "No daña a otro objetivo")
			if grupo and id == "espada_corta":
				enemigo.hp = 1
				await accion.ejecutar(jugador, [enemigo], arena)
				comprobar(enemigo.hp == 0 and not arena.comando.esta_activo() and jugador.global_position.distance_to(base) < 0.01, "Muerte en primer corte detiene secuencia y vuelve a base")
			arena.queue_free()
			await process_frame
	print("FALLOS: ", fallos)
	quit(1 if fallos else 0)
