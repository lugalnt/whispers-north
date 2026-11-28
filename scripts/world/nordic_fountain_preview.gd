extends Node3D

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("263c43"))
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color("263c43")
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color("b8d0d0")
	environment.environment.ambient_light_energy = 0.65
	add_child(environment)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55,-25,0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)
	var floor_mesh := BoxMesh.new()
	floor_mesh.size = Vector3(14,0.1,14)
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color("626d60")
	floor_mat.roughness = 1.0
	var floor_node := MeshInstance3D.new()
	floor_node.mesh = floor_mesh
	floor_node.material_override = floor_mat
	floor_node.position.y = -0.05
	add_child(floor_node)
	var fountain: Node3D = preload("res://scenes/world/Entities/Fountain.tscn").instantiate()
	add_child(fountain)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 10.8
	add_child(camera)
	camera.position = Vector3(9,8,12)
	camera.look_at(Vector3(0,1.0,0))
	camera.make_current()
