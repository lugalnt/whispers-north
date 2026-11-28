extends Node3D

@export var animar: bool = true
var fighters: Array[Battler] = []

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("30413e"))
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 5.2
	camera.position = Vector3(0,2.0,10)
	add_child(camera)
	camera.make_current()
	for i in 2:
		var fighter: Battler = preload("res://scenes/combat/battlers/PlayerBattler.tscn").instantiate()
		add_child(fighter)
		fighter.position.x = -1.8 if i == 0 else 1.8
		fighter.respiracion = 0
		fighters.append(fighter)
		var label := Label3D.new()
		label.text = "Bloqueo" if i == 0 else "Salto / esquive"
		label.font_size = 40
		label.pixel_size = 0.006
		label.position = Vector3(fighter.position.x,-0.3,0)
		add_child(label)
		if animar: ciclo(fighter,i==1)

func ciclo(fighter: Battler, salto: bool) -> void:
	while is_inside_tree():
		if salto: await fighter.animar_esquive()
		else: await fighter.animar_bloqueo(false)
		await get_tree().create_timer(0.65).timeout
