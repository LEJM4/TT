extends "res://docs/pruefung/check_base.gd"
## Zählt nachts die Lichter im Bild (29.12.2026). Godot beleuchtet ein Bildelement mit höchstens 16
## Lichtern, und der Boden eines Raums ist eins: Sind mehr im Bild, fehlt ihm der Schein mancher
## Laterne, mit harten Kanten an den Kacheln. Neue Häuser bringen Lichter mit - danach einmal aufrufen.
## Bilder mit mehr als dem Ausschnitt des Spiels, etwa Übersichten, zeigen den Fehler trotzdem.
## Szene: jedes Level, etwa levels/middle_ages/middle_ages.tscn

## Was die Kamera zeigt: 480 x 270 bei Zoom 2, in Pixeln der Welt.
const VIEW := Vector2(240, 135)
const MOST := 16
const STEP := 16.0


func run() -> void:
	EventBus.day_phase_requested.emit(&"night", true)
	await wait(60)
	var areas: Array[Rect2] = []
	for light: PointLight2D in level.find_children("*", "PointLight2D", true, false):
		if light.enabled and light.is_visible_in_tree() and light.texture != null:
			var half := light.texture.get_size() * light.texture_scale * 0.5 * light.global_scale.abs()
			areas.append(Rect2(light.global_position + light.offset - half, half * 2.0))
	print("Lichter: ", areas.size())
	for room: Room in get_tree().get_nodes_in_group("rooms"):
		_count(room, areas)


func _count(room: Room, areas: Array[Rect2]) -> void:
	var bounds := room.get_bounds()
	var most := 0
	var where := Vector2.ZERO
	var spot := bounds.position
	while spot.y <= bounds.end.y:
		var seen := Rect2(spot - VIEW * 0.5, VIEW)
		var number := 0
		for area in areas:
			if area.intersects(seen):
				number += 1
		if number > most:
			most = number
			where = spot - bounds.position
		spot.x += STEP
		if spot.x > bounds.end.x:
			spot = Vector2(bounds.position.x, spot.y + STEP)
	ok(most <= MOST, "%s: höchstens %d Lichter im Bild, bei %s" % [room.name, most, where])
