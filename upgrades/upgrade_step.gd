class_name UpgradeStep
extends Resource
## UpgradeStep - eine Stufe an der Werkbank (Z2): was sie kostet und was sie bringt.
##
## Teil eines UpgradePath. Jede Zahl kommt zu den Werten der Stufe davor dazu. Was zum
## Gegenstand nicht passt, bleibt ohne Wirkung - Schaden etwa zählt nur bei Waffen und
## Geschossen.

## Was sie kostet: Münzen und Material, jedes einmal.
@export var cost: Array[ItemStack] = []
@export_group("Bringt")
## Waffe oder Geschoss: so viel mehr Schaden.
@export var damage := 0.0
## Fernkampf und Anhänger: so viel mehr Schaden macht jedes Geschoss.
@export var projectile_damage := 0.0
## So viel weniger Schaden macht jeder Treffer.
@export var armor := 0.0
## So viel mehr Leben. Ein Herz sind 20.
@export var max_health := 0.0
## So viel mehr Ausdauer.
@export var max_stamina := 0.0
## So viel mehr Energie (L4c).
@export var max_energy := 0.0
## So viel weiter reicht das Licht; 0,2 heißt: um ein Fünftel.
@export_range(0.0, 4.0, 0.05) var light := 0.0


## Bringt die Stufe überhaupt etwas?
func has_effect() -> bool:
	return damage != 0.0 or projectile_damage != 0.0 or armor != 0.0 or max_health != 0.0 or max_stamina != 0.0 or max_energy != 0.0 or light != 0.0
