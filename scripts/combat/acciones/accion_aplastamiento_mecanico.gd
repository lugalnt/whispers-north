extends "res://scripts/combat/acciones/accion_embestida.gd"
## Los cuadros articulados hacen la carga y el contacto; no deformar el sprite entero.
func ejecutar(origen: Battler, objetivos: Array[Battler], arena: Node) -> void:
	if objetivos.is_empty() or not origen.esta_vivo(): return
	var victima: Battler = objetivos[0]
	await origen.caminar_hasta(victima.posicion_frente(origen),duracion_acercarse)
	origen.mirar_hacia(victima.global_position.x)
	arena.reproducir_sonido(sonido_carga)
	origen.reproducir(origen.anim_ataque)
	var al_resolver: Callable = func(resultado: ComandoAccion.Resultado):
		if resultado == ComandoAccion.Resultado.EXITO: victima.animar_esquive()
	arena.comando.resuelto.connect(al_resolver,CONNECT_ONE_SHOT)
	# Contacto = comienzo del cuadro 5: 100+80+140+100+240 ms.
	var pos: Vector2 = arena.a_pantalla(victima.punto_cabeza()+Vector3.UP*0.6)
	var resultado = await arena.comando.ejecutar(0.66,ventana_antes,ventana_despues,pos,mostrar_indicador)
	if arena.comando.resuelto.is_connected(al_resolver): arena.comando.resuelto.disconnect(al_resolver)
	if resultado == ComandoAccion.Resultado.EXITO:
		arena.reproducir_sonido(sonido_esquive)
		arena.mostrar_texto(victima,"¡Esquivado!",Color(0.55,1,0.65))
	elif victima.esta_vivo():
		arena.reproducir_sonido(sonido_golpe)
		arena.aplicar_impacto(origen,victima,calcular_danio(origen,victima,poder))
		arena.sacudir_camara(0.2)
		if victima.esta_vivo(): victima.animar_herido()
	await origen.esperar_animacion()
	await origen.volver_a_base(duracion_volver)

