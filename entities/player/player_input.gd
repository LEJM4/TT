extends IntentSource
## PlayerInput - übersetzt Tastatur und Maus in Absichten (lokaler Spieler).
##
## Liest die Aktionen aus InputSetup und füllt die Felder von IntentSource.
## Die Zielrichtung zeigt von der Figur zum Mauszeiger.
## Dash, Fähigkeiten, E und Q zählen je Tastendruck genau einmal; Halten löst nichts weiter aus.
## Jede Raste des Mausrads wechselt das Geschoss um eins (M11a).
## Der Knoten läuft vor der Figur (process_physics_priority = -1 in player.tscn),
## damit sie im selben Bild die frischen Absichten liest.
## Ist ein Menü der Figur offen, etwa das Inventar (EventBus.menu_changed), meldet
## er keine Absichten: Die Figur bleibt stehen, die Welt läuft weiter (M11).
## Er zählt die offenen Menüs, etwa Inventar und Gespräch (M15): Erst wenn alle zu
## sind, geht es weiter. Hält der Spieler dann noch eine Maustaste - etwa vom
## Klick, der ein Gespräch beendet -, greift die Figur erst nach dem Loslassen an.
## Liegt die Maus auf einem Bedienelement, das Klicks annimmt - etwa der
## Überschrift der Missionsliste (M17) -, greift sie nicht an und schießt nicht,
## bis die Taste wieder los ist.
## Blick (Wunsch des Nutzers vom 05.12.2026): Bewegt sich die Maus spürbar, führt
## die Zielrichtung den Blick (aim_active) - noch eine Weile danach, ebenso beim
## Hieb und beim Wurf. Sonst blickt die Figur in Laufrichtung. Wie lange und ab
## welcher Bewegung, steht in der Werte-Datei look (data/player/look.tres).

## Näher als so viele Pixel an der Figur ändert die Maus die Zielrichtung nicht.
const AIM_DEAD_ZONE := 1.0
## Aktionen der Fähigkeiten in der Reihenfolge ihrer Plätze.
const ABILITY_ACTIONS: Array[String] = ["ability_1", "ability_2", "ability_3"]

## Werte-Datei: wie lange die Maus den Blick führt und welche Bewegung zählt.
@export var look: LookStats

var _aim_hold_left := 0.0
var _mouse_motion := 0.0
var _dash_pressed := false
var _ability_pressed := -1
var _ammo_cycle := 0
var _interact_pressed := false
var _disguise_pressed := false
var _potion_pressed := false
var _blocked := false
var _open_menus := 0
var _wait_for_release := false


func _ready() -> void:
	if look == null:
		push_warning("PlayerInput: keine Werte-Datei für den Blick gesetzt, nutze Standardwerte.")
		look = LookStats.new()
	EventBus.menu_changed.connect(_on_menu_changed)


func _input(event: InputEvent) -> void:
	# Mausbewegungen zählen hier, auch über durchlässigen Teilen des HUD.
	if _blocked:
		return
	var motion := event as InputEventMouseMotion
	if motion == null:
		return
	_mouse_motion += motion.screen_relative.length()
	if _mouse_motion >= look.mouse_min_motion:
		_mouse_motion = 0.0
		_aim_hold_left = maxf(look.mouse_hold_time, 0.001)


func _unhandled_input(event: InputEvent) -> void:
	if _blocked:
		return
	if event.is_action_pressed("dash"):
		_dash_pressed = true
	for index in ABILITY_ACTIONS.size():
		if event.is_action_pressed(ABILITY_ACTIONS[index]):
			_ability_pressed = index
	if event.is_action_pressed("ammo_next"):
		_ammo_cycle += 1
	elif event.is_action_pressed("ammo_previous"):
		_ammo_cycle -= 1
	if event.is_action_pressed("interact"):
		_interact_pressed = true
	if event.is_action_pressed("disguise"):
		_disguise_pressed = true
	if event.is_action_pressed("use_potion"):
		_potion_pressed = true


func _physics_process(delta: float) -> void:
	if _blocked:
		_clear()
		return
	move_direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	wants_sprint = Input.is_action_pressed("sprint")
	wants_sneak = Input.is_action_pressed("sneak")
	wants_attack = Input.is_action_pressed("attack_primary")
	wants_shoot = Input.is_action_pressed("attack_secondary")
	if (wants_attack or wants_shoot) and _pointer_on_control():
		# Der Klick gehört dem Bedienelement (M17).
		_wait_for_release = true
	if _wait_for_release:
		if wants_attack or wants_shoot:
			wants_attack = false
			wants_shoot = false
		else:
			_wait_for_release = false
	_update_aim_active(delta)
	wants_dash = _dash_pressed
	_dash_pressed = false
	wants_ability = _ability_pressed
	_ability_pressed = -1
	wants_ammo_cycle = _ammo_cycle
	_ammo_cycle = 0
	wants_interact = _interact_pressed
	_interact_pressed = false
	wants_disguise = _disguise_pressed
	_disguise_pressed = false
	wants_potion = _potion_pressed
	_potion_pressed = false
	var body := get_parent() as Node2D
	if body == null:
		return
	var to_mouse := body.get_global_mouse_position() - body.global_position
	if to_mouse.length() > AIM_DEAD_ZONE:
		aim_direction = to_mouse.normalized()


# Führt die Zielrichtung den Blick? Kurz nach einer Mausbewegung und bei Hieb oder Wurf.
func _update_aim_active(delta: float) -> void:
	if wants_attack or wants_shoot:
		_aim_hold_left = maxf(look.mouse_hold_time, 0.001)
	aim_active = _aim_hold_left > 0.0
	_aim_hold_left = maxf(_aim_hold_left - delta, 0.0)
	# Langsames Schieben verfällt nach und nach, Zittern sammelt sich so nicht an.
	var leak := look.mouse_min_motion / maxf(look.mouse_motion_window, 0.01)
	_mouse_motion = move_toward(_mouse_motion, 0.0, leak * delta)


# Ein Menü der eigenen Figur ist auf- oder zugegangen.
func _on_menu_changed(player_id: int, is_open: bool) -> void:
	var owner_id: Variant = get_parent().get("player_id")
	if owner_id == null or int(owner_id) != player_id:
		return
	if is_open:
		_open_menus += 1
	else:
		_open_menus = maxi(_open_menus - 1, 0)
	var was_blocked := _blocked
	_blocked = _open_menus > 0
	if was_blocked and not _blocked:
		_wait_for_release = true
	_clear()


# Liegt die Maus auf einem Bedienelement, das Klicks annimmt (M17)?
func _pointer_on_control() -> bool:
	var hovered := get_viewport().gui_get_hovered_control()
	return hovered != null and hovered.mouse_filter == Control.MOUSE_FILTER_STOP


# Keine Absichten: stehen, nicht angreifen, nichts drücken. Die Zielrichtung bleibt,
# führt aber den Blick nicht mehr.
func _clear() -> void:
	aim_active = false
	_aim_hold_left = 0.0
	_mouse_motion = 0.0
	move_direction = Vector2.ZERO
	wants_sprint = false
	wants_sneak = false
	wants_attack = false
	wants_shoot = false
	wants_dash = false
	wants_ability = -1
	wants_ammo_cycle = 0
	wants_interact = false
	wants_disguise = false
	wants_potion = false
	_dash_pressed = false
	_ability_pressed = -1
	_ammo_cycle = 0
	_interact_pressed = false
	_disguise_pressed = false
	_potion_pressed = false
