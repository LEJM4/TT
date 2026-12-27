class_name Parcel
extends CharacterBody2D
## Parcel - ein Paket, das auf den Förderbändern mitfährt (L4b).
##
## Von selbst bewegt es sich nicht: Das Band schiebt es (ConveyorBelt). Man kommt nicht hindurch,
## kann es aber zerschlagen (Kinder Health und Hurtbox). Ein Stempel (Press ohne Schaden) drückt
## ihm "Retour" auf. Welches Bild es hat, sagt kind; die Bilder liegen nebeneinander im Blatt, in
## der zweiten Reihe dieselben mit Stempel.
## Hinlegen und wieder einsammeln tut es eine Paketlinie (ParcelLine).
##
## Abschalten: Knoten löschen.

## Es ist kaputt gegangen.
signal broken
## Jemand hat ihm einen Stempel aufgedrückt.
signal stamped

## Welches Bild: 0 ist das erste im Blatt.
@export var kind := 0

## Trägt es schon einen Stempel?
var is_stamped := false

@onready var _picture := get_node_or_null("Picture") as Sprite2D
@onready var _health := get_node_or_null("Health") as Health


func _ready() -> void:
	if _health != null:
		_health.died.connect(_on_died)
	_show()


## Drückt ihm den Stempel auf.
func stamp() -> void:
	if is_stamped:
		return
	is_stamped = true
	_show()
	stamped.emit()


func _on_died() -> void:
	broken.emit()
	queue_free()


func _show() -> void:
	if _picture == null:
		return
	var column := kind % maxi(_picture.hframes, 1)
	var row := 1 if is_stamped and _picture.vframes > 1 else 0
	_picture.frame_coords = Vector2i(column, row)
