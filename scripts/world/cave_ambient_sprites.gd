extends Node3D
## El origen representa el suelo; partículas decorativas sin colisiones.
@export_range(0, 40) var gotas: int = 8
@export_range(0, 80) var polvo: int = 20
@export_range(0, 12) var fragmentos: int = 3
@export_range(0, 8) var neblinas: int = 3
@export var extension := Vector2(4.0, 3.0)
@export_range(0.5, 12.0) var altura: float = 3.0
@export_range(0.0, 3.0) var velocidad: float = 1.0
@export var semilla: int = 73
const TEXTURAS = [
	preload("res://assets/sprites/environment/cave_ambient_v1/cave_water_drop.png"),
	preload("res://assets/sprites/environment/cave_ambient_v1/cave_dust_mote.png"),
	preload("res://assets/sprites/environment/cave_ambient_v1/cave_rock_chip.png"),
	preload("res://assets/sprites/environment/cave_ambient_v1/cave_mist.png")]
static var atlas_compartidos: Array[AtlasTexture] = []
var elementos: Array[Dictionary] = []
var tiempo: float = 0.0

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	if atlas_compartidos.is_empty():
		for textura in TEXTURAS:
			var imagen: Image = textura.get_image()
			if imagen.is_compressed():
				imagen.decompress()
			var atlas := AtlasTexture.new()
			atlas.atlas = textura
			atlas.region = imagen.get_used_rect()
			atlas.filter_clip = true
			atlas_compartidos.append(atlas)
	for tipo in range(4):
		var atlas := atlas_compartidos[tipo]
		for i in range([gotas, polvo, fragmentos, neblinas][tipo]):
			var sprite := Sprite3D.new()
			sprite.name = ["Gota", "Polvo", "Fragmento", "Neblina"][tipo] + str(i)
			sprite.texture = atlas
			sprite.pixel_size = [0.12, 0.07, 0.10, 3.5][tipo] * rng.randf_range(0.85, 1.15) / maxf(atlas.region.size.x, atlas.region.size.y)
			sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			# Relleno tenue en partículas translúcidas; gotas y roca reciben luz local.
			sprite.shaded = tipo == 0 or tipo == 2
			if tipo == 1:
				sprite.modulate = Color(0.75, 0.8, 0.84, 1)
			elif tipo == 3:
				sprite.modulate = Color(0.52, 0.6, 0.66, 1)
			sprite.no_depth_test = false
			sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(sprite)
			elementos.append({"sprite": sprite, "tipo": tipo, "fase": rng.randf() * 30.0,
				"ritmo": rng.randf_range(0.8, 1.2), "base": Vector3(rng.randf_range(-extension.x, extension.x), rng.randf_range(0.2, 0.8), rng.randf_range(-extension.y, extension.y))})
	_actualizar()

func _process(delta: float) -> void:
	tiempo += delta * velocidad
	_actualizar()

func _actualizar() -> void:
	var camara := get_viewport().get_camera_3d()
	for e in elementos:
		var sprite: Sprite3D = e.sprite
		var t: float = tiempo * e.ritmo + e.fase
		var base: Vector3 = e.base
		var giro := 0.0
		match int(e.tipo):
			0, 2:
				var roca: bool = e.tipo == 2
				var periodo := 9.0 if roca else 2.8
				var caida := sqrt(2.0 * altura / 9.8)
				var edad := fposmod(t, periodo)
				var avance := clampf(edad / caida, 0.0, 1.0)
				sprite.position = Vector3(base.x + (avance * 0.18 if roca else 0.0), maxf(0.0, altura - 4.9 * edad * edad), base.z)
				sprite.modulate.a = clampf(minf(avance * 12.0, (1.0 - avance) * 12.0), 0.0, 1.0)
				giro = edad * 4.0 if roca else 0.0
			1:
				sprite.position = Vector3(base.x + sin(t * 0.27) * 0.35, base.y * altura + sin(t * 0.4) * 0.08, base.z + cos(t * 0.21) * 0.3)
				sprite.modulate.a = 0.45 + 0.2 * sin(t * 0.6)
				giro = t * 0.1
			3:
				var ciclo := fposmod(t / 24.0, 1.0)
				sprite.position = Vector3(lerpf(-extension.x, extension.x, ciclo), 0.45 + sin(t * 0.25) * 0.06, base.z)
				sprite.modulate.a = maxf(0.0, sin(ciclo * PI)) * 0.42
		if camara != null:
			sprite.global_basis = camara.global_basis.orthonormalized()
			sprite.rotate_object_local(Vector3.FORWARD, giro)

