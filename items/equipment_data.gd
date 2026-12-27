class_name EquipmentData
extends ItemData
## EquipmentData - ein Gegenstand zum Anlegen: Waffe, Fernkampf, Rüstung oder Anhänger (M11).
##
## Er liegt im Inventar wie jeder Gegenstand; angelegt wird er über den Baustein
## Equipment der Figur, auf den Platz aus slot. Was er bewirkt, steht in seinen
## Werten; leere Werte wirken nicht. Gegenstände liegen unter data/items/,
## etwa katana.tres oder ruby_charm.tres.

## Ausrüstungsplätze einer Figur.
enum Slot { WEAPON, RANGED, ARMOR, CHARM }

## Namen der Plätze für die Anzeige, in der Reihenfolge von Slot.
const SLOT_NAMES: Array[String] = ["Waffe", "Fernkampf", "Rüstung", "Anhänger"]

## Auf welchen Platz er gehört.
@export var slot := Slot.WEAPON
## Waffe: die Werte des Schwerthiebs - Schaden, Trefferzone, Pause.
@export var melee: MeleeStats
## Fernkampf: so viel mehr Schaden macht jedes Geschoss beim Aufprall.
@export var projectile_damage_bonus := 0.0
## Rüstung: so viel weniger Schaden macht jeder Treffer; mindestens 1 bleibt.
@export var armor := 0.0
## Anhänger: so viel mehr Leben.
@export var max_health_bonus := 0.0
## Anhänger: so viel mehr Ausdauer, also länger sprinten (Z2).
@export var max_stamina_bonus := 0.0
## So viel mehr Energie für Fähigkeiten (L4c), 40 macht aus 100 Punkten 140.
@export var max_energy_bonus := 0.0
## Anhänger: so viel weiter reicht das Licht um die Figur, nachts und in Höhlen (L2a). 0,5
## heißt: um die Hälfte weiter.
@export_range(0.0, 4.0, 0.05) var light_bonus := 0.0


## Name des Platzes, etwa "Waffe".
func get_slot_name() -> String:
	return SLOT_NAMES[slot]


## Die Werte als kurzer Text für die Fenster, etwa "Schaden 15, Pause 0,5 s" oder "Schutz 5".
func describe() -> String:
	var parts := PackedStringArray()
	for value in get_values():
		parts.append(" ".join(value))
	return ", ".join(parts)


## Dieselben Werte einzeln, je Name und Zahl, etwa ["Schaden", "15"] - für die Werkbank (Z2).
## Die Wörter sind kurz, damit auch zwei Werte in eine Zeile des Inventars passen.
func get_values() -> Array[PackedStringArray]:
	var values: Array[PackedStringArray] = []
	if melee != null:
		values.append(PackedStringArray(["Schaden", _number(melee.damage)]))
		values.append(PackedStringArray(["Pause", "%s s" % _number(melee.cooldown)]))
	if projectile_damage_bonus != 0.0:
		values.append(PackedStringArray(["Wurfschaden", "%+d" % roundi(projectile_damage_bonus)]))
	if armor != 0.0:
		values.append(PackedStringArray(["Schutz", _number(armor)]))
	if max_health_bonus != 0.0:
		values.append(PackedStringArray(["Leben", "%+d" % roundi(max_health_bonus)]))
	if max_stamina_bonus != 0.0:
		values.append(PackedStringArray(["Ausdauer", "%+d" % roundi(max_stamina_bonus)]))
	if max_energy_bonus != 0.0:
		values.append(PackedStringArray(["Energie", "%+d" % roundi(max_energy_bonus)]))
	if light_bonus != 0.0:
		values.append(PackedStringArray(["Licht", "%+d %%" % roundi(light_bonus * 100.0)]))
	return values


# Zahl mit deutschem Komma und ohne überflüssige Nullen: 0.5 wird "0,5", 15.0 wird "15".
func _number(value: float) -> String:
	if is_equal_approx(value, roundf(value)):
		return str(roundi(value))
	var text := ("%.2f" % value).rstrip("0").rstrip(".")
	return text.replace(".", ",")
