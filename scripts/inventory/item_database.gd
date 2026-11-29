class_name ItemDatabase
extends RefCounted

## Registro centralizado y escáner automático de ítems del juego.
## Descubre dinámicamente cualquier recurso .tres creado en res://data/items/.
## Permite añadir nuevos ítems simplemente guardando un nuevo .tres en esa carpeta.

const CARPETA_ITEMS: String = "res://data/items/"

static var _cache_items: Dictionary = {}
static var _inicializado: bool = false

## Inicializa la base de datos escaneando res://data/items/
static func inicializar() -> void:
	_cache_items.clear()
	
	for nombre in ResourceLoader.list_directory(CARPETA_ITEMS):
		if nombre.get_extension() in ["tres", "res"]:
			_registrar_item_archivo(CARPETA_ITEMS + nombre)
	_inicializado = true

## Registra un archivo de recurso en la caché
static func _registrar_item_archivo(ruta: String) -> void:
	if not ResourceLoader.exists(ruta):
		return
	var res = load(ruta)
	if res is InventoryItem:
		var item: InventoryItem = res as InventoryItem
		if not item.id.is_empty():
			_cache_items[item.id] = item

## Obtiene un ítem por su ID único (ej: "queso_nordico")
static func obtener_item(item_id: String) -> InventoryItem:
	if not _inicializado or _cache_items.is_empty():
		inicializar()
	return _cache_items.get(item_id, null)

## Registra dinámicamente un ítem en tiempo de ejecución
static func registrar_item(item: InventoryItem) -> void:
	if item != null and not item.id.is_empty():
		_cache_items[item.id] = item

## Devuelve la lista completa de todos los ítems registrados en el proyecto
static func obtener_todos_los_items() -> Array[InventoryItem]:
	if not _inicializado or _cache_items.is_empty():
		inicializar()
	var lista: Array[InventoryItem] = []
	for k in _cache_items.keys():
		lista.append(_cache_items[k])
	return lista

## Devuelve un duplicado del diccionario completo con todos los ítems indexados por ID
static func obtener_diccionario_items() -> Dictionary:
	if not _inicializado or _cache_items.is_empty():
		inicializar()
	return _cache_items.duplicate()


## Comprueba si existe un ítem con el id dado
static func tiene_item(item_id: String) -> bool:
	if not _inicializado:
		inicializar()
	return _cache_items.has(item_id)
