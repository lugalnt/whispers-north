extends SceneTree

const DIR := "res://assets/models/nordic_fountain/"
const PERIOD := 1.6
var flow: Animation
var model: Node3D

func _initialize() -> void: build.call_deferred()

func material(hex: String, texture: Texture2D = null) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.albedo_texture = texture
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.roughness = 0.9
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func mesh_node(parent: Node3D, label: String, mesh: Mesh, mat: Material, position := Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = label
	n.mesh = mesh
	n.material_override = mat
	n.position = position
	parent.add_child(n)
	return n

func group(label: String) -> Node3D:
	var n := Node3D.new()
	n.name = label
	model.add_child(n)
	return n

func lathe(profile: Array[Vector2], sides: int, repeats := 1.0) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in profile.size()-1:
		var d := profile[j+1]-profile[j]
		for i in sides:
			for corner: Vector2i in [Vector2i(0,0),Vector2i(1,1),Vector2i(1,0),Vector2i(0,0),Vector2i(0,1),Vector2i(1,1)]:
				var k: int = i+corner.x
				var p: Vector2 = profile[j+corner.y]
				var a := TAU*k/sides
				st.set_normal(Vector3(cos(a)*d.y,-d.x,sin(a)*d.y).normalized())
				st.set_uv(Vector2(float(k)/sides*repeats,p.y))
				st.add_vertex(Vector3(cos(a)*p.x,p.y,sin(a)*p.x))
	st.index()
	return st.commit()

func cylinder(parent: Node3D, label: String, radius: float, height: float, y: float, mat: Material) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	return mesh_node(parent,label,mesh,mat,Vector3(0,y,0))

func water_point(t: float, angle: float, upper: bool) -> Vector3:
	var radius := lerpf(0.06,0.82,t) if upper else lerpf(1.52,2.65,t)
	var y := 2.38-0.16*t+4.2*t*(1.0-t) if upper else 2.34+0.7*t-2.35*t*t
	return Vector3(cos(angle)*radius,y,sin(angle)*radius)

func stream_mesh(angle: float, upper: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 24:
		for side in 6:
			for corner: Vector2i in [Vector2i(0,0),Vector2i(1,1),Vector2i(1,0),Vector2i(0,0),Vector2i(0,1),Vector2i(1,1)]:
				var t := (j+corner.y)/24.0
				var p := water_point(t,angle,upper)
				var tangent := (water_point(minf(t+0.002,1.0),angle,upper)-water_point(maxf(t-0.002,0.0),angle,upper)).normalized()
				var axis := Vector3(-sin(angle),0,cos(angle))
				var normal := tangent.cross(axis).normalized()
				var a := TAU*(side+corner.x)/6.0
				var radial := axis*cos(a)+normal*sin(a)
				st.set_normal(radial)
				st.set_uv(Vector2((side+corner.x)/6.0,t*3.0))
				st.add_vertex(p+radial*(0.035 if upper else 0.055))
	st.index()
	return st.commit()

func position_keys(n: Node3D, angle: float, upper: bool, phase: float) -> void:
	var track := flow.add_track(Animation.TYPE_POSITION_3D)
	flow.track_set_path(track,NodePath(String(model.get_path_to(n))+":position"))
	flow.track_insert_key(track,0.0,water_point(phase,angle,upper))
	for i in range(1,25):
		var t := (i/24.0-phase)*PERIOD
		if t > 0 and t < PERIOD: flow.track_insert_key(track,t,water_point(i/24.0,angle,upper))
	var wrap := (1.0-phase)*PERIOD
	if wrap < PERIOD:
		flow.track_insert_key(track,wrap-0.001,water_point(1.0,angle,upper))
		flow.track_insert_key(track,wrap,water_point(0.0,angle,upper))
		for i in range(1,25):
			var t := wrap+i/24.0*PERIOD
			if t < PERIOD: flow.track_insert_key(track,t,water_point(i/24.0,angle,upper))
	flow.track_insert_key(track,PERIOD,water_point(phase,angle,upper))

func own(n: Node, owner_root: Node) -> void:
	for child in n.get_children():
		child.owner = owner_root
		own(child,owner_root)

func build() -> void:
	var stone := material("c6c3b4",load("res://assets/sprites/environment/materials/nordic_surfaces_v2/ruin_masonry.png"))
	var trim := material("b7b6a4")
	var dark := material("565e58")
	var bronze := material("847051")
	var water := material("72b5c1",load("res://assets/sprites/environment/materials/nordic_surfaces_v2/nordic_water.png"))
	water.roughness = 0.35
	water.resource_local_to_scene = true
	var jet := material("75c5d7")
	jet.roughness = 0.25
	var foam := material("d9f1e6")
	foam.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	model = Node3D.new()
	model.name = "NordicFountain"
	root.add_child(model)
	var stone_group := group("Stone")
	var streams := group("Streams")
	var drops := group("Droplets")
	var ripples := group("Ripples")
	cylinder(stone_group,"Footing",3.9,0.18,0.09,dark)
	cylinder(stone_group,"Step",3.72,0.16,0.25,stone)
	cylinder(stone_group,"BasinFloor",3.42,0.14,0.39,stone)
	mesh_node(stone_group,"BasinWall",lathe([Vector2(3.45,0.32),Vector2(3.52,0.78),Vector2(3.65,0.88),Vector2(3.65,1.01),Vector2(3.02,1.01),Vector2(3.02,0.88),Vector2(3.12,0.76),Vector2(3.12,0.45),Vector2(3.45,0.32)],12,6.0),stone)
	mesh_node(stone_group,"Rim",lathe([Vector2(3.67,0.93),Vector2(3.67,1.04),Vector2(3.0,1.04),Vector2(3.0,0.93)],12),trim)
	mesh_node(stone_group,"Pedestal",lathe([Vector2(0.68,0.45),Vector2(0.68,0.74),Vector2(0.44,0.88),Vector2(0.38,1.70),Vector2(0.64,1.85)],8,2.0),stone)
	cylinder(stone_group,"ColumnCollar",0.46,0.12,1.28,bronze)
	mesh_node(stone_group,"UpperBowl",lathe([Vector2(0.4,1.77),Vector2(0.65,1.86),Vector2(1.27,2.12),Vector2(1.40,2.26),Vector2(1.40,2.37),Vector2(1.17,2.37),Vector2(1.17,2.22),Vector2(0.48,1.98),Vector2(0.4,1.77)],12,2.0),stone)
	mesh_node(stone_group,"UpperLip",lathe([Vector2(1.41,2.30),Vector2(1.41,2.40),Vector2(1.16,2.40),Vector2(1.16,2.30)],12),trim)
	cylinder(stone_group,"Nozzle",0.16,0.24,2.28,bronze)
	var pool := cylinder(model,"Pool",3.10,0.015,0.685,water)
	var upper_pool := cylinder(model,"UpperPool",1.17,0.015,2.235,water)
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	upper_pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Small inset metal plaques repeat around the basin, readable at the town camera scale.
	for i in 12:
		var a := TAU*(i+0.5)/12.0
		var plaque := BoxMesh.new()
		plaque.size = Vector3(0.22,0.26,0.035)
		var n := mesh_node(stone_group,"Plaque%d"%i,plaque,bronze,Vector3(cos(a)*3.43,0.65,sin(a)*3.43))
		n.rotation.y = -a+PI/2
	flow = Animation.new()
	flow.resource_name = "flow"
	flow.length = PERIOD
	flow.loop_mode = Animation.LOOP_LINEAR
	for level in 2:
		for i in 4:
			var upper := level == 1
			var a := TAU*i/4.0+PI/4
			var id := "%d_%d" % [level,i]
			if not upper:
				var outlet_mesh := CylinderMesh.new()
				outlet_mesh.top_radius = 0.095
				outlet_mesh.bottom_radius = 0.13
				outlet_mesh.height = 0.32
				outlet_mesh.radial_segments = 8
				var direction := Vector3(cos(a),0,sin(a))
				var outlet := mesh_node(stone_group,"Outlet%d"%i,outlet_mesh,bronze,direction*1.36+Vector3.UP*2.34)
				outlet.quaternion = Quaternion(Vector3.UP,direction)
			var stream := mesh_node(streams,"Jet"+id,stream_mesh(a,upper),jet)
			stream.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for d in 3:
				var drop_mesh := SphereMesh.new()
				drop_mesh.radius = 0.065 if not upper else 0.045
				drop_mesh.height = drop_mesh.radius*2.4
				drop_mesh.radial_segments = 6
				drop_mesh.rings = 3
				var n := mesh_node(drops,"Drop%s_%d"%[id,d],drop_mesh,foam,water_point(d/3.0,a,upper))
				n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				position_keys(n,a,upper,d/3.0)
			var ring_mesh := lathe([Vector2(0.28,0),Vector2(0.32,0)],16)
			for r in 2:
				var endpoint := water_point(1.0,a,upper)
				endpoint.y = 2.25 if upper else 0.704
				var ring := mesh_node(ripples,"Ripple%s_%d"%[id,r],ring_mesh,foam,endpoint)
				ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var idx := flow.add_track(Animation.TYPE_SCALE_3D)
				flow.track_set_path(idx,NodePath(String(model.get_path_to(ring))+":scale"))
				for k in 33:
					var phase := fmod(k/32.0+r*0.5,1.0)
					var size := maxf(0.015,sin(phase*PI)*(0.95 if upper else 1.8))
					flow.track_insert_key(idx,k/32.0*PERIOD,Vector3(size,1,size))
	var scroll := flow.add_track(Animation.TYPE_VALUE)
	flow.track_set_path(scroll,NodePath("Pool:material_override:uv1_offset"))
	flow.track_insert_key(scroll,0.0,Vector3.ZERO)
	flow.track_insert_key(scroll,PERIOD,Vector3(0,1,0))
	var library := AnimationLibrary.new()
	library.add_animation(&"flow",flow)
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	player.add_animation_library(&"",library)
	player.autoplay = "flow"
	model.add_child(player)
	own(model,model)
	var packed := PackedScene.new()
	assert(packed.pack(model)==OK)
	assert(ResourceSaver.save(packed,DIR+"NordicFountain.tscn")==OK)
	# glTF supports transform animation, but not Godot material property tracks.
	flow.remove_track(scroll)
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	assert(doc.append_from_scene(model,state)==OK)
	assert(doc.write_to_filesystem(state,DIR+"NordicFountain.glb")==OK)
	model.queue_free()
	print("NORDIC_FOUNTAIN_BUILD_OK: native scene, GLB, 8 jets, 24 droplets, 16 ripples")
	quit()
