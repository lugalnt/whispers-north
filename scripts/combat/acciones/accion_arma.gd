extends BattlerAction

## Ataque equipado; cada instancia conserva el arma del inicio del encuentro.
var arma: InventoryItem

func configurar(item: InventoryItem) -> void:
	arma = item
	objetivo = Objetivo.ENEMIGO
	match arma.familia_arma:
		InventoryItem.FamiliaArma.LIGERA:
			nombre = "Corte doble"
			descripcion = "Dos cortes rápidos. Confirma cada impacto para aumentar el daño."
		InventoryItem.FamiliaArma.COLOSAL:
			nombre = "Golpe pesado"
			descripcion = "Un golpe fuerte tras una preparación larga. Confirma al impactar."
		InventoryItem.FamiliaArma.DISTANCIA:
			nombre = "Disparo preciso"
			descripcion = "Dispara desde tu posición. La ventana de precisión es más estrecha."

func numero_impactos() -> int:
	return 2 if arma.familia_arma == InventoryItem.FamiliaArma.LIGERA else 1

func danio_impacto(origen: Battler, victima: Battler, exito: bool) -> int:
	var base: int = calcular_danio(origen, victima, 0)
	match arma.familia_arma:
		InventoryItem.FamiliaArma.LIGERA:
			return maxi(1, floori(base * 0.45)) + (1 if exito else 0)
		InventoryItem.FamiliaArma.COLOSAL:
			return maxi(1, roundi(base * 1.4)) + (2 if exito else 0)
		_:
			return maxi(1, roundi(base * 1.2)) + (3 if exito else 0)

func ejecutar(origen: Battler, objetivos: Array[Battler], arena: Node) -> void:
	if arma == null or objetivos.is_empty(): return
	var victima: Battler = objetivos[0]
	if not is_instance_valid(victima) or not victima.esta_vivo(): return
	var distancia: bool = arma.familia_arma == InventoryItem.FamiliaArma.DISTANCIA
	var pesada: bool = arma.familia_arma == InventoryItem.FamiliaArma.COLOSAL
	await arena.mostrar_mensaje(nombre + " · " + arma.nombre, 0.5)
	if not distancia:
		await origen.caminar_hasta(victima.posicion_frente(origen), 0.45)
	origen.mirar_hacia(victima.global_position.x)
	var visual := Sprite3D.new()
	visual.name = "ArmaTemporal"
	visual.texture = arma.icono
	visual.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	visual.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	visual.no_depth_test = false
	if arma.icono:
		visual.pixel_size = (1.3 if pesada else 0.85) / maxf(arma.icono.get_width(), arma.icono.get_height())
	visual.position = Vector3(0.35, origen.altura * 0.5, 0.15)
	origen.add_child(visual)
	for impacto in numero_impactos():
		if not is_instance_valid(victima) or not victima.esta_vivo() or not origen.esta_vivo(): break
		var tiempo: float = 0.9 if pesada else (0.7 if distancia else 0.42)
		var ventana: float = 0.09 if distancia else 0.16
		# El arma gira durante la preparación; Finn mantiene su sprite de combate 32×32.
		if not distancia:
			visual.rotation.z = -0.9
			var giro: Tween = origen.create_tween()
			giro.tween_property(visual, "rotation:z", 1.0, tiempo)
		var resultado: int = await arena.comando.ejecutar(tiempo, ventana, 0.04, arena.a_pantalla(origen.punto_cabeza() + Vector3.UP * 0.5), true, 0.04)
		if not is_instance_valid(victima) or not victima.esta_vivo(): break
		var exito: bool = resultado == ComandoAccion.Resultado.EXITO
		if distancia:
			await _disparar(origen, victima, arena)
		if not is_instance_valid(victima) or not victima.esta_vivo(): break
		# Ligera: máximo 2 de stun por acción; colosal: 3 en un impacto.
		arena.aplicar_impacto(origen, victima, danio_impacto(origen, victima, exito), 3 if pesada else 1, exito)
		arena.reproducir_sonido(preload("res://assets/audio/impactos_fisicos/Audio/golpe_pesado.ogg") if pesada else preload("res://assets/audio/acciones_rpg/Audio/corte_espada.ogg"))
		arena.sacudir_camara(0.16 if pesada else 0.06)
		if victima.esta_vivo(): await victima.animar_herido()
		await arena.esperar(0.18)
	visual.queue_free()
	if distancia:
		origen.quedarse_quieto()
		origen.mirar_al_frente()
	else:
		await origen.volver_a_base(0.5 if pesada else 0.3)

func _disparar(origen: Battler, victima: Battler, arena: Node) -> void:
	var flecha := MeshInstance3D.new()
	flecha.name = "FlechaCombate"
	var malla := CylinderMesh.new()
	malla.top_radius = 0.025
	malla.bottom_radius = 0.025
	malla.height = 0.65
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("c6a879")
	malla.material = material
	flecha.mesh = malla
	arena.add_child(flecha)
	flecha.global_position = origen.global_position + Vector3.UP * origen.altura * 0.55
	var destino: Vector3 = victima.global_position + Vector3.UP * victima.altura * 0.5
	var direccion: Vector3 = (destino - flecha.global_position).normalized()
	flecha.quaternion = Quaternion(Vector3.UP, direccion)
	var punta := MeshInstance3D.new()
	var cono := CylinderMesh.new()
	cono.top_radius = 0.0
	cono.bottom_radius = 0.1
	cono.height = 0.22
	cono.material = material
	punta.mesh = cono
	punta.position.y = 0.4
	flecha.add_child(punta)
	var tween: Tween = arena.create_tween()
	tween.tween_property(flecha, "global_position", destino, 0.28)
	await tween.finished
	flecha.queue_free()
