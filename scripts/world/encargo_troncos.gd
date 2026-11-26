extends Node3D
const RECIBIDO := &"encargo.troncos.recibido"
const GUARDIAN := &"encargo.troncos.guardian"
const RECOGIDO := &"encargo.troncos.recogido"
const ENTREGADO := &"encargo.troncos.entregado"
var charla: InteraccionDialogo
var guardian: Node3D
func _ready() -> void:
	guardian = $Guardian
	var gs = get_node("/root/GameState")
	if gs.tiene_progreso(GUARDIAN):
		guardian.queue_free()
	else:
		guardian.get_node("EncuentroCombate").victoria.connect(_victoria)
	charla = $Troncos/InteraccionDialogo
	charla.dialogo_iniciado.connect(actualizar)
	charla.dialogo_terminado.connect(_recoger)
	actualizar()
func actualizar() -> void:
	var gs = get_node("/root/GameState")
	if gs.tiene_progreso(RECOGIDO):
		$Troncos.hide()
		charla.desactivar()
	elif not gs.tiene_progreso(RECIBIDO):
		charla.cambiar_lineas_rapidas(["Troncos secos para la chimenea. Será mejor hablar con papá antes de llevármelos."])
	elif not gs.tiene_progreso(GUARDIAN):
		charla.cambiar_lineas_rapidas(["No parece dispuesto a dejarme acercar a la leña."])
	else:
		charla.cambiar_lineas_rapidas(["El camino está libre. Recojo el montón de troncos para papá."])
func _victoria() -> void:
	get_node("/root/GameState").marcar_progreso(GUARDIAN)
	actualizar()
func _recoger() -> void:
	if charla._recurso_generado_cache == null: return
	var gs = get_node("/root/GameState")
	if gs.tiene_progreso(RECIBIDO) and gs.tiene_progreso(GUARDIAN):
		gs.reclamar_unico(RECOGIDO)
	actualizar()
