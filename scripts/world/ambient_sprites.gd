extends Node3D
## Ambientación reutilizable. El origen es el suelo local; sin colisión ni input.
@export_range(0, 40) var hojas: int = 12
@export_range(0, 12) var libelulas: int = 3
@export_range(0, 8) var aves: int = 2
@export var extension := Vector2(8.0, 5.0)
@export_range(1.0, 12.0) var altura: float = 4.0
@export var semilla: int = 42
@export_range(0.1, 3.0) var velocidad: float = 1.0
const TEXTURAS = [
	preload("res://assets/sprites/environment/house_ambient_v1/falling_leaf_green.png"),
	preload("res://assets/sprites/environment/house_ambient_v1/dragonfly.png"),
	preload("res://assets/sprites/environment/house_ambient_v1/gliding_bird.png")]
static var atlas_compartidos: Array[AtlasTexture] = []
var elementos: Array[Dictionary] = []
var tiempo: float = 0.0

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	# Recortar el margen transparente una sola vez para todas las zonas.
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
	for tipo in range(3):
		var atlas := atlas_compartidos[tipo]
		var region := atlas.region
		for i in range([hojas, libelulas, aves][tipo]):
			var sprite := Sprite3D.new()
			sprite.name = ["Hoja", "Libelula", "Ave"][tipo] + str(i)
			sprite.texture = atlas
			sprite.pixel_size = [0.22, 0.28, 0.65][tipo] * rng.randf_range(0.85, 1.15) / maxf(region.size.x, region.size.y)
			sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			sprite.no_depth_test = false
			sprite.shaded = true
			sprite.double_sided = true
			sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(sprite)
			elementos.append({"sprite": sprite, "tipo": tipo, "fase": rng.randf(), "direccion": 1.0 if rng.randf() > 0.5 else -1.0,
				"base": Vector3(rng.randf_range(-extension.x, extension.x), 0, rng.randf_range(-extension.y, extension.y))})
	_actualizar()

func _process(delta: float) -> void:
	tiempo += delta * velocidad
	_actualizar()

func _actualizar() -> void:
	var camara := get_viewport().get_camera_3d()
	for e in elementos:
		var sprite: Sprite3D = e.sprite
		var fase: float = e.fase
		var t := tiempo + fase * 20.0
		var base: Vector3 = e.base
		var giro := 0.0
		match int(e.tipo):
			0:
				var ciclo := fposmod(t * 0.13, 1.0)
				sprite.position = base + Vector3(sin(t * 1.7) * 0.55, (1.0 - ciclo) * altura, cos(t) * 0.25)
				giro = sin(t * 2.0) * 0.8 + t * 0.3
				sprite.modulate.a = minf(1.0, minf(ciclo, 1.0 - ciclo) * 10.0)
			1:
				sprite.position = base * 0.65 + Vector3(sin(t * 0.8) * 0.9, 1.0 + sin(t * 2.2) * 0.13, sin(t * 1.6) * 0.45)
				giro = sin(t * 0.8) * 0.3
			2:
				var ciclo := fposmod(t * 0.055, 1.0)
				sprite.position = Vector3(float(e.direccion) * lerpf(-extension.x - 2.0, extension.x + 2.0, ciclo), altura + 1.0 + sin(t * 0.7) * 0.25, base.z)
				giro = sin(t * 0.7) * 0.08
				sprite.modulate.a = minf(1.0, minf(ciclo, 1.0 - ciclo) * 12.0)
		if camara != null:
			sprite.global_basis = camara.global_basis.orthonormalized()
			sprite.rotate_object_local(Vector3.FORWARD, giro)
			if int(e.tipo) == 2:
				# El asset mira a la derecha; comparar velocidad con la derecha de la cámara.
				var rumbo := global_basis * Vector3(float(e.direccion), 0, 0)
				sprite.flip_h = rumbo.dot(camara.global_basis.x) < 0.0


