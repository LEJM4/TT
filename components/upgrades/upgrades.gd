class_name Upgrades
extends Node
## Upgrades - weiß, was eine Figur an der Werkbank verbessert hat (Z2).
##
## Benutzung: die Szene upgrades.tscn als Kind mit dem Namen "Upgrades" an die Spielfigur
## hängen, vor "Equipment" und "PlayerProgress". Er merkt sich je Gegenstand eine Stufe -
## für alle Stücke davon: Wer seine Shuriken schärft, wirft ab dann nur noch scharfe, auch
## die aus dem Korb. Was die Stufen bringen, steht in catalog (data/upgrades/).
## improve(gegenstand) liefert ihn mit seinen besseren Werten. Danach fragen Equipment und
## AmmoSelector, wenn sie rechnen, und die Fenster, wenn sie Namen und Werte zeigen
## (Upgrades.shown). Im Inventar liegt weiter der Gegenstand selbst.
## Eine Stufe weiter geht es nur mit raise() - das tut die Werkbank, nachdem bezahlt ist.
## Für den Spielstand liefert get_saved_state() die Stufen; das macht PlayerProgress.
##
## Abschalten: Knoten löschen - alles hat wieder seine einfachen Werte, die Werkbank bietet
## nichts an.

## Dieser Gegenstand ist jetzt auf dieser Stufe; item null: Alles kam neu aus dem Spielstand.
signal changed(item: ItemData, level: int)

## Unter diesem Namen hängt er an der Figur.
const NODE_NAME := "Upgrades"

## Was sich verbessern lässt und was es bringt.
@export var catalog: UpgradeCatalog

# Je Gegenstand, seiner Kennung nach, die Stufe.
var _levels := {}
# Schon gerechnete Kopien, damit nicht jeder Wurf neu rechnet: "kunai+1" -> ItemData.
var _made := {}


func _ready() -> void:
	if catalog == null:
		push_warning("Upgrades: keine Liste gesetzt - es lässt sich nichts verbessern.")
		return
	for problem in catalog.check():
		push_warning("Upgrades: %s" % problem)


## Der Baustein dieser Figur; null, wenn sie keinen hat.
static func of(figure: Node) -> Upgrades:
	if not is_instance_valid(figure):
		return null
	return figure.get_node_or_null(NODE_NAME) as Upgrades


## So zeigen Fenster einen Gegenstand dieser Figur: mit Stufe und besseren Werten, wenn er
## welche hat, sonst ihn selbst.
static func shown(figure: Node, item: ItemData) -> ItemData:
	var own := of(figure)
	return own.improve(item) if own != null else item


## Auf welcher Stufe ist dieser Gegenstand? 0: wie gefunden.
func get_level(item: ItemData) -> int:
	if item == null:
		return 0
	return int(_levels.get(String(item.id), 0))


## So viele Stufen gibt es für ihn; 0: Er lässt sich nicht verbessern.
func get_level_count(item: ItemData) -> int:
	var path := _path_of(item)
	return path.get_level_count() if path != null else 0


## Die nächste Stufe; null, wenn es keine gibt.
func get_next_step(item: ItemData) -> UpgradeStep:
	var path := _path_of(item)
	return path.get_step_after(get_level(item)) if path != null else null


## Der Gegenstand mit den Werten seiner Stufe.
func improve(item: ItemData) -> ItemData:
	return _at_level(item, get_level(item))


## Der Gegenstand, wie er nach der nächsten Stufe wäre.
func preview(item: ItemData) -> ItemData:
	return _at_level(item, get_level(item) + 1)


## Hebt ihn um eine Stufe. Liefert, ob es eine gab.
func raise(item: ItemData) -> bool:
	if get_next_step(item) == null:
		return false
	var level := get_level(item) + 1
	_levels[String(item.id)] = level
	changed.emit(item, level)
	return true


## Alle Stufen für den Spielstand, etwa {"iron_sword": 1}.
func get_saved_state() -> Dictionary:
	return _levels.duplicate()


## Stellt die Stufen aus dem Spielstand her. Unbekanntes bleibt liegen und stört nicht.
func apply_saved_state(data: Dictionary) -> void:
	_levels.clear()
	for id: Variant in data:
		var level: Variant = data[id]
		if level is int or level is float:
			_levels[str(id)] = maxi(int(level), 0)
	changed.emit(null, 0)


func _path_of(item: ItemData) -> UpgradePath:
	return catalog.find(item) if catalog != null else null


func _at_level(item: ItemData, level: int) -> ItemData:
	if item == null or level <= 0:
		return item
	var path := _path_of(item)
	if path == null:
		return item
	var key := "%s+%d" % [item.id, mini(level, path.get_level_count())]
	if not _made.has(key):
		_made[key] = path.improved(level)
	return _made[key]
