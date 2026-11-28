extends "res://scripts/combat/jarrito_battler.gd"
## Patrón por instancia: aprender el ritmo importa más que la suerte.
## Hereda la protección de derrota y el reinicio de clips no cíclicos.
@export var patron_ataques: Array[int] = [1, 2, 3, 0]
var _paso_patron: int = 0

func inicializar_stats() -> void:
	super.inicializar_stats()
	_paso_patron = 0

func elegir_accion_ia(azar: RandomNumberGenerator) -> BattlerAction:
	if patron_ataques.is_empty() or acciones.is_empty():
		return super.elegir_accion_ia(azar)
	var indice: int = patron_ataques[_paso_patron % patron_ataques.size()]
	_paso_patron += 1
	if indice < 0 or indice >= acciones.size():
		return super.elegir_accion_ia(azar)
	return acciones[indice]
