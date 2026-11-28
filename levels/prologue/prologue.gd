extends Control
## Prologue - der Prolog vor einem neuen Spiel (M21): ein paar Zeilen Text auf
## Schwarz, Seite für Seite.
##
## Der SceneManager zeigt diese Szene bei "Neues Spiel", wenn data/world/travel.tres
## sie als prologue_scene nennt. Den Text liest sie aus data (PrologueData, die
## Datei data/story/prologue.tres). E, Leertaste oder ein Klick zeigen die nächste
## Seite - blendet eine noch ein, steht sie sofort ganz da -, Esc überspringt den
## Rest. Nach der letzten Seite geht es mit SceneManager.start_game() ins
## Startlevel: Ein neues Spiel hat weder Lauf noch Zeitkapsel.
## Der Prolog speichert nichts und zählt keine Spielzeit - er hat keine level_id.
##
## Abschalten: in data/world/travel.tres prologue_scene leeren - ein neues Spiel
## beginnt gleich im Startlevel.

## Der Text des Prologs.
@export var data: PrologueData
## Szene, die ohne SceneManager folgt.
@export_file("*.tscn") var fallback_scene := "res://levels/stone_age/stone_age.tscn"

var _page := -1
var _done := false
var _fade: Tween

@onready var _text := $Page as Label
@onready var _hint := $Hint as Label


func _ready() -> void:
	if data == null:
		push_warning("Prologue: kein Text gesetzt - es geht gleich los.")
	else:
		for problem in data.check():
			push_warning("Prologue: %s" % problem)
	_hint.text = data.hint if data != null else ""
	_show_page(0)


func _unhandled_input(event: InputEvent) -> void:
	if _done:
		return
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_finish()
	elif event.is_action_pressed(&"dialog_next") or _is_click(event):
		get_viewport().set_input_as_handled()
		_next()


## Die Seite, die gerade zu sehen ist; -1 vor der ersten.
func get_page() -> int:
	return _page


## Ist der Prolog vorbei - geht es gerade ins Startlevel?
func is_done() -> bool:
	return _done


func _next() -> void:
	if _fade != null and _fade.is_running():
		_fade.kill()
		_text.modulate.a = 1.0
		return
	_show_page(_page + 1)


func _show_page(index: int) -> void:
	if data == null or index >= data.pages.size():
		_finish()
		return
	_page = index
	_text.text = data.pages[index]
	_text.modulate.a = 0.0
	_fade = create_tween()
	_fade.tween_property(_text, "modulate:a", 1.0, maxf(data.fade_time, 0.01))


func _finish() -> void:
	if _done:
		return
	var manager := get_node_or_null("/root/SceneManager")
	if manager != null:
		# Verweigert, solange der SceneManager noch überblendet - dann gilt der nächste Druck.
		_done = manager.call("start_game")
		return
	_done = true
	push_warning("Prologue: Kein SceneManager - es geht mit %s weiter." % fallback_scene)
	get_tree().change_scene_to_file(fallback_scene)


func _is_click(event: InputEvent) -> bool:
	var click := event as InputEventMouseButton
	return click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT
