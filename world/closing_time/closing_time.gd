class_name ClosingTime
extends Node2D
## ClosingTime - Feierabend (L4c): Die Uhr schlägt sechs, und die ganze Stadt geht nach Hause.
##
## Haben die Mäuse ein neues Zuhause (Kind "Home", MissionCondition) und sind sie eingezogen
## (family), führt dieser Knoten eine kurze Szene vor: Die Kamera blickt zum Uhrturm, die Zeiger
## aller Uhren rücken auf sechs (Gruppe "town_clocks"), es schlägt, und es wird Abend. Aus den
## Hallen strömen die Arbeiter, Fritzis Mama rennt zu ihrer Tochter, der Direktor rennt noch
## schneller - er musste elf Tage lang -, und auf dem Platz fliegen Zeitungen. Dann meldet er
## done_event an die Missionen; ab da stehen alle an ihren neuen Plätzen (MissionGate).
## Solange nimmt keine Figur Eingaben an.
## Wer mitspielt, sind Puppets unter "Cast"; wohin sie gehen, sagen Marker2D unter "Walks", in
## einem Knoten mit demselben Namen. Wer unter Cast "Worker" im Namen hat, kommt nacheinander;
## "Mother" und "Director" haben ihren eigenen Auftritt; alle übrigen hüpfen auf dem Platz.
## Plätze unter "Spots": LookClock, LookYard, LookStreet.
## Wird das Spiel mittendrin beendet, beginnt die Szene beim nächsten Mal von vorn. Sie startet
## nur, solange jemand im Raum room ist.
## Er entscheidet nichts außer dem Ende der Mission.
## Werte: data/world/closing_time.tres.
##
## Abschalten: Knoten löschen - es wird nie sechs, das letzte Ziel bleibt offen.

## Der nächste Teil beginnt.
signal step_changed(step: Step)
## Ein Glockenschlag.
signal struck
## Es ist sechs - und alle haben Feierabend.
signal finished

enum Step { WAITING, LOOKING, TURNING, GONG, YARD, RUSH, STREET, DONE }

const STEP_NAMES: Array[String] = ["wartet", "Blick zur Uhr", "die Zeiger rücken vor", "es schlägt", "Feierabend", "der Direktor rennt", "auf dem Platz", "vorbei"]
## Wer später losgeht, folgt um so viele Sekunden.
const WORKER_DELAY := 0.55

## Werte-Datei.
@export var settings: ClosingTimeSettings
## Der Raum, in dem es geschieht.
@export var room: Room
## Die Mäusefamilie: Erst wenn sie eingezogen ist, geht es los.
@export var family: MouseFamily
## Dieses Ereignis meldet er am Ende an die Missionen.
@export var done_event: StringName = &"six_oclock"
@export_group("Effekte")
## Klang im Bild, wenn es schlägt: der Ring und das Wort daneben.
@export var gong: EffectData
@export var gong_word: EffectData
## Über Fritzis Mama, wenn sie da ist.
@export var hearts: EffectData
## Ausruf über Fritzi.
@export var shout: EffectData
## Zeitungen, die in die Luft fliegen.
@export var papers: EffectData

var step := Step.WAITING

var _wait := 0.0
var _clock := 0.0
var _gongs_left := 0
var _locked: Array[int] = []
var _watched: Array[int] = []
var _paper_left := 0.0
# Je Puppe: die Punkte, die sie noch vor sich hat, und ihr Tempo.
var _walks := {}

@onready var _home := get_node_or_null("Home") as MissionCondition
@onready var _done := get_node_or_null("Done") as MissionCondition


func _ready() -> void:
	if settings == null:
		push_warning("ClosingTime: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = ClosingTimeSettings.new()
	for puppet in _cast(""):
		puppet.visible = false
	if _home == null or _done == null:
		push_warning("ClosingTime: Die Bedingungen Home und Done fehlen - es wird nie sechs.")
		set_physics_process(false)


func _exit_tree() -> void:
	_unlock()
	for id in _watched:
		EventBus.camera_focus_changed.emit(id, Vector2.ZERO, false)
	_watched.clear()


func _physics_process(delta: float) -> void:
	_clock += delta
	_wait -= delta
	match step:
		Step.WAITING:
			_look_for_start()
		Step.LOOKING:
			if _wait <= 0.0:
				_turn_clocks()
		Step.TURNING:
			if _wait <= 0.0:
				_gongs_left = settings.gongs
				EventBus.day_phase_requested.emit(&"dusk", true)
				_strike()
		Step.GONG:
			if _wait <= 0.0:
				_strike()
		Step.YARD:
			_send_workers()
			if _wait <= 0.0:
				_rush()
		Step.RUSH:
			if _wait <= 0.0:
				_celebrate()
		Step.STREET:
			_throw_papers(delta)
			if _wait <= 0.0:
				_finish()
	_guide_walks()
	_guide_camera()


## Läuft die Szene gerade?
func is_running() -> bool:
	return step != Step.WAITING and step != Step.DONE


# Es geht los, sobald die Mäuse eingezogen sind und jemand in der Stadt ist.
func _look_for_start() -> void:
	if not _home.is_met or _done.is_met or _players().is_empty():
		_wait = settings.start_delay
		return
	if family != null and is_instance_valid(family) and family.mode != MouseFamily.Mode.HIDDEN:
		_wait = settings.start_delay
		return
	if _wait > 0.0:
		return
	_lock()
	_begin(Step.LOOKING, settings.look_time)


func _turn_clocks() -> void:
	for node in get_tree().get_nodes_in_group(TownClock.GROUP):
		var clock := node as TownClock
		if clock != null:
			clock.run_to(settings.closing_minutes, settings.turn_time)
	_begin(Step.TURNING, settings.turn_time + 0.2)


func _strike() -> void:
	if _gongs_left <= 0:
		_open_yard()
		return
	_gongs_left -= 1
	if gong != null:
		OneShotEffect.spawn(gong, _spot("LookClock"), get_tree().current_scene)
	if gong_word != null:
		OneShotEffect.spawn(gong_word, _spot("LookClock") + Vector2(-58.0 if _gongs_left % 2 == 0 else 58.0, -20.0 + (_gongs_left % 3) * 9.0), get_tree().current_scene)
	struck.emit()
	_begin(Step.GONG, settings.gong_time)


# --- Die Leute ------------------------------------------------------------------------------------

func _open_yard() -> void:
	_begin(Step.YARD, settings.yard_time)
	_clock = 0.0
	if shout != null:
		OneShotEffect.spawn(shout, _spot("Fritzi") + Vector2(0.0, -26.0), get_tree().current_scene)
	for puppet in _cast("Mother"):
		_send(puppet, settings.speeds.y)


func _send_workers() -> void:
	var index := 0
	for puppet in _cast("Worker"):
		if not _walks.has(puppet) and not puppet.visible and _clock >= index * WORKER_DELAY:
			_send(puppet, settings.speeds.x)
		index += 1


func _rush() -> void:
	_begin(Step.RUSH, settings.rush_time)
	for puppet in _cast("Director"):
		_send(puppet, settings.speeds.z)


func _celebrate() -> void:
	_begin(Step.STREET, settings.street_time)
	_paper_left = 0.0
	for puppet in _cast(""):
		if not _is_walker(puppet):
			puppet.visible = true
			puppet.hop_every = randf_range(0.5, 0.9)


func _throw_papers(delta: float) -> void:
	_paper_left -= delta
	if papers == null or _paper_left > 0.0:
		return
	_paper_left = 0.22
	OneShotEffect.spawn(papers, _spot("LookStreet") + Vector2(randf_range(-96.0, 96.0), randf_range(-40.0, 44.0)), get_tree().current_scene)


func _finish() -> void:
	for puppet in _cast(""):
		puppet.queue_free()
	_walks.clear()
	_unlock()
	_begin(Step.DONE)
	if done_event != &"":
		EventBus.mission_event.emit(done_event, 1)
	finished.emit()


# Alle Puppets unter "Cast", deren Name so beginnt.
func _cast(prefix: String) -> Array[Puppet]:
	var list: Array[Puppet] = []
	var cast := get_node_or_null("Cast")
	if cast == null:
		return list
	for child in cast.get_children():
		var puppet := child as Puppet
		if puppet != null and not puppet.is_queued_for_deletion() and String(puppet.name).begins_with(prefix):
			list.append(puppet)
	return list


func _is_walker(puppet: Puppet) -> bool:
	return get_node_or_null("Walks/" + String(puppet.name)) != null


# Schickt eine Puppe los: Sie erscheint am ersten Punkt und geht zu allen weiteren.
func _send(puppet: Puppet, speed: float) -> void:
	var walk := get_node_or_null("Walks/" + String(puppet.name))
	if walk == null or walk.get_child_count() == 0:
		return
	var points: Array[Vector2] = []
	for child in walk.get_children():
		if child is Node2D:
			points.append((child as Node2D).global_position)
	puppet.global_position = points.pop_front()
	puppet.visible = true
	_walks[puppet] = {"points": points, "speed": speed}


func _guide_walks() -> void:
	for puppet: Variant in _walks.keys():
		if not is_instance_valid(puppet):
			_walks.erase(puppet)
			continue
		var walker := puppet as Puppet
		if walker.is_walking():
			continue
		var points: Array[Vector2] = _walks[puppet]["points"]
		if points.is_empty():
			if _walks[puppet].get("is_there") != true:
				_walks[puppet]["is_there"] = true
				_arrive(walker)
			continue
		walker.walk_to(points.pop_front(), float(_walks[puppet]["speed"]))


# Am Ziel: Mama umarmt Fritzi, die anderen sind zu Hause.
func _arrive(puppet: Puppet) -> void:
	if String(puppet.name).begins_with("Mother"):
		puppet.look(_spot("Fritzi") - puppet.global_position)
		if hearts != null:
			OneShotEffect.spawn(hearts, puppet.global_position.lerp(_spot("Fritzi"), 0.5) + Vector2(0.0, -10.0), get_tree().current_scene)
		return
	puppet.visible = false


# --- Hilfen ----------------------------------------------------------------------------------------

func _begin(new_step: Step, wait := 0.0) -> void:
	step = new_step
	_wait = wait
	step_changed.emit(step)
	EventBus.debug_value_changed.emit(String(name), STEP_NAMES[step] if is_running() else "")


func _players() -> Array[Node2D]:
	var list: Array[Node2D] = []
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player != null and player.get("is_dead") != true and (room == null or room.contains(player.global_position)):
			list.append(player)
	return list


func _lock() -> void:
	for player in _players():
		var id := int(player.get("player_id"))
		_locked.append(id)
		EventBus.menu_changed.emit(id, true)


func _unlock() -> void:
	for id in _locked:
		EventBus.menu_changed.emit(id, false)
	_locked.clear()


func _guide_camera() -> void:
	var now: Array[int] = []
	if is_running():
		for player in _players():
			var id := int(player.get("player_id"))
			now.append(id)
			EventBus.camera_focus_changed.emit(id, _spot("LookYard" if step == Step.YARD or step == Step.RUSH else "LookStreet" if step == Step.STREET else "LookClock"), true)
	for id in _watched:
		if not now.has(id):
			EventBus.camera_focus_changed.emit(id, Vector2.ZERO, false)
	_watched = now


func _spot(spot_name: String) -> Vector2:
	var marker := get_node_or_null("Spots/" + spot_name) as Node2D
	return marker.global_position if marker != null else global_position
