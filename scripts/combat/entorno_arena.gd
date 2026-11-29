extends RefCounted
static func aplicar(arena: Node3D, tipo: String, personalizado: PackedScene = null) -> void:
	var escenario = arena.get_node("Escenario")
	for n in escenario.get_children():
		if n.name != "PlataformaSuelo": n.hide()
	var ambiente = arena.get_node_or_null("AmbientacionViva")
	if ambiente:
		ambiente.hide()
		ambiente.process_mode = Node.PROCESS_MODE_DISABLED
	var decor := Node3D.new()
	decor.name = "EntornoLocal"
	escenario.add_child(decor)
	if personalizado:
		decor.add_child(personalizado.instantiate())
		return
	var cueva := tipo == "cueva"
	var interior := tipo == "casa"
	var suelo := StandardMaterial3D.new()
	var textura := "nordic_v1/cold_grass.png"
	if cueva: textura = "nordic_surfaces_v2/fractured_rock.png"
	elif interior: textura = "nordic_wood_v1/light_pine_planks.png"
	elif tipo == "ruinas": textura = "nordic_surfaces_v2/ruin_masonry.png"
	elif tipo == "pueblo": textura = "nordic_v1/dirt_path.png"
	suelo.albedo_texture = load("res://assets/sprites/environment/materials/" + textura)
	suelo.roughness = 1.0
	suelo.metallic_specular = 0.15
	suelo.uv1_triplanar = true
	suelo.uv1_scale = Vector3.ONE * 0.3
	suelo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	escenario.get_node("PlataformaSuelo").material_override = suelo
	iluminar(arena, tipo)
	if cueva:
		# Claridad de la entrada sobre la zona jugable, lejos del muro del fondo.
		var entrada := SpotLight3D.new()
		entrada.position = Vector3(-2.0, 6.0, 5.5)
		entrada.rotation_degrees = Vector3(-42.0, -15.0, 0.0)
		entrada.light_color = Color("#c9def2")
		entrada.light_energy = 1.4
		entrada.light_specular = 0.12
		entrada.spot_range = 15.0
		entrada.spot_attenuation = 0.55
		entrada.spot_angle = 41.0
		decor.add_child(entrada)
	if cueva or interior:
		var pared := CSGBox3D.new()
		pared.size = Vector3(90, 20, 2)
		pared.position = Vector3(0, 8, -16)
		var mat := suelo.duplicate()
		mat.albedo_texture = load("res://assets/sprites/environment/materials/nordic_surfaces_v2/" + ("cave_rock.png" if cueva else "cream_plaster.png"))
		pared.material = mat
		decor.add_child(pared)
	else:
		escenario.get_node("FondoSprite").show()
	var rng := RandomNumberGenerator.new()
	rng.seed = 251126
	for i in range(65 if tipo == "bosque" else (5 if interior else 19)):
		var x := -27.0 + (i % 19) * 3.0 + rng.randf_range(-0.8, 0.8)
		if tipo == "ruinas" and i % 3 != 0:
			continue
		if interior: x = -12.0 + i * 6.0
		var z := -10.0 - (i % 3) * 2.2 - (i / 19) * 3.0
		var ruta := "NordicProps/nordic_pine.tscn"
		if cueva: ruta = "NordicDecor/cave_stalagmites.tscn"
		elif interior: ruta = "NordicDecor/house_bookshelf.tscn"
		elif tipo == "ruinas": ruta = "NordicDecor/combat_broken_pillar.tscn"
		elif tipo == "pueblo": ruta = "NordicDecor/town_flower_planter.tscn"
		var objeto = load("res://scenes/world/Entities/" + ruta).instantiate()
		decor.add_child(objeto)
		objeto.position = Vector3(x,0,z)
		objeto.scale *= rng.randf_range(0.85, 1.2)
		objeto.scale *= 1.2 if cueva else (1.25 if tipo == "ruinas" else 1.0)
	if tipo == "pueblo":
		for x in [-13.0, 0.0, 13.0]:
			var casa = load("res://assets/models/nordic_houses/CasaEntramado.tscn").instantiate()
			decor.add_child(casa)
			casa.position = Vector3(x,0,-22)
			casa.scale = Vector3.ONE * 0.8
	if tipo in ["bosque", "ruinas"]:
		for i in range(14):
			var arbusto = load("res://scenes/world/Entities/NordicProps/dense_bush.tscn").instantiate()
			decor.add_child(arbusto)
			arbusto.position = Vector3(-24 + i * 3.5,0,-8 - rng.randf_range(0,4))
	if cueva or tipo == "ruinas":
		for x in [-8.0, 8.0]:
			var brasero = load("res://scenes/world/Entities/NordicDecor/combat_brazier.tscn").instantiate()
			brasero.position = Vector3(x,0,-5)
			var fuego := brasero.get_node("Resplandor") as OmniLight3D
			fuego.omni_range = 9.5 if cueva else 6.0
			fuego.light_energy = 1.8 if cueva else 1.05
			decor.add_child(brasero)


	_enriquecer(decor, tipo)
	# El follaje recortado recibe luz y proyecta la silueta, incluidos sus huecos.
	for visual: Sprite3D in decor.find_children("Visual", "Sprite3D", true, false):
		if visual.alpha_cut == SpriteBase3D.ALPHA_CUT_DISCARD:
			visual.shaded = true
			visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED

static func iluminar(arena: Node3D, tipo: String) -> void:
	var sol := arena.get_node("DireccionalLight3D") as DirectionalLight3D
	var camara := arena.get_node("CamaraCombate") as Camera3D
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = Color("#93abc1")
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	match tipo:
		"cueva":
			# Luz fría de la boca de la cueva y focos cálidos junto al suelo.
			ambiente.background_color = Color("#141d2b")
			_configurar_luz(sol, ambiente, Vector2(-31, -29), Color("#bbd8ef"), 0.42, Color("#7e9eba"), 0.19)
		"casa":
			_configurar_luz(sol, ambiente, Vector2(-37, 48), Color("#ffe6c7"), 0.62, Color("#b6bfc8"), 0.23)
		"pueblo":
			_configurar_luz(sol, ambiente, Vector2(-45, 35), Color("#fff0d9"), 0.87, Color("#b3c6d4"), 0.29)
		"ruinas":
			_configurar_luz(sol, ambiente, Vector2(-32, -52), Color("#fff0cf"), 0.90, Color("#adbed1"), 0.33)
		_:
			_configurar_luz(sol, ambiente, Vector2(-47, -32), Color("#fff4d8"), 0.79, Color("#adc8d3"), 0.31)
	camara.environment = ambiente

static func _configurar_luz(sol: DirectionalLight3D, ambiente: Environment, angulos: Vector2,
		color_directo: Color, energia: float, color_ambiente: Color, relleno: float) -> void:
	sol.rotation_degrees = Vector3(angulos.x, angulos.y, 0)
	sol.light_color = color_directo
	sol.light_energy = energia
	sol.shadow_opacity = 0.82
	sol.directional_shadow_max_distance = 55.0
	ambiente.ambient_light_color = color_ambiente
	ambiente.ambient_light_energy = relleno

static func _material(archivo: String, color := Color.WHITE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/sprites/environment/materials/" + archivo)
	m.albedo_color = color
	m.roughness = 1.0
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE * 0.4
	return m

static func _caja(p: Node3D, pos: Vector3, tam: Vector3, mat: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = tam
	n.mesh = mesh
	n.material_override = mat
	n.position = pos
	p.add_child(n)
	return n

static func _roca(p: Node3D, pos: Vector3, tam: Vector3, mat: Material) -> void:
	var n := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radial_segments = 7
	mesh.rings = 3
	mesh.radius = 0.5
	mesh.height = 1.0
	n.mesh = mesh
	n.material_override = mat
	n.scale = tam
	n.position = pos + Vector3(0, tam.y * 0.35, 0)
	n.rotation.y = pos.x * 0.71
	p.add_child(n)

static func _prop(p: Node3D, ruta: String, pos: Vector3, escala: float = 1.0) -> void:
	var n = load("res://scenes/world/Entities/" + ruta + ".tscn").instantiate()
	n.position = pos
	n.scale *= escala
	p.add_child(n)

static func _enriquecer(p: Node3D, tipo: String) -> void:
	# Local coordinates: the central combat lanes remain clear of geometry.
	var piedra := _material("nordic_surfaces_v2/fractured_rock.png", Color(0.8,0.86,0.88))
	var madera := _material("nordic_wood_v1/dark_oak_panels.png")
	var mamposteria := _material("nordic_surfaces_v2/ruin_masonry.png")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7391
	if tipo in ["bosque", "ruinas", "pueblo"]:
		for i in range(48):
			var pos := Vector3(rng.randf_range(-25,25),0,rng.randf_range(-18,-6))
			var rutas := ["grass_tuft", "wildflowers", "mossy_rock", "snow_bank"]
			var escala := rng.randf_range(0.7,1.25)
			if tipo == "pueblo" and i % 4 >= 2:
				# Rocas y nieve en los márgenes entre casas, detrás del mobiliario.
				var margen := i / 4
				pos.x = -26.0 + margen * 4.6
				pos.z = -18.0 if i % 4 == 2 else -16.7
				if i % 4 == 3:
					pos.x += 2.1
				escala *= 0.72
			_prop(p, "NordicProps/" + rutas[i % 4], pos, escala)
		var ambiente = load("res://scenes/world/Entities/AmbientSprites.tscn").instantiate()
		ambiente.hojas = 20
		ambiente.libelulas = 3
		ambiente.aves = 2
		ambiente.extension = Vector2(23,7)
		ambiente.position = Vector3(0,0,-9)
		p.add_child(ambiente)
	else:
		var ambiente = load("res://scenes/world/Entities/CaveAmbientSprites.tscn").instantiate()
		ambiente.gotas = 10 if tipo == "cueva" else 0
		ambiente.polvo = 22 if tipo == "cueva" else 10
		ambiente.fragmentos = 2 if tipo == "cueva" else 0
		ambiente.neblinas = 2 if tipo == "cueva" else 0
		ambiente.extension = Vector2(22,5)
		ambiente.altura = 6
		ambiente.position.z = -9
		p.add_child(ambiente)
	if tipo in ["cueva", "bosque"]:
		for i in range(18 if tipo == "cueva" else 7):
			var x := -25.0 + i * (3.0 if tipo == "cueva" else 8.0)
			_roca(p, Vector3(x,0,-12-rng.randf_range(0,4)), Vector3(rng.randf_range(3,5),rng.randf_range(5,9) if tipo == "cueva" else rng.randf_range(1,2.5),3), piedra)
		if tipo == "cueva":
			for i in range(16):
				_prop(p,"NordicDecor/cave_mushrooms",Vector3(rng.randf_range(-24,24),0,rng.randf_range(-12,-6)),rng.randf_range(0.8,1.5))
		else:
			for x in [-13.0, 15.0]:
				var tronco := MeshInstance3D.new()
				var cilindro := CylinderMesh.new()
				cilindro.top_radius = 0.45
				cilindro.bottom_radius = 0.6
				cilindro.height = 4
				cilindro.radial_segments = 9
				tronco.mesh = cilindro
				tronco.material_override = madera
				tronco.position = Vector3(x,0.55,-7)
				tronco.rotation = Vector3(0,0.25,PI/2)
				p.add_child(tronco)
	if tipo == "ruinas":
		# Tras el claro, el pórtico y la galería derruida recortan el bosque a distintas alturas.
		var arco := preload("res://assets/models/nordic_ruins/ArcoRuina_Doble.tscn")
		var muro := preload("res://assets/models/nordic_ruins/MuroRuina_Tramo.tscn")
		var pilar := preload("res://assets/models/nordic_ruins/PilarRoto_PuntaAlta.tscn")
		_pieza_ruina(p, arco, Vector3(-2.6, 0, -13), 1.42, -0.23)
		_pieza_ruina(p, muro, Vector3(1.8, 0, -14.3), 1.28, -0.35)
		_pieza_ruina(p, muro, Vector3(6.7, 0, -16.5), 1.42, -0.55)
		_pieza_ruina(p, pilar, Vector3(-7.3, 0, -8.5), 1.36, 0.5)
		_pieza_ruina(p, pilar, Vector3(8.1, 0, -10.4), 1.08, -0.3)
		for i in range(18):
			var punto := Vector3(-26 + i * 3 + rng.randf_range(-0.9,0.9), 0, rng.randf_range(-23,-18))
			_prop(p, "NordicProps/nordic_pine", punto, rng.randf_range(0.85,1.45))
		for x in [-15.0, 14.0]:
			for dx in [-2.0,2.0]:
				_caja(p,Vector3(x+dx,2.6,-11),Vector3(1.3,5.2,1.5),mamposteria)
				_caja(p,Vector3(x+dx,0.3,-11),Vector3(2,0.6,2),mamposteria)
			_caja(p,Vector3(x,5.25,-11),Vector3(5.5,1,1.6),mamposteria)
			_caja(p,Vector3(x,0.8,-15),Vector3(9,1.6,1.2),mamposteria)
		for i in range(12):
			_roca(p,Vector3(rng.randf_range(-24,24),0,rng.randf_range(-14,-7)),Vector3(1.3,0.7,1),piedra)
	if tipo == "pueblo":
		for x in [-18.0,-9.0,9.0,18.0]:
			_prop(p,"NordicDecor/town_bench",Vector3(x,0,-7),1.3)
			for dx in [-2.0,2.0]:
				_caja(p,Vector3(x+dx,1,-12),Vector3(0.25,2,0.25),madera)
			for y in [0.65,1.4]:
				_caja(p,Vector3(x,y,-12),Vector3(4.3,0.18,0.18),madera)
	if tipo == "casa":
		for x in [-21.0,-7.0,7.0,21.0]:
			_caja(p,Vector3(x,4,-14.5),Vector3(0.6,8,0.7),madera)
		_caja(p,Vector3(0,7,-14),Vector3(48,0.7,0.8),madera)
		for x in [-10.0,10.0]:
			_caja(p,Vector3(x,1.4,-7),Vector3(4,0.25,2),madera)
			for dx in [-1.6,1.6]:
				for dz in [-0.7,0.7]:
					_caja(p,Vector3(x+dx,0.65,-7+dz),Vector3(0.22,1.3,0.22),madera)
			_prop(p,"NordicDecor/house_firewood",Vector3(x+3,0,-10),1.5)
			var farol := preload("res://scenes/world/Entities/FarolInterior.tscn").instantiate() as Node3D
			farol.position = Vector3(x - signf(x) * 1.4, 1.84, -6.8)
			farol.scale = Vector3.ONE * 1.4
			var luz := farol.get_node("LuzCalida") as OmniLight3D
			luz.light_energy = 0.95
			luz.omni_range = 8.0
			p.add_child(farol)

static func _pieza_ruina(padre: Node3D, escena: PackedScene, lugar: Vector3, escala: float, giro: float) -> void:
	var pieza := escena.instantiate() as Node3D
	pieza.position = lugar
	pieza.rotation.y = giro
	pieza.scale = Vector3.ONE * escala
	padre.add_child(pieza)
