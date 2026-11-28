extends SceneTree

const DIR := "res://assets/sprites/vfx/weapon_hit_v1/"
const CLIPS := ["slash", "slash_diagonal", "thrust", "impact"]
const TIMES := [0.035, 0.035, 0.045, 0.055, 0.045, 0.04, 0.035, 0.03]

func _initialize() -> void:
	var source := Image.load_from_file(DIR + "source/generated_atlas.png")
	var atlas := Image.create(512, 256, false, Image.FORMAT_RGBA8)
	atlas.fill(Color(0, 0, 0, 0))
	var palette: Array[Color] = [Color("171c23"), Color("343e47"), Color("626b70"), Color("969c99"), Color("cbcbbd"), Color("eeead6"), Color("fff6d8"), Color("bb9856")]
	for row in 4:
		for col in 7:
			# Fixed source grid preserves trajectory; do not independently crop/recenter frames.
			var start := Vector2i(roundi(col * source.get_width() / 8.0), roundi(row * source.get_height() / 4.0))
			var end := Vector2i(roundi((col + 1) * source.get_width() / 8.0), roundi((row + 1) * source.get_height() / 4.0))
			var cell := source.get_region(Rect2i(start, end - start))
			cell.resize(60, 60, Image.INTERPOLATE_NEAREST)
			for y in 60:
				for x in 60:
					var c := cell.get_pixel(x, y)
					if c.a < 0.59: continue
					var nearest := palette[0]
					var distance := INF
					for p in palette:
						var d := Vector3(c.r - p.r, c.g - p.g, c.b - p.b).length_squared()
						if d < distance:
							distance = d
							nearest = p
					atlas.set_pixel(col * 64 + 2 + x, row * 64 + 2 + y, nearest)
	assert(atlas.save_png(DIR + "weapon_hit.png") == OK)
	# Write external texture reference before import so the resource remains atlas-backed.
	var lines := PackedStringArray(['[gd_resource type="SpriteFrames" load_steps=34 format=3]', '', '[ext_resource type="Texture2D" path="' + DIR + 'weapon_hit.png" id="1"]'])
	for i in 32:
		lines.append('\n[sub_resource type="AtlasTexture" id="Frame%d"]\natlas = ExtResource("1")\nregion = Rect2(%d, %d, 64, 64)' % [i, (i % 8) * 64, (i / 8) * 64])
	lines.append('\n[resource]\nanimations = [')
	var metadata := {"image": "weapon_hit.png", "cell_size": [64,64], "columns": 8, "animations": {}}
	for row in 4:
		var entries := PackedStringArray()
		for col in 8:
			entries.append('{"duration": %.3f, "texture": SubResource("Frame%d")}' % [TIMES[col], row * 8 + col])
		lines.append('{"frames": [%s], "loop": false, "name": &"%s", "speed": 1.0}%s' % [", ".join(entries), CLIPS[row], "," if row < 3 else ""])
		metadata.animations[CLIPS[row]] = {"row":row, "durations_seconds":TIMES, "contact_frame":2, "contact_time":0.07, "loop":false}
	lines.append("]")
	FileAccess.open(DIR + "frames.tres", FileAccess.WRITE).store_string("\n".join(lines) + "\n")
	FileAccess.open(DIR + "weapon_hit.json", FileAccess.WRITE).store_string(JSON.stringify(metadata, "\t") + "\n")
	print("WEAPON_HIT_ASSETS_OK: 32 frames, 64x64, four clips")
	quit()
