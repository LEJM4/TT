class_name Porter
extends StagedNpc
## Porter - ein Pförtner-Roboter am Fabriktor (L4a): "Karte bitte."
##
## Er ist ein StagedNpc, den der Stun anhält (Kind "Stunnable"): Solange er stillsteht, redet er
## nicht und hält auch nichts fest. Ob die Schranke aufgeht, entscheidet ein StillCue, der beide
## Pförtner beobachtet.
##
## Abschalten: Knoten löschen - er bewacht nichts mehr. Fehlen beide, bleibt die Schranke zu.

@onready var _stunnable := get_node_or_null("Stunnable") as Stunnable


func _ready() -> void:
	if _stunnable != null:
		_stunnable.stunned.connect(func(_seconds: float) -> void: _on_still(true))
		_stunnable.recovered.connect(func() -> void: _on_still(false))
	super()


## Steht er gerade still?
func is_still() -> bool:
	return _stunnable != null and _stunnable.is_stunned()


func has_news() -> bool:
	return not is_still() and super()


func _on_still(still: bool) -> void:
	if _interactable != null and not is_talking():
		_interactable.enabled = not still
	_refresh_bubble()
