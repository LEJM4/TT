extends "res://docs/pruefung/check_base.gd"
## Prüft die Regeln von Überfahrt und Zyklop einzeln (L2c). Mit der Testkammer den Inselhof: Seil,
## Tintenfisch, Brocken, Stampfwelle, Gehör, Fell, Glocke, Runden, Brille, Rückwurf, Probefahrt.
## Mit der Antike, was nur dort gilt: Seil vor der Mission, Fährmann, Zeitanker, Schaf, Danach, Bär.
## Szenen: levels/test_chamber/test_chamber.tscn und levels/antiquity/antiquity.tscn

var yard: Node2D
var life: Health
var bag: Inventory


func run() -> void:
	life = player.get_node("Health") as Health
	bag = player.get_node("Inventory") as Inventory
	if find("IslandPractice") != null:
		yard = find("IslandPractice") as Node2D
		await _yard()
	else:
		await _town()


func _yard() -> void:
	EventBus.unlock_requested.emit(1, &"ranged")
	await wait(10)
	await _rope()
	await _octopus()
	await _strike()
	await _wave()
	await _hearing()
	await _fur()
	await _rounds()
	await _throw_ride()
	await _boat()


# --- Seil ------------------------------------------------------------------------------------------------
func _rope() -> void:
	var rope := yard.get_node("RopeCorner/Rope") as Rope
	var crate := yard.get_node("RopeCorner/Crate") as HangingLoad
	await jump(at(60, 90))
	_shoot("shuriken", at(70, 62), Vector2.RIGHT)
	await wait(20)
	ok(not rope.is_on and absf(rope.get_sway()) > 0.3 and not crate.is_down, "Shuriken: Es schaukelt, %.1f Pixel" % rope.get_sway())
	var events := _listen()
	_shoot("kunai", at(70, 62), Vector2.RIGHT)
	await wait(70)
	ok(rope.is_on and crate.is_down, "Kunai: Das Seil ist durch, die Kiste unten")
	ok(not (crate.get_node("Landed/Body/CollisionShape2D") as CollisionShape2D).disabled and not (crate.get_node("Hanging") as Node2D).visible, "die Kiste ist jetzt fest")
	ok(rope.get_saved_state() == {"cut": true}, "gemerkt: %s" % str(rope.get_saved_state()))
	ok(not events.has("rope"), "ohne Mission meldet es nichts: %s" % str(events))
	_shoot("kunai", at(70, 62), Vector2.RIGHT)
	await wait(30)
	ok(rope.is_on, "ein zweites Kunai fliegt einfach vorbei")


# --- Tintenfisch --------------------------------------------------------------------------------------------
func _octopus() -> void:
	var octopus := yard.get_node("OctopusPool/Octopus") as Octopus
	var places: Array[Vector2] = []
	for spot in octopus.spots.get_children():
		places.append((spot as Node2D).global_position)
	await jump(at(206, 214))
	life.reset()
	var seen: Array[Vector2] = []
	var spits := [0]
	octopus.spat.connect(func(_way: Vector2) -> void: spits[0] += 1)
	var twin := (load("res://entities/enemies/octopus/octopus.tscn") as PackedScene).instantiate() as Octopus
	twin.spots = octopus.spots
	octopus.get_parent().add_child(twin)
	var shared := 0
	for frame in 1500:
		await wait(1)
		if octopus.is_up() and not seen.has(octopus.global_position):
			seen.append(octopus.global_position)
		if octopus.get_spot() != null and octopus.get_spot() == twin.get_spot():
			shared += 1
	twin.leave()
	ok(seen.size() >= 3 and seen.all(func(point: Vector2) -> bool: return places.has(point)), "er taucht nur an seinen Plätzen auf: %d verschiedene" % seen.size())
	ok(shared == 0, "zwei teilen sich nie einen Platz")
	ok(spits[0] >= 5 and life.current < 100.0 and fmod(life.current, 5.0) == 0.0, "%d Mal gespuckt, Leben %.0f" % [spits[0], life.current])
	while octopus.phase != Octopus.Phase.HIDDEN:
		await wait(1)
	await wait(3)
	ok(not (octopus.get_node("Hurtbox") as Hurtbox).monitorable, "unter Wasser ist er nicht zu treffen")
	while not octopus.is_up():
		await wait(1)
	await wait(3)
	ok((octopus.get_node("Hurtbox") as Hurtbox).monitorable, "oben schon")
	var died := [false]
	octopus.health.died.connect(func() -> void: died[0] = true)
	_shoot("shuriken", octopus.global_position + Vector2(30, -4), Vector2.LEFT)
	await wait(20)
	ok(octopus.health.current == 6.0, "ein Shuriken: Leben %.0f" % octopus.health.current)
	_shoot("shuriken", octopus.global_position + Vector2(30, -4), Vector2.LEFT)
	await wait(20)
	ok(died[0], "der zweite besiegt ihn")
	life.reset()


# --- Brocken und Welle ------------------------------------------------------------------------------------------
func _strike() -> void:
	var scene := load("res://world/boulder/hurled_boulder.tscn") as PackedScene
	for case: Array in [["mitten im Kreis", Vector2.ZERO, 20.0], ["am Rand", Vector2(13, 0), 20.0], ["knapp daneben", Vector2(19, 0), 0.0], ["darüber", Vector2(0, -11), 0.0]]:
		life.reset()
		await wait(40)
		await jump(at(200, 350) + (case[1] as Vector2) - Vector2(0, 5))
		var boulder := scene.instantiate() as Boulder
		yard.add_child(boulder)
		boulder.launch(at(120, 300), at(200, 350))
		var strike := boulder.get_node("Strike") as BoulderStrike
		await wait(10)
		var there := strike.visible and strike.global_position.distance_to(at(200, 350)) < 1.0
		await wait(90)
		ok(there and is_equal_approx(100.0 - life.current, case[2]), "Brocken %s: Schaden %.0f" % [case[0], 100.0 - life.current])
	life.reset()
	await wait(60)


func _wave() -> void:
	var wave := (load("res://world/shockwave/shockwave.tscn") as PackedScene).instantiate() as Shockwave
	yard.add_child(wave)
	wave.global_position = at(200, 340)
	for case: Array in [["ganz nah", Vector2(8, 4), 20.0], ["mitten drin", Vector2(34, 6), 20.0], ["weit genug weg", Vector2(66, 0), 0.0], ["unten weit genug weg", Vector2(0, 36), 0.0]]:
		life.reset()
		await wait(50)
		await jump(wave.global_position + (case[1] as Vector2) - Vector2(0, 5))
		await wait(4)
		wave.burst()
		await wait(45)
		ok(is_equal_approx(100.0 - life.current, case[2]), "Welle, %s: Schaden %.0f" % [case[0], 100.0 - life.current])
	life.reset()
	await wait(50)
	await jump(wave.global_position + Vector2(34, 1))
	life.make_invulnerable(1.0)
	wave.burst()
	await wait(45)
	ok(life.current == 100.0, "unverwundbar, wie im Dash: Es geht hindurch")
	wave.queue_free()
	await wait(5)


# --- Der Zyklop ----------------------------------------------------------------------------------------------------
func _cyclops() -> Cyclops:
	return yard.get_node("CyclopsCourt/Cyclops") as Cyclops


func _fight() -> CyclopsFight:
	return yard.get_node("CyclopsCourt/Fight") as CyclopsFight


func _hearing() -> void:
	var cyclops := _cyclops()
	ok(cyclops.brain.current_name == &"Rest" and not cyclops.is_threat(), "er ruht, bis die Regie ihn weckt")
	await jump(at(496, 150))
	await wait(20)
	await close_talk()
	await wait(90)
	ok(_fight().step == CyclopsFight.Step.FIGHT and cyclops.is_awake(), "nach der Begrüßung ist er wach")
	ok((find("BossPanel").get_node("Box") as Control).visible, "die Anzeige ist da")
	ok(not (yard.get_node("CyclopsCourt/Fight/Blocker/CollisionShape2D") as CollisionShape2D).disabled, "der Rückweg ist zu")
	life.make_invulnerable(100000.0)
	cyclops.forget_noise()
	player.velocity = Vector2.ZERO
	steer(Vector2.LEFT)
	await wait(30)
	steer(Vector2.ZERO)
	ok(not cyclops.has_noise(), "Gehen hört er nicht")
	Input.action_press("sprint")
	steer(Vector2.RIGHT)
	await wait(32)
	steer(Vector2.ZERO)
	Input.action_release("sprint")
	ok(cyclops.has_noise() and cyclops.last_noise().distance_to(player.global_position) < 24.0, "Rennen hört er")
	cyclops.forget_noise()
	_shoot("shuriken", at(560, 170), Vector2.RIGHT)
	await wait(40)
	ok(cyclops.has_noise() and cyclops.last_noise().x > at(560, 0).x and cyclops.is_in_territory(cyclops.last_noise()), "ein Wurfstern an der Wand lenkt ihn ab: %s" % str((cyclops.last_noise() - yard.global_position).round()))
	EventBus.noise_made.emit(at(200, 350), 400.0, null)
	ok(cyclops.last_noise().x > at(560, 0).x, "Lärm außerhalb des Platzes zählt nicht")
	var goals: Array[Vector2] = []
	cyclops.threw.connect(func(goal: Vector2) -> void: goals.append(goal))
	await _until(&"Listen")
	goals.clear()
	cyclops.remember_noise(at(560, 170))
	for frame in 400:
		if not goals.is_empty():
			break
		await wait(1)
	ok(goals.size() > 0 and goals[0].distance_to(at(560, 170)) < 2.0, "er wirft dorthin, wo es laut war")
	cyclops.forget_noise()
	var outside := 0
	for index in 200:
		if not cyclops.territory.contains(cyclops.pick_target()) or cyclops.pick_target().distance_to(cyclops.global_position) < Cyclops.OWN_SPACE - 1.0:
			outside += 1
	ok(outside == 0, "geraten wird nur auf dem Platz und nie auf die eigenen Füße")


func _fur() -> void:
	var cyclops := _cyclops()
	await _until(&"Listen")
	var before := cyclops.health.current
	var blocked := [0]
	cyclops.fur.hit_blocked.connect(func(_way: Vector2) -> void: blocked[0] += 1)
	_shoot("shuriken", cyclops.global_position + Vector2(0, 40), Vector2.UP)
	await wait(14)
	ok(blocked[0] == 1 and cyclops.health.current == before, "horcht er, prallt es am Fell ab")
	await _until(&"Look")
	await wait(4)
	_shoot("shuriken", cyclops.global_position + Vector2(0, 40), Vector2.UP)
	await wait(14)
	ok(cyclops.health.current == before - 6.0, "schaut er, wirkt es: %.0f" % (before - cyclops.health.current))
	cyclops.health.reset()
	var bell := yard.get_node("CyclopsCourt/BellLeft") as Bell
	var other := yard.get_node("CyclopsCourt/BellRight") as Bell
	await jump(at(560, 170))
	await _until(&"Listen")
	bell.ring()
	await wait(3)
	ok(cyclops.brain.current_name == &"Turned" and cyclops.facing.x < 0.0, "eine Glocke: Er dreht sich zu ihr")
	before = cyclops.health.current
	_shoot("shuriken", cyclops.global_position + Vector2(-40, -20), Vector2.RIGHT)
	await wait(14)
	ok(cyclops.health.current == before, "von vorn prallt es ab")
	_shoot("shuriken", cyclops.global_position + Vector2(40, -20), Vector2.LEFT)
	await wait(14)
	ok(cyclops.health.current == before - 12.0, "in den Rücken zählt es doppelt: %.0f" % (before - cyclops.health.current))
	_shoot("shuriken", cyclops.global_position + Vector2(40, -20), Vector2.LEFT)
	await wait(14)
	ok(cyclops.brain.current_name != &"Turned", "nach zwei Treffern dreht er sich um")
	await _until(&"Listen")
	bell.ring()
	await wait(3)
	ok(cyclops.brain.current_name != &"Turned", "auf dieselbe Glocke fällt er so schnell nicht wieder herein")
	await _until(&"Listen")
	other.ring()
	await wait(3)
	ok(cyclops.brain.current_name == &"Turned" and cyclops.facing.x > 0.0, "auf die andere schon")


func _rounds() -> void:
	var cyclops := _cyclops()
	var fight := _fight()
	var glasses := load("res://data/items/cyclops_glasses.tres") as ItemData
	var shown := [0]
	EventBus.contest_called.connect(func(_id: int, _text: String) -> void: shown[0] += 1)
	ok(not bag.has(glasses) or bag.remove(glasses, 9), "ohne Brille")
	cyclops.health.apply_damage(1000.0)
	await wait(5)
	ok(cyclops.brain.current_name == &"Dizzy" and shown[0] == 1, "genug gekitzelt: Ihm ist schwindlig")
	await jump(cyclops.global_position + Vector2(0, 14))
	await wait(10)
	await tap("interact")
	await wait(5)
	ok(fight.step == CyclopsFight.Step.FIGHT and shown[0] == 2, "ohne Brille geht es nicht")
	for frame in 700:
		if cyclops.brain.current_name != &"Dizzy":
			break
		await wait(1)
	ok(is_equal_approx(cyclops.health.current, cyclops.health.get_maximum() * 0.5), "er kommt zu sich, Leben %.0f von %.0f" % [cyclops.health.current, cyclops.health.get_maximum()])
	bag.add(glasses, 1)
	var maxima: Array[float] = [cyclops.health.get_maximum()]
	for round_index in 3:
		cyclops.health.apply_damage(1000.0)
		await wait(5)
		await jump(cyclops.global_position + Vector2(0, 14))
		await wait(10)
		await tap("interact")
		await wait(5)
		ok(fight.step in [CyclopsFight.Step.FITTING, CyclopsFight.Step.SEEING] and not bag.has(glasses), "Runde %d: Er hat sie auf" % (round_index + 1))
		if round_index == 2:
			break
		await wait(80)
		ok(not (find("BossPanel").get_node("Box") as Control).visible, "beim Reden ist die Anzeige weg")
		await close_talk()
		await wait(150)
		var lying := _find_pickup(glasses)
		ok(lying != null and cyclops.territory.contains(lying.global_position) and lying.global_position.distance_to(cyclops.global_position) > 30.0, "er schüttelt sie ab, sie liegt auf dem Platz")
		ok(fight.round_index == round_index + 1 and fight.step == CyclopsFight.Step.FIGHT, "Runde %d beginnt" % (fight.round_index + 1))
		maxima.append(cyclops.health.get_maximum())
		ok(fight.get_saved_state() == {"met": true, "round": round_index + 1, "done": false}, "gemerkt: %s" % str(fight.get_saved_state()))
		if lying != null:
			await jump(lying.global_position)
			await wait(20)
		ok(bag.has(glasses), "aufgehoben")
		if round_index == 0:
			await _stomp(cyclops)
	ok(maxima[0] < maxima[1] and maxima[1] < maxima[2], "jede Runde mehr Leben: %s" % str(maxima))
	for index in 12:
		await wait(50)
		await close_talk()
		if fight.is_done:
			break
	await wait(20)
	ok(fight.is_done and fight.step == CyclopsFight.Step.DONE and cyclops.brain.current_name == &"Rest", "beim dritten Mal bleibt sie sitzen")
	ok((cyclops.get_node("View") as CyclopsView).wear_glass and not cyclops.is_threat(), "er trägt sie und ist friedlich")
	ok((yard.get_node("CyclopsCourt/Fight/Blocker/CollisionShape2D") as CollisionShape2D).disabled and not (yard.get_node("CyclopsCourt/Fight/Blocker/Rock") as CanvasItem).visible, "der Weg ist wieder frei")
	ok(not (find("BossPanel").get_node("Box") as Control).visible, "die Anzeige ist weg")


func _stomp(cyclops: Cyclops) -> void:
	var stomps := [0]
	cyclops.stomp_started.connect(func() -> void: stomps[0] += 1)
	await _until(&"Listen")
	await jump(cyclops.global_position + Vector2(24, 20))
	for frame in 200:
		if stomps[0] > 0:
			break
		await wait(1)
	ok(stomps[0] > 0, "ab der zweiten Runde stampft er, wer ihm zu nahe kommt")
	await jump(at(560, 170))


func _throw_ride() -> void:
	var fight := _fight()
	var cyclops := _cyclops()
	life.reset()
	await jump(cyclops.global_position + Vector2(0, 14))
	await wait(20)
	await tap("interact")
	await wait(20)
	var lines := await finish_talk([1])
	ok(lines == [&"count", &"throw"], "er bietet es an: %s" % str(lines))
	var ride := fight.get_node("ThrowRide") as ThrowRide
	await wait(5)
	ok(ride.is_flying() and not player.visible and fight.step == CyclopsFight.Step.THROWING, "er hebt dich hoch")
	var before := player.global_position
	steer(Vector2.DOWN)
	await wait(20)
	steer(Vector2.ZERO)
	ok(player.global_position.distance_to(before) < 1.0, "solange steht man still")
	for frame in 600:
		if not ride.is_flying():
			break
		await wait(1)
	await wait(5)
	ok(player.visible and player.global_position.distance_to(at(200, 346)) < 2.0 and fight.step == CyclopsFight.Step.DONE, "gelandet, Schaden %.0f" % (100.0 - life.current))
	before = player.global_position
	steer(Vector2.RIGHT)
	await wait(20)
	steer(Vector2.ZERO)
	ok(player.global_position.distance_to(before) > 8.0, "danach geht man wieder")


# --- Probefahrt ----------------------------------------------------------------------------------------------------------
func _boat() -> void:
	var sea := find("SeaCrossing") as SeaCrossing
	var goal := (yard.get_node("FerryArrival") as Node2D).global_position
	life.make_invulnerable(100000.0)
	await jump(at(84, 330))
	ok(sea.begin(player) and not sea.begin(player), "er legt ab, und nur einmal")
	await wait(60)
	ok(sea.phase == SeaCrossing.Phase.SAILING and player.global_position.distance_to(sea.global_position) < 20.0, "an Bord")
	var out := 0
	for direction: Vector2 in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2(1, 1), Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1)]:
		steer(direction.normalized())
		await wait(70)
		steer(Vector2.ZERO)
		if player.global_position.distance_to(sea.global_position) > 48.0:
			out += 1
	ok(out == 0, "niemand fällt über Bord")
	var most := 0
	for frame in 3400:
		most = maxi(most, get_tree().get_nodes_in_group(Octopus.GROUP).size())
		if not sea.is_running():
			break
		await wait(1)
	await wait(30)
	ok(sea.is_on and player.global_position.distance_to(goal) < 3.0, "angekommen, Tintenfische zugleich höchstens %d" % most)
	ok(get_tree().get_nodes_in_group(Octopus.GROUP).is_empty(), "keiner bleibt zurück")
	await jump(at(84, 330))
	await wait(60)
	ok(sea.begin(player), "noch einmal")
	await wait(90)
	ok(not sea.is_running() and player.global_position.distance_to(goal) < 3.0, "beim zweiten Mal nur eine Blende")


# --- In der Antike -----------------------------------------------------------------------------------------------------------
func _town() -> void:
	life.make_invulnerable(100000.0)
	for frame in 900:
		if bool(find("DialogWindow").call("is_open")):
			break
		await wait(1)
	await finish_talk([1])
	EventBus.unlock_requested.emit(1, &"ranged")
	var rope := find("Rope") as Rope
	var boat := find("TraderBoat") as HangingLoad
	var trader := find("HarborTrader") as Ferryman
	ok(not (boat.get_node("Landed/Interactable") as Interactable).enabled, "am hängenden Boot kein E")
	_shoot("kunai", rope.global_position + Vector2(-20, 12), Vector2.RIGHT)
	await wait(200)
	ok(rope.is_on and boat.is_down and _state("boat").is_empty(), "das Seil vor der Mission durchgeschnitten")
	_skip_to_glasses()
	await wait(30)
	ok(count("cyclops_glasses") == 1 and _state("boat") == "active" and _goal("boat", 1), "das Seil zählt trotzdem")
	for frame in 1200:
		if trader.global_position.distance_to((find("TraderSpot") as Node2D).global_position) < 1.0:
			break
		await wait(1)
	await jump(trader.global_position + Vector2(-14, -10))
	await wait(10)
	var lines := await chat()
	ok(lines == [&"boat", &"glasses"], "er wundert sich: %s" % str(lines))
	await wait(20)
	ok(_state("boat") == "done" and _state("cyclops") == "active", "weiter mit der Insel")
	ok((find("AnchorPier") as TimeAnchor).is_on, "der Zeitanker am Steg leuchtet")
	lines = await chat([2])
	ok(lines == [&"splash", &"warn", &"later"], "er fragt: %s" % str(lines))
	var sea := find("SeaCrossing") as SeaCrossing
	ok(not sea.is_running(), "wer Moment sagt, bleibt")
	sea.apply_saved_state({"done": true})
	lines = await chat([1])
	await wait(90)
	var island := find("CyclopsIslandInside") as Node2D
	ok(player.global_position.distance_to((island.get_node("Arrival") as Node2D).global_position) < 3.0 and _goal("cyclops", 0), "schon einmal drüben gewesen: nur eine Blende")
	ok((island.get_node("TimeAnchor") as TimeAnchor).is_on, "der Zeitanker der Insel leuchtet")
	await _sheep(island)
	await _lost_glasses(island)
	await _whole_place(island)
	var fight := island.get_node("Fight") as CyclopsFight
	fight.apply_saved_state({"met": true, "round": 2, "done": true})
	EventBus.mission_event.emit(&"cyclops_sees", 1)
	await wait(60)
	ok(_state("cyclops") == "done" and count("pebble") == 1, "der Zyklop sieht, Kiesel %d" % count("pebble"))
	ok((find("CyclopsFriend") as Node2D).visible and not (find("CyclopsIsland").get_node("Cyclops") as Node2D).visible, "drüben winkt er")
	ok((find("SailingShip") as Node2D).visible and not (find("ShipB") as Node2D).visible, "die Schiffe fahren")
	var boulders := [0]
	EventBus.noise_made.connect(func(_origin: Vector2, _reach: float, maker: Node) -> void: boulders[0] += 1 if maker is Boulder else 0)
	await wait(1500)
	ok(boulders[0] == 0, "in 25 Sekunden kein Brocken mehr")
	for who: Array in [["Fisherman", &"ships"], ["OliveSeller", &"roof"]]:
		await jump((find(who[0]) as Node2D).global_position + Vector2(0, 17))
		await wait(10)
		lines = await chat()
		ok(lines.size() > 0 and lines[0] == who[1], "%s: %s" % [who[0], str(lines)])
	await jump(trader.global_position + Vector2(-14, -10))
	await wait(10)
	lines = await chat([1])
	ok(lines == [&"free", &"go"], "der Händler: %s" % str(lines))
	await wait(90)
	ok(player.global_position.distance_to((island.get_node("Arrival") as Node2D).global_position) < 3.0, "er rudert einen jederzeit hinüber")
	var ferryman := island.get_node("Ferryman") as Ferryman
	await jump(ferryman.global_position + Vector2(-16, 0))
	await wait(10)
	lines = await chat([1])
	ok(lines == [&"calm", &"go"], "und zurück: %s" % str(lines))
	await wait(90)
	ok(player.global_position.distance_to((find("FerryHome") as Node2D).global_position) < 3.0, "wieder am Strand")
	await _companion()


func _sheep(island: Node2D) -> void:
	var sheep := island.get_node("Sheep/GoldenSheep") as GoldenSheep
	var lines := await _ask_sheep(sheep)
	ok(lines == [&"baa", &"where"] and not sheep.is_on, "ohne Schere: %s" % str(lines))
	bag.add(load("res://data/items/shears.tres"), 1)
	await wait(5)
	lines = await _ask_sheep(sheep)
	await wait(20)
	ok(sheep.is_on and count("golden_fleece") == 1 and count("shears") == 0 and _state("golden_fleece") == "done", "geschoren: %s, Vlies %d" % [str(lines), count("golden_fleece")])
	lines = await _ask_sheep(sheep)
	ok(lines == [&"cool"] and count("golden_fleece") == 1, "danach: %s" % str(lines))
	await _go_to_sheep(sheep)
	await tap("interact")
	await wait(20)
	ok(bool(find("DialogWindow").call("is_open")) and not (player.get_node("Interactor/Prompt") as Node2D).visible, "im Gespräch verschwindet das E")
	await finish_talk()
	# Es darf inzwischen weitergelaufen sein, also wieder hin.
	await _go_to_sheep(sheep)
	ok((player.get_node("Interactor/Prompt") as Node2D).visible, "danach ist es wieder da")


func _ask_sheep(sheep: GoldenSheep) -> Array[StringName]:
	await _go_to_sheep(sheep)
	return await chat()


# Es läuft umher, und die anderen Schafe stehen im Weg: noch einmal versuchen, bis E greift.
func _go_to_sheep(sheep: GoldenSheep) -> void:
	for attempt in 6:
		await jump(sheep.global_position + Vector2(14.0 if attempt % 2 == 0 else -14.0, 0.0))
		await wait(6)
		if (player.get_node("Interactor") as Interactor).focus == sheep.get_node("Interactable"):
			return
		await wait(40)


# Neben dem Kran ist auf dem Steg kein Platz für den Bären: Er darf dort nicht hängen bleiben. Auf der
# Insel ist die Figur allein, und nach der Fahrt steht er gleich neben ihr.
func _companion() -> void:
	await jump(Vector2(860, 440))
	GameState.join_companion(&"bear", 1, player.global_position + Vector2(-30, 14))
	await wait(420)
	await finish_talk()
	await wait(300)
	var bear := get_tree().get_first_node_in_group("companions") as Companion
	ok(bear != null and _gap(bear) < 60.0, "der Bär ist dabei")
	await walk(Vector2(847, 636), "mit ihm über den Steg")
	await wait(240)
	ok(_gap(bear) > 8.0 and _gap(bear) < 60.0, "am Kran bleibt er in der Nähe, Abstand %.0f" % _gap(bear))
	await walk(Vector2(842, 580), "zurück am Kran vorbei")
	await walk(Vector2(760, 470), "zum Markt")
	await wait(240)
	ok(_gap(bear) < 60.0, "er ist mitgekommen, Abstand %.0f" % _gap(bear))
	EventBus.teleport_requested.emit(1, (find("CyclopsIslandInside").get_node("Arrival") as Node2D).global_position)
	await wait(120)
	var place := bear.global_position
	await wait(120)
	ok(_gap(bear) > 500.0 and place.distance_to(bear.global_position) < 2.0, "auf die Insel kommt er nicht mit, er wartet")
	EventBus.teleport_requested.emit(1, (find("FerryHome") as Node2D).global_position)
	await wait(100)
	ok(_gap(bear) > 8.0 and _gap(bear) < 60.0, "zurück am Strand steht er daneben, Abstand %.0f" % _gap(bear))


func _gap(node: Node2D) -> float:
	return node.global_position.distance_to(player.global_position)


func _lost_glasses(island: Node2D) -> void:
	bag.remove(load("res://data/items/cyclops_glasses.tres"), 1)
	var lost := island.get_node("LostGlasses") as LostItem
	for frame in 900:
		if lost.is_lying():
			break
		await wait(1)
	ok(lost.is_lying(), "eine verlorene Brille liegt am Zeitanker")
	await jump(lost.global_position)
	await wait(30)
	ok(count("cyclops_glasses") == 1, "aufgehoben")


# Wo man im Kampf stehen kann, gehört zu seinem Platz. Bis L4b fehlte der Streifen hinter ihm: Wer
# dort zwei Sekunden stand, beendete den Kampf.
func _whole_place(island: Node2D) -> void:
	var cyclops := island.get_node("Cyclops") as Cyclops
	var blocker := island.get_node("Fight/Blocker/CollisionShape2D") as CollisionShape2D
	var was_at := cyclops.global_position
	cyclops.global_position += Vector2(0, -400)
	blocker.disabled = false
	await wait(3)
	var open: Array[Vector2] = [island.global_position + Vector2(192, 180)]
	var seen := {open[0]: true}
	var outside := 0
	while not open.is_empty() and seen.size() < 6000:
		var here: Vector2 = open.pop_back()
		if not cyclops.is_in_territory(here):
			outside += 1
		for step: Vector2 in [Vector2(4, 0), Vector2(-4, 0), Vector2(0, 4), Vector2(0, -4)]:
			if seen.has(here + step) or player.test_move(Transform2D(0.0, here), step):
				continue
			seen[here + step] = true
			open.append(here + step)
	blocker.disabled = true
	cyclops.global_position = was_at
	ok(seen.size() > 1000 and seen.size() < 6000 and outside == 0, "der Platz gehört ganz zum Zyklopen: %d Punkte, %d außerhalb" % [seen.size(), outside])


# --- Hilfen ----------------------------------------------------------------------------------------------------------------------
func at(x: float, y: float) -> Vector2:
	return yard.global_position + Vector2(x, y)


# Wirft ohne Figur: genau von dort, genau dorthin.
func _shoot(item: String, from: Vector2, way: Vector2) -> void:
	var ammo := load("res://data/items/%s.tres" % item) as AmmoData
	EventBus.projectile_requested.emit(load("res://entities/projectile/projectile.tscn"), from, way, ammo.shot, 16)


# Wartet, bis der Zyklop diesen Zustand neu beginnt.
func _until(state: StringName) -> void:
	var cyclops := _cyclops()
	for frame in 1800:
		if cyclops.brain.current_name != state:
			break
		await wait(1)
	for frame in 1800:
		if cyclops.brain.current_name == state:
			break
		await wait(1)
	await wait(2)


func _listen() -> Array[String]:
	var list: Array[String] = []
	EventBus.mission_event.connect(func(event: StringName, _amount: int) -> void: list.append(String(event)))
	return list


func _find_pickup(item: ItemData) -> Pickup:
	for node in level.find_children("*", "Pickup", true, false):
		var pickup := node as Pickup
		if pickup != null and pickup.item == item and not pickup.is_queued_for_deletion() and _cyclops().is_in_territory(pickup.global_position):
			return pickup
	return null


func _state(mission: String) -> String:
	return String(GameState.get_mission_state("antiquity", mission).get("state", ""))


func _goal(mission: String, index: int) -> bool:
	var data: Dictionary = GameState.get_mission_state("antiquity", mission)
	var progress: Variant = data.get("progress")
	return String(data.get("state", "")) == "done" or (progress is Array and index < (progress as Array).size() and int((progress as Array)[index]) > 0)


func _skip_to_glasses() -> void:
	bag.add(load("res://data/items/gear.tres"), 6)
	await wait(5)
	EventBus.mission_hand_in_requested.emit(1, &"gears")
	await wait(5)
	for event: Array in [[&"target_hit", 3], [&"suspicion_heard", 1], [&"contest_won", 1], [&"priestess_met", 1], [&"owl_eye_taken", 1]]:
		EventBus.mission_event.emit(event[0], event[1])
	await wait(5)
	bag.add(load("res://data/items/bronze_ring.tres"), 1)
	bag.add(load("res://data/items/owl_crystal.tres"), 1)
	await wait(5)
	EventBus.mission_hand_in_requested.emit(1, &"glasses")
