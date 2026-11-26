extends BattlerAction
## Embestida corta: un QTE defensivo bloquea el 65 %; perfecto evita todo el daño.

@export_group("Comando de bloqueo")
@export var mostrar_indicador: bool = true
@export var ventana_antes: float = 0.22
@export var ventana_despues: float = 0.06
@export var sonido_esquive: AudioStream = preload("res://assets/audio/impactos_fisicos/Audio/bloqueo_exitoso.ogg")


func ejecutar(origen: Battler, objetivos: Array[Battler], arena: Node) -> void:
	if objetivos.is_empty() or not origen.esta_vivo():
		return
	var victima: Battler = objetivos[0]
	var frente: Vector3 = victima.posicion_frente(origen)
	var direccion: float = signf(frente.x - origen.global_position.x)
	var carga: Vector3 = frente - Vector3(direccion * 0.6, 0, 0)
	await origen.caminar_hasta(carga, 0.35)
	origen.mirar_hacia(victima.global_position.x)
	origen.reproducir(origen.anim_ataque)
	# Anticipación: cuadros 4-6 (150 + 180 + 180 ms); embestida: 7-8.
	var tween := origen.create_tween()
	tween.tween_interval(0.51)
	tween.tween_property(origen, "global_position", frente, 0.17)
	await resolver_bloqueo(origen, victima, arena, 0.68)
	await origen.esperar_animacion()
	await origen.volver_a_base(0.35)

func resolver_bloqueo(origen: Battler, victima: Battler, arena: Node, tiempo: float) -> void:
	var pos_indicador: Vector2 = arena.a_pantalla(victima.punto_cabeza() + Vector3.UP * 0.6)
	var resultado: ComandoAccion.Resultado = await arena.comando.ejecutar(
		tiempo, ventana_antes, ventana_despues, pos_indicador, mostrar_indicador, 0.04, "Bloquea al impacto")
	if victima.esta_vivo():
		var bloqueo: bool = resultado == ComandoAccion.Resultado.EXITO
		var perfecto: bool = bloqueo and arena.comando.ultimo_perfecto
		var danio := calcular_danio(origen, victima, poder)
		arena.aplicar_impacto(origen, victima, danio, 0, false, bloqueo, perfecto)
		arena.reproducir_sonido(preload("res://assets/audio/impactos_fisicos/Audio/bloqueo_perfecto.ogg") if perfecto else (sonido_esquive if bloqueo else origen.sfx_ataque_golpe))
		if bloqueo:
			victima.destello(Color(0.55, 0.8, 1.0))
		elif victima.esta_vivo():
			victima.animar_herido()
