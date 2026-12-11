class_name EnemySpawner
extends Node2D
## EnemySpawner - lässt alle gerufenen Gegner eines Levels erscheinen, an einer Stelle (T3).
##
## Gegner, die im Level stehen, legt der Level-Bauer hin. Gegner, die erst im Spiel
## dazukommen - etwa der Schwarm aus dem zerstörten Bienenstock -, bestellt man über
## den EventBus (enemy_requested). Dieser Knoten baut die Szene, setzt sie an den Ort
## der Bestellung, reicht die Angaben (setup) an apply_setup() des Gegners, wenn er
## das kennt, und hängt ihn als eigenes Kind ein. Mit y_sort_enabled sortiert er sie
## mit dem übrigen Level nach Höhe.
## Im Online-Spiel entscheidet später allein der Gastgeber hier über Gegner.
##
## Abschalten: Knoten aus dem Level löschen - dann erscheinen keine gerufenen Gegner.


func _ready() -> void:
	EventBus.enemy_requested.connect(_on_enemy_requested)


func _on_enemy_requested(scene: PackedScene, origin: Vector2, setup: Dictionary) -> void:
	if scene == null:
		return
	var node := scene.instantiate()
	var enemy := node as Node2D
	if enemy == null:
		push_warning("EnemySpawner: Die Wurzel der Szene ist kein Node2D.")
		node.queue_free()
		return
	# Ort und Angaben stehen vor dem Einhängen, damit der Gegner sie in _ready schon kennt.
	enemy.position = to_local(origin)
	if enemy.has_method("apply_setup"):
		enemy.call("apply_setup", setup)
	add_child(enemy)
