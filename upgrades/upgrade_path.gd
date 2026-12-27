class_name UpgradePath
extends Resource
## UpgradePath - so lässt sich ein Gegenstand an der Werkbank verbessern (Z2).
##
## Je Gegenstand eine Datei in data/upgrades/, etwa iron_sword.tres: der Gegenstand und seine
## Stufen, meist zwei. Damit die Werkbank sie kennt, steht sie in data/upgrades/catalog.tres.
## improved() liefert den Gegenstand, wie er auf einer Stufe ist: eine Kopie mit besseren
## Werten und dem Namen "Schwert +1". Die Kopie dient nur zum Rechnen und Zeigen - im
## Inventar und im Spielstand liegt immer der Gegenstand selbst.

## Um diesen Gegenstand geht es: Ausrüstung oder ein Geschoss.
@export var item: ItemData
## Seine Stufen, der Reihe nach.
@export var steps: Array[UpgradeStep] = []


## So viele Stufen gibt es.
func get_level_count() -> int:
	return steps.size()


## Die Stufe, die nach level kommt; null, wenn es keine mehr gibt.
func get_step_after(level: int) -> UpgradeStep:
	if level < 0 or level >= steps.size():
		return null
	return steps[level]


## Der Gegenstand auf dieser Stufe; auf Stufe 0 er selbst.
func improved(level: int) -> ItemData:
	var count := clampi(level, 0, steps.size())
	if item == null or count == 0:
		return item
	var copy := item.duplicate() as ItemData
	copy.display_name = "%s +%d" % [item.display_name, count]
	var gear := copy as EquipmentData
	if gear != null and gear.melee != null:
		# Eine eigene Kopie: Die Werte-Datei der Waffe bleibt, wie sie ist.
		gear.melee = gear.melee.duplicate() as MeleeStats
	var ammo := copy as AmmoData
	if ammo != null and ammo.shot != null:
		ammo.shot = ammo.shot.duplicate() as RangedStats
	for index in count:
		if steps[index] == null:
			continue
		if gear != null:
			_add_to_gear(gear, steps[index])
		elif ammo != null and ammo.shot != null:
			ammo.shot.damage += steps[index].damage
	return copy


## Prüft die Datei; eine leere Liste heißt: alles in Ordnung.
func check() -> PackedStringArray:
	var problems := PackedStringArray()
	if item == null:
		problems.append("Es fehlt der Gegenstand.")
		return problems
	if not item is EquipmentData and not item is AmmoData:
		problems.append("%s lässt sich nicht verbessern: weder Ausrüstung noch Geschoss." % item.display_name)
	for index in steps.size():
		var step := steps[index]
		if step == null:
			problems.append("%s: Stufe %d ist leer." % [item.display_name, index + 1])
			continue
		if not step.has_effect():
			problems.append("%s: Stufe %d bringt nichts." % [item.display_name, index + 1])
		var named := {}
		for part in step.cost:
			if part == null or part.item == null:
				problems.append("%s: Bei den Kosten von Stufe %d fehlt ein Gegenstand." % [item.display_name, index + 1])
			elif named.has(part.item.id):
				problems.append("%s: %s steht zweimal bei den Kosten von Stufe %d." % [item.display_name, part.item.display_name, index + 1])
			else:
				named[part.item.id] = true
	return problems


func _add_to_gear(gear: EquipmentData, step: UpgradeStep) -> void:
	if gear.melee != null:
		gear.melee.damage += step.damage
	gear.projectile_damage_bonus += step.projectile_damage
	gear.armor += step.armor
	gear.max_health_bonus += step.max_health
	gear.max_stamina_bonus += step.max_stamina
	gear.max_energy_bonus += step.max_energy
	gear.light_bonus += step.light
