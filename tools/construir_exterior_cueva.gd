extends SceneTree
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var raiz := Node3D.new()
	raiz.name = "ExteriorCuevaNatural"
	var roca: StandardMaterial3D = load("res://assets/sprites/environment/materials/nordic_surfaces_v2/fractured_rock.tres").duplicate()
	roca.uv1_triplanar = true
	roca.uv1_scale = Vector3.ONE * 0.45
	roca.albedo_color = Color(0.71,0.75,0.73)
	var interior: StandardMaterial3D = roca.duplicate()
	interior.albedo_color = Color(0.29,0.33,0.32)
	# Contorno en Y/Z: base izquierda, arco desigual y base derecha.
	var borde := [Vector2(-2.05,-0.15),Vector2(-2.15,1.5),Vector2(-1.75,2.95),Vector2(-0.85,3.65),Vector2(0.25,3.85),Vector2(1.4,3.25),Vector2(2.0,2.1),Vector2(2.05,-0.15)]
	var silueta := [Vector2(-6.8,-0.25),Vector2(-6.0,3.3),Vector2(-4.3,6.1),Vector2(-2.5,7.8),Vector2(0.0,8.3),Vector2(3.4,6.7),Vector2(5.8,3.9),Vector2(6.5,-0.25)]
	var frente: Array[Vector3] = []
	var fuera: Array[Vector3] = []
	var fondo: Array[Vector3] = []
	for i in borde.size():
		frente.append(Vector3(49.5 + sin(i*2.1)*0.18,borde[i].y,4.3+borde[i].x))
		fuera.append(Vector3(51.0 + sin(i*1.7)*0.7,silueta[i].y,4.3+silueta[i].x))
		fondo.append(Vector3(55.9,silueta[i].y*0.72,4.3+silueta[i].x*0.9))
	var caras := SurfaceTool.new()
	caras.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(borde.size()-1):
		quad(caras,frente[i],fuera[i],fuera[i+1],frente[i+1])
		quad(caras,fuera[i],fondo[i],fondo[i+1],fuera[i+1])
	mesh(raiz,"MacizoRocoso",caras,roca,true)
	var tunel := SurfaceTool.new()
	tunel.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(borde.size()-1):
		quad(tunel,frente[i],frente[i+1],Vector3(54.5,borde[i+1].y*0.85,4.3+borde[i+1].x*0.8),Vector3(54.5,borde[i].y*0.85,4.3+borde[i].x*0.8))
	mesh(raiz,"ParedesInterior",tunel,interior,true)
	var oscuro := StandardMaterial3D.new()
	oscuro.albedo_color = Color(0.025,0.035,0.033)
	oscuro.roughness = 1
	oscuro.cull_mode = BaseMaterial3D.CULL_DISABLED
	var tapa := SurfaceTool.new()
	tapa.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(borde.size()-1):
		tri(tapa,Vector3(54.55,1.2,4.3),Vector3(54.55,borde[i].y,4.3+borde[i].x),Vector3(54.55,borde[i+1].y,4.3+borde[i+1].x))
	mesh(raiz,"OscuridadProfunda",tapa,oscuro,false)
	# Pedregal lateral: nunca invade el eje de llegada ni el trigger.
	var posiciones := [Vector3(48.9,0.35,0.2),Vector3(49.5,0.6,-0.8),Vector3(50.1,1.1,-1.7),Vector3(48.7,0.24,8.2),Vector3(49.8,0.6,9.4),Vector3(51.2,0.95,10.0),Vector3(47.9,0.12,0.8),Vector3(48.0,0.13,7.6)]
	for z in [-17.8,-14.6,-11.2,-8.4,-5.1,-1.7,8.4,11.4,14.9,18.5]:
		posiciones.append(Vector3(46.8+sin(z)*0.25, 0.7+absf(sin(z*1.2))*0.45,z))
	for i in posiciones.size():
		var piedra := MeshInstance3D.new()
		piedra.name = "PiedraBase%d" % i
		var esfera := SphereMesh.new()
		esfera.radial_segments = 7
		esfera.rings = 3
		piedra.mesh = esfera
		piedra.material_override = roca
		piedra.position = posiciones[i]
		var alto: float = posiciones[i].y+0.15
		piedra.scale = Vector3(alto*2.8,alto,alto*2.3)
		piedra.rotation = Vector3(0.1,sin(i*3.0),0.2)
		raiz.add_child(piedra)
		piedra.owner = raiz
		piedra.create_trimesh_collision()
		for hijo in piedra.get_children():
			hijo.owner = raiz
			for nieto in hijo.get_children(): nieto.owner = raiz
	var escena := PackedScene.new()
	escena.pack(raiz)
	var err := ResourceSaver.save(escena,"res://scenes/world/Entities/ExteriorCuevaNatural.tscn")
	print("EXTERIOR GUARDADO: ",err)
	raiz.free()
	quit(err)
func tri(st: SurfaceTool,a:Vector3,b:Vector3,c:Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
func quad(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3) -> void:
	tri(st,a,b,c)
	tri(st,a,c,d)
func mesh(raiz:Node3D,nombre:String,st:SurfaceTool,mat:Material,colision:bool) -> void:
	st.generate_normals()
	var visual := MeshInstance3D.new()
	visual.name = nombre
	visual.mesh = st.commit()
	visual.material_override = mat
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	raiz.add_child(visual)
	visual.owner = raiz
	if colision:
		visual.create_trimesh_collision()
		for hijo in visual.get_children():
			hijo.owner = raiz
			for nieto in hijo.get_children(): nieto.owner = raiz

