class_name DayNightClock
extends Node
## DayNightClock - die Uhr für Tag & Nacht (T1).
##
## Benutzung: day_night_clock.tscn liegt im LevelFrame und in der Testkammer - eine
## Uhr je Level; im Online-Spiel zählt später nur die des Gastgebers. Dauer, Farben
## und Hinweise kommen aus der Werte-Datei (DayNightSettings, data/world/day_night.tres).
## Die Uhr läuft nur in dem Level, in dem gerade ein Lauf läuft (GameState), und nicht
## in den Levels, die die Werte-Datei ausnimmt: In der Zeitkapsel steht die Zeit still.
## Jede Reise beginnt am Morgen. Die Uhrzeit gehört zum Levelstand: Die Uhr legt sie
## in jedem Bild bei GameState ab (set_day_time) - nach Rasten, Tod, Laden und
## Beenden geht es dort weiter; ein Spielstand ohne Uhrzeit beginnt am Morgen. Rasten
## am Zeitanker überspringt die Nacht nicht. Hält das Pausenmenü die Welt an, steht
## auch die Uhr; Inventar und Gespräche halten sie nicht an.
## Meldungen über den EventBus:
##   day_time_changed(sekunden, tageszeit, dunkelheit) in jedem Bild - und sofort als
##     Antwort auf day_time_requested, für alle, die den Stand gleich brauchen;
##   day_phase_changed(tageszeit, vorher), wenn eine neue Tageszeit beginnt;
##   notice_requested zu Beginn von Morgen und Abend - der Hinweis oben in der Mitte.
## Auf day_phase_requested springt sie zum Beginn einer Tageszeit (L4c), etwa zum Feierabend.
## Debug-Zeile "Zeit", etwa "Abend · noch 0:25". Nur im Debug-Build springt N
## (debug_next_daytime) zum Beginn der nächsten Tageszeit - nicht F9: Die hält im
## eingebetteten Spiel das ganze Spiel an (Pause der Spielleiste des Editors).
## Sie entscheidet nur die Uhrzeit; was daraus folgt, entscheiden die anderen.
##
## Abschalten: Knoten löschen - dann ist überall Tag; drinnen (RoomAmbient) bleibt es,
## wie es ist.

## Aktion der Test-Taste: zur nächsten Tageszeit springen (N, nur im Debug-Build).
const SKIP_ACTION := &"debug_next_daytime"
## Name der Debug-Zeile.
const DEBUG_KEY := "Zeit"
## Sekunden zwischen zwei Meldungen an die Debug-Anzeige.
const DEBUG_INTERVAL := 1.0

## Werte-Datei mit Dauer, Farben und Hinweisen.
@export var settings: DayNightSettings

var _running := false
var _seconds := 0.0
var _is_quiet := false
var _phase := &""
var _debug_left := 0.0


func _enter_tree() -> void:
	# Schon hier, vor jedem _ready(): Wer beim Erscheinen fragt, bekommt eine Antwort.
	if settings == null:
		push_warning("DayNightClock: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = DayNightSettings.new()
	_running = _runs_here()
	if not _running:
		return
	var saved := -1.0
	var state := _game_state()
	if state != null:
		saved = float(state.call("get_day_time"))
	_seconds = wrapf(saved if saved >= 0.0 else settings.start_seconds, 0.0, settings.day_length())
	_phase = settings.phase_at(_seconds)
	if not EventBus.day_time_requested.is_connected(_on_day_time_requested):
		EventBus.day_time_requested.connect(_on_day_time_requested)
	if not EventBus.day_phase_requested.is_connected(_on_day_phase_requested):
		EventBus.day_phase_requested.connect(_on_day_phase_requested)


func _exit_tree() -> void:
	if EventBus.day_time_requested.is_connected(_on_day_time_requested):
		EventBus.day_time_requested.disconnect(_on_day_time_requested)
	if EventBus.day_phase_requested.is_connected(_on_day_phase_requested):
		EventBus.day_phase_requested.disconnect(_on_day_phase_requested)


func _ready() -> void:
	if not _running:
		EventBus.debug_value_changed.emit(DEBUG_KEY, "steht still")
		return
	_store()
	_report()


func _process(delta: float) -> void:
	if not _running:
		return
	_set_time(_seconds + delta)
	_debug_left -= delta
	if _debug_left <= 0.0:
		_report()


func _unhandled_input(event: InputEvent) -> void:
	if not _running or not OS.is_debug_build() or not InputMap.has_action(SKIP_ACTION):
		return
	if event.is_action_pressed(SKIP_ACTION):
		get_viewport().set_input_as_handled()
		skip_to_next_phase()


## Läuft die Uhr in diesem Level?
func is_running() -> bool:
	return _running


## Die Uhrzeit in Sekunden ab dem Beginn des Morgens.
func get_seconds() -> float:
	return _seconds


## Die Tageszeit: &"dawn", &"day", &"dusk" oder &"night"; leer, wenn die Uhr steht.
func get_phase() -> StringName:
	return _phase if _running else &""


## Springt zum Beginn der nächsten Tageszeit - die Test-Taste N.
func skip_to_next_phase() -> void:
	if not _running:
		return
	_set_time(settings.phase_start(settings.next_phase(_phase)))
	_report()


func _set_time(seconds: float) -> void:
	_seconds = wrapf(seconds, 0.0, settings.day_length())
	_store()
	var phase := settings.phase_at(_seconds)
	if phase != _phase:
		var previous := _phase
		_phase = phase
		EventBus.day_phase_changed.emit(phase, previous)
		_notify(phase)
	_emit_state()


# Die Uhrzeit gehört zum Levelstand.
func _store() -> void:
	var state := _game_state()
	if state != null:
		state.call("set_day_time", _seconds)


func _emit_state() -> void:
	EventBus.day_time_changed.emit(_seconds, _phase, settings.darkness_at(_seconds))


func _notify(phase: StringName) -> void:
	if _is_quiet:
		return
	var text := ""
	match phase:
		&"dawn":
			text = settings.dawn_notice
		&"dusk":
			text = settings.dusk_notice
	if not text.is_empty():
		EventBus.notice_requested.emit(settings.notice_kind, text)


func _on_day_time_requested() -> void:
	if _running:
		_emit_state()


# Jemand möchte, dass diese Tageszeit beginnt (L4c), etwa der Feierabend den Abend.
func _on_day_phase_requested(phase: StringName, is_quiet: bool) -> void:
	if not _running or phase == _phase:
		return
	_is_quiet = is_quiet
	_set_time(settings.phase_start(phase))
	_is_quiet = false
	_report()


# Debug-Zeile "Zeit": Tageszeit und wie lange sie noch dauert.
func _report() -> void:
	_debug_left = DEBUG_INTERVAL
	var left := settings.phase_start(_phase) + settings.phase_length(_phase) - _seconds
	EventBus.debug_value_changed.emit(DEBUG_KEY, "%s · noch %s" % [settings.title_of(_phase), _clock_text(left)])


# Läuft hier die Zeit? Nur im laufenden Level und nicht in einem ausgenommenen.
func _runs_here() -> bool:
	var level_id := _level_id()
	if settings.is_excluded(level_id):
		return false
	var state := _game_state()
	if state == null:
		return true
	return state.call("has_run") == true and String(state.get("current_level")) == level_id


# Kennung des Levels wie bei GameState.level_id_of(): level_id der Level-Szene, sonst
# ihr Dateiname.
func _level_id() -> String:
	var root: Node = self
	while root.owner != null:
		root = root.owner
	var id: Variant = root.get("level_id")
	if (id is String or id is StringName) and not String(id).is_empty():
		return String(id)
	return root.scene_file_path.get_file().get_basename()


func _game_state() -> Node:
	return get_node_or_null("/root/GameState")


# Sekunden als Minuten und Sekunden, etwa "3:05".
static func _clock_text(seconds: float) -> String:
	var whole := maxi(ceili(seconds), 0)
	return "%d:%02d" % [floori(whole / 60.0), whole % 60]
