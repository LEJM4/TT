extends "res://docs/pruefung/check_base.gd"
## Tiere und Statisten der Steinzeit: Gehen die beiden Wanderer ihre Runde, trifft das
## Wildschwein, wirft der Affe, beißt nachts der Werwolf? Dazu der Schaden der Dornen.
## Szene: levels/stone_age/stone_age.tscn

const HOME := Vector2(480, 520)

var _health: Node


func run() -> void:
	_health = player.get_node("Health")
	find("DayNightClock").call("skip_to_next_phase")
	await _walkers()
	await _boar()
	await _monkey()
	await _thorns()
	await _werewolf()


func _walkers() -> void:
	await _put(HOME)
	var ends := {"WalkerRiver": [Vector2(590, 736), Vector2(800, 376)], "WalkerBerries": [Vector2(498, 744), Vector2(326, 574)]}
	var seen := {"WalkerRiver": [0, 0], "WalkerBerries": [0, 0]}
	for i in 60 * 6 * 4:
		await wait(15)
		for walker: String in ends:
			for side in 2:
				if (find(walker) as Node2D).global_position.distance_to(ends[walker][side]) < 8.0:
					seen[walker][side] += 1
	for walker: String in seen:
		ok(seen[walker][0] > 4 and seen[walker][1] > 4, "%s war am Lager und am Ziel: %s Viertelsekunden" % [walker, seen[walker]])


func _boar() -> void:
	for i in 3:
		await _meet("WildBoar", 40.0, "das Wildschwein trifft")


func _monkey() -> void:
	await _put(Vector2(600, 566))
	await wait(60 * 6)
	ok(_life() < 100.0, "der Affe trifft bei freier Sicht: Leben %.0f" % _life())


func _thorns() -> void:
	await _put((find("Thorns") as Node2D).global_position)
	await wait(60 * 3)
	ok(_life() < 100.0, "drei Sekunden in den Dornen kosten %.0f Leben" % (100.0 - _life()))


func _werewolf() -> void:
	await _put(HOME)
	for i in 2:
		find("DayNightClock").call("skip_to_next_phase")
		await wait(10)
	await wait(60 * 6)
	for i in 3:
		await _meet("Wolf", 64.0, "der Werwolf beißt")


# Die Figur taucht vor dem Tier auf und bleibt stehen: Es soll sie bemerken und treffen.
# Gewartet wird, bis der Platz frei zu sehen ist, in seinem Revier liegt und kein Felsen dazwischen
# steht: Über den sähe es hinweg und rennte immer wieder dagegen - das soll es ja auch (L2a).
# Dreht es sich gerade weg und trottet davon, ohne sie zu sehen, taucht sie noch einmal auf.
func _meet(animal_name: String, distance: float, text: String) -> void:
	var animal := find(animal_name) as CharacterBody2D
	var area := animal.get("territory") as Territory
	var eyes := animal.get_node("Perception") as Perception
	for attempt in 5:
		var spot := Vector2.ZERO
		for i in 120:
			spot = animal.global_position + Vector2(animal.get("facing")).normalized() * distance
			if (area == null or area.contains(spot)) and eyes.has_line_of_sight(spot) and not animal.test_move(animal.global_transform, spot - animal.global_position):
				break
			await wait(30)
		await _put(spot)
		var frames := 0
		while frames < 60 * 5 and _life() >= 100.0:
			await wait(1)
			frames += 1
		var life := _life()
		await _put(HOME)
		await wait(60 * 5)
		if life < 100.0:
			ok(true, "%s nach %.1f s bei %s, Leben %.0f, Anlauf %d" % [text, frames / 60.0, spot.round(), life, attempt + 1])
			return
	ok(false, "%s auch beim fünften Mal nicht" % text)


# Die Figur geheilt an einen Ort setzen.
func _put(at: Vector2) -> void:
	_health.call("reset")
	player.global_position = at
	player.velocity = Vector2.ZERO
	await wait(3)


func _life() -> float:
	return float(_health.get("current"))
