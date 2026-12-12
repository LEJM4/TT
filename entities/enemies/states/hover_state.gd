extends EnemyState
## Hover - Lauern eines Fliegers (C3; nach dem Test angepasst): Er fliegt die Figur
## an, stößt herab und fliegt danach zu seinem Platz zurück.
##
## Ein Flieger, etwa die Fledermaus, hängt an seinem Platz - dem Startpunkt (home),
## Zustand "Patrol" ohne Strecke. Bemerkt er eine Figur, folgt nach dem "!" dieser
## Zustand an Stelle von "Chase":
##   Ist sein Angriff bereit und trifft er sie von hier aus - der Sturzflug, ein
##   EnemyChargeAttack -, folgt "Attack".
##   Ist der Angriff bereit, die Figur aber zu weit weg oder ohne freie Sicht, fliegt
##   er mit chase_speed auf sie zu - "Anfliegen".
##   Sonst - nach einem Sturzflug, solange der Angriff noch nicht wieder bereit ist -
##   fliegt er zu seinem Platz zurück und lauert dort.
## Verliert er sie länger als lose_time - zu weit weg, hinter einer Wand -, folgt
## "Return": zurück an den Platz, dann hängt er wieder. Unsichtbar oder tot: sofort.
## Weil er zwischen zwei Sturzflügen an seinen Platz zurückkehrt und die Figur von
## dort aus im Blick behalten muss - track_tiles -, greift er nur in dessen Nähe an.
## Ein Gegnertyp lauert so, wenn sein Zustand "Chase" dieses Skript bekommt - so in
## flyer_enemy.tscn.

enum Mode { APPROACH, FLY_BACK, WAIT }

## Anzeigenamen der Arten, in der Reihenfolge von Mode.
const MODE_NAMES: Array[String] = ["Anfliegen", "Zurückfliegen", "Lauern"]

var _lost_time := 0.0
var _mode := Mode.FLY_BACK


func enter(_previous: StringName, _data: Dictionary) -> void:
	enemy.set_aware(true)
	_lost_time = 0.0
	_mode = Mode.FLY_BACK
	enemy.report_state()


func physics_update(delta: float) -> void:
	var nearest := enemy.look_for_target(true)
	if nearest != null:
		enemy.target = nearest
	if not enemy.is_valid_target(enemy.target):
		# Unsichtbar, tot oder weg: zurück an den Platz.
		machine.transition_to(&"Return")
		return
	var watched: Node2D = enemy.target
	if enemy.can_track(watched):
		_lost_time = 0.0
		enemy.last_known_position = watched.global_position
		var ready_attack := enemy.choose_attack(watched)
		if ready_attack != null:
			machine.transition_to(&"Attack", {"attack": ready_attack})
			return
		var main := enemy.main_attack()
		if main != null and main.is_ready():
			# Bereit, aber noch zu weit weg: hinfliegen.
			_set_mode(Mode.APPROACH)
			enemy.move_to(watched.global_position, enemy.stats.chase_speed)
			return
	else:
		_lost_time += delta
		if _lost_time >= enemy.stats.lose_time:
			machine.transition_to(&"Return")
			return
	if enemy.move_to(enemy.home, enemy.stats.chase_speed):
		enemy.stop()
		enemy.face_point(enemy.last_known_position)
		_set_mode(Mode.WAIT)
	else:
		_set_mode(Mode.FLY_BACK)


## Anzeigename: anfliegen, zurückfliegen oder lauern.
func get_display_name() -> String:
	return MODE_NAMES[_mode]


func _set_mode(mode: Mode) -> void:
	if mode == _mode:
		return
	_mode = mode
	enemy.report_state()
