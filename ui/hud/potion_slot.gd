extends Control
## PotionSlot - die Heiltränke einer Spielfigur, unten neben dem Geschoss (Z2).
##
## Kinder: Cell mit Icon (Symbol) und Count (Anzahl), Flash (rotes Aufblitzen) und Key (die
## Taste darunter). Zu sehen ist der Platz, sobald die Figur zum ersten Mal einen Trank hatte -
## den Merker dafür setzt ihr Baustein PotionBelt. Ohne Trank ist das Symbol blass. Wollte sie
## trinken und es ging nicht, weil keiner da ist oder das Leben voll ist, blitzt der Platz rot.
## Er zeigt nur an; getrunken wird am PotionBelt. Das HUD ruft bind().
##
## Abschalten: den Knoten aus hud.tscn löschen.

## Symbol, solange kein Trank da ist.
@export var empty_item: ItemData
## So lange blitzt der Platz, in Sekunden.
@export var flash_time := 0.3
## So blass ist das Symbol ohne Trank.
@export_range(0.0, 1.0, 0.05) var empty_alpha := 0.35

var _belt: PotionBelt
var _inventory: Inventory

@onready var _icon := $Cell/Icon as TextureRect
@onready var _count := $Cell/Count as Label
@onready var _flash := $Flash as CanvasItem


func _ready() -> void:
	visible = false
	_flash.modulate.a = 0.0


## Zeigt die Tränke dieser Figur; null blendet den Platz aus.
func bind(player: Node) -> void:
	if is_instance_valid(_belt) and _belt.refused.is_connected(_on_refused):
		_belt.refused.disconnect(_on_refused)
	if is_instance_valid(_inventory) and _inventory.changed.is_connected(_refresh):
		_inventory.changed.disconnect(_refresh)
	_belt = player.get_node_or_null(PotionBelt.NODE_NAME) as PotionBelt if player != null else null
	_inventory = player.get_node_or_null("Inventory") as Inventory if player != null else null
	if _belt != null:
		_belt.refused.connect(_on_refused)
	if _inventory != null:
		_inventory.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	if _belt == null:
		visible = false
		return
	var potion := _belt.get_potion()
	var count := _belt.get_count()
	visible = count > 0 or _belt.is_known()
	var shown: ItemData = potion if potion != null else empty_item
	_icon.texture = shown.icon if shown != null else null
	_icon.modulate.a = 1.0 if count > 0 else empty_alpha
	_count.text = str(count)


func _on_refused(reason: StringName) -> void:
	# In der kurzen Pause nach einem Schluck blitzt nichts - es geht ja gleich weiter.
	if not visible or reason == &"busy":
		return
	_flash.modulate.a = 1.0
	var tween := _flash.create_tween()
	tween.tween_property(_flash, "modulate:a", 0.0, flash_time)
