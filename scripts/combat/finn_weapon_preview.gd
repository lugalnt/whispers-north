extends Node3D

@export var animar: bool = true
var fighters: Array[Battler] = []
var grips: Array[Node3D] = []
const HELD = preload("res://scripts/combat/finn_held_weapon.gd")

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("30413e"))
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 5.2
	camera.position = Vector3(0,1.6,10)
	add_child(camera)
	camera.make_current()
	var ids := ["espada_corta", "hacha_lenador", "mandoble_ruinas"]
	for i in 3:
		var fighter: Battler = preload("res://scenes/combat/battlers/PlayerBattler.tscn").instantiate()
		add_child(fighter)
		fighter.position.x = -3.0 + i * 3.0
		fighter.respiracion = 0
		fighters.append(fighter)
		var item: InventoryItem = load("res://data/items/"+ids[i]+".tres")
		var held := HELD.new()
		held.configurar(fighter.visual,item)
		fighter.add_child(held)
		grips.append(held)
		var label := Label3D.new()
		label.text = item.nombre
		label.font_size = 36
		label.pixel_size = 0.006
		label.no_depth_test = true
		label.position = Vector3(fighter.position.x,-0.25,0)
		add_child(label)
		if animar: ciclo(fighter,item.familia_arma == InventoryItem.FamiliaArma.COLOSAL)

func ciclo(fighter: Battler, pesada: bool) -> void:
	while is_inside_tree():
		var preparation := 0.9 if pesada else 0.42
		fighter.preparar_arma(preparation)
		await get_tree().create_timer(preparation).timeout
		fighter.descargar_arma(pesada)
		WeaponHitVFX.emitir(self,fighter.position+Vector3(1.5,1.15,0.15),"slash_diagonal" if pesada else "slash",1.5,false,1.0,Color.WHITE,true)
		await fighter.esperar_animacion()
		fighter.quedarse_quieto()
		await get_tree().create_timer(0.7).timeout
