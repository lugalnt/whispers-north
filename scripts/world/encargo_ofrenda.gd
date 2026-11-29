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
			charla.cambiar_lineas_rapidas(["Las flores están a salvo. Desde el brasero todavía se distingue una torre partida entre los árboles."])
		elif gs.tiene_progreso(OBJETO) and not gs.tiene_progreso(GUARDIAS):
			charla.cambiar_lineas_rapidas(["¡Ese repiqueteo otra vez! Hay dos jarras entre las flores y el fuego."])
		elif gs.tiene_progreso(OBJETO):
			charla.cambiar_lineas_rapidas(["Hay tallos secos en la piedra. Las flores de la abuela caben justo a su lado.", "Desde aquí entra luz por el otro extremo de la cueva. Entre las ramas… ¿son tejados? Solo quedan los muros. La anciana sabrá de quién eran."])
		else:
			charla.cambiar_lineas_rapidas(["Un antiguo brasero en mitad de la cueva. Alguien ha cuidado estas piedras durante años."])
	else:
		if gs.tiene_progreso(ENTREGADO):
			charla.cambiar_lineas_rapidas(["Si llegas a la ciudad, mira bien sus piedras. Los nombres sobreviven mucho tiempo a quienes los tallaron."])
		elif colocada:
			charla.cambiar_lineas_rapidas([
				"Finn: Dejé las flores. Había más de esas jarras, y andaban solas. Al otro lado vi unos muros. ¿Quién vivía allí?",
				"Mi abuela nació tras esos muros. Decía que desde su ventana oía a los alfareros abrir el horno al amanecer.",
				"Finn: ¿Y por qué se vinieron todos aquí? ¿Fue por esas cosas?",
				"Eso quise saber yo también. Me contó hasta el color de su ventana, pero de la última noche nunca soltó palabra.",
				"Si vas, pisa de lado en la grava y gira sobre el pie firme. Así no perderás el equilibrio.",
				"Finn: Gracias. Quiero ver si aún queda algo escrito allí."
			])
		elif gs.tiene_progreso(RECIBIDO):
			charla.cambiar_lineas_rapidas(["Donde se ensancha la cueva arde un brasero. Deja allí el ramo, cariño, y a la vuelta me cuentas si sigue encendido."])
		else:
			charla.cambiar_lineas_rapidas([
				"Finn: Perdone, ¿ha visto alguna vez una jarra que…? Déjeme ayudarla con ese ramo.",
				"Qué amable. Cada invierno dejo flores en el santuario de la cueva. Este año la cuesta puede más que mis rodillas.",
				"Finn: Yo se las llevo. ¿Junto al fuego, donde se ensancha el túnel?",
				"Justo allí. Ven a verme cuando vuelvas."
			])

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
