extends SceneTree
func _initialize() -> void: run.call_deferred()
func run() -> void:
	for zona in ["World","World_Town","World_ForestRuins"]:
		var mundo = load("res://scenes/world/"+zona+".tscn").instantiate()
		root.add_child(mundo)
		current_scene = mundo
		await create_timer(0.4).timeout
		var bosque = mundo.get_node("BosqueGenerado") if zona == "World_ForestRuins" else mundo.get_node("LimitesMundo/BosqueDistante")
		var tipos := {}
		for s in bosque.get_children():
			if not s is Sprite3D: continue
			var tipo: String = s.texture.resource_path.get_file()
			if tipo in ["grass_tuft.png","wildflowers.png","mossy_rock.png","snow_bank.png"]:
				tipos[tipo] = int(tipos.get(tipo,0))+1
				assert(s.position.is_finite())
				if zona != "World_ForestRuins":
					assert(mundo.get_node("LimitesMundo")._zona_bosque(Vector2(s.global_position.x,s.global_position.z)))
		assert(tipos.size() == 4)
		print("PASS ",zona," cuatro tipos fuera de caminos: ",tipos)
		current_scene = null
		mundo.queue_free()
		await process_frame
	quit()
