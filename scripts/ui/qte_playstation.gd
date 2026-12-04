extends RefCounted
## Assets de presentación. Los bindings y la lectura de gameplay siguen en Input Map.
const RUTA := "res://assets/sprites/ui/playstation_qte_v1/"
const BOTONES := {
	0: "cross", 1: "circle", 2: "square", 3: "triangle",
	7: "l3", 8: "r3", 9: "l1", 10: "r1",
	11: "dpad_up", 12: "dpad_down", 13: "dpad_left", 14: "dpad_right",
}
static var _texturas: Dictionary = {}

static func clave_boton(indice: int) -> String:
	return BOTONES.get(indice, "")

static func clave_eje(eje: int, valor: float) -> String:
	if eje == 4: return "l2"
	if eje == 5: return "r2"
	if eje < 0 or eje > 3: return ""
	var direccion := ("left" if valor < 0 else "right") if eje % 2 == 0 else ("up" if valor < 0 else "down")
	return ("lstick_" if eje < 2 else "rstick_") + direccion

static func clave_accion(accion: StringName) -> String:
	# Misma prioridad que InputHints: primer binding de mando configurado.
	for evento in InputMap.action_get_events(accion):
		if evento is InputEventJoypadButton:
			return clave_boton(evento.button_index)
		if evento is InputEventJoypadMotion:
			return clave_eje(evento.axis, evento.axis_value)
	return ""

static func textura(clave: String) -> Texture2D:
	if clave.is_empty(): return null
	if not _texturas.has(clave):
		_texturas[clave] = load(RUTA + clave + ".svg")
	return _texturas[clave]

static func icono_accion(accion: StringName) -> Texture2D:
	return textura(clave_accion(accion))
