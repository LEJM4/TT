class_name Rammer
extends Node
## Rammer - wer im Ansturm gegen etwas Zerbrechliches prallt, macht es kaputt (L3c).
##
## Hängt als Kind an einem Gegner mit Ansturm (EnemyChargeAttack, attack_path). Meldet der
## einen Aufprall (crashed), sieht der Baustein nach, wogegen der Gegner gerannt ist: Hat
## das Ding eine Hurtbox - Kiste, Kettenpfeiler -, bekommt sie damage Schaden, gleich
## welche Arten von Treffern sie sonst annimmt. So lässt sich der Hauptmann in der
## Schatzkammer gegen die Pfeiler locken, an denen die Drachenmutter hängt.
## Benommen ist er danach wie nach jedem Aufprall.
##
## Abschalten: Knoten löschen - er prallt nur ab.

## Er hat etwas gerammt.
signal rammed(thing: Node2D)

## Der Ansturm, auf den er hört.
@export var attack_path: NodePath = ^"../Attacks/Charge"
## So viel Schaden richtet ein Aufprall an.
@export_range(1.0, 9999.0, 1.0) var damage := 200.0

var _body: CharacterBody2D


func _ready() -> void:
	_body = get_parent() as CharacterBody2D
	var attack := get_node_or_null(attack_path) as EnemyChargeAttack
	if _body == null or attack == null:
		push_warning("Rammer an %s: kein Ansturm unter %s gefunden." % [get_parent().name, attack_path])
		return
	attack.crashed.connect(_on_crashed)


func _on_crashed(direction: Vector2) -> void:
	var hit: Array[Node2D] = []
	for index in _body.get_slide_collision_count():
		var thing := _body.get_slide_collision(index).get_collider() as Node2D
		if thing == null or hit.has(thing):
			continue
		hit.append(thing)
		var hurtbox := thing.get_node_or_null("Hurtbox") as Hurtbox
		if hurtbox != null and hurtbox.receive_hit(damage, direction):
			rammed.emit(thing)
