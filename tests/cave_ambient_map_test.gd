extends SceneTree
func _initialize() -> void:
 run.call_deferred()
func run() -> void:
 var cave: Node3D = load("res://scenes/world/World_Cave.tscn").instantiate()
 root.add_child(cave)
 current_scene = cave
 await create_timer(1.0).timeout
 var count := 0
 for sector in cave.get_node("AmbienteCueva").get_children():
  sector.set_process(false)
  for step in range(300):
   sector._process(0.1)
   for e in sector.elementos:
    var pos: Vector3 = e.sprite.global_position
    assert(pos.y >= 0.0 and pos.y < 6.0)
    assert(pos.z > -3.0 and pos.z < 3.0)
    assert(pos.x >= -3.0 and pos.x <= 87.0)
  count += sector.elementos.size()
  sector.set_process(true)
 assert(count == 125)
 print("CAVE_MAP_OK: 125 sprites, cinco sectores, dentro del suelo, techo y paredes")
 if DisplayServer.get_name() != "headless":
  var cam := Camera3D.new()
  root.add_child(cam)
  cam.global_transform = cave.get_node("Cameras/Sector_PasoUno").global_transform
  cam.make_current()
  await create_timer(0.7).timeout
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("user://cave_ambient_integrated.png")
 cave.queue_free()
 await process_frame
 quit()
