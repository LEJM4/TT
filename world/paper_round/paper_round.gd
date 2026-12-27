class_name PaperRound
extends Node2D
## PaperRound - Zeitungen austragen (L4a): vor jede Haustür eine werfen, bevor die Zeit um ist.
##
## Unter "Mats" liegen die Fußmatten (Doormat). Die Runde beginnt, wenn der NPC giver eine
## Gesprächszeile mit der Wirkung action gesagt hat und das Gespräch zu Ende ist: Die Figur
## bekommt für jede Tür eine Zeitung und ein paar mehr und hat sie gleich in der Hand. Endet ein
## Wurf auf einer Matte oder an der Tür dahinter, zählt er. Daneben ist daneben: Diese Zeitung
## nimmt der Wind mit.
## Liegt vor jeder Tür eine, meldet sie won - darauf hört ein MissionCue. Ist die Zeit um oder
## keine Zeitung mehr da, lost; dann darf man noch einmal. Was übrig ist, sammelt sie wieder ein.
## Zeit und Stand zeigt das HUD über EventBus.challenge_changed, "Geschafft!" über contest_called.
## Wer gewonnen hat, entscheidet nur dieser Knoten - auch später im Mehrspieler.
## Werte: data/world/paper_round.tres.
##
## Abschalten: Knoten löschen - es gibt nichts auszutragen.

## Die Runde beginnt.
signal started(player: Node2D)
## Vor einer weiteren Tür liegt eine: so viele, von so vielen.
signal delivered(count: int, total: int)
## Vor jeder Tür liegt eine.
signal won
## Zu spät, oder keine Zeitung mehr da.
signal lost
## Die Runde ist vorbei, so oder so.
signal finished(has_won: bool)

## Werte-Datei.
@export var settings: PaperRoundSettings
## Die Zeitung: ein Geschoss.
@export var paper: AmmoData
## Dieser NPC verteilt die Zeitungen.
@export var giver: Npc
## So heißt die Wirkung seiner Gesprächszeile, mit der es losgeht.
@export var action: StringName = &"paper_round"

## Läuft gerade eine Runde?
var is_running := false
## Sekunden bis zum Ende.
var time_left := 0.0

var _player: Node2D
var _player_id := 0
var _mats: Array[Doormat] = []
var _count := 0
var _asked_by := 0
var _shown := -1
var _quiet := 0.0
var _before: AmmoData


func _ready() -> void:
	if settings == null:
		push_warning("PaperRound: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = PaperRoundSettings.new()
	var holder := get_node_or_null("Mats")
	if holder != null:
		for child in holder.get_children():
			if child is Doormat:
				_mats.append(child as Doormat)
				child.tree_exited.connect(_on_mat_gone.bind(child))
	if _mats.is_empty() or paper == null:
		push_warning("PaperRound %s: Matten oder Zeitung fehlen - es gibt nichts auszutragen." % name)
	EventBus.dialog_line_shown.connect(_on_line_shown)
	EventBus.dialog_finished.connect(_on_dialog_finished)
	EventBus.noise_made.connect(_on_noise_made)
	EventBus.player_teleported.connect(_on_player_teleported)


func _exit_tree() -> void:
	if is_running:
		_clear_display()


func _physics_process(delta: float) -> void:
	if not is_running:
		return
	if not is_instance_valid(_player) or _player.get("is_dead") == true:
		_finish(false, false)
		return
	time_left -= delta
	_quiet += delta
	_show_time()
	if time_left <= 0.0 or (_papers_left() == 0 and _quiet >= settings.empty_time):
		_finish(false, true)


## So viele Türen haben ihre Zeitung.
func get_count() -> int:
	return _count


## So viele Türen gibt es.
func get_total() -> int:
	return _mats.size()


## Beginnt mit dieser Figur; liefert, ob es ging.
func start(player: Node2D) -> bool:
	if is_running or _mats.is_empty() or paper == null or not is_instance_valid(player):
		return false
	var id: Variant = player.get("player_id")
	_player = player
	_player_id = int(id) if id is int else 0
	_count = 0
	_shown = -1
	_quiet = 0.0
	time_left = settings.time_limit
	is_running = true
	for mat in _mats:
		mat.set_delivered(false)
		mat.set_wanted(true)
	var selector := _selector()
	_before = selector.selected if selector != null else null
	var missing := _mats.size() + settings.spare - _papers_left()
	if missing > 0:
		EventBus.loot_granted.emit(paper, missing, player.global_position, player)
	_select(paper)
	_show_time()
	started.emit(player)
	return true


# Eine Matte ist verschwunden: Diese Tür zählt nicht mehr mit.
func _on_mat_gone(mat: Doormat) -> void:
	_mats.erase(mat)
	_recount.call_deferred()


func _recount() -> void:
	if not is_running or not is_inside_tree():
		return
	_count = 0
	for mat in _mats:
		if mat.is_on:
			_count += 1
	_shown = -1
	if _mats.is_empty():
		_finish(false, false)
	elif _count >= _mats.size():
		_finish(true, true)


# --- Gespräch ------------------------------------------------------------------------------

func _on_line_shown(player_id: int, source_id: int, line: Resource) -> void:
	var dialog_line := line as DialogLine
	if giver == null or source_id != giver.get_instance_id() or dialog_line == null:
		return
	_asked_by = player_id if dialog_line.action == action else 0


func _on_dialog_finished(player_id: int, source_id: int, completed: bool) -> void:
	if giver == null or source_id != giver.get_instance_id() or _asked_by != player_id:
		return
	_asked_by = 0
	if not completed:
		return
	for node in get_tree().get_nodes_in_group(&"players"):
		if node.get("player_id") == player_id:
			start(node as Node2D)
			return


# --- Werfen --------------------------------------------------------------------------------

# Jede Zeitung ist zu hören: leise im Flug, laut am Ende (FlightNoise). Das Ende zählt.
func _on_noise_made(origin: Vector2, reach: float, maker: Node) -> void:
	var flying := maker as Projectile
	if not is_running or flying == null or not _is_paper(flying.shot):
		return
	_quiet = 0.0
	var noise := flying.get_node_or_null("FlightNoise") as FlightNoise
	if noise == null or not is_equal_approx(reach, ViewSettings.tiles(noise.impact_tiles)):
		return
	for mat in _mats:
		if not mat.is_on and mat.takes(origin):
			mat.set_delivered(true)
			_count += 1
			_shown = -1
			_show_time()
			delivered.emit(_count, _mats.size())
			if _count >= _mats.size():
				_finish(true, true)
			return


# Mit einem Wurfhandschuh fliegt eine Kopie der Werte; das Bild darin ist dasselbe.
func _is_paper(shot: RangedStats) -> bool:
	return shot != null and paper != null and paper.shot != null and (shot == paper.shot or (shot.skin != null and shot.skin == paper.shot.skin))


func _finish(has_won: bool, call_out: bool) -> void:
	is_running = false
	_clear_display()
	for mat in _mats:
		mat.set_wanted(false)
	_take_back()
	if call_out:
		EventBus.contest_called.emit(_player_id, "Geschafft!" if has_won else "Zu spät!" if time_left <= 0.0 else "Keine mehr da!")
	if has_won:
		won.emit()
	else:
		lost.emit()
	finished.emit(has_won)
	_player = null


# Was übrig ist, geht zurück; danach ist wieder in der Hand, was vorher darin war.
func _take_back() -> void:
	var inventory := _inventory()
	if inventory == null:
		return
	var left := inventory.count(paper)
	if left > 0:
		inventory.remove(paper, left)
	if _before != null:
		_select(_before)


func _papers_left() -> int:
	var inventory := _inventory()
	return inventory.count(paper) if inventory != null else 0


func _inventory() -> Inventory:
	return _player.get_node_or_null("Inventory") as Inventory if is_instance_valid(_player) else null


func _selector() -> AmmoSelector:
	return _player.get_node_or_null("AmmoSelector") as AmmoSelector if is_instance_valid(_player) else null


func _select(item: AmmoData) -> void:
	var selector := _selector()
	if selector == null or item == null:
		return
	for _step in selector.available().size():
		if selector.selected != null and selector.selected.is_same_item(item):
			return
		selector.cycle(1)


# --- Anzeige -------------------------------------------------------------------------------

func _show_time() -> void:
	var step := ceili(time_left * 4.0)
	if step == _shown:
		return
	_shown = step
	EventBus.challenge_changed.emit(_player_id, settings.title, _count, _mats.size(), maxf(time_left, 0.0))


func _clear_display() -> void:
	EventBus.challenge_changed.emit(_player_id, settings.title, 0, 0, 0.0)


# Wer woandershin versetzt wird, trägt nicht weiter aus.
func _on_player_teleported(player_id: int, _point: Vector2) -> void:
	if is_running and player_id == _player_id:
		_finish(false, false)
