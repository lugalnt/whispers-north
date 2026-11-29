extends "res://scripts/combat/acciones/accion_embestida.gd"
## Los clips articulados hacen el movimiento; nunca deformar todo el sprite.
@export_group("Ataque del Coloso")
@export var animacion: StringName = &"attack"
@export var acercarse: bool = true
@export var esquivable: bool = true
@export var onda_suelo: bool = false
## En la descarga rúnica, tiempo_impacto es la emisión del proyectil.
@export_range(0.0, 2.0) var tiempo_vuelo: float = 0.0
@export var carga_previa: bool = false
@export var aviso: String = "El Coloso alza ambos puños. Sus nudillos crujen."
@export var doble_impacto: bool = false

func danio_del_impacto(origen: Battler, blanco: Battler, indice: int) -> int:
	var total := calcular_danio(origen, blanco, poder)
	if not doble_impacto:
		return total
	var segundo := floori(total * 0.5)
	return total - segundo if indice == 0 else maxi(1, segundo)

func ejecutar(origen: Battler, objetivos: Array[Battler], arena: Node) -> void:
	if not origen.esta_vivo(): return
	var vivos: Array[Battler] = []
	for candidato in objetivos:
		if is_instance_valid(candidato) and candidato.esta_vivo(): vivos.append(candidato)
	if vivos.is_empty(): return
	var victima: Battler = vivos[0]
	await arena.mostrar_mensaje(aviso, 1.1)
	if acercarse:
		await origen.caminar_hasta(victima.posicion_frente(origen), duracion_acercarse)
	origen.mirar_hacia(victima.global_position.x)
	arena.reproducir_sonido(sonido_carga)
	if carga_previa and origen.reproducir(&"charge"):
		await origen.esperar_animacion()
	for indice in (2 if doble_impacto else 1):
		if not origen.esta_vivo() or not is_instance_valid(victima) or not victima.esta_vivo():
			break
		await _ejecutar_impacto(origen, victima, vivos, arena, indice)
	# Dejar terminar la reacción defensiva antes del siguiente turno.
	await arena.esperar(0.35)
	if acercarse:
		await origen.volver_a_base(duracion_volver)
	else:
		origen.quedarse_quieto()
		origen.mirar_al_frente()

func _ejecutar_impacto(origen: Battler, victima: Battler, vivos: Array[Battler], arena: Node, indice: int) -> void:
	origen.reproducir(animacion)
	var proyectil: MeshInstance3D = null
	if tiempo_vuelo > 0.0:
		proyectil = _crear_proyectil(origen, victima, arena)
	if onda_suelo:
		var efecto: Tween = origen.create_tween()
		efecto.tween_interval(tiempo_impacto)
		efecto.tween_callback(_emitir_onda.bind(origen, vivos, arena))
	var al_resolver: Callable = func(resultado: ComandoAccion.Resultado):
		if esquivable and resultado == ComandoAccion.Resultado.EXITO:
			for blanco in vivos:
				if is_instance_valid(blanco) and blanco.esta_vivo(): blanco.animar_esquive()
	arena.comando.resuelto.connect(al_resolver, CONNECT_ONE_SHOT)
	var pos: Vector2 = arena.a_pantalla(victima.punto_cabeza() + Vector3.UP * 0.6)
	var resultado: int = await arena.comando.ejecutar(tiempo_impacto + tiempo_vuelo,
		ventana_antes, ventana_despues, pos, mostrar_indicador, 0.045)
	if arena.comando.resuelto.is_connected(al_resolver):
		arena.comando.resuelto.disconnect(al_resolver)
	if is_instance_valid(proyectil): proyectil.queue_free()
	var exito: bool = resultado == ComandoAccion.Resultado.EXITO
	var perfecto: bool = exito and arena.comando.ultimo_perfecto
	arena.reproducir_sonido(sonido_esquive if exito else sonido_golpe)
	for blanco in vivos:
		if not is_instance_valid(blanco) or not blanco.esta_vivo(): continue
		if esquivable and exito:
			arena.mostrar_texto(blanco, "¡Esquivado!", Color(0.55, 1, 0.65))
		else:
			arena.aplicar_impacto(origen, blanco, danio_del_impacto(origen, blanco, indice),
				0, false, exito, perfecto)
			if exito:
				blanco.destello(Color(0.55, 0.8, 1.0))
			elif blanco.esta_vivo():
				blanco.animar_herido()
	if not exito: arena.sacudir_camara(0.2 if esquivable else 0.1)
	await origen.esperar_animacion()

func _crear_proyectil(origen: Battler, victima: Battler, arena: Node) -> MeshInstance3D:
	var runa := MeshInstance3D.new()
	runa.name = "ProyectilRunico"
	var cristal := SphereMesh.new()
	cristal.radius = 0.18
	cristal.height = 0.5
	cristal.radial_segments = 4
	cristal.rings = 2
	runa.mesh = cristal
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color("ffb54f")
	runa.material_override = material
	arena.add_child(runa)
	runa.global_position = origen.global_position + Vector3.UP * origen.altura * 0.55
	runa.hide()
	var vuelo: Tween = runa.create_tween()
	vuelo.tween_interval(tiempo_impacto)
	vuelo.tween_callback(runa.show)
	vuelo.tween_property(runa, "global_position", victima.global_position + Vector3.UP * victima.altura * 0.5, tiempo_vuelo)
	return runa

func _emitir_onda(origen: Battler, blancos: Array[Battler], arena: Node) -> void:
	var onda := MeshInstance3D.new()
	onda.name = "OndaColoso"
	var anillo := TorusMesh.new()
	anillo.inner_radius = 0.85
	anillo.outer_radius = 1.0
	anillo.rings = 24
	anillo.ring_segments = 6
	onda.mesh = anillo
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color("e9ac62")
	onda.material_override = material
	arena.add_child(onda)
	onda.global_position = origen.global_position + Vector3.UP * 0.08
	onda.scale = Vector3(0.3, 0.15, 0.3)
	var radio: float = 1.0
	for blanco in blancos:
		radio = maxf(radio, origen.global_position.distance_to(blanco.global_position) + 0.5)
	var expansion: Tween = onda.create_tween().set_parallel(true)
	expansion.tween_property(onda, "scale", Vector3(radio, 0.15, radio), 0.12)
	expansion.tween_property(material, "albedo_color:a", 0.0, 0.4)
	expansion.chain().tween_callback(onda.queue_free)
