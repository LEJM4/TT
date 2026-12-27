extends "res://docs/pruefung/check_base.gd"
## Bausteine der Burg für sich (L3b): Verkleidung an und aus, wer darauf hereinfällt, das
## Fangen mit jedem Ausgang, die Wachen, der Hinterhalt nach einem Tod, der wartende Bär,
## die Tipps in jedem Stand und was nach dem Neuladen bleibt.
## Szene: levels/middle_ages/middle_ages.tscn

const CLOTHES := "res://data/costumes/child_clothes.tres"

var _bag: Inventory
var _disguise: Disguise
var _kid: TagKid
var _guard: WatchGuard
var _caught := 0
var _ends: Array[bool] = []


func run() -> void:
	find("DayNightClock").call("skip_to_next_phase")
	_fetch()
	GameState.unlock(&"melee")
	GameState.unlock(&"dash")
	await _check_disguise()
	await _check_guard()
	await _check_tag()
	await _check_bear()
	await _check_hints()
	await _check_ambush()


func _fetch() -> void:
	_bag = player.get_node("Inventory") as Inventory
	_disguise = player.get_node("Disguise") as Disguise
	_kid = find("HatKid") as TagKid
	_guard = find("GuardPlaza") as WatchGuard
	(_guard.get_node("Catcher") as Catcher).caught.connect(func(_victim: Node2D) -> void: _caught += 1)
	_kid.tag_finished.connect(func(won: bool) -> void: _ends.append(won))


# --- Verkleiden ---------------------------------------------------------------------------

func _check_disguise() -> void:
	await jump(Vector2(2176, 600))
	var own := _view().skin
	await tap("disguise")
	ok(_disguise.costume == null and _view().skin == own, "ohne Kleider bewirkt V nichts")
	var notices: Array[String] = []
	var listen := func(kind: String, title: String) -> void: notices.append(kind + " / " + title)
	EventBus.notice_requested.connect(listen)
	_bag.add(load(CLOTHES), 1)
	await wait(5)
	EventBus.notice_requested.disconnect(listen)
	ok(notices == ["Verkleidung / Kinderkleider: Taste V"], "Hinweis: %s" % str(notices))
	await _dress()
	ok(_is_child() and _view().skin != own, "V: verkleidet")
	await wait(30)
	await tap("disguise")
	await wait(5)
	ok(not _is_child() and _view().skin == own, "V: wieder wie vorher")
	await _dress()
	await strike(player.global_position + Vector2(20, 0))
	ok(not _is_child(), "ein Hieb lässt sie auffliegen")
	await wait(30)
	await _dress()
	(player.get_node("Health") as Health).apply_damage(5.0)
	await wait(5)
	ok(not _is_child(), "ein Treffer auch")
	await wait(40)
	await _dress()
	await tap("ability_1")
	await wait(5)
	ok(_is_child(), "Taste 1 ohne freie Fähigkeit: nichts geschieht")
	GameState.unlock(&"haste")
	await wait(5)
	await tap("ability_1")
	await wait(5)
	ok(not _is_child(), "eine Fähigkeit lässt sie auffliegen")
	await wait(40)
	await _dress()
	_bag.remove(load(CLOTHES), 1)
	await wait(5)
	ok(not _is_child() and _view().skin == own, "ohne die Kleider ist sie wieder sie selbst")
	_bag.add(load(CLOTHES), 1)
	var barrel := find("HidingBarrels").get_child(4) as Node2D
	await jump(barrel.global_position + Vector2(0, 9))
	await _dress()
	await tap("interact")
	await wait(20)
	await tap("disguise")
	await wait(5)
	ok(player.is_in_group("in_hiding") and _is_child(), "im Fass zieht sie sich nicht um")
	await tap("interact")
	await wait(20)
	ok(player.visible and _is_child(), "wieder heraus, immer noch als Kind")
	await tap("disguise")
	await wait(30)


# --- Wachen -----------------------------------------------------------------------------------

func _check_guard() -> void:
	# Geduckt hinter ihm: Er merkt nichts. Aufrecht vor ihm: Er kommt.
	_guard.global_position = Vector2(2176, 496)
	_guard.set("route", null)
	_guard.face(Vector2.UP)
	await jump(Vector2(2176, 524))
	await wait(60)
	ok(not _guard.is_aware, "hinter ihm still: unbemerkt")
	await _dress()
	await jump(Vector2(2176, 452))
	await wait(60)
	print("         Wache %s blickt %s, Figur %s" % [str(_guard.global_position.round()), str(_guard.facing), str(player.global_position.round())])
	ok(not _guard.is_aware and _caught == 0, "als Kind vor ihm: unbemerkt")
	await tap("disguise")
	await wait(20)
	ok(_guard.is_aware, "sie zieht sich vor ihm um: Er merkt es")
	await wait(20)
	await tap("disguise")
	await wait(20)
	ok(_is_child() and (_guard.is_aware or _caught == 1), "zurück in die Kinderkleider hilft dann nicht mehr")
	var frames := 0
	while _caught == 0 and frames < 300:
		await wait(1)
		frames += 1
	await finish_talk()
	await wait(80)
	ok(_caught == 1 and player.global_position.distance_to((find("ReleaseSpot") as Node2D).global_position) < 6.0, "gepackt und ans Tor gesetzt")
	var life := (_guard.get_node("Health") as Health).current
	await jump(_guard.global_position + Vector2(-18, 0))
	await strike(_guard.global_position)
	ok((_guard.get_node("Health") as Health).current == life, "sein Leben bleibt voll: %.0f" % life)
	frames = 0
	while _caught == 1 and frames < 300:
		await wait(1)
		frames += 1
	ok(_caught == 2, "wer ihn haut, wird gepackt")
	await finish_talk()
	await wait(80)
	_guard.process_mode = Node.PROCESS_MODE_DISABLED
	_guard.visible = false


# --- Fangen -----------------------------------------------------------------------------------

func _check_tag() -> void:
	if _is_child():
		await tap("disguise")
		await wait(30)
	await _to_kid()
	var before := _kid.global_position
	var lines := await chat()
	ok(lines == [&"mine", &"no"], "als Erwachsene: %s" % str(lines))
	var far := 0.0
	for i in 240:
		await wait(1)
		far = maxf(far, _kid.global_position.distance_to(before))
	ok(far > 40.0 and not _kid.is_playing(), "das Kind rennt lachend davon: %.0f px" % far)
	# Aufgeflogen.
	await _dress()
	await _to_kid()
	await chat([1])
	ok(_kid.is_playing(), "als Kind darf sie mitspielen")
	await wait(60)
	await tap("disguise")
	await wait(10)
	ok(_ends == [false], "ausgezogen: Das Spiel ist sofort vorbei")
	lines = await finish_talk()
	ok(lines == [&"fake"], "das Kind schimpft: %s" % str(lines))
	# Zeit um.
	await wait(40)
	await _dress()
	await _to_kid()
	await chat([1])
	_kid.set("_time_left", 0.5)
	await wait(60)
	lines = await finish_talk([2])
	ok(_ends == [false, false] and lines == [&"lost", &"rest"], "Zeit um: %s" % str(lines))
	# Weggegangen.
	await wait(40)
	await _to_kid()
	await chat([1])
	ok(_kid.is_playing(), "noch einmal")
	await jump(Vector2(2176, 600))
	ok(_ends.size() == 3 and not _ends[2] and not bool(find("DialogWindow").call("is_open")), "sie geht weg: Das Spiel endet still")
	ok(not (find("ChallengePanel") as Control).visible, "die Anzeige ist weg")
	ok(count("jester_hat") == 0 and not _kid.is_done, "keine Mütze ohne Sieg")


func _to_kid() -> void:
	for i in 3:
		await jump(_kid.global_position + Vector2(0, 16))
		await wait(20)
		if player.global_position.distance_to(_kid.global_position) < 22.0:
			return


# --- Bär ----------------------------------------------------------------------------------------

func _check_bear() -> void:
	EventBus.companion_join_requested.emit(1, &"bear", player.global_position + Vector2(40, 30))
	await wait(150)
	await close_talk()
	var bear := get_tree().get_first_node_in_group("companions") as Companion
	await jump((find("JesterHut") as Node2D).global_position + Vector2(128, 120))
	await wait(240)
	ok(bear.global_position.x < 2700.0, "in die Hütte passt er nicht, er wartet: %s" % str(bear.global_position.round()))
	await jump(Vector2(2176, 600))
	await wait(60)
	ok(bear.global_position.distance_to(player.global_position) < 80.0, "draussen ist er wieder da")


# --- Tipps ---------------------------------------------------------------------------------------

func _check_hints() -> void:
	EventBus.mission_event.emit(&"maid_found", 1)
	EventBus.mission_start_requested.emit(1, &"errand")
	_bag.add(load("res://data/items/fish.tres"), 1)
	_bag.add(load("res://data/items/wheat.tres"), 8)
	await wait(10)
	EventBus.mission_hand_in_requested.emit(1, &"errand")
	EventBus.mission_start_requested.emit(1, &"castle")
	EventBus.mission_event.emit(&"castle_arrived", 1)
	await _expect(&"jester", "in der Burg")
	EventBus.mission_event.emit(&"jester_found", 1)
	EventBus.mission_start_requested.emit(1, &"jester_hat")
	await _expect(&"tag", "Kleider schon dabei")
	_bag.remove(load(CLOTHES), 1)
	await _expect(&"clothes", "ohne Kleider")
	_bag.add(load(CLOTHES), 1)
	_bag.add(load("res://data/items/jester_hat.tres"), 1)
	await _expect(&"hat_back", "Mütze dabei")
	EventBus.mission_hand_in_requested.emit(1, &"jester_hat")
	EventBus.mission_start_requested.emit(1, &"castle_plan")
	await _expect(&"guardroom", "Vorstellung")
	await wait(80)
	ok((find("JesterShow") as Node2D).visible and not (find("Jester") as Node2D).visible, "der Narr steht auf der Bühne")


func _expect(id: StringName, text: String) -> void:
	await wait(20)
	var hints: Array = find("HintGuide").call("valid_hints", player)
	var first: StringName = (hints[0] as HintData).id if hints.size() > 0 else &""
	ok(first == id, "Tipp %s: %s" % [text, first])


# --- Hinterhalt ------------------------------------------------------------------------------------

# Stirbt sie im Kampf, steht beim nächsten Mal alles wieder wie am Anfang.
func _check_ambush() -> void:
	var ambush := find("Ambush") as GuardAmbush
	EventBus.save_requested.emit("Prüfung")
	await jump(ambush.global_position + Vector2(0, 10))
	await chat()
	await jump(ambush.barrel.global_position + Vector2(0, 9))
	await tap("interact")
	var frames := 0
	while ambush.step != GuardAmbush.Step.FIGHT and frames < 3000:
		if bool(find("DialogWindow").call("is_open")):
			await finish_talk()
		await wait(1)
		frames += 1
	ok(ambush.step == GuardAmbush.Step.FIGHT, "der Kampf beginnt")
	ok(not bool(find("DoorLeft").get("is_on")), "die Tür ist zu")
	(player.get_node("Health") as Health).apply_damage(1000.0)
	await wait(400)
	refresh()
	_fetch()
	ambush = find("Ambush") as GuardAmbush
	var anchor := find("CastleYard").get_node("TimeAnchor") as Node2D
	ok(player.get("is_dead") != true and player.global_position.distance_to(anchor.global_position) < 40.0, "nach dem Tod geht es am Tor der Burg weiter: %s" % str(player.global_position.round()))
	ok(ambush.step == GuardAmbush.Step.CALM and not ambush.is_done and ambush.barrel.visible, "der Hinterhalt steht wieder auf Anfang, das Fass ist heil")
	ok(bool(find("DoorLeft").get("is_on")), "die Tür ist offen")
	ok(get_tree().current_scene.find_children("*", "CastleGuard", true, false).is_empty(), "keine Gegner mehr da")
	ok(int(_bag.call("count", load(CLOTHES))) == 1 and not _is_child(), "Kinderkleider dabei, aber nicht angezogen")
	ok(_kid.is_done == false and (find("Audience") as Node2D).visible, "die Vorstellung läuft weiter")


func _dress() -> void:
	await wait(30)
	if not _is_child():
		await tap("disguise")
		await wait(8)


func _is_child() -> bool:
	return Disguise.is_dressed_as(player, &"child")


func _view() -> CharacterView:
	return player.get_node("CharacterView") as CharacterView
