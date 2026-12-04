extends SceneTree
var fallos := 0
func _initialize() -> void: run.call_deferred()
func check(ok: bool, texto: String) -> void:
	if not ok: fallos += 1
	print("PASS " if ok else "FAIL ", texto)

# Simulación determinista de HP: sin críticos, curas ni stun (margen conservador).
# El combate con animación/QTE se verifica por separado en coloso_combate_test.gd.
func duelo(jugador: Battler, boss: Battler, accion: BattlerAction, defender: bool) -> Dictionary:
	var vida: int = jugador.stats.max_hp
	var vida_jefe: int = boss.stats.max_hp
	var turnos := 0
	var ciclo: Array[int] = [1, 2, 3, 0]
	while vida > 0 and vida_jefe > 0 and turnos < 30:
		vida_jefe -= accion.danio_impacto(jugador, boss, true) * accion.numero_impactos()
		turnos += 1
		if vida_jefe <= 0: break
		var ataque = boss.acciones[ciclo[(turnos - 1) % 4]]
		for impacto in (2 if ataque.doble_impacto else 1):
			var danio: int = ataque.danio_del_impacto(boss, jugador, impacto)
			if defender and turnos % 3 != 1:
				danio = 0 if ataque.esquivable else maxi(1, roundi(danio * 0.35))
			vida -= danio
	return {"victoria": vida_jefe <= 0, "hp": vida, "turnos": turnos}

func run() -> void:
	var gs = root.get_node("GameState")
	gs.nueva_partida()
	var jugador: Battler = gs.PlayerBattlerScene.instantiate()
	var boss: Battler = load("res://scenes/combat/battlers/BossRuinasBattler.tscn").instantiate()
	jugador.stats = gs.stats.duplicate()
	var basico: Battler = load("res://scenes/combat/battlers/JarritoBattler.tscn").instantiate()
	var golpe: int = BattlerAction.calcular_danio(basico, jugador, basico.acciones[0].poder)
	check(golpe == 5, "El ánfora común quita 5 HP a Finn sin armadura")
	var ataque_finn: int = BattlerAction.calcular_danio(jugador, basico, jugador.acciones[0].poder)
	check(ceili(float(basico.stats.max_hp) / ataque_finn) in [2, 3], "Primer enemigo dura dos o tres ataques sin equipo")
	for nombre in ["JarritoGuardian", "JarritoEscupidorBattler", "JarritoKamikazeBattler", "PotBattler"]:
		var enemigo: Battler = load("res://scenes/combat/battlers/" + nombre + ".tscn").instantiate()
		check(enemigo.stats.max_hp < boss.stats.max_hp and enemigo.stats.probabilidad_critico == 0.0, nombre + ": vida inferior al jefe y daño sin picos aleatorios")
		var esperado := 15 if nombre == "JarritoKamikazeBattler" else 5
		check(BattlerAction.calcular_danio(enemigo, jugador, enemigo.acciones[0].poder) == esperado, nombre + ": daño sin armadura")
		enemigo.free()
	for i in boss.acciones.size():
		var tecnica = boss.acciones[i]
		var total: int = tecnica.danio_del_impacto(boss, jugador, 0)
		if tecnica.doble_impacto:
			total += tecnica.danio_del_impacto(boss, jugador, 1)
		check(total == [8, 5, 6, 7][i], tecnica.nombre + ": daño total")
	gs.agregar_exp(50)
	gs.agregar_item("chaleco_cuero")
	gs.equipar("chaleco_cuero")
	var danos: Array[int] = []
	for id in ["espada_corta", "hacha_lenador", "mandoble_ruinas"]:
		gs.agregar_item(id)
		gs.equipar(id)
		jugador.stats = gs.stats.duplicate()
		var accion = load("res://scripts/combat/acciones/accion_arma.gd").new()
		accion.configurar(ItemDatabase.obtener_item(id))
		danos.append(accion.danio_impacto(jugador, boss, true) * accion.numero_impactos())
		var resultado := duelo(jugador, boss, accion, true)
		print("BALANCE ", id, " nivel 2 + chaleco: ", resultado)
		check(resultado.victoria and resultado.turnos >= 5 and resultado.turnos <= 9 and resultado.hp > 0, id + ": jefe ganable con dos defensas de cada tres y sin curación")
	check(danos[1] > danos[0] and float(danos[1]) / danos[0] <= 1.5, "Hacha mejora daño/stun sin duplicar a la espada")
	gs.nueva_partida()
	gs.agregar_item("espada_corta")
	gs.equipar("espada_corta")
	jugador.stats = gs.stats.duplicate()
	var accion = load("res://scripts/combat/acciones/accion_arma.gd").new()
	accion.configurar(ItemDatabase.obtener_item("espada_corta"))
	check(not duelo(jugador, boss, accion, false).victoria, "El jefe requiere defenderse, prepararse o usar curas")
	basico.free()
	jugador.free()
	boss.free()
	await process_frame
	print("BALANCE_COMBATE FALLOS: ", fallos)
	quit(1 if fallos else 0)
