extends Node
## Objeto de misión custodiado en progreso: no ocupa slots ni puede consumirse.
const RECIBIDO := &"encargo.ofrenda.recibido"
const OBJETO := &"encargo.ofrenda.objeto_recibido"
const COLOCADA := &"encargo.ofrenda.colocada"
const ENTREGADO := &"encargo.ofrenda.entregado"
const GUARDIAS := &"encargo.ofrenda.guardias_derrotados"
const HABILIDAD := &"encargo.ofrenda.habilidad_desbloqueada"
@export var es_altar := false
var charla: InteraccionDialogo

func _ready() -> void:
	charla = get_parent().get_node("InteraccionDialogo")
	charla.maximo_interacciones = -1
	charla.dialogo_iniciado.connect(actualizar)
	charla.dialogo_terminado.connect(_terminar)
	actualizar()

func actualizar() -> void:
	var gs = get_node("/root/GameState")
	var colocada: bool = gs.tiene_progreso(COLOCADA)
	if es_altar:
		get_parent().get_node("Ofrenda").visible = colocada
		if colocada:
			charla.cambiar_lineas_rapidas(["Las flores siguen frescas junto al fuego. A la abuela le gustará saberlo."])
		elif gs.tiene_progreso(OBJETO) and not gs.tiene_progreso(GUARDIAS):
			charla.cambiar_lineas_rapidas(["Dos sombras de barro cruzan las brasas. Aprieto las flores contra el pecho."])
		elif gs.tiene_progreso(OBJETO):
			charla.cambiar_lineas_rapidas(["Hay tallos secos en la piedra. Las flores de la abuela caben justo a su lado.", "Por un momento huele al jardín de su casa."])
		else:
			charla.cambiar_lineas_rapidas(["Un antiguo brasero en mitad de la cueva. Alguien ha cuidado estas piedras durante años."])
	else:
		if gs.tiene_progreso(ENTREGADO):
			charla.cambiar_lineas_rapidas(["Gracias por llevar mi ofrenda, Finn. Hay costumbres que merece la pena conservar.", "Fíjate en las piedras marcadas y en las luces del camino. A veces señalan un desvío que merece la pena explorar."])
		elif colocada:
			charla.cambiar_lineas_rapidas(["Gracias por llevar mi ofrenda, Finn. Déjame compartir algunos consejos para tus viajes.", "En el bosque, sigue los claros entre los árboles. Si encuentras runas, observa bien lo que hay a su alrededor antes de continuar.", "Ya puedes continuar hacia el bosque. Encontrarás el paso al otro extremo de la cueva."])
		elif gs.tiene_progreso(RECIBIDO):
			charla.cambiar_lineas_rapidas(["Guarda bien mi ofrenda. El brasero está hacia la mitad de la cueva, donde el túnel se ensancha. Vuelve conmigo cuando hayas dejado la ofrenda."])
		else:
			charla.cambiar_lineas_rapidas(["Antes llevaba flores a la cueva cada invierno. ¿Podrías dejar esta ofrenda por mí?", "Busca el brasero hacia la mitad de la cueva. Su luz cálida te ayudará a encontrarlo. Llevarás la ofrenda aparte de tus provisiones.", "Cuando hayas terminado, vuelve a verme. Conozco algunos senderos y señales que podrían ayudarte a explorar."])

func _terminar() -> void:
	if charla._recurso_generado_cache == null: return
	var gs = get_node("/root/GameState")
	if es_altar:
		if gs.tiene_progreso(RECIBIDO) and gs.tiene_progreso(OBJETO) and gs.tiene_progreso(GUARDIAS) and not gs.tiene_progreso(COLOCADA):
			gs.marcar_progreso(COLOCADA)

	else:
		if gs.tiene_progreso(COLOCADA) and not gs.tiene_progreso(ENTREGADO):
			gs.marcar_progreso(ENTREGADO)
			gs.desbloquear_accion("barrida_vortice", "Barrida Torbellino")
			gs.marcar_progreso(HABILIDAD)
		gs.reclamar_unico(RECIBIDO)
		gs.reclamar_unico(OBJETO)
	actualizar()
