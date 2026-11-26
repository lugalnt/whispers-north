extends "res://scripts/combat/acciones/accion_embestida_jarrito.gd"

func ejecutar(origen: Battler, objetivos: Array[Battler], arena: Node) -> void:
	if objetivos.is_empty() or not origen.esta_vivo(): return
	if not origen.has_meta(&"mecha_encendida"):
		origen.set_meta(&"mecha_encendida", true)
		origen.visual.modulate = Color(1, 0.55, 0.35)
		await arena.mostrar_mensaje("¡El Jarrito enciende su mecha!", 0.9)
		return
	var victima := objetivos[0]
	await origen.caminar_hasta(victima.posicion_frente(origen), 0.4)
	origen.reproducir(origen.anim_ataque)
	await resolver_bloqueo(origen, victima, arena, 0.68)
	origen.recibir_danio(origen.hp)
