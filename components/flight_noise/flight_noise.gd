class_name FlightNoise
extends Node
## FlightNoise - ein Geschoss ist zu hören (L2a): Es surrt vorbei, und es schlägt auf.
##
## Hängt als Kind "FlightNoise" am Geschoss. Unterwegs meldet er alle step Pixel ein leises
## Geräusch (flight_tiles), am Ende des Flugs und an jeder Bronze, von der es abprallt (L2b),
## ein lautes (impact_tiles), bei einer Explosion ein sehr lautes (blast_tiles) - alles über
## EventBus.noise_made. Wer zuhört, entscheidet selbst, was er tut: Ein Schaf rennt davon.
## So lenkt man ab, ohne jemanden zu treffen: daneben werfen.
##
## Abschalten: Knoten löschen - Geschosse sind lautlos wie vor L2a.

## Alle so viele Pixel des Flugs ein Geräusch.
@export_range(4.0, 64.0, 1.0) var step := 12.0
## So weit ist das Surren im Flug zu hören, in Kacheln. 0: gar nicht.
@export_range(0.0, 20.0, 0.25) var flight_tiles := 1.75
## So weit ist der Aufschlag zu hören, in Kacheln.
@export_range(0.0, 20.0, 0.25) var impact_tiles := 4.0
## So weit ist eine Explosion zu hören, in Kacheln.
@export_range(0.0, 40.0, 0.5) var blast_tiles := 9.0

var _projectile: Projectile
var _last := Vector2.INF


func _ready() -> void:
	_projectile = get_parent() as Projectile
	if _projectile == null:
		push_warning("FlightNoise %s: hängt nicht an einem Geschoss." % name)
		set_physics_process(false)
		return
	_projectile.launched.connect(_on_launched)
	_projectile.landed.connect(func(at: Vector2, _direction: Vector2) -> void: _make(at, impact_tiles))
	_projectile.detonated.connect(func(at: Vector2) -> void: _make(at, blast_tiles))
	_projectile.bounced.connect(func(at: Vector2, _direction: Vector2) -> void: _make(at, impact_tiles))


func _physics_process(_delta: float) -> void:
	if _last == Vector2.INF or flight_tiles <= 0.0:
		return
	var here := _projectile.global_position
	if here.distance_to(_last) < step:
		return
	_last = here
	_make(here, flight_tiles)


func _on_launched(_shot: RangedStats) -> void:
	_last = _projectile.global_position


func _make(at: Vector2, reach_tiles: float) -> void:
	if reach_tiles > 0.0:
		EventBus.noise_made.emit(at, ViewSettings.tiles(reach_tiles), _projectile)
