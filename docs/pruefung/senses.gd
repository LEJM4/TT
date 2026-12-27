extends "res://docs/pruefung/check_base.gd"
## Was der Wolf wittert (Z): wache Gegner außerhalb des Bildes, Schlafende, Ruhe.
## Szene: levels/stone_age/stone_age.tscn


func run() -> void:
	GameState.join_companion(&"wolf")
	GameState.choose_companion(1, &"wolf")
	SceneManager.reload_level("Prüfung")
	await wait(150)
	refresh()
	var wolf := get_tree().get_first_node_in_group("companions") as Companion
	ok(wolf != null and wolf.companion_id == &"wolf", "der Wolf ist dabei")
	var boar := find("WildBoar") as Enemy
	var monkey := find("Monkey") as Enemy
	# Unverwundbar und weit weg von allem, was jagt: Es geht nur ums Wittern.
	EventBus.debug_power_requested.emit(1, &"invulnerable")
	for enemy: Enemy in [boar, monkey]:
		ok(enemy.is_in_group("enemies") and enemy.is_threat(), "%s ist wach und gefährlich" % enemy.name)
	await jump(Vector2(480, 900))
	await wait(300)
	ok(not bubble(wolf), "weit weg von allen: keine Sprechblase")
	# So lange, bis er wieder meldet, wen er schon beim Landen gewittert hat (repeat_time).
	await wait(1560)
	var text := await ask(wolf)
	ok(text.contains("Alles ist ruhig"), "E: %s" % text)
	# 10 Kacheln links vom Wildschwein: nicht im Bild, aber zu wittern - gleich nach der Frage.
	await jump(boar.global_position + Vector2(-165, 10))
	var shown := false
	for i in 120:
		shown = shown or bubble(wolf)
		await wait(1)
	ok(shown, "das Wildschwein ist noch nicht im Bild: Sprechblase")
	# Läuft es gleich danach weg, weiß der Wolf trotzdem, wen er gemeint hat (13 Kacheln sind 208).
	boar.global_position = player.global_position + Vector2(225, 0)
	text = await ask(wolf)
	ok(text.contains("knurrt nach rechts"), "gleich danach zu weit weg, E: %s" % text)
	var reported := wolf.get_node("DangerSense").get("_reported") as Dictionary
	reported.clear()
	# Es streift umher und kann inzwischen zu weit weg sein: noch einmal heran.
	await jump(boar.global_position + Vector2(-150, 10))
	text = await ask(wolf)
	ok(text.contains("knurrt nach rechts"), "E: %s" % text)
	ok(reported.has(boar.get_instance_id()), "wen er auf E genannt hat, den meldet er nicht gleich noch einmal")
	await wait(200)
	ok(not bubble(wolf), "danach ist die Sprechblase weg, sie kommt nicht gleich wieder")
	# Nachts schläft das Wildschwein. Vorher weggehen: Wen es gerade ansieht, den behält es im
	# Auge, solange er dasteht - es schläft erst ein, wenn es wieder ruhig grast.
	await jump(Vector2(480, 900))
	while String(find("HintGuide").get("_phase")) != "night":
		find("DayNightClock").call("skip_to_next_phase")
		await wait(20)
	await wait(200)
	ok(not boar.is_threat(), "nachts schläft das Wildschwein")
	await jump(boar.global_position + Vector2(-100, 10))
	text = await ask(wolf)
	ok(text.contains("Dort schläft jemand"), "E: %s" % text)
	print("        längste Texte: ", _longest(wolf))


func bubble(wolf: Companion) -> bool:
	return (wolf.get_node("DangerSense/TalkBubble") as CanvasItem).visible


# Zum Wolf drehen, E drücken, den Text lesen.
func ask(wolf: Companion) -> String:
	for i in 40:
		await face(wolf.global_position - player.global_position)
		var interactor := player.get_node("Interactor") as Interactor
		if interactor.focus != null and wolf.is_ancestor_of(interactor.focus):
			break
		if player.global_position.distance_to(wolf.global_position) > 30.0:
			steer((wolf.global_position - player.global_position).normalized())
			await wait(3)
			steer(Vector2.ZERO)
	await tap("interact")
	await wait(10)
	var window := find("DialogWindow")
	var line := window.get("_line") as DialogLine
	var text := line.text if line != null and bool(window.call("is_open")) else ""
	await finish_talk()
	return text


# So viele Zeilen brauchen die Texte im Dialogfenster höchstens - drei passen hinein.
func _longest(wolf: Companion) -> String:
	var values := wolf.get_node("DangerSense").get("settings") as DangerSenseSettings
	var most := 0
	for text: String in [values.danger_text, values.asleep_text, values.quiet_text]:
		most = maxi(most, text.replace(DangerSenseSettings.DIRECTION, "weit nach rechts unten").length())
	return "%d Zeichen" % most
