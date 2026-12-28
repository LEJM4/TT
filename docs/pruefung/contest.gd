extends "res://docs/pruefung/play_temple.gd"
## Wie fair ist das Wettwerfen gegen Herkules (27.12.2026)? Prüf-Spieler werfen im Tempelhof der
## Testkammer viele Runden hintereinander, ohne Gespräche dazwischen; am Ende steht, wie oft sie
## gewinnen. Sie zögern und zielen daneben wie Menschen, jeder verschieden gut. "wild" zielt kaum
## und wirft, so schnell es geht - das darf sich nicht lohnen.
## Angaben: runden=5 (je Spieler und Stand), wer=neuling,anfaenger,mittel,gut,wild,
##          niederlagen=0,1,2 (so oft hat er schon verloren - Herkules lässt dann nach),
##          dazu jede Zahl aus data/world/contest.tres, um etwas auszuprobieren: throw_pause=2.2
## In einer Minute schafft ein Lauf etwa 20 Runden. Unter 14 Runden je Spieler ist das Ergebnis nur
## grob: lieber mehrere Läufe zugleich, jeder mit eigenem PRUEF_ORT (siehe in_kopie.sh).
## Szene: levels/test_chamber/test_chamber.tscn

## Bedenkzeit in Sekunden, Zielfehler in Pixeln, Vorhalten als Anteil.
const PLAYERS := {
	"neuling": [1.15, 17.0, 0.2],
	"anfaenger": [0.95, 12.0, 0.45],
	"mittel": [0.62, 8.5, 0.7],
	"gut": [0.4, 5.5, 0.9],
	"wild": [0.0, 34.0, 0.0],
}

var _throws := 0
var _hits := 0
var _golden_hits := 0
var _lost_points := 0
var _boasts := 0
var _jugs := 0


func run() -> void:
	_contest = find("TemplePractice").get_node("Contest") as ThrowingContest
	var rival := _contest.hand as ContestRival
	for talk: String in ["won_dialog", "lost_dialog", "fun_won_dialog", "fun_lost_dialog"]:
		rival.set(talk, null)
	EventBus.unlock_requested.emit(1, &"ranged")
	_rest_of_level(find("TemplePractice"))
	_contest.settings = _contest.settings.duplicate() as ContestSettings
	for property in _contest.settings.get_property_list():
		if argument(property.name) != "":
			_contest.settings.set(property.name, float(argument(property.name)))
	_contest.finished.connect(func(won: bool) -> void: _finished = 1 if won else 0)
	_contest.scored.connect(func(by_player: bool, points: int, _at_: Vector2) -> void:
		if by_player:
			_hits += 1
			_golden_hits += 1 if points > 1 else 0)
	_contest.boasted.connect(func() -> void: _boasts += 1)
	_contest.cheated.connect(func(_at_: Vector2) -> void: _jugs += 1)
	_contest.penalized.connect(func(points: int, _at_: Vector2) -> void: _lost_points += points)
	(player.get_node("RangedAttack") as RangedAttack).shot_fired.connect(func(_way: Vector2) -> void:
		if _contest.phase == ThrowingContest.Phase.RUNNING:
			_throws += 1)
	await jump(_contest.global_position + Vector2(-14, 20))
	var rounds := int(argument("runden")) if argument("runden") != "" else 5
	var losses := argument("niederlagen").split(",") if argument("niederlagen") != "" else PackedStringArray(["0"])
	for who in (argument("wer").split(",") if argument("wer") != "" else PackedStringArray(PLAYERS.keys())):
		for lost in losses:
			await _measure(who, int(lost), rounds)


# Was nicht mitspielt, ruht - sonst rechnet jede Runde die ganze Testkammer mit.
func _rest_of_level(room: Node) -> void:
	for node in level.find_children("*", "Room", true, false):
		if node != room and not node.is_ancestor_of(room):
			node.process_mode = Node.PROCESS_MODE_DISABLED


func _measure(who: String, lost: int, rounds: int) -> void:
	think = PLAYERS[who][0]
	error = PLAYERS[who][1]
	lead = PLAYERS[who][2]
	_throws = 0
	_hits = 0
	_golden_hits = 0
	_lost_points = 0
	_boasts = 0
	_jugs = 0
	var wins := 0
	var own := 0
	var rival := 0
	var scores := PackedStringArray()
	for index in rounds:
		_finished = -1
		_contest.losses = lost
		_contest.start(player)
		await _throw_contest()
		scores.append("%d:%d" % [_contest.own_points, _contest.rival_points])
		own += _contest.own_points
		rival += _contest.rival_points
		while _finished < 0:
			await wait(1)
		wins += _finished
		await wait(5)
	var count_ := float(rounds)
	print("%s, %d verloren: gewinnt %d von %d (%d %%), im Schnitt %.1f:%.1f | Würfe %.1f, Treffer %.1f (%d %%), golden %.1f, Abzug %.1f, Krüge %.1f, prahlt %.1f | %s" % [who, lost, wins, rounds, roundi(100.0 * wins / count_), own / count_, rival / count_, _throws / count_, _hits / count_, roundi(100.0 * _hits / maxf(_throws, 1.0)), _golden_hits / count_, _lost_points / count_, _jugs / count_, _boasts / count_, " ".join(scores)])
