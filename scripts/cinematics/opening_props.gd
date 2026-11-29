extends RefCounted
## Shared, editable native geometry for the opening. No gameplay dependencies.
const BASE := "res://assets/sprites/environment/"

static func material(path: String, tint := Color.WHITE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	if not path.is_empty(): m.albedo_texture = load(path)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.roughness = 1.0
	return m

static func box(parent: Node3D, label: String, at: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	n.mesh = mesh
	n.material_override = mat
	parent.add_child(n)
	n.position = at
	return n

static func sprite(parent: Node3D, path: String, at: Vector3, height: float) -> Sprite3D:
	var s := Sprite3D.new()
	s.texture = load(path)
	s.pixel_size = height/s.texture.get_height()
	s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	parent.add_child(s)
	s.position = at
	return s

static func crate() -> Node3D:
	var root := Node3D.new()
	root.name = "MovingCrate"
	box(root,"Caja",Vector3(0,0.34,0),Vector3(0.8,0.68,0.65),material(BASE+"house_ambient_v1/moving_crate.png"))
	return root

static func arch() -> Node3D:
	var root := Node3D.new()
	root.name = "DreamCaveEntrance"
	var stone := material(BASE+"materials/nordic_surfaces_v2/cave_rock.png",Color("637778"))
	for i in 11:
		var angle := float(i)/10.0*PI
		var n := box(root,"Piedra%d"%i,Vector3(cos(angle)*3.1,0.8+sin(angle)*4.0,0),Vector3(1.5,1.8,2.0),stone)
		n.rotation.z = angle-PI/2
		n.rotation.y = sin(i*3.4)*0.18
	var dark := material("",Color("010204"))
	dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	box(root,"Oscuridad",Vector3(0,2,-1.1),Vector3(5.1,5.5,0.1),dark)
	for side in [-1,1]:
		for j in 3:
			var rock := MeshInstance3D.new()
			rock.name = "Roca%d_%d"%[side,j]
			var mesh := SphereMesh.new()
			mesh.radial_segments = 7
			mesh.rings = 3
			mesh.radius = 1.0
			mesh.height = 2.0
			rock.mesh = mesh
			rock.material_override = stone
			root.add_child(rock)
			rock.position = Vector3(side*(3.5+j*0.85),1.3,-1.5-j*0.5)
			rock.scale = Vector3(2.1,2.9-j*0.5,2.5)
			rock.rotation.z = side*0.24
	return root

static func portal() -> Node3D:
	var root := Node3D.new()
	root.name = "DreamPortal"
	var stone := material(BASE+"materials/nordic_surfaces_v2/ruin_masonry.png",Color("566d74"))
	for i in 16:
		var angle := TAU*i/16.0
		var n := box(root,"Dovela%d"%i,Vector3(cos(angle)*1.9,2.7+sin(angle)*2.6,0),Vector3(0.72,0.85,0.65),stone)
		n.rotation.z = angle-PI/2
	var surface := MeshInstance3D.new()
	surface.name = "Velo"
	var mesh := QuadMesh.new()
	mesh.size = Vector2(3.8,5.2)
	surface.mesh = mesh
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/cinematics/opening_v1/dream_portal.gdshader")
	surface.material_override = mat
	root.add_child(surface)
	surface.position = Vector3(0,2.7,0.12)
	var glow := material("",Color("94c7bf"))
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for i in 9:
		var angle := PI*float(i)/8.0
		var rune := box(root,"Runa%d"%i,Vector3(cos(angle)*1.9,2.7+sin(angle)*2.6,0.36),Vector3(0.10,0.24,0.05),glow)
		rune.rotation.z = angle
	return root
