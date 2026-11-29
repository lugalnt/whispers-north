extends Node3D
## Standalone prologue: all actors/sets are cinematic copies, never gameplay NPCs.
signal terminada(saltada: bool)
signal plano_cambiado(nombre: String)
const P = preload("res://scripts/cinematics/opening_props.gd")
const HINTS = preload("res://scripts/ui/input_hints.gd")
const ASSETS := "res://assets/cinematics/opening_v1/"
const FLAG := &"cinematica.introduccion"
const PLANOS := ["llegada","estacionar","bajar","mudanza","anochecer","habitacion","dormir","vacio","bosque","llamada","entrar","siluetas","portal","cruzar","despertar","fin"]
const DURACIONES := [8.0,4.0,7.0,28.0,7.0,7.0,5.0,6.0,12.0,6.5,6.0,7.0,7.0,0.6,6.0,1.5]
const FINN_RUTA := [Vector3(-5.8,0.96,6.8),Vector3(-0.1,0.96,6.8),Vector3(1.3,0.96,3.2),Vector3(3,0.96,1.3)]
const ERLAND_RUTA := [Vector3(-6.8,1.05,7.6),Vector3(0.0,1.05,7.6),Vector3(1.2,1.05,3.0),Vector3(1.9,1.05,1.0)]
@export_range(0.1,30.0) var velocidad: float = 1.0
@export var iniciar_juego_al_terminar: bool = true
var activa := true
var plano := ""
var tiempo := 0.0
var indice := 0
var camara: Camera3D
var finn: AnimatedSprite3D
var erland: Sprite3D
var erland_pasos: Array[AtlasTexture] = []
var erland_pies: Array[float] = []
var dormido: Sprite3D
var sombra_finn: MeshInstance3D
var casa_finn: Node3D
var _pies_por_frame := {}
var _finn_andando := false
var _distancia_paso := 0.0
var pueblo: Node3D
var cuarto: Node3D
var bosque: Node3D
var caverna: Node3D
var coche: Node3D
var carroceria: Node3D
var polvo: Array[MeshInstance3D] = []
var destellos: Array[MeshInstance3D] = []
var vegetacion: Array[Sprite3D] = []
var hojas: Array[Sprite3D] = []
var musica: AudioStreamPlayer
var musica_sueno: AudioStreamPlayer
var ruedas: Array[Sprite3D] = []
var equipaje: Array[Node3D] = []
var entregadas: Array[Node3D] = []
var carga_finn: Node3D
var carga_erland: Node3D
var arboles: Array[Sprite3D] = []
var sombras: Array[AnimatedSprite3D] = []
var entrada: Node3D
var entrada_materiales: Array[ShaderMaterial] = []
var portal: Node3D
var suelo_sueno: ShaderMaterial
var ambiente: Environment
var sol: DirectionalLight3D
var capa: CanvasLayer
var negro: ColorRect
var subtitulo: Label
var pista: Label
var motor: AudioStreamPlayer
var atmosfera: AudioStreamPlayer
var efecto: AudioStreamPlayer
var pasos: AudioStreamPlayer
var _paso_t := 0.0
var _posicion_pasos := Vector3.ZERO
var _mando := false

func _ready() -> void:
	_crear_mundo()
	_crear_actores()
	_crear_ui()
	motor = _audio(ASSETS+"car_engine_loop.wav",-25)
	var engine := motor.stream.duplicate() as AudioStreamWAV
	engine.loop_mode = AudioStreamWAV.LOOP_FORWARD
	engine.loop_begin = 0
	engine.loop_end = engine.data.size()/2
	motor.stream = engine
	atmosfera = _audio("res://assets/audio/sugAmbience/2.-fuera casa campo bosque/sr/forest_treewind3.wav",-26)
	efecto = _audio("res://assets/audio/impactos_fisicos/Audio/golpe_pesado.ogg",-22)
	pasos = _audio("res://assets/audio/impactos_fisicos/Audio/footstep_wood_002.ogg",-25)
	musica = _audio("res://assets/audio/music/peritune/morning_snowfields.ogg",-21)
	musica.bus = "Music"
	musica_sueno = _audio("res://assets/audio/music/peritune/deep_frost_calling.ogg",-21)
	musica_sueno.bus = "Music"
	_cambiar_plano(0)

func _audio(path: String, volume: float) -> AudioStreamPlayer:
	var a := AudioStreamPlayer.new()
	a.stream = load(path)
	a.volume_db = volume
	a.bus = "SFX"
	add_child(a)
	return a

func _crear_mundo() -> void:
	var world := WorldEnvironment.new()
	ambiente = Environment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = Color("171f29")
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color("b9c8d0")
	ambiente.ambient_light_energy = 0.75
	world.environment = ambiente
	add_child(world)
	sol = DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-55,-30,0)
	sol.light_color = Color("ffe5b9")
	sol.light_energy = 0.65
	sol.shadow_enabled = true
	sol.shadow_opacity = 0.45
	add_child(sol)
	camara = Camera3D.new()
	camara.projection = Camera3D.PROJECTION_ORTHOGONAL
	camara.far = 90
	add_child(camara)
	camara.make_current()
	pueblo = Node3D.new()
	pueblo.name = "LlegadaAlPueblo"
	add_child(pueblo)
	var grass := P.material(P.BASE+"materials/nordic_v1/cold_grass.png")
	grass.uv1_scale = Vector3(12,12,12)
	P.box(pueblo,"Pradera",Vector3(0,-0.15,-10),Vector3(150,0.2,100),grass)
	var dirt := P.material(P.BASE+"materials/nordic_v1/dirt_path.png")
	dirt.uv1_scale = Vector3(12,3,1)
	P.box(pueblo,"Camino",Vector3(0,0,5),Vector3(65,0.04,5),dirt)
	P.box(pueblo,"AccesoCasa",Vector3(4,0.01,1),Vector3(3.2,0.04,5),dirt)
	for i in 4:
		var house: Node3D = load("res://scenes/world/Entities/CasaFinn.tscn" if i==0 else "res://assets/models/nordic_houses/CasaEntramado.tscn").instantiate()
		pueblo.add_child(house)
		house.position = Vector3(4,0,-4.4) if i==0 else Vector3(-15+i*13,0,-13)
		if i==0:
			casa_finn = house
			house.name = "CasaFinn"
			house.scale = Vector3.ONE*1.1
		if i>0: house.scale *= 0.8
	for i in 18:
		P.sprite(pueblo,P.BASE+"nordic_props_v1/nordic_pine.png",Vector3(-26+i*3.2,3.5,-17-(i%3)*1.8),7)
	var mountains := P.sprite(pueblo,P.BASE+"backgrounds/nordic_v1/snowy_mountain_panorama.png",Vector3(0,9,-38),26)
	mountains.modulate = Color("a7bcc7")
	for i in 12:
		var tree := _planta(pueblo,P.BASE+"trees/tree1.png",Vector3(-25+i*4.2,0,12.0+(i%3)),2.1+(i%3)*0.25)
		tree.modulate = Color("52726c")
	for i in 18:
		var leaf := P.sprite(pueblo,P.BASE+"house_ambient_v1/falling_leaf_green.png",Vector3.ZERO,0.16)
		hojas.append(leaf)
	for i in 12:
		P.sprite(pueblo,P.BASE+"nordic_props_v1/grass_tuft.png",Vector3(-16+i*3,0.32,1.6),0.64)
	P.sprite(pueblo,P.BASE+"nordic_decor_v1/town_bench.png",Vector3(9,0.8,-0.1),1.6)
	P.sprite(pueblo,P.BASE+"nordic_decor_v1/town_flower_planter.png",Vector3(9,0.55,-2),1.1)
	P.sprite(pueblo,P.BASE+"nordic_decor_v1/house_firewood.png",Vector3(0.2,0.55,-2),1.1)
	for i in 7:
		P.sprite(pueblo,P.BASE+"nordic_props_v1/mossy_rock.png",Vector3(-12+i*4,0.4,-7-(i%2)),0.8)
	_crear_coche()
	for i in 4:
		var crate: Node3D = load(ASSETS+"MovingCrate.tscn").instantiate()
		carroceria.add_child(crate)
		crate.scale = Vector3.ONE*0.8
		crate.position = Vector3(-1.2+(i%2)*0.9,2.57+(i/2)*0.544,0)
		equipaje.append(crate)
		var delivered: Node3D = load(ASSETS+"MovingCrate.tscn").instantiate()
		pueblo.add_child(delivered)
		delivered.scale = Vector3.ONE*0.8
		delivered.position = Vector3(2.4+(i%2)*0.9,0.04+(i/2)*0.544,0.4)
		delivered.hide()
		entregadas.append(delivered)
	# Reuse the real bedroom geometry without running house quests, player or audio.
	var house_copy: Node3D = load("res://scenes/world/World_House.tscn").instantiate()
	cuarto = house_copy.get_node("Cuarto")
	house_copy.remove_child(cuarto)
	_limpiar_decorado(cuarto)
	house_copy.free()
	add_child(cuarto)
	cuarto.position = Vector3(100,0,0)
	for light: OmniLight3D in cuarto.find_children("*","OmniLight3D",true,false):
		light.light_energy *= 0.5
	bosque = Node3D.new()
	bosque.name = "BosqueDelSueno"
	add_child(bosque)
	bosque.position.x = 200
	suelo_sueno = ShaderMaterial.new()
	suelo_sueno.shader = load(ASSETS+"dream_ground.gdshader")
	suelo_sueno.set_shader_parameter("ground_texture",load(P.BASE+"materials/nordic_v1/cold_grass.png"))
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(45,28)
	floor_mesh.mesh = plane
	floor_mesh.material_override = suelo_sueno
	bosque.add_child(floor_mesh)
	var species := ["nordic_props_v1/nordic_pine.png","trees/tree1.png","trees/tree1_snowy.png"]
	for row in 4:
		for col in 14:
			var front := row>=2
			var x := -16+col*2.0+sin(col*3.1+row)*0.5
			var z := (-5.2-row*4.0 if not front else 8.8+(row-2)*3.2)+sin(col*2.7)*0.4
			var height := (3.6 if front else 5.1)+fmod(col*0.7+row,1.2)
			var tree := _planta(bosque,P.BASE+species[(col+row)%3],Vector3(x,0,z),height)
			_material_aparicion(tree,Color("71858a"),row*17+col)
			arboles.append(tree)
	for i in 36:
		var path := "nordic_props_v1/dense_bush.png" if i%3==0 else ("nordic_props_v1/mossy_rock.png" if i%3==1 else "nordic_props_v1/grass_tuft.png")
		var plant := _planta(bosque,P.BASE+path,Vector3(-15+(i/2)*1.5,0,-2.8 if i%2==0 else 3.6),0.5+(i%3)*0.2)
		_material_aparicion(plant,Color("71858a"),i)
		vegetacion.append(plant)
	entrada = load(ASSETS+"DreamCaveEntrance.tscn").instantiate()
	bosque.add_child(entrada)
	entrada.position = Vector3(12,0,-3)
	for mesh: MeshInstance3D in entrada.find_children("*","MeshInstance3D",true,false):
		var old := mesh.material_override as StandardMaterial3D
		var mat := ShaderMaterial.new()
		mat.shader = load(ASSETS+"forest_reveal.gdshader")
		if old.albedo_texture: mat.set_shader_parameter("sprite_texture",old.albedo_texture)
		mat.set_shader_parameter("tint",old.albedo_color*Color(0.55,0.65,0.70))
		mat.set_shader_parameter("wind",0.0)
		mesh.material_override = mat
		entrada_materiales.append(mat)
	var spark_mat := P.material("",Color("b8e4d6"))
	spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for i in 16:
		var mote := P.box(bosque,"Destello%d"%i,Vector3.ZERO,Vector3(0.07,0.07,0.07),spark_mat)
		destellos.append(mote)
	caverna = Node3D.new()
	caverna.name = "CuevaDelSueno"
	add_child(caverna)
	caverna.position.x = 300
	var rock := P.material(P.BASE+"materials/nordic_surfaces_v2/cave_rock.png",Color("404f63"))
	rock.uv1_scale = Vector3(5,5,5)
	P.box(caverna,"Suelo",Vector3(0,-0.15,-3),Vector3(20,0.2,25),rock)
	for i in 14:
		var side := -1 if i%2==0 else 1
		var n := P.box(caverna,"Pared%d"%i,Vector3(side*(7.0+(i%3)*0.4),2.5,8-(i/2)*3),Vector3(3,5+(i%3),3.6),rock)
		n.rotation.z = side*0.13
	P.box(caverna,"Fondo",Vector3(0,3,-12),Vector3(17,6,1),rock)
	portal = load(ASSETS+"DreamPortal.tscn").instantiate()
	caverna.add_child(portal)
	portal.position.z = -8
	for i in 5:
		var shadow := AnimatedSprite3D.new()
		shadow.sprite_frames = load("res://assets/creatures/Coloso/combat/frames.tres" if i==4 else "res://data/combat/jarrito_frames.tres")
		shadow.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		shadow.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		shadow.modulate = Color("080d19")
		shadow.pixel_size = 0.025 if i==4 else 0.032
		caverna.add_child(shadow)
		shadow.position = Vector3(-3.8 if i%2==0 else 3.4,2.4 if i==4 else 1.0,3-i*2)
		shadow.play("idle")
		sombras.append(shadow)

func _limpiar_decorado(node: Node) -> void:
	node.set_script(null)
	if node is CSGShape3D: node.use_collision = false
	for child in node.get_children():
		if child is Area3D or child is CollisionObject3D:
			node.remove_child(child)
			child.free()
		else: _limpiar_decorado(child)

func _crear_coche() -> void:
	coche = Node3D.new()
	coche.name = "AutoMudanza"
	pueblo.add_child(coche)
	carroceria = Node3D.new()
	carroceria.name = "CarroceriaSuspension"
	coche.add_child(carroceria)
	var body := P.sprite(carroceria,"res://assets/sprites/ui/main_menu/Auto.png",Vector3(0,1.44,0),3.3)
	body.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	var crop := AtlasTexture.new()
	crop.atlas = body.texture
	crop.region = Rect2(0,90,1400,540)
	body.texture = crop
	body.pixel_size = 0.0046
	for x in [-1.794,1.89]:
		var wheel := P.sprite(coche,"res://assets/sprites/ui/main_menu/Llantas_Auto.png",Vector3(x,0.635,0.03),1.2)
		# Fixed-Y billboarding discards rotation.z; wheels must retain their local basis.
		wheel.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		ruedas.append(wheel)
	for i in 9:
		var dust := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radial_segments = 6
		mesh.rings = 3
		dust.mesh = mesh
		var mat := P.material("",Color(0.47,0.40,0.28,0.2))
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		dust.material_override = mat
		pueblo.add_child(dust)
		polvo.append(dust)

func _crear_actores() -> void:
	var player_copy: Node3D = load("res://scenes/player/player_32.tscn").instantiate()
	finn = AnimatedSprite3D.new()
	finn.sprite_frames = player_copy.get_node("Sprite2_5D").sprite_frames
	player_copy.free()
	finn.pixel_size = 0.06
	finn.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	finn.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	add_child(finn)
	finn.play("walk_side")
	finn.frame_changed.connect(_alinear_pies_finn)
	sombra_finn = MeshInstance3D.new()
	var disk := CylinderMesh.new()
	disk.top_radius = 0.30
	disk.bottom_radius = 0.30
	disk.height = 0.004
	disk.radial_segments = 16
	sombra_finn.mesh = disk
	var shadow_mat := P.material("",Color(0,0,0,0.24))
	shadow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sombra_finn.material_override = shadow_mat
	sombra_finn.scale.z = 0.65
	add_child(sombra_finn)
	erland = Sprite3D.new()
	erland.set_script(preload("res://scripts/world/erland_visual.gd"))
	erland.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	erland.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	add_child(erland)
	erland.set_process(false)
	for i in 8:
		var frame_tex := AtlasTexture.new()
		frame_tex.atlas = load(ASSETS+"erland_walk_v3.png")
		frame_tex.region = Rect2((i%4)*32,(i/4)*32,32,32)
		erland_pasos.append(frame_tex)
		var frame_image := frame_tex.get_image()
		if frame_image.is_compressed(): frame_image.decompress()
		erland_pies.append(frame_image.get_used_rect().end.y-32.0)
	for actor in [finn,erland]:
		var crate: Node3D = load(ASSETS+"MovingCrate.tscn").instantiate()
		add_child(crate)
		crate.scale *= 0.8
		if actor==finn: carga_finn=crate
		else: carga_erland=crate
	dormido = P.sprite(self,ASSETS+"finn_sleep_v2.png",Vector3.ZERO,1.5)
	dormido.hframes = 4
	dormido.pixel_size = 0.024
	dormido.shaded = false
	dormido.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	dormido.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD

func _planta(parent: Node3D, path: String, at: Vector3, height: float) -> Sprite3D:
	var tex := load(path) as Texture2D
	var img := tex.get_image()
	if img.is_compressed(): img.decompress()
	var atlas := AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = Rect2(img.get_used_rect())
	var tree := Sprite3D.new()
	tree.texture = atlas
	tree.pixel_size = height/atlas.get_height()
	tree.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	tree.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	parent.add_child(tree)
	tree.position = at+Vector3.UP*height/2
	return tree

func _material_aparicion(sprite: Sprite3D, color: Color, phase: float) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = load(ASSETS+"forest_reveal.gdshader")
	# Shader UVs reference the full source texture, matching Sprite3D's atlas UVs.
	mat.set_shader_parameter("sprite_texture",(sprite.texture as AtlasTexture).atlas)
	mat.set_shader_parameter("tint",color)
	mat.set_shader_parameter("phase",phase)
	sprite.material_override = mat

func _crear_ui() -> void:
	capa = CanvasLayer.new()
	capa.layer = 130
	add_child(capa)
	var ui := Control.new()
	capa.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for bottom in [false,true]:
		var bar := ColorRect.new()
		bar.color = Color("080d12")
		ui.add_child(bar)
		bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE if bottom else Control.PRESET_TOP_WIDE)
		if bottom: bar.offset_top = -100
		else: bar.offset_bottom = 42
	subtitulo = Label.new()
	ui.add_child(subtitulo)
	subtitulo.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	subtitulo.offset_top = -88
	subtitulo.offset_bottom = -12
	subtitulo.offset_left = 45
	subtitulo.offset_right = -45
	subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	subtitulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitulo.add_theme_font_size_override("font_size",23)
	subtitulo.add_theme_color_override("font_color",Color("e5dfce"))
	pista = Label.new()
	ui.add_child(pista)
	pista.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	pista.offset_right = -24
	pista.offset_top = 8
	pista.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_pista()
	negro = ColorRect.new()
	ui.add_child(negro)
	negro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	negro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	negro.color = Color(0,0,0,0)

func _pista() -> void:
	pista.text = "%s · Saltar introducción" % HINTS.accion(&"ui_cancel",_mando)

func _encuadrar(target: Vector3, offset: Vector3, size: float) -> void:
	camara.position = target+offset
	camara.look_at(target)
	camara.size = size

func _cambiar_plano(next: int) -> void:
	indice = next
	plano = PLANOS[indice]
	tiempo = 0
	_paso_t = 0
	pueblo.visible = indice<=4
	cuarto.visible = indice in [5,6,14,15]
	bosque.visible = indice>=7 and indice<=10
	caverna.visible = indice>=11 and indice<=13
	finn.visible = indice>=2 and indice not in [6,14,15]
	erland.visible = indice>=2 and indice<=4
	dormido.visible = indice in [6,14,15]
	carga_finn.visible = false
	carga_erland.visible = false
	finn.flip_h = false
	finn.play("walk_side")
	finn.pause()
	finn.frame = 0
	erland._vista = -1
	erland._mostrar(1)
	erland.flip_h = false
	negro.color = Color(0,0,0,0)
	camara.projection = Camera3D.PROJECTION_PERSPECTIVE if indice<=4 else Camera3D.PROJECTION_ORTHOGONAL
	camara.fov = 44
	ambiente.background_color = Color("171f29") if indice<7 else Color.BLACK
	ambiente.ambient_light_energy = 0.75 if indice<7 or indice>=14 else 0.48
	sol.light_energy = 0.65 if indice<5 else 0.18
	if indice>1: motor.stop()
	match plano:
		"llegada":
			subtitulo.text = "Erland: Ya llegamos, Finn. Esa es nuestra nueva casa."
			motor.play()
			atmosfera.play()
			musica.play()
			musica_sueno.stop()
		"estacionar": subtitulo.text = ""
		"bajar":
			subtitulo.text = "Finn: Se siente distinto a como lo imaginaba."
			efecto.stream = load("res://assets/audio/sfx/snd_dooropen.wav")
			efecto.pitch_scale = 1
			efecto.play()
		"mudanza": subtitulo.text = "Erland: Primero las cajas. Mañana habrá tiempo para explorar."
		"anochecer": subtitulo.text = "Unas horas después…"
		"habitacion":
			atmosfera.stop()
			subtitulo.text = "Finn: Creo que lo demás puede esperar hasta mañana."
		"dormir": subtitulo.text = ""
		"vacio":
			subtitulo.text = ""
			atmosfera.stream = load(ASSETS+"dream_call.wav")
			atmosfera.volume_db = -23
			atmosfera.play()
			musica.stop()
			musica_sueno.play()
		"bosque": subtitulo.text = "Finn: ¿Dónde estoy…?"
		"llamada": subtitulo.text = "Finn: Esa cueva… Siento que algo me llama desde dentro."
		"entrar": subtitulo.text = ""
		"siluetas":
			subtitulo.text = "Finn: ¿Hay alguien ahí?"
			atmosfera.play()
		"portal": subtitulo.text = "Finn: Es como si quisiera que lo cruzara…"
		"cruzar": subtitulo.text = ""
		"despertar":
			atmosfera.stop()
			musica_sueno.stop()
			musica.play()
			efecto.stream = load("res://assets/audio/impactos_fisicos/Audio/golpe_pesado.ogg")
			efecto.pitch_scale = 0.7
			efecto.play()
			subtitulo.text = "Finn: ¡Ah!… Solo fue un sueño."
		"fin": subtitulo.text = ""
	_muestrear(0)
	_posicion_pasos = finn.position
	plano_cambiado.emit(plano)

func _process(delta: float) -> void:
	if not activa: return
	tiempo += delta*velocidad
	var t := clampf(tiempo/DURACIONES[indice],0,1)
	_muestrear(t)
	if _finn_andando and finn.visible:
		var distance := _posicion_pasos.distance_to(finn.position)
		if distance<3: _paso_t+=distance
		if _paso_t>=0.70:
			_paso_t = fmod(_paso_t,0.70)
			pasos.play()
	_posicion_pasos = finn.position
	if plano in ["llegada","estacionar"] and not motor.playing: motor.play()
	if t>=1:
		if indice+1<PLANOS.size(): _cambiar_plano(indice+1)
		else: finalizar(false)

func _caminar(from: Vector3, to: Vector3, t: float, anim := "walk_side") -> void:
	finn.position = from.lerp(to,t)
	finn.play(anim)
	finn.speed_scale = 0.0
	_distancia_paso = from.distance_to(to)*t
	finn.frame = int(_distancia_paso/0.35)%finn.sprite_frames.get_frame_count(anim)
	_finn_andando = t>0 and t<1
	finn.flip_h = to.x<from.x
	_alinear_pies_finn()
	if not _finn_andando:
		finn.frame=0
		finn.pause()

func _alinear_pies_finn() -> void:
	var key := String(finn.animation)+str(finn.frame)
	if not _pies_por_frame.has(key):
		var tex := finn.sprite_frames.get_frame_texture(finn.animation,finn.frame)
		var img := tex.get_image()
		if img.is_compressed(): img.decompress()
		_pies_por_frame[key] = img.get_used_rect().end.y-img.get_height()/2.0
	finn.offset.y = float(_pies_por_frame[key])-0.96/finn.pixel_size

func _longitud_ruta(points: Array) -> float:
	var length := 0.0
	for i in range(1,points.size()): length+=points[i-1].distance_to(points[i])
	return length

func _punto_ruta(points: Array, t: float) -> Vector3:
	var distance := _longitud_ruta(points)*clampf(t,0,1)
	for i in range(1,points.size()):
		var segment: float = points[i-1].distance_to(points[i])
		if distance<=segment: return points[i-1].lerp(points[i],distance/segment)
		distance-=segment
	return points[-1]

func _caminar_ruta(points: Array, t: float, backward := false) -> void:
	var at := 1.0-t if backward else t
	var p := _punto_ruta(points,at)
	var next := _punto_ruta(points,clampf(at+(-0.01 if backward else 0.01),0,1))
	var direction := next-p
	if direction.length_squared()<0.00001:
		direction = p-_punto_ruta(points,clampf(at+(0.01 if backward else -0.01),0,1))
	var animation := "walk_side"
	if absf(direction.z)>absf(direction.x)*1.6: animation="walk_up" if direction.z<0 else "walk_down"
	elif absf(direction.z)>absf(direction.x)*0.35: animation="walk_up_side" if direction.z<0 else "walk_down_side"
	_caminar(points[0],points[-1],t,animation)
	finn.position = p
	finn.flip_h = direction.x<0
	_distancia_paso = _longitud_ruta(points)*t
	finn.frame = int(_distancia_paso/0.35)%4 if t>0 and t<1 else 0
	_alinear_pies_finn()

func _mudanza(t: float) -> void:
	# The first delivery returns around the bumper. The last delivery stays at home.
	var seconds := t*DURACIONES[3]
	var cycle := 0 if seconds<17.0 else 1
	var local := seconds if cycle==0 else seconds-17.0
	var returning := cycle==0 and local>=10.0
	var progress := clampf((local-10.0)/7.0,0,1) if returning else clampf((local-1.2)/7.0,0,1)
	var at := 1.0-progress if returning else progress
	_caminar_ruta(FINN_RUTA,progress,returning)
	erland.position = _punto_ruta(ERLAND_RUTA,at)
	var moving := progress>0 and progress<1
	if not moving:
		finn.pause()
		finn.frame=0
		_finn_andando=false
	for i in 4:
		equipaje[i].visible = cycle==0 and i<2
		entregadas[i].visible = i<cycle*2
	for who in 2:
		var carried := carga_finn if who==0 else carga_erland
		var actor: Node3D = finn if who==0 else erland
		var source_index := (2 if cycle==0 else 0)+who
		var target_index := cycle*2+who
		var hand: Vector3 = actor.position+Vector3(0.28,-0.16,0.48)
		carried.visible = local<9.4
		carried.rotation.z = 0
		if local<1.2:
			carried.position = equipaje[source_index].global_position.lerp(hand,smoothstep(0,1.2,local))
		elif local<8.2: carried.position=hand
		elif local<9.4:
			carried.position = hand.lerp(entregadas[target_index].global_position,smoothstep(8.2,9.4,local))
		else: entregadas[target_index].show()
	_paso_erland(local<9.4,returning,moving,_longitud_ruta(ERLAND_RUTA)*progress)

func _paso_erland(carry: bool, left: bool, walking: bool, distance := 0.0) -> void:
	# Same four-frame, distance-driven cadence as Finn; no bobbing or whole-body tilt.
	var frame_index := (int(distance/0.35)%4 if walking else 0)+(4 if carry else 0)
	erland.texture = erland_pasos[frame_index]
	erland.pixel_size = 0.065625
	erland.offset.y = erland_pies[frame_index]
	erland.flip_h = left

func _ambiente_animado(t: float) -> void:
	# Local, deterministic motion also works when previewing an individual shot.
	for i in hojas.size():
		var u := fmod(tiempo*0.16+i*0.19,1.0)
		hojas[i].position = Vector3(-13+i*1.5+sin(u*TAU+i)*1.2,4.0*(1-u),1.6+cos(i)*2)
		hojas[i].rotation.z = u*TAU+i
	for i in polvo.size():
		polvo[i].visible = indice<2
		if indice<2:
			var u := fmod(tiempo*0.8+i/9.0,1.0)
			polvo[i].position = coche.position+Vector3(-2-u*2.6,0.15+u*0.45,0.3)
			polvo[i].scale = Vector3.ONE*(0.15+u*0.55)
			(polvo[i].material_override as StandardMaterial3D).albedo_color.a = (1-u)*0.20*(1.0-t if indice==1 else 1.0)
	if indice<=4:
		musica.volume_db = -21.0+(-35.0*t if indice==4 else 0.0)
	elif indice in [5,6]: musica.volume_db = -30.0-35.0*t if indice==6 else -30.0
	elif indice>=7 and indice<=13: musica_sueno.volume_db = lerpf(-35,-19,clampf(t*3,0,1)) if indice==7 else -19.0
	elif indice>=14: musica.volume_db = lerpf(-35,-24,t)

func _muestrear(t: float) -> void:
	var smooth := t*t*(3-2*t)
	_finn_andando=false
	finn.rotation.z = 0
	erland.rotation.z = 0
	match plano:
		"llegada", "estacionar", "bajar", "mudanza", "anochecer":
			_encuadrar(Vector3(0,1,0),Vector3(0,10,26),18)
			coche.position = Vector3(-4.5,0,5)
			for i in 4:
				equipaje[i].visible = indice<3
				entregadas[i].visible = indice>=4
			if plano=="llegada":
				_encuadrar(Vector3(lerpf(-9,-2,t),1,0),Vector3(0,10,26),18)
				coche.position.x = lerpf(-21,-8,t)
				negro.color.a = maxf(0,1-t*4)
			elif plano=="estacionar":
				coche.position.x = lerpf(-8,-4.5,1-pow(1-t,3))
				_encuadrar(Vector3(lerpf(-2,0,smooth),1,0),Vector3(0,10,26),18)
			carroceria.position.y = 0
			carroceria.rotation.z = 0
			if indice<2:
				var speed := 1.0 if indice==0 else pow(1-t,2)
				for wheel in ruedas: wheel.rotation.z = -(coche.position.x+21)/0.60
				carroceria.position.y = sin(tiempo*16)*0.035*speed
				carroceria.rotation.z = sin(tiempo*8)*0.008*speed-sin(t*PI)*0.015*(1 if indice==1 else 0)
				motor.pitch_scale = 0.85+speed*0.28
				motor.volume_db = -25-10*(1-speed)
			elif plano=="bajar":
				var exit_t := clampf(t/0.40,0,1)
				_caminar(Vector3(-3.9,0.96,6.5),FINN_RUTA[0],exit_t)
				erland.position = Vector3(-5.8,1.05,6.5).lerp(ERLAND_RUTA[0],exit_t)
				_paso_erland(false,true,exit_t<1,exit_t*1.49)
				if exit_t>=1:
					finn.flip_h=false
					finn.frame=0
					_paso_erland(false,false,false)
			elif plano=="mudanza":
				_mudanza(t)
			elif plano=="anochecer":
				var entry_t := smoothstep(0.1,0.72,t)
				var home_path := [FINN_RUTA[-1],Vector3(4.4,0.96,1.3),Vector3(4.4,0.96,0.2),Vector3(4,1.268,-0.55),Vector3(4,1.268,-1.5)]
				_caminar_ruta(home_path,entry_t)
				var father_t := smoothstep(0.22,0.88,t)
				erland.position = _punto_ruta([ERLAND_RUTA[-1],Vector3(1.9,1.05,1.6),Vector3(4.4,1.05,1.6),Vector3(4.4,1.05,0.2),Vector3(4,1.358,-0.55),Vector3(4,1.358,-1.5)],father_t)
				_paso_erland(false,false,father_t>0 and father_t<1,father_t*4.1)
				finn.visible = entry_t<1
				erland.visible = father_t<1
				sol.light_energy = lerpf(0.65,0.05,t)
				ambiente.ambient_light_energy = lerpf(0.75,0.25,t)
				negro.color.a = smoothstep(0.78,1.0,t)
		"habitacion", "dormir", "despertar", "fin":
			_encuadrar(Vector3(98.8,1,-1.4),Vector3(0,3.6,6),5.4)
			dormido.position = Vector3(96.95,1.40,-1.9)
			dormido.frame = 0
			if plano=="habitacion":
				_caminar(Vector3(101.4,0.96,0.1),Vector3(97.5,0.96,-0.1),clampf(t/0.65,0,1))
				negro.color.a = maxf(0,1-t*4)
			elif plano=="dormir":
				dormido.frame = int(tiempo*1.4)%2
				negro.color.a = clampf((t-0.45)/0.55,0,1)
			elif plano=="despertar":
				dormido.frame = 2 if t<0.6 else 3
				dormido.position.y += sin(t*PI*2)*0.08*exp(-t*4)
				negro.color = Color(0.75,0.86,0.85,maxf(0,0.45-t*3))
				_encuadrar(Vector3(98.5,1,-1.4),Vector3(sin(t*40)*0.05*exp(-t*8),3.6,6),lerpf(4.8,5.4,smooth))
			elif plano=="fin":
				dormido.frame = 3
				negro.color.a = t
		"vacio", "bosque", "llamada", "entrar":
			var walk_t := t if plano=="bosque" else (0.0 if plano=="vacio" else 1.0)
			var x := lerpf(-8,8,walk_t)
			_caminar(Vector3(192,0.96,0),Vector3(208,0.96,0),walk_t)
			_encuadrar(Vector3(lerpf(190,208,walk_t),1,0),Vector3(0,10,15),15)
			var reveal := x+5.0 if plano!="vacio" else -100.0
			if plano=="bosque": reveal = lerpf(-15.0,x+5.0,clampf(t*5,0,1))
			if plano in ["llamada","entrar"]: reveal = 19
			suelo_sueno.set_shader_parameter("reveal_x",reveal)
			for tree: Sprite3D in arboles+vegetacion:
				var amount := smoothstep(0,5,reveal-tree.position.x)
				tree.visible = amount>0.01
				(tree.material_override as ShaderMaterial).set_shader_parameter("reveal",amount)
			entrada.visible = plano in ["llamada","entrar"]
			var cave_reveal := smoothstep(0,0.5,t) if plano=="llamada" else 1.0
			for mat in entrada_materiales: mat.set_shader_parameter("reveal",cave_reveal)
			for i in destellos.size():
				destellos[i].visible = entrada.visible and (plano=="entrar" or t>0.15)
				var u := fmod(tiempo*0.36+i/16.0,1.0)
				destellos[i].position = Vector3(12-u*4,1.4+sin(u*PI)*1.2+sin(i*3)*0.5,-2.5+u*3.0)
				destellos[i].scale = Vector3.ONE*maxf(0.05,sin(u*PI)*1.8)
			if plano=="vacio":
				_caminar(Vector3(186,0.96,0),Vector3(192,0.96,0),t)
				_encuadrar(Vector3(190,1,0),Vector3(0,10,15),15)
				negro.color.a = maxf(0,1-t*3)
			elif plano=="llamada":
				finn.pause()
				finn.rotation.z = sin(tiempo*2)*0.008
				_encuadrar(Vector3(lerpf(208,210,smooth),1,lerpf(0,-1,smooth)),Vector3(0,10,15),15-t)
			elif plano=="entrar":
				_caminar_ruta([Vector3(208,0.96,0),Vector3(210,0.96,-0.35),Vector3(212,0.96,-2.8)],clampf((t-0.10)/0.78,0,1))
				_encuadrar(Vector3(210,1,-1),Vector3(0,10,15),14)
				negro.color.a = smoothstep(0.82,1,t)
		"siluetas", "portal", "cruzar":
			_encuadrar(Vector3(300,1.7,-3),Vector3(0,5,17),13)
			for i in sombras.size():
				sombras[i].visible = plano!="siluetas" or t>i*0.15
			if plano=="siluetas":
				_caminar(Vector3(300,0.96,6),Vector3(300,0.96,1),t,"walk_up")
				negro.color.a = maxf(0,1-t*4)
			elif plano=="portal":
				_caminar(Vector3(300,0.96,1),Vector3(300,0.96,-6.5),t,"walk_up")
				_encuadrar(Vector3(300,1.7,-3).lerp(Vector3(300,2,-6),smooth),Vector3(0,5,17).lerp(Vector3(0,4,13),smooth),lerpf(13,9,smooth))
			else:
				# Wake upon reaching the threshold; Finn never crosses the portal.
				finn.position = Vector3(300,0.96,-6.5)
				finn.play("walk_up")
				finn.pause()
				_encuadrar(Vector3(300,2.4,-7),Vector3(0,2.5,10),8)
				negro.color = Color(0.75,0.86,0.85,smooth*0.75)
			var mat := portal.get_node("Velo").material_override as ShaderMaterial
			mat.set_shader_parameter("pulse",smooth if plano=="cruzar" else 0.0)
	_ambiente_animado(t)
	_alinear_pies_finn()
	sombra_finn.visible = finn.visible and plano!="vacio"
	sombra_finn.position = finn.position-Vector3(0,0.94,0)

func _input(event: InputEvent) -> void:
	if not activa or event.is_echo(): return
	HINTS.registrar(event)
	if event is InputEventJoypadButton: _mando=true
	elif event is InputEventKey or event is InputEventMouseButton: _mando=false
	_pista()
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		finalizar(true)

func finalizar(saltada: bool) -> void:
	if not activa: return
	activa=false
	for audio in [motor,atmosfera,efecto,pasos,musica,musica_sueno]: audio.stop()
	terminada.emit(saltada)
	if iniciar_juego_al_terminar:
		var gs := get_node("/root/GameState")
		gs.marcar_progreso(FLAG)
		gs.preparar_transicion("Llegada_Cama",Vector3.ZERO,"Camera1")
		get_tree().change_scene_to_file.call_deferred(gs.ESCENA_CASA)
