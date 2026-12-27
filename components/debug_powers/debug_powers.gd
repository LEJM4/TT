class_name DebugPowers
extends Node
## DebugPowers - Freiflug und Unverwundbarkeit zum Testen, nur im Debug-Build (G2).
##
## Benutzung: die Szene debug_powers.tscn als Kind "DebugPowers" an eine Spielfigur
## hängen. Die Tasten liegen bei DebugKeys: Einfg schaltet den Freiflug um, Entf
## die Unverwundbarkeit - für die Figur mit derselben player_id. DebugKeys meldet
## das über EventBus.debug_power_requested; angewandt wird es hier:
##   Freiflug      Die Figur geht durch Wände, Blöcke, NPCs und Gegner: Ihre
##                 collision_mask ist solange 0. Treffer, Bedienen mit E,
##                 Aufsammeln, Druckplatten und Räume wirken wie sonst.
##   Unverwundbar  Sie nimmt keinen Schaden. Entschieden wird weiter in Health:
##                 Der Baustein hält dort jeden Physik-Schritt die
##                 Unverwundbarkeit aufrecht (make_invulnerable), wie ein Dash.
## Beides bleibt an, bis die Taste noch einmal gedrückt wird - auch über
## Neuladen, Tod und Reisen hinweg, bis das Spiel endet. Gespeichert wird es nicht.
## Jedes Umschalten zeigt oben in der Mitte kurz einen Hinweis, etwa
## "Test-Taste" und "Freiflug an" (notice_requested). Dazu die Debug-Zeile
## "S1 Test": "Freiflug", "unverwundbar" oder beides; ist nichts an, verschwindet sie.
## Im fertigen Spiel (kein Debug-Build) tut der Baustein nichts.
##
## Abschalten: Knoten löschen - Einfg und Entf bewirken nichts, alles andere läuft.

## Name des Freiflugs in debug_power_requested.
const FREE_FLIGHT := &"free_flight"
## Name der Unverwundbarkeit in debug_power_requested.
const INVULNERABLE := &"invulnerable"
## Name des Lebens an der Figur.
const HEALTH_NAME := "Health"
## Überschrift des Hinweises oben in der Mitte.
const NOTICE_KIND := "Test-Taste"
## Namen im Hinweis.
const TITLES := {FREE_FLIGHT: "Freiflug", INVULNERABLE: "Unverwundbar"}

## So lange hält jeder Physik-Schritt die Unverwundbarkeit, in Sekunden.
@export var invulnerable_hold := 0.25

# Was an ist, je Spielfigur: player_id -> {FREE_FLIGHT: bool, INVULNERABLE: bool}.
# Statisch, damit es einen Szenenwechsel übersteht; gilt bis zum Ende des Spiels.
static var _active := {}

var _flying := false
var _saved_mask := 0

@onready var _body := get_parent() as CollisionObject2D
@onready var _health := get_parent().get_node_or_null(HEALTH_NAME) as Health


func _ready() -> void:
	if not OS.is_debug_build():
		set_physics_process(false)
		return
	EventBus.debug_power_requested.connect(_on_power_requested)
	_apply()
	# Erst melden, wenn die Debug-Anzeige bereit ist und zuhört.
	_report.call_deferred()


func _exit_tree() -> void:
	# Fällt der Baustein zur Laufzeit weg, stößt die Figur wieder an Wände.
	if _flying and is_instance_valid(_body):
		_body.collision_mask = _saved_mask
		_flying = false


func _physics_process(_delta: float) -> void:
	if _health != null and is_on(INVULNERABLE):
		_health.make_invulnerable(invulnerable_hold)


## Ist der Freiflug (FREE_FLIGHT) oder die Unverwundbarkeit (INVULNERABLE) für diese Figur an?
func is_on(power: StringName) -> bool:
	var flags: Dictionary = _active.get(_player_id(), {})
	return flags.get(power, false) == true


func _on_power_requested(player_id: int, power: StringName) -> void:
	if player_id != _player_id():
		return
	if power != FREE_FLIGHT and power != INVULNERABLE:
		push_warning("DebugPowers: \"%s\" gibt es nicht - nur %s und %s." % [power, FREE_FLIGHT, INVULNERABLE])
		return
	set_on(power, not is_on(power))
	EventBus.notice_requested.emit(NOTICE_KIND, "%s %s" % [TITLES[power], "an" if is_on(power) else "aus"])


## Schaltet etwas ohne Hinweis ein oder aus - für den Nachbarn AdminMode (27.12.2026).
func set_on(power: StringName, now_on: bool) -> void:
	var player_id := _player_id()
	var flags: Dictionary = _active.get(player_id, {})
	flags[power] = now_on
	_active[player_id] = flags
	_apply()
	_report()


func _apply() -> void:
	if _body == null:
		return
	var fly := is_on(FREE_FLIGHT)
	if fly == _flying:
		return
	_flying = fly
	if fly:
		_saved_mask = _body.collision_mask
		_body.collision_mask = 0
	else:
		_body.collision_mask = _saved_mask


func _player_id() -> int:
	var id: Variant = get_parent().get("player_id")
	if id is int:
		return id
	return 1


func _report() -> void:
	var parts := PackedStringArray()
	if is_on(FREE_FLIGHT):
		parts.append("Freiflug")
	if is_on(INVULNERABLE):
		parts.append("unverwundbar")
	EventBus.debug_value_changed.emit("S%d Test" % _player_id(), ", ".join(parts))
