extends SceneTree
const BASE = "res://assets/creatures/Jarro/model/Jarron_3D.glb"
func _initialize():
	build.call_deferred()
func material(color: Color, glow := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.88
	if glow:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = 0.35
	return m
func mesh_node(parent: Node3D, label: String, mesh: Mesh, mat: Material, pos: Vector3) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = label
	n.mesh = mesh
	n.material_override = mat
	n.position = pos
	parent.add_child(n)
	return n
func ring(parent: Node3D, label: String, radius: float, thickness: float, pos: Vector3, mat: Material):
	var t := TorusMesh.new()
	t.inner_radius = radius - thickness
	t.outer_radius = radius + thickness
	t.rings = 16
	t.ring_segments = 6
	return mesh_node(parent,label,t,mat,pos)
func track(anim: Animation, type: int, path: String, times: Array, values: Array):
	var idx := anim.add_track(type)
	anim.track_set_path(idx,NodePath(path))
	for i in times.size(): anim.track_insert_key(idx,times[i],values[i])
func own(n: Node, owner_root: Node):
	for c in n.get_children():
		c.owner = owner_root
		own(c,owner_root)
func build():
	for variant in ["Escupidor", "Kamikaze"]:
		var model: Node3D = load(BASE).instantiate()
		model.name = "Jarrito" + variant
		root.add_child(model)
		var ctrl: Node3D = model.get_node("CTRL_Jarro")
		var body: Node3D = ctrl.get_node("Jarro_Body")
		var turquoise := material(Color("488e87"))
		var iron := material(Color("473c35"))
		var clay := material(Color("b88b61"))
		var bright := material(Color("ffb34f"),true)
		if variant == "Escupidor":
			ring(body,"BandaTurquesa",1.31,0.055,Vector3(0,0.05,0),turquoise)
			var spout := CylinderMesh.new()
			spout.top_radius = 0.24
			spout.bottom_radius = 0.34
			spout.height = 0.72
			spout.radial_segments = 10
			var nozzle := mesh_node(body,"Boquilla",spout,clay,Vector3(-0.65,0.35,-1.25))
			nozzle.rotation.x = -PI / 2.0
			var opening := CylinderMesh.new()
			opening.top_radius = 0.185
			opening.bottom_radius = 0.185
			opening.height = 0.012
			opening.radial_segments = 10
			mesh_node(nozzle,"Hueco",opening,material(Color("172d2b")),Vector3(0,0.366,0))
			ring(nozzle,"BordeBoquilla",0.235,0.045,Vector3(0,0.36,0),turquoise)
			ctrl.get_node("Flame_Main").material_override = material(Color("3a9e90"),true)
			ctrl.get_node("Flame_Main/Flame_Inner").material_override = material(Color("e4eed0"),true)
		else:
			ring(body,"RefuerzoInferior",1.22,0.065,Vector3(0,-0.34,0),iron)
			ring(body,"RefuerzoSuperior",1.19,0.065,Vector3(0,0.54,0),iron)
			for i in 8:
				var angle := i * TAU / 8.0
				var rivet := SphereMesh.new()
				rivet.radius = 0.075
				rivet.height = 0.15
				rivet.radial_segments = 8
				rivet.rings = 4
				mesh_node(body,"Remache" + str(i),rivet,clay,Vector3(sin(angle)*1.25,0.54,cos(angle)*1.25))
			var rune := BoxMesh.new()
			rune.size = Vector3(0.10,0.42,0.04)
			mesh_node(body,"FisuraIncandescente",rune,bright,Vector3(0,0.07,-1.35))
			ctrl.get_node("Flame_Main").material_override = material(Color("d34825"),true)
			ctrl.get_node("Flame_Main/Flame_Inner").material_override = material(Color("ffe099"),true)
		var ap: AnimationPlayer = model.get_node("AnimationPlayer")
		var lib: AnimationLibrary = ap.get_animation_library("").duplicate(true)
		ap.remove_animation_library("")
		ap.add_animation_library("",lib)
		for anim_name in ["Attack", "Charge", "Hurt", "Defeat"]:
			var anim := Animation.new()
			anim.length = 1.0 if anim_name != "Defeat" else 1.2
			var times := [0.0,0.25,0.5,0.75,1.0]
			var scales := [Vector3.ONE,Vector3(1.08,0.9,1.08),Vector3(0.94,1.12,0.94),Vector3(1.03,0.97,1.03),Vector3.ONE]
			var angles := [0.0,-0.14,0.24,0.06,0.0]
			if anim_name == "Hurt": angles = [0.0,-0.28,0.12,-0.08,0.0]
			if anim_name == "Charge":
				angles = [0.0,0.05,-0.05,0.08,0.0]
				scales = [Vector3.ONE,Vector3(1.06,0.94,1.06),Vector3(1.12,0.88,1.12),Vector3(1.16,0.84,1.16),Vector3.ONE]
			if anim_name == "Defeat":
				times = [0.0,0.2,0.4,0.7,1.2]
				scales = [Vector3.ONE,Vector3(1.15,1.15,1.15),Vector3(1.25,0.65,1.25),Vector3(0.01,0.01,0.01),Vector3(0.001,0.001,0.001)]
			track(anim,Animation.TYPE_SCALE_3D,"CTRL_Jarro",times,scales)
			var rotations: Array = []
			for angle in angles: rotations.append(Quaternion(Vector3.RIGHT,angle))
			track(anim,Animation.TYPE_ROTATION_3D,"CTRL_Jarro",times,rotations)
			lib.add_animation(anim_name,anim)
		# Separate fragments remain visible after defeat; all other clips reset them.
		for i in 7:
			var chip := PrismMesh.new()
			chip.size = Vector3(0.30,0.13,0.23)
			var part := mesh_node(model,"Esquirla"+str(i),chip,clay,Vector3.ZERO)
			part.scale = Vector3.ONE * 0.001
			for anim_name in lib.get_animation_list():
				var anim := lib.get_animation(anim_name)
				if anim_name == "Defeat":
					var angle := i * TAU / 7.0
					track(anim,Animation.TYPE_SCALE_3D,part.name,[0.0,0.35,0.4,1.2],[Vector3.ONE*0.001,Vector3.ONE*0.001,Vector3.ONE,Vector3.ONE])
					track(anim,Animation.TYPE_POSITION_3D,part.name,[0.0,0.35,0.6,1.2],[Vector3(0,0.7,0),Vector3(0,0.7,0),Vector3(sin(angle),1.0,cos(angle)),Vector3(sin(angle)*1.6,0.07,cos(angle)*1.6)])
				else:
					track(anim,Animation.TYPE_SCALE_3D,part.name,[0.0],[Vector3.ONE*0.001])
		# Each action animates the flame as well when played standalone.
		var flame_source: Animation = lib.get_animation("Flame")
		for anim_name in lib.get_animation_list():
			if anim_name == "Flame": continue
			var anim := lib.get_animation(anim_name)
			for i in range(anim.get_track_count()-1,-1,-1):
				if str(anim.track_get_path(i)).begins_with("CTRL_Jarro/Flame_Main"):
					anim.remove_track(i)
			for i in flame_source.get_track_count():
				var path := str(flame_source.track_get_path(i))
				if not path.begins_with("CTRL_Jarro/Flame_Main"): continue
				var type := flame_source.track_get_type(i)
				var idx := anim.add_track(type)
				anim.track_set_path(idx,NodePath(path))
				for sample in range(int(ceil(anim.length / 0.08))+1):
					var time := minf(sample * 0.08,anim.length)
					var source_time := fposmod(time,flame_source.length)
					var value: Variant
					match type:
						Animation.TYPE_POSITION_3D: value = flame_source.position_track_interpolate(i,source_time)
						Animation.TYPE_ROTATION_3D: value = flame_source.rotation_track_interpolate(i,source_time)
						Animation.TYPE_SCALE_3D: value = flame_source.scale_track_interpolate(i,source_time)
						_: continue
					anim.track_insert_key(idx,time,value)
		if variant == "Escupidor":
			var ball := SphereMesh.new()
			ball.radius = 0.18
			ball.height = 0.36
			ball.radial_segments = 8
			ball.rings = 4
			var ember := mesh_node(model,"AscuaDisparo",ball,material(Color("9edac0"),true),Vector3(-0.65,1.1,-1.9))
			ember.scale = Vector3.ONE * 0.001
			for anim_name in lib.get_animation_list():
				var anim := lib.get_animation(anim_name)
				if anim_name == "Attack":
					track(anim,Animation.TYPE_POSITION_3D,"AscuaDisparo",[0.0,0.42,0.85,1.0],[Vector3(-0.65,1.1,-1.9),Vector3(-0.65,1.1,-1.9),Vector3(-0.65,1.1,-4.8),Vector3(-0.65,1.1,-5.5)])
					track(anim,Animation.TYPE_SCALE_3D,"AscuaDisparo",[0.0,0.40,0.44,0.85,1.0],[Vector3.ONE*0.001,Vector3.ONE*0.001,Vector3.ONE,Vector3.ONE,Vector3.ONE*0.001])
				else: track(anim,Animation.TYPE_SCALE_3D,"AscuaDisparo",[0.0],[Vector3.ONE*0.001])
		else:
			# The suicide attack ends broken; the caller must not return it to Idle.
			lib.remove_animation("Attack")
			var burst: Animation = lib.get_animation("Defeat").duplicate(true)
			lib.add_animation("Attack",burst)
			var flash_mesh := SphereMesh.new()
			flash_mesh.radius = 0.8
			flash_mesh.height = 1.6
			flash_mesh.radial_segments = 8
			flash_mesh.rings = 4
			var flash := mesh_node(model,"DestelloExplosion",flash_mesh,bright,Vector3(0,0.7,0))
			flash.scale = Vector3.ONE * 0.001
			for anim_name in lib.get_animation_list():
				var anim := lib.get_animation(anim_name)
				if anim_name == "Attack":
					track(anim,Animation.TYPE_SCALE_3D,"DestelloExplosion",[0.0,0.3,0.43,0.62,1.2],[Vector3.ONE*0.001,Vector3.ONE*0.001,Vector3.ONE*1.8,Vector3.ONE*0.001,Vector3.ONE*0.001])
				else: track(anim,Animation.TYPE_SCALE_3D,"DestelloExplosion",[0.0],[Vector3.ONE*0.001])
		ap.autoplay = "Idle"
		own(model,model)
		var folder: String = "res://assets/creatures/Jarrito"+variant+"/model/"
		DirAccess.make_dir_recursive_absolute(folder)
		var packed := PackedScene.new()
		assert(packed.pack(model) == OK)
		assert(ResourceSaver.save(packed,folder+"Jarrito"+variant+".tscn") == OK)
		var doc := GLTFDocument.new()
		var state := GLTFState.new()
		assert(doc.append_from_scene(model,state) == OK)
		assert(doc.write_to_filesystem(state,folder+"Jarrito"+variant+".glb") == OK)
		print("MODEL_OK: ",variant," ",ap.get_animation_list())
		model.free()
	quit()

