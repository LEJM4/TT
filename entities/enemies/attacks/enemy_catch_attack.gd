class_name EnemyCatchAttack
extends EnemyAttack
## EnemyCatchAttack - Angriffs-Modul: Der Gegner packt sein Ziel, statt es zu verletzen (L3b).
##
## Als "Waffe" löst er den Baustein Catcher neben dem Gegner aus; der bringt die Figur weg.
## Solange er sie festhält, steht der Gegner still.
##
## Abschalten: enabled aus oder den Knoten löschen - der Gegner verfolgt nur.


func _ready() -> void:
	super()
	if weapon != null and not (weapon is Catcher):
		push_warning("EnemyCatchAttack %s: \"%s\" ist kein Catcher." % [name, weapon_name])
		weapon = null


func is_busy() -> bool:
	var catcher := weapon as Catcher
	return catcher != null and catcher.is_busy()


func _weapon_ready() -> bool:
	return (weapon as Catcher).can_catch()


func _weapon_reach() -> float:
	return (weapon as Catcher).reach


func _trigger(_direction: Vector2) -> bool:
	return (weapon as Catcher).catch(enemy.target)
