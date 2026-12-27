extends "res://docs/pruefung/play_temple.gd"
## Spielt das Ende der Antike mit echten Tasten durch (L2c): der Händler am Kran, das Seil, die
## Überfahrt, die Insel, der Kampf gegen den Zyklopen, der Wurf zurück in die Stadt - bis die
## Zeitkapsel bereit ist. Er spielt wie ein Mensch: mit Bedenkzeit und Zielfehler.
## Angaben: ganz    - vorher das ganze Level (L2a, L2b), sonst wird bis zur Brille gesprungen
##          neuling - langsamer und ungenauer, rennt manchmal
##          sterben - lässt sich im Kampf einmal besiegen: Geht es am Zeitanker weiter?
##          zurueck - fährt am Ende mit dem Boot zurück, statt sich werfen zu lassen
## Szene: levels/antiquity/antiquity.tscn

## Anfänger sieht einen roten Kreis erst nach so vielen Sekunden, Geübte nach der zweiten Zahl.
const REACTION := [0.5, 0.25]
## Bedenkzeit vor einem Wurf und Zielfehler in Pixeln, ebenso.
const AIM_TIME := [0.65, 0.32]
const AIM_ERROR := [13.0, 7.0]

var _skill := 1
var _sea: SeaCrossing
var _island: Node2D
var _fight: CyclopsFight
var _cyclops: Cyclops
var _seen := {}
var _hits: Array[String] = []
var _shots := 0
var _think := 0.0
var _sprint_left := 0.0
var _deaths := 0
## Der Shuriken, zu dem er gerade geht, seit wann, und welche er aufgegeben hat.
var _star: Pickup
var _star_time := 0.0
var _given_up: Array[int] = []


func run() -> void:
	var args := OS.get_cmdline_user_args()
	_skill = 0 if args.has("neuling") else 1
	EventBus.player_died.connect(func(_id: int) -> void: _deaths += 1)
	if args.has("ganz"):
		_contest = find("ArenaInside").get_node("Contest") as ThrowingContest
		_hall = find("TempleInside") as Node2D
		_contest.finished.connect(func(won: bool) -> void: _finished = 1 if won else 0)
		EventBus.noise_made.connect(func(origin: Vector2, _reach: float, maker: Node) -> void:
			if maker is Boulder: _landed.append(origin))
		avoid_enemies = true
		await _landing()
		find("DayNightClock").call("skip_to_next_phase")
		await _gears()
		await _targets()
		await _suspicion()
		await _stadium()
		await _temple()
		await _glasses()
	else:
		await _skip_to_glasses()
	avoid_enemies = true
	_fetch()
	await _rope()
	await _crossing()
	await _island_walk()
	await _battle()
	await _after(args.has("zurueck"))
	await _leave()
	print("Gestorben: %d" % _deaths)


# Alles bis zur Brille, ohne es zu spielen.
func _skip_to_glasses() -> void:
	await _skip()
	EventBus.mission_event.emit(&"contest_won", 1)
	EventBus.mission_event.emit(&"priestess_met", 1)
	EventBus.mission_event.emit(&"owl_eye_taken", 1)
	await wait(5)
	var bag := player.get_node("Inventory") as Inventory
	bag.add(load("res://data/items/bronze_ring.tres"), 1)
	bag.add(load("res://data/items/owl_crystal.tres"), 1)
	await wait(5)
	EventBus.mission_hand_in_requested.emit(1, &"glasses")
	await wait(20)
	ok(_state("glasses") == "done" and _state("boat") == "active" and count("cyclops_glasses") == 1, "übersprungen bis zur Brille")


# Nach einem Tod ist alles neu.
func _fetch() -> void:
	refresh()
	_sea = find("SeaCrossing") as SeaCrossing
	_island = find("CyclopsIslandInside") as Node2D
	_fight = _island.get_node("Fight") as CyclopsFight
	_cyclops = _island.get_node("Cyclops") as Cyclops
	_seen.clear()
	var life := player.get_node("Health") as Health
	life.damaged.connect(func(amount: float) -> void: _hits.append("%.0f" % amount))


# --- Das Seil ---------------------------------------------------------------------------------------------

func _rope() -> void:
	var trader := find("HarborTrader") as Ferryman
	for frame in 1200:
		if trader.global_position.distance_to(_place("TraderSpot")) < 2.0:
			break
		await wait(1)
	ok(trader.global_position.distance_to(_place("TraderSpot")) < 2.0, "der Händler wartet am Kran")
	await jump(Vector2(862, 546))
	await walk(trader.global_position + Vector2(-10, -15), "über den Steg zu ihm")
	await face(Vector2.DOWN)
	var lines := await chat()
	ok(lines.size() == 4 and lines[-1] == &"basket", "er erzählt: %s" % str(lines))
	lines = await chat()
	ok(lines[0] == &"rope", "danach: %s" % str(lines))
	var rope := find("Rope") as Rope
	await walk(Vector2(842, 580), "neben den Kran")
	await _pick(AMMO)
	await _shoot_at(Vector2(rope.global_position.x, rope.global_position.y + 12.0))
	await wait(40)
	ok(not rope.is_on, "ein Shuriken lässt das Seil nur schaukeln")
	if count("kunai") == 0:
		await walk(_place_of("Harbor/KunaiBasket") + Vector2(15, 0), "zum Korb")
		await tap("interact")
		await wait(20)
		ok(count("kunai") == 5, "Kunai aus dem Korb: %d" % count("kunai"))
		await walk(Vector2(842, 580), "zurück neben den Kran")
	await _pick("kunai")
	for attempt in 3:
		await _shoot_at(Vector2(rope.global_position.x, rope.global_position.y + 12.0))
		await wait(50)
		if rope.is_on:
			break
	await wait(90)
	var boat := find("TraderBoat") as HangingLoad
	ok(rope.is_on and boat.is_down and _state("boat") == "done" and _state("cyclops") == "active", "das Seil ist durch, das Boot schwimmt")
	await walk(Vector2(857, 626), "zum Boot")
	await face(Vector2.RIGHT)
	var focus := (player.get_node("Interactor") as Interactor).focus
	ok(focus != null and (boat.is_ancestor_of(focus) or trader.is_ancestor_of(focus)), "E am Boot oder am Händler")
	lines = await chat([1])
	ok(lines[-1] == &"go", "er legt ab: %s" % str(lines))


# --- Die Überfahrt ------------------------------------------------------------------------------------------

func _crossing() -> void:
	if count(AMMO) > 0:
		await _pick(AMMO)
	for frame in 300:
		if _sea.phase == SeaCrossing.Phase.SAILING:
			break
		await wait(1)
	ok(_sea.phase == SeaCrossing.Phase.SAILING, "an Bord bei %s" % str((player.global_position - _sea.global_position).round()))
	_hits.clear()
	_shots = 0
	var start := seconds()
	while is_instance_valid(_sea) and _sea.phase == SeaCrossing.Phase.SAILING and _life() > 0:
		await _sail_step()
	steer(Vector2.ZERO)
	if _life() <= 0:
		print("%6.1f s  untergegangen nach %.1f s, Treffer %s" % [seconds(), seconds() - start, str(_hits)])
		await _wake_up()
		ok(player.global_position.distance_to(_place_of("Harbor/AnchorPier")) < 30.0, "erwacht am Steg bei %s" % str(player.global_position.round()))
		var trader := find("HarborTrader") as Ferryman
		await walk(trader.global_position + Vector2(-10, -15), "wieder zu ihm")
		await face(Vector2.DOWN)
		await chat([1])
		await _crossing()
		return
	print("%6.1f s  Überfahrt %.1f s, Leben %d, Treffer %s, geworfen %d, Tintenfische übrig %d" % [seconds(), seconds() - start, _life(), str(_hits), _shots, get_tree().get_nodes_in_group(Octopus.GROUP).size()])
	for frame in 900:
		if _state_goal("cyclops", 0):
			break
		await wait(1)
	await wait(60)
	ok(_state_goal("cyclops", 0) and player.global_position.distance_to((_island.get_node("Arrival") as Node2D).global_position) < 8.0, "auf der Insel bei %s" % str((player.global_position - _island.global_position).round()))


# Ein Bild an Bord: erst ausweichen, dann werfen, sonst zur Mitte.
func _sail_step() -> void:
	var away := _escape()
	if away != Vector2.ZERO:
		steer(away)
		await wait(1)
		return
	steer(Vector2.ZERO)
	if count(AMMO) == 0:
		# Leer geworfen: Am Bug steht ein Korb.
		await _go((_sea.get_node("Basket") as Node2D).global_position + Vector2(-13, 2), 4.0)
		await tap("interact")
		return
	var victim := _up_octopus()
	if victim != null and count(AMMO) > 0:
		_think += 1.0 / 60.0
		if _think >= AIM_TIME[_skill]:
			_think = 0.0
			await _shoot_at(victim.global_position + Vector2(0, -4))
			_shots += 1
			return
	else:
		_think = 0.0
	var middle := _sea.global_position + Vector2(4, 2)
	if player.global_position.distance_to(middle) > 14.0:
		steer((middle - player.global_position).normalized())
	await wait(1)


func _up_octopus() -> Octopus:
	for node in get_tree().get_nodes_in_group(Octopus.GROUP):
		var octopus := node as Octopus
		if octopus != null and octopus.is_up() and not octopus.is_dead:
			return octopus
	return null


# Wohin, um dem nächsten Einschlag oder einer Tinte zu entkommen? ZERO: Es droht nichts.
func _escape() -> Vector2:
	var feet := player.global_position + Vector2(0, 5)
	for node in level.find_children("*", "BoulderStrike", true, false):
		var strike := node as BoulderStrike
		if not strike.visible or not _noticed(strike):
			continue
		var gap := feet - strike.global_position
		if Vector2(gap.x, gap.y * 2.0).length() < strike.settings.radius + 9.0:
			# Anfänger laufen manchmal erst in die falsche Richtung.
			if _skill == 0 and strike.get_instance_id() % 6 == 0 and Engine.get_physics_frames() - int(_seen[strike.get_instance_id()]) < 18:
				return Vector2.from_angle(float(strike.get_instance_id() % 100))
			return _best_way(func(at: Vector2) -> float: return Vector2(at.x + 0.0 - strike.global_position.x, (at.y + 5.0 - strike.global_position.y) * 2.0).length())
	for node in level.find_children("*", "Projectile", true, false):
		var ink := node as Projectile
		if ink.shot == null or ink.shot.damage != 5.0 or not _noticed(ink):
			continue
		var way := Vector2.from_angle(ink.rotation)
		var to_me := player.global_position - ink.global_position
		var along := to_me.dot(way)
		if along > 0.0 and along < 70.0 and absf(to_me.cross(way)) < 12.0:
			var side := way.orthogonal() * (1.0 if to_me.cross(way) < 0.0 else -1.0)
			return side if not player.test_move(player.global_transform, side * 8.0) else -side
	return Vector2.ZERO


# Erst nach der Schrecksekunde sieht er, was da kommt.
func _noticed(node: Node) -> bool:
	var id := node.get_instance_id()
	if not _seen.has(id):
		# Wer gerade zielt, bemerkt es später.
		_seen[id] = Engine.get_physics_frames() + int(REACTION[_skill] * randf_range(0.7, 1.3) * (1.7 if _think > 0.0 else 1.0) * 60.0)
	return Engine.get_physics_frames() >= int(_seen[id])


# Die Richtung, in der score am größten wird, ohne gegen etwas Festes zu laufen.
func _best_way(score: Callable) -> Vector2:
	var best := Vector2.ZERO
	var best_score := -INF
	for index in 12:
		var way := Vector2.from_angle(index * TAU / 12.0)
		if player.test_move(player.global_transform, way * 12.0):
			continue
		var value: float = score.call(player.global_position + way * 14.0)
		if value > best_score:
			best_score = value
			best = way
	return best


# --- Die Insel ------------------------------------------------------------------------------------------------

func _island_walk() -> void:
	var ferryman := _island.get_node("Ferryman") as Ferryman
	await walk(ferryman.global_position + Vector2(-17, 0), "zum Händler am Steg")
	await face(Vector2.RIGHT)
	var lines := await chat([2])
	ok(lines == [&"wait", &"later"], "er wartet: %s" % str(lines))
	var anchor := _island.get_node("TimeAnchor") as TimeAnchor
	ok(anchor.is_on, "der Zeitanker der Insel leuchtet schon")
	await walk(anchor.global_position + Vector2(0, 16), "zum Zeitanker", 4.0, true)
	await tap("interact")
	await wait(20)
	ok(_life() >= 100, "gerastet, Leben %d" % _life())
	await walk(_island.global_position + Vector2(226, 318), "zum Schild", 4.0, true)
	await face(Vector2.UP)
	lines = await chat()
	ok(lines.size() == 2, "das Schild: %s" % str(lines))
	await walk(_island.global_position + Vector2(192, 226), "zur Lücke")


func _battle() -> void:
	if OS.get_cmdline_user_args().has("sterben") and _deaths == 0:
		await _lose_once()
	var start := seconds()
	_hits.clear()
	_shots = 0
	await _enter_arena()
	var rounds: Array[String] = []
	var round_start := seconds()
	var last_round := _fight.round_index
	while not _fight.is_done:
		if _life() <= 0:
			print("%6.1f s  besiegt in Runde %d nach %.1f s, Treffer %s" % [seconds(), _fight.round_index + 1, seconds() - start, str(_hits)])
			var had := _fight.round_index
			await _wake_up()
			var anchor := _island.get_node("TimeAnchor") as Node2D
			ok(player.global_position.distance_to(anchor.global_position) < 30.0, "erwacht am Zeitanker der Insel")
			ok(_fight.round_index == had, "Runde %d bleibt" % (had + 1))
			await _get_glasses()
			await walk(_island.global_position + Vector2(192, 226), "wieder zur Lücke")
			_hits.clear()
			await _enter_arena()
			continue
		await _fight_step()
		if seconds() - round_start > 240.0:
			ok(false, "Runde %d dauert über vier Minuten: %s" % [_fight.round_index + 1, _where()])
			break
		if _fight.round_index != last_round or _fight.step == CyclopsFight.Step.SEEING:
			rounds.append("%.0f s" % (seconds() - round_start))
			round_start = seconds()
			last_round = _fight.round_index
			if _fight.step == CyclopsFight.Step.SEEING:
				break
	steer(Vector2.ZERO)
	print("%6.1f s  Kampf %.1f s, Runden %s, Leben %d, Treffer %s, geworfen %d" % [seconds(), seconds() - start, str(rounds), _life(), str(_hits), _shots])
	for frame in 3000:
		if _fight.is_done:
			break
		if find("DialogWindow").call("is_open"):
			await tap("dialog_next")
		await wait(6)
	await wait(60)
	ok(_fight.is_done and _state("cyclops") == "done", "Freunde: Mission %s" % _state("cyclops"))
	ok(count("pebble") == 1 and count("cyclops_glasses") == 0, "Kiesel %d, Brille %d" % [count("pebble"), count("cyclops_glasses")])
	ok(bool(find("MissionTracker").call("are_required_done")), "alle Pflichtmissionen erfüllt")


# Wo gerade alles ist - für einen Kampf, der nicht weitergeht.
func _where() -> String:
	var star := _nearest_star()
	var glasses := _lying("cyclops_glasses")
	return "Figur %s, Zyklop %s bei %s, Shuriken %d, nächster %s, Brille %s" % [str(player.global_position.round()), _cyclops.brain.current_name, str(_cyclops.global_position.round()), count(AMMO), str(star.global_position.round()) if star != null else "-", str(glasses.global_position.round()) if glasses != null else "-"]


func _enter_arena() -> void:
	for frame in 200:
		if _fight.step != CyclopsFight.Step.WAITING:
			break
		steer(Vector2.UP)
		await wait(1)
	steer(Vector2.ZERO)
	ok(_fight.step == CyclopsFight.Step.GREETING, "er hat dich gehört")
	var lines := await finish_talk()
	for frame in 120:
		if _fight.step == CyclopsFight.Step.FIGHT:
			break
		await wait(1)
	ok(_fight.step == CyclopsFight.Step.FIGHT, "der Kampf beginnt: %s" % str(lines))


# Ein Bild im Kampf.
func _fight_step() -> void:
	if find("DialogWindow").call("is_open"):
		steer(Vector2.ZERO)
		await tap("dialog_next")
		await wait(6)
		return
	var away := _escape()
	if away != Vector2.ZERO:
		steer(away)
		await wait(1)
		return
	var state: StringName = _cyclops.brain.current_name
	var glasses := _lying("cyclops_glasses")
	if state == &"Dizzy" and count("cyclops_glasses") > 0:
		await _go(_cyclops.global_position + Vector2(0, 12), 9.0)
		var hand := (player.get_node("Interactor") as Interactor).focus
		if hand == _cyclops.get_node("Interactable"):
			steer(Vector2.ZERO)
			await tap("interact")
		return
	if state == &"Stomp" or (_cyclops.is_crowded() and _fight.round_index > 0 and state != &"Dizzy"):
		steer((player.global_position - _cyclops.global_position).normalized())
		await wait(1)
		return
	if glasses != null and count("cyclops_glasses") == 0:
		await _go(glasses.global_position, 1.0)
		return
	if (state == &"Look" or state == &"Turned") and count(AMMO) > 0 and (state != &"Turned" or _behind()):
		steer(Vector2.ZERO)
		_think += 1.0 / 60.0
		if _think >= AIM_TIME[_skill] * (1.0 if _shots == 0 else 0.7):
			_think = 0.0
			await _shoot_at(_cyclops.global_position + Vector2(0, -20))
			_shots += 1
		else:
			await wait(1)
		return
	_think = 0.0
	# Zeit zum Aufheben, sonst Abstand halten - und gehen, nicht rennen.
	var star := _nearest_star()
	if star != null and count(AMMO) < 8:
		if star != _star:
			_star = star
			_star_time = 0.0
		_star_time += 1.0 / 60.0
		# Liegt er hinter einer Glocke, kommt man geradeaus nicht hin: Ein Mensch lässt ihn liegen.
		if _star_time > 5.0:
			_given_up.append(star.get_instance_id())
		await _go(star.global_position, 1.0)
		return
	if count(AMMO) == 0:
		await _go((_island.get_node("Basket") as Node2D).global_position + Vector2(14, 0), 5.0)
		await tap("interact")
		return
	# Anfänger rennen ab und zu, obwohl sie es besser wissen.
	_sprint_left -= 1.0 / 60.0
	if _skill == 0 and _sprint_left < -4.0:
		_sprint_left = 0.7
	if _sprint_left > 0.0:
		Input.action_press("sprint")
	else:
		Input.action_release("sprint")
	var wish := _cyclops.home + Vector2(54.0 if player.global_position.x > _cyclops.home.x else -54.0, 58.0)
	if player.global_position.distance_to(wish) > 10.0 or _sprint_left > 0.0:
		steer((wish - player.global_position).normalized() if _sprint_left <= 0.0 else Vector2.from_angle(seconds() * 3.0))
	else:
		steer(Vector2.ZERO)
	await wait(1)


func _go(point: Vector2, near: float) -> void:
	if player.global_position.distance_to(point) > near:
		steer((point - player.global_position).normalized())
	else:
		steer(Vector2.ZERO)
	await wait(1)


# Trifft ein Wurf von hier seinen Rücken?
func _behind() -> bool:
	return _cyclops.fur.is_from_behind(_cyclops.global_position - player.global_position)


func _lying(item: String) -> Pickup:
	for node in level.find_children("*", "Pickup", true, false):
		var pickup := node as Pickup
		if pickup != null and not pickup.is_queued_for_deletion() and String(pickup.item.id) == item and _cyclops.is_in_territory(pickup.global_position):
			return pickup
	return null


func _nearest_star() -> Pickup:
	var best: Pickup = null
	for node in level.find_children("*", "Pickup", true, false):
		var pickup := node as Pickup
		if pickup == null or pickup.is_queued_for_deletion() or String(pickup.item.id) != AMMO or not _cyclops.is_in_territory(pickup.global_position):
			continue
		if _given_up.has(pickup.get_instance_id()):
			continue
		if pickup.global_position.distance_to(_cyclops.global_position) < 50.0 and _fight.round_index > 0:
			continue
		if best == null or pickup.global_position.distance_to(player.global_position) < best.global_position.distance_to(player.global_position):
			best = pickup
	return best


func _lose_once() -> void:
	await _enter_arena()
	# Eine Runde gewinnen, dann verlieren: Die Runde muss bleiben.
	_cyclops.health.apply_damage(500.0)
	while _fight.round_index == 0 and _life() > 0:
		await _fight_step()
	await wait(30)
	print("%6.1f s  Runde %d, jetzt lässt er sich besiegen" % [seconds(), _fight.round_index + 1])
	(player.get_node("Health") as Health).apply_damage(5000.0)
	var had := _fight.round_index
	await _wake_up()
	ok(player.global_position.distance_to((_island.get_node("TimeAnchor") as Node2D).global_position) < 30.0, "erwacht am Zeitanker der Insel")
	ok(_fight.round_index == had and had == 1, "Runde %d ist geblieben" % (_fight.round_index + 1))
	await _get_glasses()
	await walk(_island.global_position + Vector2(192, 226), "wieder zur Lücke")


# Ging die Brille im Kampf verloren, liegt sie am Zeitanker.
func _get_glasses() -> void:
	if count("cyclops_glasses") > 0:
		return
	var lost := _island.get_node("LostGlasses") as LostItem
	for frame in 900:
		if lost.is_lying():
			break
		await wait(1)
	ok(lost.is_lying(), "die Brille liegt wieder am Zeitanker")
	await gather(lost.global_position)
	ok(count("cyclops_glasses") == 1, "aufgehoben")


func _wake_up() -> void:
	steer(Vector2.ZERO)
	Input.action_release("sprint")
	for frame in 1200:
		await get_tree().physics_frame
		var now := get_tree().get_first_node_in_group("players")
		if now != null and is_instance_valid(now) and now != player:
			break
		if now == player and frame > 200 and _life() > 0:
			break
	await wait(90)
	_fetch()


# --- Danach -----------------------------------------------------------------------------------------------------

func _after(by_boat: bool) -> void:
	await walk(_cyclops.global_position + Vector2(0, 14), "zu ihm", 6.0)
	await face(Vector2.UP)
	if by_boat:
		var talk := await chat([2])
		ok(talk == [&"count", &"bye"], "er zählt Schafe: %s" % str(talk))
		await walk(_island.global_position + Vector2(192, 226), "zur Lücke")
		var ferryman := _island.get_node("Ferryman") as Ferryman
		await walk(ferryman.global_position + Vector2(-17, 0), "zurück zum Händler", 4.0, true)
		await face(Vector2.RIGHT)
		talk = await chat([1])
		ok(talk == [&"calm", &"go"], "er rudert zurück: %s" % str(talk))
		await wait(90)
		ok(player.global_position.distance_to(_place_of("Harbor/FerryHome")) < 10.0, "wieder am Strand bei %s" % str(player.global_position.round()))
	else:
		var lines := await chat([1])
		ok(lines == [&"count", &"throw"], "er wirft: %s" % str(lines))
		var ride := _fight.get_node("ThrowRide") as ThrowRide
		ok(ride.is_flying() and not player.visible, "er hebt dich hoch")
		for frame in 900:
			if not ride.is_flying():
				break
			await wait(1)
		await wait(10)
		ok(player.visible and player.global_position.distance_to(_place_of("WorkshopYard/ThrowGoal")) < 6.0, "gelandet im Hof bei %s" % str(player.global_position.round()))
	await wait(30)
	ok(not (find("CyclopsIsland") as Node2D).get_node("Cyclops").visible and (find("CyclopsFriend") as Node2D).visible, "drüben winkt er, statt zu werfen")
	ok((find("SailingShip") as Node2D).visible and not (find("CyclopsShip") as Node2D).visible, "ein Schiff segelt")
	await walk(_place("Inventor") + Vector2(0, 17), "zur Erfinderin", 4.0, true, 60.0)
	await face(Vector2.UP)
	var last := await chat()
	ok(last[0] == &"tube" and last.has(&"bench") and last.size() == 5, "sie freut sich und erzählt vom Werkzeug: %s" % str(last))


# --- Hilfen --------------------------------------------------------------------------------------------------------

func _place_of(path: String) -> Vector2:
	return (level.get_node("Town/" + path) as Node2D).global_position


# Wählt mit dem Mausrad, was geworfen wird.
func _pick(item: String) -> void:
	var selector := player.get_node("AmmoSelector") as AmmoSelector
	for turn in 12:
		if selector.selected != null and String(selector.selected.id) == item:
			return
		await tap("ammo_next")
		await wait(4)
	ok(false, "%s lässt sich nicht wählen" % item)


# Zielt mit der Maus und wirft einmal, mit dem Zielfehler eines Menschen.
func _shoot_at(point: Vector2) -> void:
	var error: float = AIM_ERROR[_skill] * player.global_position.distance_to(point) / 120.0
	await aim(point + Vector2(randfn(0.0, error * 0.5), randfn(0.0, error * 0.5)))
	Input.action_press("attack_secondary")
	await wait(3)
	Input.action_release("attack_secondary")
	await wait(2)


func _state_goal(mission: String, index: int) -> bool:
	var data: Dictionary = GameState.get_mission_state("antiquity", mission)
	var progress: Variant = data.get("progress")
	return String(data.get("state", "")) == "done" or (progress is Array and index < (progress as Array).size() and int((progress as Array)[index]) > 0)
