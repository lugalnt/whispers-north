extends SceneTree
const DIR = "res://assets/creatures/Coloso/"
var stone: StandardMaterial3D
var dark: StandardMaterial3D
var crystal: StandardMaterial3D
var glow: StandardMaterial3D
func _initialize(): build.call_deferred()
func mat(hex: String, emissive := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.roughness = 0.95
	if emissive:
		m.emission_enabled = true
		m.emission = m.albedo_color
		m.emission_energy_multiplier = 0.25
	return m
func node(parent: Node3D, label: String, pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.name = label
	n.position = pos
	parent.add_child(n)
	return n
func box(parent: Node3D, label: String, size: Vector3, pos: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return geo(parent,label,mesh,pos,material)
func geo(parent: Node3D, label: String, mesh: Mesh, pos: Vector3, material: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = label
	n.mesh = mesh
	n.position = pos
	n.material_override = material
	parent.add_child(n)
	return n
func cylinder(parent: Node3D, label: String, radius: float, height: float, pos: Vector3, material: Material):
	var m := CylinderMesh.new()
	m.top_radius = radius * 0.88
	m.bottom_radius = radius
	m.height = height
	m.radial_segments = 8
	return geo(parent,label,m,pos,material)
func shard(parent: Node3D, label: String, pos: Vector3, height: float, tilt: float):
	var m := CylinderMesh.new()
	m.top_radius = 0.0
	m.bottom_radius = height * 0.28
	m.height = height
	m.radial_segments = 5
	var g = geo(parent,label,m,pos,crystal)
	g.rotation.z = tilt
func track(a: Animation, type: int, path: String, times: Array, vals: Array):
	var i := a.add_track(type)
	a.track_set_path(i,NodePath(path))
	for k in times.size(): a.track_insert_key(i,times[k],vals[k])
func own(n: Node, r: Node):
	for c in n.get_children():
		c.owner = r
		own(c,r)
func build():
	stone = mat("b3aa87")
	dark = mat("30323a")
	crystal = mat("8e2943")
	glow = mat("ed793d",true)
	var pale := mat("d3c9a5")
	var moss := mat("606b4b")
	var root_model := Node3D.new()
	root_model.name = "Coloso"
	var rig := node(root_model,"Rig",Vector3.ZERO)
	cylinder(rig,"Cintura",0.62,0.4,Vector3(0,1.55,0),dark)
	var torso = node(rig,"Torso",Vector3(0,2.05,0))
	cylinder(torso,"Coraza",0.92,0.85,Vector3.ZERO,stone)
	for side in [-1,1]:
		box(torso,"Pecho"+str(side),Vector3(0.65,0.65,0.14),Vector3(side*0.38,0.05,-0.73),pale)
		# Angular glowing rune inset into each breastplate.
		for k in 3:
			var rune := box(torso,"Runa"+str(side)+str(k),Vector3(0.07,0.28,0.025),Vector3(side*0.38+(k-1)*0.14,0.05,-0.81),glow)
			rune.rotation.z = (-0.6 if k%2==0 else 0.6)
		var arm := node(rig,"Brazo"+str(side),Vector3(side*1.05,2.35,0))
		cylinder(arm,"Hombrera",0.48,0.42,Vector3.ZERO,stone)
		cylinder(arm,"Junta",0.22,0.5,Vector3(0,-0.43,0),dark)
		cylinder(arm,"Antebrazo",0.34,0.75,Vector3(0,-0.95,0),stone)
		for k in 3:
			box(arm,"Estria"+str(k),Vector3(0.055,0.6,0.04),Vector3((k-1)*0.16,-0.95,-0.31),dark)
		var fist := box(arm,"Puno",Vector3(0.63,0.48,0.65),Vector3(0,-1.43,-0.10),stone)
		for k in 3: box(fist,"Nudillo"+str(k),Vector3(0.16,0.19,0.12),Vector3((k-1)*0.19,-0.02,-0.35),pale)
		for k in 3: shard(arm,"Cristal"+str(k),Vector3((k-1)*0.22,0.40+(k%2)*0.15,0),0.55+(k%2)*0.25,-side*(0.1+k*0.13))
		var leg := node(rig,"Pierna"+str(side),Vector3(side*0.43,1.4,0))
		cylinder(leg,"Muslo",0.31,0.52,Vector3(0,-0.24,0),stone)
		cylinder(leg,"Rodilla",0.24,0.18,Vector3(0,-0.58,0),dark)
		cylinder(leg,"Espinilla",0.29,0.5,Vector3(0,-0.9,0),stone)
		box(leg,"Pie",Vector3(0.62,0.25,0.80),Vector3(0,-1.25,-0.19),stone)
		box(leg,"Musgo",Vector3(0.3,0.04,0.12),Vector3(0,-1.10,-0.40),moss)
	# Layered stone plates and broken edges give the rigid model the sprite's mass.
	for side in [-1,1]:
		var arm: Node3D = rig.get_node("Brazo"+str(side))
		cylinder(arm,"BordeHombrera",0.50,0.10,Vector3(0,-0.20,0),pale)
		cylinder(arm,"Muneca",0.39,0.13,Vector3(0,-1.25,0),pale)
		var hip := box(rig,"Cadera"+str(side),Vector3(0.45,0.35,0.24),Vector3(side*0.5,1.35,-0.40),stone)
		hip.rotation.z = side*0.25
		var leg: Node3D = rig.get_node("Pierna"+str(side))
		cylinder(leg,"Rodillera",0.32,0.18,Vector3(0,-0.55,-0.10),pale)
		for k in 3:
			box(leg,"Ranura"+str(k),Vector3(0.04,0.32,0.02),Vector3((k-1)*0.14,-0.90,-0.27),dark)
		for k in 4:
			var chip := box(arm,"Desgaste"+str(k),Vector3(0.10,0.12,0.025),Vector3((k%2)*0.30-0.15,-0.75-(k/2)*0.24,-0.33),pale if k%2==0 else moss)
			chip.rotation.z = 0.22*k
	for k in 3:
		box(rig,"Abdomen"+str(k),Vector3(0.85,0.12,0.20),Vector3(0,1.55+k*0.15,-0.57),stone)
	var head := node(rig,"Cabeza",Vector3(0,2.85,-0.04))
	cylinder(head,"Casco",0.43,0.6,Vector3.ZERO,stone)
	box(head,"VisorCerrado",Vector3(0.55,0.32,0.08),Vector3(0,-0.02,-0.39),dark)
	box(head,"Nasal",Vector3(0.12,0.48,0.12),Vector3(0,-0.04,-0.46),pale)
	for side in [-1,1]:
		var cheek := box(head,"Mejilla"+str(side),Vector3(0.20,0.42,0.16),Vector3(side*0.27,-0.10,-0.38),pale)
		cheek.rotation.z = -side*0.15
	for k in 3: shard(head,"Corona"+str(k),Vector3((k-1)*0.25,0.46,0.03),0.40+(k%2)*0.30,(k-1)*-0.2)
	for i in 12:
		var rubble := box(root_model,"Escombro"+str(i),Vector3(0.42,0.28,0.38),Vector3.ZERO,stone if i<9 else crystal)
		rubble.scale = Vector3.ONE * 0.001
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	root_model.add_child(player)
	var lib := AnimationLibrary.new()
	player.add_animation_library("",lib)
	for clip in ["Idle","Walk","Alert","Charge","Attack","Hurt","Defeat"]:
		var a := Animation.new()
		a.length = 1.2
		if clip in ["Idle","Walk"]: a.loop_mode = Animation.LOOP_LINEAR
		var times := [0.0,0.2,0.4,0.6,0.85,1.2]
		var heights := [0.0,-0.02,0.06,0.09,0.02,0.0]
		var angles := [0.0,0.015,-0.02,0.02,0.01,0.0]
		if clip in ["Charge","Alert"]:
			heights = [0.0,-0.05,-0.12,-0.16,-0.12,0.0]
			angles = [0.0,0.3,0.5,0.7,0.5,0.0]
		if clip == "Attack":
			heights = [0.0,-0.12,0.22,0.35,-0.16,0.0]
			angles = [0.0,0.7,2.2,2.5,0.8,0.0]
		if clip == "Hurt": angles = [0.0,-0.2,-0.35,0.12,-0.06,0.0]
		if clip == "Defeat": heights = [0.0,-0.12,-0.40,-0.65,-0.8,-0.8]
		var pos: Array = []
		for h in heights: pos.append(Vector3(0,h,0))
		track(a,Animation.TYPE_POSITION_3D,"Rig",times,pos)
		track(a,Animation.TYPE_SCALE_3D,"Rig",times,[Vector3.ONE,Vector3.ONE,Vector3.ONE,Vector3.ONE,Vector3.ONE*0.001,Vector3.ONE*0.001] if clip=="Defeat" else [Vector3.ONE,Vector3.ONE,Vector3.ONE,Vector3.ONE,Vector3.ONE,Vector3.ONE])
		for side in [-1,1]:
			var rot: Array = []
			var legs: Array = []
			for k in 6:
				rot.append(Quaternion(Vector3.RIGHT,angles[k] if clip!="Walk" else sin(k*TAU/5)*side*0.35))
				legs.append(Quaternion(Vector3.RIGHT,sin(k*TAU/5)*side*0.25 if clip=="Walk" else 0.0))
			track(a,Animation.TYPE_ROTATION_3D,"Rig/Brazo"+str(side),times,rot)
			track(a,Animation.TYPE_ROTATION_3D,"Rig/Pierna"+str(side),times,legs)
		for i in 12:
			var path := "Escombro"+str(i)
			var angle := i*TAU/12
			if clip == "Defeat":
				track(a,Animation.TYPE_SCALE_3D,path,[0.0,0.6,0.8,1.2],[Vector3.ONE*0.001,Vector3.ONE*0.001,Vector3.ONE,Vector3.ONE])
				track(a,Animation.TYPE_POSITION_3D,path,[0.0,0.6,0.85,1.2],[Vector3(0,1.3,0),Vector3(0,1.3,0),Vector3(sin(angle),0.7,cos(angle)),Vector3(sin(angle)*1.3,0.14,cos(angle)*1.3)])
			else: track(a,Animation.TYPE_SCALE_3D,path,[0.0],[Vector3.ONE*0.001])
		lib.add_animation(clip,a)
	player.autoplay = "Idle"
	own(root_model,root_model)
	var packed := PackedScene.new()
	assert(packed.pack(root_model)==OK)
	assert(ResourceSaver.save(packed,DIR+"model/Coloso.tscn")==OK)
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	assert(doc.append_from_scene(root_model,state)==OK)
	assert(doc.write_to_filesystem(state,DIR+"model/Coloso.glb")==OK)
	root_model.free()
	build_sprites()
	print("COLOSO_BUILD_OK")
	quit()
func build_sprites():
	var im := Image.load_from_file(DIR+"source/coloso_atlas.png")
	im.resize(768,512,Image.INTERPOLATE_NEAREST)
	var colors: Array[Color] = []
	for h in ["000000","23252c","3b3d43","514e43","716b55","8f866a","b3aa87","d3c9a5","e8dfbc","414b35","657047","351524","5a1c32","8e2943","b64b5c","d4787c","8c3b27","c65d30","ed793d","ffd08a"]: colors.append(Color(h))
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x,y)
			if c.a < 0.7:
				im.set_pixel(x,y,Color(0,0,0,0))
				continue
			var best := colors[0]
			var dist := INF
			for col in colors:
				var d := Vector3(c.r-col.r,c.g-col.g,c.b-col.b).length_squared()
				if d<dist:
					dist=d
					best=col
			im.set_pixel(x,y,best)
	# Stable idle armor, a small deliberate hop rather than frame-to-frame morphing.
	var idle := im.get_region(Rect2i(0,0,128,128))
	for i in 6:
		var lift: int = [0,1,2,3,1,0][i]
		im.fill_rect(Rect2i(i*128,0,128,128),Color(0,0,0,0))
		im.blit_rect(idle,Rect2i(0,lift,128,128-lift),Vector2i(i*128,0))
	assert(im.save_png(DIR+"combat/Coloso_Combat.png")==OK)
