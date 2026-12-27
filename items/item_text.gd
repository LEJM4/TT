class_name ItemText
extends RefCounted
## ItemText - Art und Werte eines Gegenstands als eine Zeile, für die Fenster (Z).
##
## Inventar und Lagerkiste zeigen denselben Text, etwa "Waffe - Schaden 15, Pause 0,5 s"
## oder "Materialien"; seit Z2 auch der Laden. values() nennt die Werte einzeln, für die
## Werkbank. Nur Text, er entscheidet nichts.


## Art und Werte als eine Zeile; leer ohne Gegenstand.
static func describe(item: ItemData) -> String:
	if item == null:
		return ""
	var gear := item as EquipmentData
	if gear != null:
		var bonus := gear.describe()
		if bonus.is_empty():
			return gear.get_slot_name()
		return "%s - %s" % [gear.get_slot_name(), bonus]
	var kind := ItemData.CATEGORY_NAMES[item.category]
	var ammo := item as AmmoData
	if ammo != null and ammo.shot != null:
		if ammo.shot.damage > 0.0:
			return "%s - Geschoss, Schaden %d" % [kind, roundi(ammo.shot.damage)]
		return "%s - Geschoss, Explosion %d" % [kind, roundi(ammo.shot.explosion_damage)]
	var potion := item as PotionData
	if potion != null and not potion.effect_text.is_empty():
		return "%s - %s" % [kind, potion.effect_text]
	return kind


## Die Werte einzeln, je Name und Zahl, etwa ["Schaden", "15"]; leer, wenn er keine hat (Z2).
static func values(item: ItemData) -> Array[PackedStringArray]:
	var gear := item as EquipmentData
	if gear != null:
		return gear.get_values()
	var result: Array[PackedStringArray] = []
	var ammo := item as AmmoData
	if ammo != null and ammo.shot != null and ammo.shot.damage > 0.0:
		result.append(PackedStringArray(["Schaden", str(roundi(ammo.shot.damage))]))
	return result
