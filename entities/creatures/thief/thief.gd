class_name Thief
extends Node2D
## Thief - ein fliegender Dieb (L3a): der Babydrache, der im Dorf Münzen stibitzt.
##
## Er streift über sein Revier (territory); hat dort jemand etwas aus seiner Wunschliste
## dabei, zieht es ihn in dessen Nähe. Bemerkt er eine Spielfigur, die etwas aus
## seiner Wunschliste dabeihat, zögert er kurz - über ihm erscheint "!" -, fliegt sie an und
## schnappt sich ein paar Stück. Damit fliegt er zu seinem Nest (nest, ein Hoard) und legt
## sie hinein; dort kann man sie sich wieder holen.
## Man kann ihm ausweichen - Sprinten ist schneller -, und man kann ihn hauen: Dann lässt
## er alles fallen, was er trägt, trudelt, flieht ins Nest und schmollt dort eine Weile.
## Verletzen kann man ihn nicht, und er tut niemandem weh.
## In Ruhe lässt er Figuren im Gespräch oder Menü, versteckte, unsichtbare und tote.
## Nachts schläft er im Nest, wenn er ein Kind "DayGate" hat (DayPhaseGate, nur Bescheid
## sagen).
## Benutzung: baby_dragon.tscn ins Level setzen, Revier und Nest wählen. Ein anderer Dieb
## bekommt eine eigene Szene mit eigenem Skin und eigener Werte-Datei.
## Was gestohlen wird, entscheidet nur er - auch später im Mehrspieler.
## Werte: data/creatures/baby_dragon.tres.
##
## Abschalten: Knoten löschen - das Dorf hat Ruhe.

## Er hat zugegriffen.
signal stole(item: ItemData, amount: int, victim: Node2D)
## Er wurde getroffen und hat fallen lassen, was er trug (0: nichts).
signal dropped(amount: int)
## Er hat eine Figur bemerkt und fliegt gleich los.
signal noticed
## Er ist mit der Beute entkommen, sie ist weg (ThiefSettings.vanish_with_loot, L3c).
signal escaped(item: ItemData, amount: int)

enum Mode { ROAM, WINDUP, SWOOP, CARRY, DAZED, FLEE, REST }
## Anzeigenamen der Zustände, in der Reihenfolge von Mode.
const MODE_NAMES: Array[String] = ["streift umher", "hat etwas entdeckt", "fliegt an", "bringt Beute heim", "trudelt", "flieht", "ruht im Nest"]
## Ab so wenigen Pixeln ist ein Punkt erreicht.
const ARRIVE_DISTANCE := 2.0
## Der Schatten am Boden: halbe Breite, Verhältnis Höhe zu Breite, Farbe.
const SHADOW_RADIUS := 6.0
const SHADOW_FLATNESS := 0.45
const SHADOW_COLOR := Color(0.0, 0.0, 0.0, 0.3)

## Werte-Datei.
@export var settings: ThiefSettings
## Hier streift er umher; nur hier bemerkt er jemanden.
@export var territory: Territory
## Sein Nest. Leer: Er ruht, wo er begonnen hat, und legt die Beute auf den Boden - oder
## verschwindet mit ihr (ThiefSettings.vanish_with_loot).
@export var nest: Hoard

## Blickrichtung - so zeigt sein CharacterView, wohin er fliegt.
var facing := Vector2.DOWN
var mode := Mode.REST
## Was er gerade trägt.
var carried_item: ItemData
var carried_amount := 0

var _home := Vector2.ZERO
var _point := Vector2.ZERO
var _timer := 0.0
var _pause := 0.0
var _clock := 0.0
var _height := 0.0
var _victim: Node2D
# Offene Menüs und Gespräche je Spieler.
var _menus := {}

@onready var _view := get_node_or_null("CharacterView") as Node2D
@onready var _wings := get_node_or_null("Wings") as Node2D
@onready var _loot := get_node_or_null("Loot") as Sprite2D
@onready var _hurtbox := get_node_or_null("Hurtbox") as Hurtbox
@onready var _health := get_node_or_null("Health") as Health
@onready var _gate := get_node_or_null("DayGate") as DayPhaseGate
@onready var _view_rest := _view.position if _view != null else Vector2.ZERO
@onready var _hurtbox_rest := _hurtbox.position if _hurtbox != null else Vector2.ZERO


func _ready() -> void:
	if settings == null:
		push_warning("Thief %s: keine Werte-Datei gesetzt, nutze Standardwerte." % name)
		settings = ThiefSettings.new()
	_home = global_position
	if _hurtbox != null:
		_hurtbox.hit_received.connect(_on_hit)
	if _loot != null:
		_loot.visible = false
	EventBus.menu_changed.connect(_on_menu_changed)
	_timer = settings.hover_max
	_report.call_deferred()


func _physics_process(delta: float) -> void:
	_clock += delta
	_pause = maxf(_pause - delta, 0.0)
	match mode:
		Mode.ROAM:
			_roam(delta)
		Mode.WINDUP:
			_timer -= delta
			if not _is_prey(_victim):
				_set_mode(Mode.ROAM)
			else:
				_face(_victim.global_position)
				if _timer <= 0.0:
					_timer = settings.chase_time
					_set_mode(Mode.SWOOP)
		Mode.SWOOP:
			_swoop(delta)
		Mode.CARRY:
			if _fly(_nest_position(), settings.carry_speed, delta):
				_deliver()
		Mode.DAZED:
			_timer -= delta
			if _timer <= 0.0:
				_set_mode(Mode.FLEE)
		Mode.FLEE:
			if _fly(_nest_position(), settings.flee_speed, delta):
				_timer = settings.sulk_time
				_set_mode(Mode.REST)
		Mode.REST:
			_timer -= delta
			if _timer <= 0.0 and not _is_bedtime():
				_begin_roam()
	_place_picture(delta)


## Trägt er gerade etwas?
func is_carrying() -> bool:
	return carried_item != null and carried_amount > 0


# --- Zustände -------------------------------------------------------------------------------
func _begin_roam() -> void:
	_point = global_position
	_timer = 0.0
	_set_mode(Mode.ROAM)


func _roam(delta: float) -> void:
	if _is_bedtime():
		_set_mode(Mode.FLEE)
		return
	if _pause <= 0.0:
		var found := _find_prey(ViewSettings.tiles(settings.notice_tiles))
		if found != null:
			_victim = found
			_timer = settings.windup_time
			_face(found.global_position)
			_set_mode(Mode.WINDUP)
			noticed.emit()
			return
	if _timer > 0.0:
		_timer -= delta
		return
	if _fly(_point, settings.roam_speed, delta):
		_timer = randf_range(settings.hover_min, maxf(settings.hover_min, settings.hover_max))
		_point = _next_point()


# Klimpert es irgendwo im Revier, zieht es ihn dorthin (lure_chance), sonst fliegt er irgendwohin.
func _next_point() -> Vector2:
	var rich := _find_prey(INF)
	if rich != null and randf() < settings.lure_chance:
		var reach := ViewSettings.tiles(settings.notice_tiles) * 0.7
		var beside := rich.global_position + Vector2.from_angle(randf() * TAU) * reach
		if territory == null or territory.contains(beside):
			return beside
		return rich.global_position
	return territory.random_point() if territory != null else _home


func _swoop(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0 or not _is_prey(_victim):
		_pause = settings.miss_pause
		_begin_roam()
		return
	_fly(_victim.global_position, settings.swoop_speed, delta)
	if global_position.distance_to(_victim.global_position) <= settings.grab_distance:
		_steal(_victim)


# Nimmt der Figur etwas ab - die eine Stelle, an der das geschieht.
func _steal(victim: Node2D) -> void:
	var inventory := victim.get_node_or_null("Inventory") as Inventory
	var item := _wish(victim)
	if inventory == null or item == null:
		_pause = settings.miss_pause
		_begin_roam()
		return
	var amount := mini(inventory.count(item), settings.steal_amount)
	if not inventory.remove(item, amount):
		return
	carried_item = item
	carried_amount = amount
	_show_loot()
	_set_mode(Mode.CARRY)
	stole.emit(item, amount, victim)


func _deliver() -> void:
	if is_carrying():
		if nest != null:
			nest.store(carried_item, carried_amount)
		elif settings.vanish_with_loot:
			escaped.emit(carried_item, carried_amount)
		else:
			EventBus.loot_requested.emit(carried_item, carried_amount, global_position)
	_empty_claws()
	_timer = settings.rest_time
	_set_mode(Mode.REST)


func _on_hit(_damage: float, direction: Vector2) -> void:
	if _health != null:
		# Ein Schreck, keine Wunde: Er ist gleich wieder heil.
		_health.reset.call_deferred()
	if mode == Mode.DAZED or mode == Mode.FLEE:
		return
	var amount := carried_amount if is_carrying() else 0
	if amount > 0:
		# Vor die Füße dessen, der am nächsten steht - so fällt nichts ins Wasser.
		var finder := _nearest_player()
		EventBus.loot_requested.emit(carried_item, amount, finder.global_position if finder != null else global_position)
	_empty_claws()
	_victim = null
	if direction != Vector2.ZERO:
		facing = -direction.normalized()
	_timer = settings.daze_time
	_set_mode(Mode.DAZED)
	dropped.emit(amount)


# --- Wen er bestiehlt -------------------------------------------------------------------------
# Die nächste Figur im Revier, die etwas für ihn hat, höchstens so weit weg.
func _find_prey(reach: float) -> Node2D:
	var best: Node2D = null
	var best_distance := reach
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if not _is_prey(player):
			continue
		if territory != null and not territory.contains(player.global_position):
			continue
		var distance := global_position.distance_to(player.global_position)
		if distance <= best_distance:
			best = player
			best_distance = distance
	return best


func _is_prey(player: Node2D) -> bool:
	if not is_instance_valid(player) or not player.is_inside_tree() or player.get("is_dead") == true:
		return false
	if Perception.is_out_of_sight(player) or int(_menus.get(player.get("player_id"), 0)) > 0:
		return false
	return _wish(player) != null


# Das Liebste, das diese Figur dabeihat; null: nichts.
func _wish(player: Node2D) -> ItemData:
	var inventory := player.get_node_or_null("Inventory") as Inventory
	if inventory == null:
		return null
	for item in settings.wanted:
		if item != null and inventory.count(item) >= settings.min_amount:
			return item
	return null


func _nearest_player() -> Node2D:
	var best: Node2D = null
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player == null:
			continue
		if best == null or global_position.distance_squared_to(player.global_position) < global_position.distance_squared_to(best.global_position):
			best = player
	return best


func _on_menu_changed(player_id: int, is_open: bool) -> void:
	_menus[player_id] = maxi(int(_menus.get(player_id, 0)) + (1 if is_open else -1), 0)


# --- Fliegen und Bild ---------------------------------------------------------------------------
# Fliegt geradewegs zum Punkt; liefert true, sobald er dort ist.
func _fly(point: Vector2, speed: float, delta: float) -> bool:
	_face(point)
	global_position = global_position.move_toward(point, speed * delta)
	return global_position.distance_to(point) <= ARRIVE_DISTANCE


func _face(point: Vector2) -> void:
	var way := point - global_position
	if way.length() > 0.5:
		facing = way.normalized()


func _nest_position() -> Vector2:
	return nest.global_position if nest != null else _home


func _is_bedtime() -> bool:
	return _gate != null and not _gate.is_active()


# Der Drache schwebt, sein Schatten bleibt am Boden; im Nest sitzt er.
func _place_picture(delta: float) -> void:
	var goal := 0.0 if mode == Mode.REST else settings.hover_height
	if mode == Mode.DAZED:
		goal = settings.hover_height * 0.35
	elif mode == Mode.SWOOP:
		goal = settings.hover_height * 0.6
	_height = move_toward(_height, goal, settings.hover_height * 3.0 * delta)
	var bob := 0.0
	if mode != Mode.REST:
		bob = sin(_clock * TAU * settings.bob_rate) * settings.bob_height
	var lift := Vector2(0.0, -_height + bob)
	var shake := Vector2.ZERO
	if mode == Mode.WINDUP or mode == Mode.DAZED:
		shake.x = sin(_clock * 45.0) * 0.8
	if _view != null:
		_view.position = _view_rest + lift + shake
	if _wings != null:
		_wings.position = _view_rest + lift + shake
		_wings.visible = _height > 1.0
	if _hurtbox != null:
		_hurtbox.position = _hurtbox_rest + lift * 0.5
	if _loot != null:
		_loot.position = _view_rest + lift + Vector2(0.0, 9.0)
	queue_redraw()


func _show_loot() -> void:
	if _loot == null or carried_item == null:
		return
	var fine := carried_item.world_image != null
	_loot.texture = carried_item.world_image if fine else carried_item.icon
	_loot.scale = Vector2.ONE / (float(maxi(carried_item.world_pixel_density, 1)) if fine else 1.0)
	_loot.visible = true


func _empty_claws() -> void:
	carried_item = null
	carried_amount = 0
	if _loot != null:
		_loot.visible = false


func _draw() -> void:
	# Je höher er fliegt, desto kleiner der Schatten.
	var share := 1.0 - 0.35 * clampf(_height / maxf(settings.hover_height, 0.1), 0.0, 1.0)
	draw_set_transform(Vector2(0.0, 6.0), 0.0, Vector2(1.0, SHADOW_FLATNESS))
	draw_circle(Vector2.ZERO, SHADOW_RADIUS * share, SHADOW_COLOR)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _set_mode(new_mode: Mode) -> void:
	mode = new_mode
	_report()


func _report() -> void:
	EventBus.debug_value_changed.emit(String(name), MODE_NAMES[mode])
