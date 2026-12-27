class_name DangerSense
extends HintGiver
## DangerSense - ein Begleiter wittert Gefahr (Z), etwa der Wolf.
##
## Der Bär kennt den Weg, der Wolf die Gefahr: Kommt ein wacher Gegner in die Nähe, den die
## Spielfigur noch nicht im Bild hat, blickt der Wolf in dessen Richtung, und ein paar
## Sekunden steht die Sprechblase über ihm. E neben ihm fragt: Er sagt, wo der nächste
## Gegner ist, ob jemand schläft oder dass alles ruhig ist. Auch ohne Sprechblase geht das,
## wenn die Figur ihn ansieht.
## Sprechblase, E, Dialogfenster und Blick kommen aus HintGiver; hier steht nur, was er weiß.
## Gegner sind alle in der Gruppe "enemies" (Enemy) im selben Raum; ob einer gerade
## gefährlich ist, sagt er selbst (is_threat) - der Wolf im Wald am Tag etwa nicht.
## Werte und Texte: DangerSenseSettings, etwa data/companions/wolf_sense.tres.
## Er entscheidet nichts; im Online-Spiel rechnet jeder Rechner selbst.
##
## Abschalten: Knoten löschen - der Begleiter folgt nur.

## Gruppe aller Gegner.
const ENEMY_GROUP := &"enemies"
## So oft schnuppert er, in Sekunden.
const CHECK_INTERVAL := 0.25

# Gegner, die er schon gemeldet hat: Kennung -> Sekunden, bis er sie wieder meldet.
var _reported := {}
# Je Spielfigur: so lange steht die Sprechblase noch; unter 0, wie lange sie schon weg ist.
var _bubble_left := {}
# Je Spielfigur: Kennung des Gegners, den die Sprechblase meldet.
var _announced := {}
var _left := 0.0


func _physics_process(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		_sniff(CHECK_INTERVAL - _left)
		_left = CHECK_INTERVAL
	super(delta)


## Er weiß es selbst und fragt keinen HintGuide.
func _listen() -> void:
	if not settings is DangerSenseSettings:
		push_warning("DangerSense an %s: Die Werte-Datei ist keine DangerSenseSettings - er wittert nichts." % _holder_name())


## Der nächste Gegner bei dieser Spielfigur; awake: nur wache oder nur harmlose. Oder null.
func nearest_enemy(player: Node2D, awake: bool) -> Enemy:
	return _nearest(player, awake, false)


# Einmal schnuppern: Wen hat die Figur noch nicht gesehen?
func _sniff(passed: float) -> void:
	var values := settings as DangerSenseSettings
	if values == null:
		return
	for id: int in _reported.keys():
		_reported[id] -= passed
		if _reported[id] <= 0.0:
			_reported.erase(id)
	for node in get_tree().get_nodes_in_group("players"):
		var player := node as Node2D
		var player_id: Variant = node.get("player_id")
		if player == null or not player_id is int:
			continue
		# Fragen kann man ihn immer; er sagt auch, dass alles ruhig ist.
		_has_hint[player_id] = true
		# Unter 0 zählt es weiter: So lange ist schon Ruhe.
		var left: float = float(_bubble_left.get(player_id, -values.pause_time)) - passed
		_bubble_left[player_id] = left
		if left <= 0.0 and _has_new.get(player_id, false):
			_has_new[player_id] = false
			_point(Vector2.ZERO)
		if _is_silent() or left > -values.pause_time:
			continue
		var enemy := _nearest(player, true, true)
		if enemy == null:
			continue
		_reported[enemy.get_instance_id()] = values.repeat_time
		_announced[player_id] = enemy.get_instance_id()
		_bubble_left[player_id] = values.bubble_time
		_has_new[player_id] = true
		_point(enemy.global_position - global_position)


# Mit only_new zählen nur Gegner, die er nicht schon gemeldet hat und die nicht im Bild sind.
func _nearest(player: Node2D, awake: bool, only_new: bool) -> Enemy:
	var values := settings as DangerSenseSettings
	if values == null:
		return null
	var here := _room_at(player.global_position)
	var best: Enemy = null
	var best_distance := ViewSettings.tiles(values.sense_tiles)
	for node in get_tree().get_nodes_in_group(ENEMY_GROUP):
		var enemy := node as Enemy
		if enemy == null or enemy.is_dead or not enemy.is_visible_in_tree() or not enemy.can_process():
			continue
		if enemy.is_threat() != awake or _room_at(enemy.global_position) != here:
			continue
		var offset := enemy.global_position - player.global_position
		if offset.length() >= best_distance:
			continue
		if only_new and (_reported.has(enemy.get_instance_id()) or _is_on_screen(offset)):
			continue
		best = enemy
		best_distance = offset.length()
	return best


# Der Gegner, den die Sprechblase gerade meldet - auch wenn er inzwischen aus der Reichweite läuft.
func _announced_enemy(player: Node2D, player_id: int) -> Enemy:
	var id := int(_announced.get(player_id, 0))
	if not _has_new.get(player_id, false) or not is_instance_id_valid(id):
		return null
	var enemy := instance_from_id(id) as Enemy
	if enemy == null or enemy.is_dead or not enemy.is_threat():
		return null
	return enemy if _room_at(enemy.global_position) == _room_at(player.global_position) else null


# Steht, was so weit weg ist, auf dem Bild der Figur?
func _is_on_screen(offset: Vector2) -> bool:
	var view := (settings as DangerSenseSettings).view
	if view == null:
		return false
	var half := view.visible_size(get_viewport_rect().size) * 0.5
	return absf(offset.x) < half.x and absf(offset.y) < half.y


func _room_at(point: Vector2) -> Room:
	for node in get_tree().get_nodes_in_group("rooms"):
		var room := node as Room
		if room != null and room.contains(point):
			return room
	return null


# E: Er sagt, was er wittert - über das Dialogfenster, wie beim Bären.
func _on_interacted(actor: Node) -> void:
	var values := settings as DangerSenseSettings
	var player := actor as Node2D
	if values == null or player == null or not player.get("player_id") is int:
		return
	var player_id := int(player.get("player_id"))
	_asking = actor
	var announced := _announced_enemy(player, player_id)
	_has_new[player_id] = false
	# Stand die Sprechblase noch da, beginnt jetzt die Ruhe. Sonst bleibt es, wie es war: Hört die
	# Figur "alles ruhig", warnt er sie gleich danach trotzdem.
	_bubble_left[player_id] = minf(float(_bubble_left.get(player_id, -values.pause_time)), 0.0)
	var text := values.quiet_text
	var offset := Vector2.ZERO
	for awake: bool in [true, false]:
		var enemy := _nearest(player, awake, false)
		if enemy == null and awake:
			enemy = announced
		if enemy == null:
			continue
		offset = enemy.global_position - player.global_position
		text = values.fill(values.danger_text if awake else values.asleep_text, offset)
		if awake:
			# Von ihm weiß sie jetzt.
			_reported[enemy.get_instance_id()] = values.repeat_time
			_bubble_left[player_id] = 0.0
		break
	_on_hint_given(player_id, get_instance_id(), text, offset)
