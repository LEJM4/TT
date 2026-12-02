class_name MissionArea
extends Area2D
## MissionArea - eine Fläche, die Missionen meldet, wenn jemand sie betritt (L1a).
##
## Benutzung: die Szene mission_area.tscn ins Level legen, darunter eine
## CollisionShape2D - die Fläche -, und im Inspektor das Ereignis event wählen,
## etwa "companion_at_capsule". Betritt ein Körper der Gruppe group die Fläche,
## meldet sie das Ereignis (EventBus.mission_event); welche Mission es zählt,
## entscheidet der MissionTracker - so lässt sich "Ort erreichen" als
## Ereignis-Ziel bauen. Wen sie bemerkt, sagt ihre Maske: in der Szene die
## Spielfiguren (Ebene 2 "player"); für Begleiter die Ebene 9 "companion" und die
## Gruppe "companions" - so am Landepunkt der Steinzeit für den Bären.
## Hat sie ein Kind "Condition" (MissionCondition), meldet sie erst, wenn dessen
## Ziel erfüllt ist; steht dann schon jemand auf der Fläche, meldet sie sofort.
## So zählt "Zurück zur Zeitkapsel" erst, wenn das Rätsel gelöst ist.
## Sie meldet bei jedem Betreten; mehr als count zählt der MissionTracker nicht.
##
## Abschalten: Knoten löschen - das Ereignis kommt nicht mehr.

## Jemand aus der Gruppe hat die Fläche betreten, während die Bedingung erfüllt ist.
signal reached(body: Node2D)

## Name des Ereignisses, etwa "companion_at_capsule". Leer: nur das Signal reached.
@export var event: StringName = &""
## Nur Körper dieser Gruppe zählen, etwa "companions". Leer: jeder, den die Maske sieht.
@export var group: StringName = &""

@onready var _condition := get_node_or_null("Condition") as MissionCondition


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if _condition != null:
		_condition.met_changed.connect(_on_condition_changed)


## Darf sie gerade melden - ohne Bedingung immer?
func is_open() -> bool:
	return _condition == null or _condition.is_met


func _on_body_entered(body: Node2D) -> void:
	if is_open() and _counts(body):
		_report(body)


func _on_condition_changed(is_met: bool) -> void:
	if not is_met:
		return
	for body in get_overlapping_bodies():
		if _counts(body):
			_report(body)
			return


func _counts(body: Node2D) -> bool:
	return group == &"" or body.is_in_group(group)


func _report(body: Node2D) -> void:
	reached.emit(body)
	if event != &"":
		EventBus.mission_event.emit(event, 1)
