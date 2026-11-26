extends SceneTree
func _initialize():
	var m = load("res://assets/creatures/Jarro/model/Jarron_3D.glb").instantiate()
	root.add_child(m)
	for n in m.find_children("*", "MeshInstance3D", true, false):
		print(n.get_path(), " ", n.get_aabb(), " pos ",n.position)
	var a = m.get_node("AnimationPlayer")
	for k in a.get_animation_list():
		var x = a.get_animation(k)
		print(k, " ",x.length)
		for i in x.get_track_count(): print(" ", x.track_get_path(i))
	quit()
