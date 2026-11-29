extends Node3D
const RECIBIDO := &"encargo.troncos.recibido"
const DESPIERTO := &"encargo.troncos.despierto"
const GUARDIAN := &"encargo.troncos.guardian"
const RECOGIDO := &"encargo.troncos.recogido"
const ENTREGADO := &"encargo.troncos.entregado"
var charla: InteraccionDialogo
var guardian: Jarrito
func _ready() -> void:
	guardian = $Guardian
	var gs = get_node("/root/GameState")
	if gs.tiene_progreso(GUARDIAN):
		guardian.queue_free()
	else:
		guardian.combate_habilitado = gs.tiene_progreso(DESPIERTO)
		if not guardian.combate_habilitado:
			guardian.get_node("BodyAnimationPlayer").pause()
			guardian.get_node("DetectionArea").body_entered.connect(_ver_jarra)
		guardian.get_node("EncuentroCombate").victoria.connect(_victoria)
	charla = $Troncos/InteraccionDialogo
	charla.dialogo_iniciado.connect(actualizar)
	charla.dialogo_terminado.connect(_recoger)
	actualizar()
func _ver_jarra(body: Node3D) -> void:
	var gs := get_node("/root/GameState")
	if body != get_tree().current_scene.get_active_player() or not gs.tiene_progreso(RECIBIDO) or guardian.combate_habilitado:
		return
	if gs.reclamar_unico(&"encargo.troncos.jarra_vista"):
		get_tree().call_group("hud_exploracion", "mostrar_hallazgo", "Qué sitio tan raro para dejar una jarra. En fin, a por la leña.")

func actualizar() -> void:
	var gs = get_node("/root/GameState")
	if gs.tiene_progreso(RECOGIDO):
		$Troncos.hide()
		charla.desactivar()
	elif not gs.tiene_progreso(RECIBIDO):
		charla.cambiar_lineas_rapidas(["Troncos secos para la chimenea. Será mejor hablar con papá antes de llevármelos."])
	elif gs.tiene_progreso(DESPIERTO) and not gs.tiene_progreso(GUARDIAN):
		charla.desactivar()
	elif not gs.tiene_progreso(GUARDIAN):
		charla.cambiar_lineas_rapidas(["Ya tengo el primer tronco… ¿Qué ha sido ese golpecito? ¡La jarra! ¡Estaba más lejos hace un segundo!"])
	else:
		charla.activar()
		charla.cambiar_lineas_rapidas(["Se ha ido. Si echo a correr todavía llego a casa antes de que se me caiga la leña."])
func _victoria() -> void:
	get_node("/root/GameState").marcar_progreso(GUARDIAN)
	actualizar()
func _recoger() -> void:
	if charla._recurso_generado_cache == null: return
	var gs = get_node("/root/GameState")
	if gs.tiene_progreso(RECIBIDO) and gs.tiene_progreso(GUARDIAN):
		gs.reclamar_unico(RECOGIDO)
	elif gs.tiene_progreso(RECIBIDO) and gs.reclamar_unico(DESPIERTO):
		guardian.combate_habilitado = true
		guardian.get_node("BodyAnimationPlayer").play(&"Idle")
	actualizar()
