class_name Stamina
extends Node
## Stamina - Ausdauer als Baustein.
##
## Benutzung: die Szene stamina.tscn als Kind an eine Figur hängen und im
## Inspektor eine Werte-Datei (StaminaStats) wählen. Die Figur ruft spend()
## auf; der Vorrat füllt sich nach einer kurzen Pause von selbst.
## Ist der Vorrat einmal leer, gilt die Figur als erschöpft, bis er wieder
## über recover_threshold liegt.
## Ausrüstung kann den Vorrat vergrößern (Z2): set_bonus_maximum(), etwa der Bernstein.
##
## Abschalten: Knoten löschen - die Spielfigur sprintet dann unbegrenzt.

## Der Vorrat hat sich geändert.
signal changed(current: float, maximum: float)
## Der Vorrat ist aufgebraucht.
signal exhausted
## Nach einer Erschöpfung ist wieder genug da.
signal recovered

## Werte-Datei mit Vorrat, Erholung und Pause.
@export var stats: StaminaStats

## Aktueller Vorrat.
var current := 0.0
## Erschöpft: Erst ab recover_threshold lässt sich wieder etwas verbrauchen.
var is_exhausted := false

var _regen_wait := 0.0
var _bonus_maximum := 0.0


func _ready() -> void:
	if stats == null:
		push_warning("Stamina: keine Werte-Datei gesetzt, nutze Standardwerte.")
		stats = StaminaStats.new()
	current = get_maximum()
	changed.emit(current, get_maximum())


func _physics_process(delta: float) -> void:
	if _regen_wait > 0.0:
		_regen_wait -= delta
		return
	if current < get_maximum():
		_set_current(current + stats.regen_per_second * delta)


## Größter Vorrat: laut Werte-Datei, dazu, was Ausrüstung gibt (Z2).
func get_maximum() -> float:
	return stats.max_stamina + _bonus_maximum


## Mehr Ausdauer durch Ausrüstung, etwa einen Anhänger (Z2). Der aktuelle Vorrat bleibt,
## wie er ist, höchstens aber der neue Höchstwert - er füllt sich ja von selbst.
func set_bonus_maximum(value: float) -> void:
	_bonus_maximum = maxf(value, 0.0)
	if stats == null:
		return
	_set_current(minf(current, get_maximum()))
	changed.emit(current, get_maximum())


## Füllt den Vorrat auf einmal ganz auf (27.12.2026); auch eine Erschöpfung ist damit vorbei.
func refill() -> void:
	_regen_wait = 0.0
	_set_current(get_maximum())


## Lässt sich gerade etwas verbrauchen?
func can_spend() -> bool:
	return not is_exhausted and current > 0.0


## Verbraucht Ausdauer und liefert, ob das möglich war.
func spend(amount: float) -> bool:
	if not can_spend():
		return false
	_regen_wait = stats.regen_delay
	_set_current(current - amount)
	return true


func _set_current(value: float) -> void:
	var new_value := clampf(value, 0.0, get_maximum())
	if is_equal_approx(new_value, current):
		return
	current = new_value
	changed.emit(current, get_maximum())
	if current <= 0.0 and not is_exhausted:
		is_exhausted = true
		exhausted.emit()
	elif is_exhausted and current >= stats.recover_threshold:
		is_exhausted = false
		recovered.emit()
