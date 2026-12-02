class_name CompanionSpawner
extends Node2D
## CompanionSpawner - erzeugt die Begleiter eines Levels an einer Stelle (L1a).
##
## Beim Betreten fragt er GameState, wer sich angeschlossen hat (get_companions),
## und setzt jeden Begleiter neben die Spielfigur mit der kleinsten Nummer - in
## jedem Level und in der Zeitkapsel, auch nach Tod und Laden. Schließt sich im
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


# Alle, die sich angeschlossen haben, neben die erste Spielfigur.
func _spawn_joined() -> void:
	if not is_inside_tree():
		return
	var state := _game_state()
	if state != null:
		var leader := _first_player()
		for companion_id: String in state.call("get_companions"):
			if find_companion(StringName(companion_id)) != null:
				continue
			var companion := _spawn(StringName(companion_id))
			if companion == null:
				continue
			if leader != null:
				companion.follow(int(leader.get("player_id")))
				companion.place_near(leader.global_position)
			else:
				companion.global_position = global_position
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


# Die Spielfigur mit der kleinsten Nummer, oder null.
func _first_player() -> Node2D:
	var best: Node2D = null
	var best_id := 0
	for node in get_tree().get_nodes_in_group("players"):
		var id: Variant = node.get("player_id")
		if not id is int:
			continue
		if best == null or int(id) < best_id:
			best = node as Node2D
			best_id = int(id)
	return best


func _report() -> void:
	var names := PackedStringArray()
	for child in get_children():
		var companion := child as Companion
		if companion != null and not companion.is_queued_for_deletion():
			names.append(companion.title)
	EventBus.debug_value_changed.emit("Begleiter", ", ".join(names) if not names.is_empty() else "keine")


func _game_state() -> Node:
	return get_node_or_null("/root/GameState")
