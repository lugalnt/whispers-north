extends SceneTree

const ICONOS = preload("res://scripts/ui/qte_playstation.gd")
const HINTS = preload("res://scripts/ui/input_hints.gd")
class VistaPS extends ComandoAccion:
	var familia_prueba := "ps"
	func _familia_mando() -> String: return familia_prueba

var fallos := 0
func _initialize() -> void: ejecutar.call_deferred()
func comprobar(ok: bool, mensaje: String) -> void:
	if not ok:
		fallos += 1
		push_error(mensaje)

func ejecutar() -> void:
	for nombre in ["Sony DualSense", "PS4 Controller", "DualShock 4", "PlayStation 5"]:
		comprobar(HINTS.familia(nombre) == "ps", "Identificación: " + nombre)
	comprobar(HINTS.familia("Xbox Controller") == "xbox", "Xbox conserva su familia")
	for i in range(4):
		comprobar(ICONOS.clave_boton(i) == ["cross", "circle", "square", "triangle"][i], "Orden físico de botones")
	comprobar(ICONOS.clave_eje(4, 1) == "l2" and ICONOS.clave_eje(5, 1) == "r2", "Gatillos por eje")
	comprobar(ICONOS.clave_eje(0, -1) == "lstick_left" and ICONOS.clave_eje(3, 1) == "rstick_down", "Stick y dirección")
	comprobar(ICONOS.clave_boton(99).is_empty(), "Botón desconocido conserva fallback textual")
	comprobar(ICONOS.clave_accion(&"interact") == "cross", "QTE principal sigue el Input Map")
	comprobar(ICONOS.clave_accion(&"vision_magica") == "triangle", "Otra acción resuelve su propio binding")
	comprobar(ICONOS.clave_accion(&"move_up") == "lstick_up", "Secuencia respeta primer binding del Input Map")
	root.size = Vector2i(1000, 700)
	root.content_scale_size = Vector2i(1000, 700)
	var fondo := ColorRect.new()
	fondo.color = Color("17232c")
	fondo.size = Vector2(1000, 700)
	root.add_child(fondo)
	var titulo := Label.new()
	titulo.text = "QTE · PlayStation / Whispers of the North"
	titulo.position = Vector2(35, 15)
	titulo.add_theme_font_size_override("font_size", 24)
	root.add_child(titulo)
	var nombres := ["cross", "circle", "square", "triangle", "l1", "r1", "l2", "r2", "l3", "r3", "dpad_up", "dpad_right", "dpad_down", "dpad_left", "lstick_up", "lstick_right", "lstick_down", "lstick_left", "rstick_up", "rstick_right", "rstick_down", "rstick_left"]
	var preparar := VistaPS.new()
	root.add_child(preparar)
	for i in nombres.size():
		var tex := ICONOS.textura(nombres[i])
		comprobar(tex != null and tex.get_size() == Vector2(32, 32), "Asset 32 × 32: " + nombres[i])
		var pos := Vector2(65 + (i % 8) * 122, 78 + (i / 8) * 100)
		var base := TextureRect.new()
		base.texture = ComandoAccion._atlas_qte["base"]
		base.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		base.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		base.position = pos
		base.size = Vector2(64, 64)
		root.add_child(base)
		var simbolo := TextureRect.new()
		simbolo.texture = tex
		simbolo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		simbolo.position = pos + Vector2(10, 10)
		simbolo.size = Vector2(44, 44)
		root.add_child(simbolo)
		var label := Label.new()
		label.text = nombres[i]
		label.position = pos + Vector2(-14, 65)
		label.add_theme_font_size_override("font_size", 13)
		root.add_child(label)
	var q := VistaPS.new()
	root.add_child(q)
	# Eventos duplicados del mapa real; nunca se agregan bindings de prueba.
	for evento in InputMap.action_get_events(&"interact"):
		if evento is InputEventJoypadButton:
			q._input(evento.duplicate())
	comprobar(q._icono_accion(&"interact") == ICONOS.textura("cross"), "PlayStation dibuja cruz")
	q.familia_prueba = "xbox"
	comprobar(q._icono_accion(&"interact") == null, "Xbox conserva etiqueta")
	q.familia_prueba = "ps"
	for evento in InputMap.action_get_events(&"interact"):
		if evento is InputEventKey:
			q._input(evento.duplicate())
			break
	comprobar(q._icono_accion(&"interact") == null and not q._usando_mando, "Teclado recupera su etiqueta")
	for evento in InputMap.action_get_events(&"move_up"):
		if evento is InputEventJoypadMotion:
			var ruido: InputEventJoypadMotion = evento.duplicate()
			ruido.axis_value = 0.05
			q._input(ruido)
	comprobar(not q._usando_mando, "Ruido del stick no cambia el dispositivo")
	q._usando_mando = true
	q._activo = true
	q._impacto = 1.0
	q._antes = 0.2
	q._t = 0.9
	q._centro = Vector2(210, 470)
	q.queue_redraw()
	var sec := VistaPS.new()
	root.add_child(sec)
	sec._usando_mando = true
	sec._activo = true
	sec._es_secuencia = true
	sec._secuencia_acciones = [&"move_up", &"move_right", &"move_down", &"move_left", &"interact"]
	sec._indice_secuencia = 1
	sec._impacto = 1.0
	sec._antes = 0.2
	sec._t = 0.85
	sec._centro = Vector2(650, 470)
	sec.queue_redraw()
	var nota := Label.new()
	nota.text = "Tamaño real: QTE individual y secuencia\nLa base y el anillo son los del juego; los símbolos tienen fondo transparente."
	nota.position = Vector2(80, 575)
	root.add_child(nota)
	if DisplayServer.get_name() != "headless":
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://assets/sprites/ui/playstation_qte_v1/preview.png")
	print("QTE PLAYSTATION: 22 assets, familias, Input Map, teclado/mando y secuencia; fallos=", fallos)
	quit(1 if fallos else 0)
