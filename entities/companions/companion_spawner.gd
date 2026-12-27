class_name CompanionSpawner
extends Node2D
## CompanionSpawner - erzeugt die Begleiter eines Levels an einer Stelle (L1a).
##
## Beim Betreten fragt er GameState, wer mitkommt (get_party), und setzt jeden dieser
## Begleiter neben die Spielfigur, der er folgt - in jedem Level und in der Zeitkapsel,
## auch nach Tod und Laden. Seit Z nimmt jede Figur einen mit: Wer sich angeschlossen
## hat und nicht mitkommt, ruht an seinem Platz (CompanionPlace), wo es einen gibt - in der
## Zeitkapsel -, sonst ist er nicht da. Ändert sich die Wahl
## (EventBus.companion_choice_changed), geht der eine an seinen Platz und der andere zu
## seiner Figur. Schließt sich im
## Spiel einer an (EventBus.companion_joined), lässt er ihn dort erscheinen, wo es
## die Bitte sagt - etwa hinter der großen Eiche -, und der Begleiter läuft zur
## Figur und begrüßt sie. Welche Szene zu welchem Begleiter gehört, steht in
## settings (data/companions/companions.tres). Die Begleiter hängen als Kinder an
## diesem Knoten; der LevelFrame sortiert sie mit Y-Sort nach Höhe ein.
## Ohne GameState folgt er den Bitten selbst (companion_join_requested) - der
## Begleiter bleibt dann, bis der Raum neu startet.
## Debug-Zeile "Begleiter": die Namen, etwa "Bär", sonst "keine".
##
## Abschalten: Knoten löschen - es erscheinen keine Begleiter; ob sich einer
## angeschlossen hat, merkt sich GameState trotzdem.

## Werte-Datei mit allen Begleitern und ihren Szenen.
@export var settings: CompanionSettings


func _ready() -> void:
	if settings == null:
		push_warning("CompanionSpawner: keine Werte-Datei gesetzt - es erscheinen keine Begleiter.")
		return
	for problem in settings.check():
		push_warning("CompanionSpawner: %s - %s" % [settings.resource_path, problem])
	EventBus.companion_joined.connect(_on_companion_joined)
	EventBus.companion_choice_changed.connect(_on_companion_choice_changed)
	if _game_state() == null:
		EventBus.companion_join_requested.connect(_on_companion_joined)
	# Erst wenn die Spielfiguren stehen: Sie erscheinen im _ready() des PlayerSpawner.
	_spawn_joined.call_deferred()


## Der Begleiter mit dieser Kennung in diesem Level, oder null.
func find_companion(companion_id: StringName) -> Companion:
	for child in get_children():
		var companion := child as Companion
		if companion != null and companion.companion_id == companion_id and not companion.is_queued_for_deletion():
			return companion
	return null


# Beim Betreten: Wer mitkommt, steht neben seiner Figur, die anderen ruhen an ihrem Platz.
func _spawn_joined() -> void:
	if not is_inside_tree():
		return
	var state := _game_state()
	if state != null:
		var party: Dictionary = state.call("get_party", _player_ids())
		for companion_id: String in state.call("get_companions"):
			if find_companion(StringName(companion_id)) == null:
				_enter(StringName(companion_id), int(party.get(companion_id, 0)))
	_report()


# Ein Begleiter erscheint gleich dort, wo er hingehört. leader_id 0: Er kommt nicht mit.
func _enter(companion_id: StringName, leader_id: int) -> void:
	var place := _place_of(companion_id)
	if leader_id == 0 and place == null:
		return
	var companion := _spawn(companion_id)
	if companion == null:
		return
	if leader_id == 0:
		companion.rest_at(place.get_rest_point(), true)
		return
	companion.follow(leader_id)
	var leader := _player(leader_id)
	if leader != null:
		companion.place_near(leader.global_position)
	else:
		companion.global_position = global_position


# Eine Figur nimmt jetzt einen anderen mit (Z): Jeder geht dorthin, wo er hingehört.
func _on_companion_choice_changed(_player_id: int, _companion_id: StringName) -> void:
	var state := _game_state()
	if state == null or not is_inside_tree():
		return
	var party: Dictionary = state.call("get_party", _player_ids())
	for companion_id: String in state.call("get_companions"):
		var id := StringName(companion_id)
		var leader_id := int(party.get(companion_id, 0))
		var companion := find_companion(id)
		if companion == null:
			_enter(id, leader_id)
		elif leader_id > 0:
			if companion.is_resting() or companion.leader_id != leader_id:
				companion.follow(leader_id)
		else:
			var place := _place_of(id)
			if place != null:
				companion.rest_at(place.get_rest_point())
			else:
				companion.queue_free()
	_report()


func _on_companion_joined(player_id: int, companion_id: StringName, at: Vector2) -> void:
	if not is_inside_tree() or find_companion(companion_id) != null:
		return
	var companion := _spawn(companion_id)
	if companion == null:
		return
	companion.global_position = at
	companion.greet(player_id)
	_report()


func _spawn(companion_id: StringName) -> Companion:
	var info := settings.find(companion_id)
	if info == null or info.scene == null:
		push_warning("CompanionSpawner: Den Begleiter \"%s\" kennt %s nicht, oder er hat keine Szene." % [companion_id, settings.resource_path])
		return null
	var companion := info.scene.instantiate() as Companion
	if companion == null:
		push_warning("CompanionSpawner: Die Szene von \"%s\" ist kein Companion." % companion_id)
		return null
	companion.companion_id = companion_id
	if companion.title.is_empty():
		companion.title = info.title
	companion.name = String(companion_id).to_pascal_case()
	add_child(companion)
	return companion


# Die Nummern aller Spielfiguren im Level, die kleinste zuerst.
func _player_ids() -> Array[int]:
	var ids: Array[int] = []
	for node in get_tree().get_nodes_in_group("players"):
		var id: Variant = node.get("player_id")
		if id is int and not ids.has(int(id)):
			ids.append(int(id))
	ids.sort()
	return ids


func _player(player_id: int) -> Node2D:
	for node in get_tree().get_nodes_in_group("players"):
		if node.get("player_id") == player_id:
			return node as Node2D
	return null


# Der Platz dieses Begleiters im Level, oder null - es gibt sie nur in der Zeitkapsel.
func _place_of(companion_id: StringName) -> CompanionPlace:
	for node in get_tree().get_nodes_in_group(CompanionPlace.GROUP):
		var place := node as CompanionPlace
		if place != null and place.companion_id == companion_id:
			return place
	return null


func _report() -> void:
	var names := PackedStringArray()
	for child in get_children():
		var companion := child as Companion
		if companion != null and not companion.is_queued_for_deletion():
			names.append(companion.title + (" (ruht)" if companion.is_resting() else ""))
	EventBus.debug_value_changed.emit("Begleiter", ", ".join(names) if not names.is_empty() else "keine")


func _game_state() -> Node:
	return get_node_or_null("/root/GameState")
