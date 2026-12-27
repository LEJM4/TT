class_name Hitbox
extends Area2D
## Hitbox - teilt Schaden an jede Hurtbox aus, die sie berührt.
##
## Benutzung: die Szene hitbox.tscn einhängen, darunter eine CollisionShape2D
## legen und im Inspektor als Maske die Ebene der Ziele wählen:
## "enemy_hurtbox" trifft Gegner, "player_hurtbox" trifft Spieler.
## Scharf ist sie nur zwischen activate() und deactivate() - oder dauerhaft
## mit active_on_start, etwa für ein Schadensfeld.
## Jeder Treffer hat eine Art - Klinge, Geschoss oder Explosion (M9). Nimmt eine
## Hurtbox diese Art nicht an, prallt er ab: kein Schaden, dafür hit_blocked -
## je Ziel einmal je Aktivierung, wie ein Treffer.
## Rückstoß (Nachbesserung C1, 12.12.2026): Mit knockback über 0 schiebt ein Treffer,
## der Schaden macht, das Ziel so weit weg - vom Treffer weg oder in push_direction,
## wenn der Angreifer sie setzt, etwa der Ansturm in seine Laufrichtung. Ob sich das
## Ziel schieben lässt, entscheidet es selbst (Baustein Knockback neben seiner Hurtbox).
##
## Abschalten: Knoten löschen - es wird kein Schaden mehr ausgeteilt.

## Arten von Treffern (M9). Die Reihenfolge passt zu Hurtbox.accepted_kinds.
enum Kind { BLADE, PROJECTILE, EXPLOSION }

## Ein Treffer hat Schaden gemacht.
signal hit_landed(hurtbox: Hurtbox)
## Ein Treffer ist abgeprallt: Die Hurtbox nimmt seine Art nicht an (M9).
signal hit_blocked(hurtbox: Hurtbox)

## Schaden pro Treffer.
@export var damage := 10.0
## Art der Treffer: Klinge, Geschoss oder Explosion (M9).
@export var kind := Kind.BLADE
## Sekunden zwischen zwei Treffern auf dasselbe Ziel. 0: jedes Ziel nur einmal je Aktivierung.
@export var hit_interval := 0.0
## Von Anfang an scharf?
@export var active_on_start := false
## Rückstoß: so weit schiebt ein Treffer das Ziel weg, in Pixeln. 0: kein Rückstoß.
@export var knockback := 0.0
## So lange dauert der Rückstoß, in Sekunden.
@export var knockback_time := 0.2

## Richtung des Rückstoßes, gesetzt vom Angreifer - etwa die Laufrichtung des
## Ansturms. Vector2.ZERO: vom Treffer weg zum Ziel.
var push_direction := Vector2.ZERO

## Ist die Hitbox gerade scharf?
var is_active := false

# Zeitpunkt des letzten Treffers je Ziel; Schlüssel ist die Kennung der Hurtbox.
var _last_hit := {}
var _clock := 0.0
var _frames_to_skip := 0


func _ready() -> void:
	if active_on_start:
		activate()


## Macht die Hitbox scharf. Jedes Ziel kann wieder getroffen werden.
func activate() -> void:
	is_active = true
	_last_hit.clear()
	# Die Physik kennt eine neue Lage erst nach ihrem nächsten Schritt.
	_frames_to_skip = 1


## Entschärft die Hitbox.
func deactivate() -> void:
	is_active = false


## Vergisst, wen sie getroffen hat - bis auf except (L2b). So trifft ein Geschoss, das von
## einem Schild abgeprallt ist, alle noch einmal, nur nicht gleich wieder denselben Schild.
func renew(except: Hurtbox) -> void:
	_last_hit.clear()
	if except != null:
		_last_hit[except.get_instance_id()] = _clock


func _physics_process(delta: float) -> void:
	if not is_active:
		return
	_clock += delta
	if _frames_to_skip > 0:
		_frames_to_skip -= 1
		return
	for area in get_overlapping_areas():
		var hurtbox := area as Hurtbox
		if hurtbox == null:
			continue
		var target_id := hurtbox.get_instance_id()
		if _last_hit.has(target_id):
			if hit_interval <= 0.0:
				continue
			var since: float = _clock - _last_hit[target_id]
			if since < hit_interval:
				continue
		var direction := (hurtbox.global_position - global_position).normalized()
		if not hurtbox.accepts(kind):
			# Abgeprallt: wie ein Treffer vermerken, sonst meldet es sich jedes Bild neu.
			_last_hit[target_id] = _clock
			hurtbox.block_hit(direction)
			hit_blocked.emit(hurtbox)
			if not is_active:
				return
			continue
		if hurtbox.receive_hit(damage, direction, _push_for(direction), knockback_time):
			_last_hit[target_id] = _clock
			hit_landed.emit(hurtbox)
			# Ein Zuhörer kann die Hitbox entschärft haben, etwa ein Geschoss nach seinem Treffer.
			if not is_active:
				return


# Rückstoß für diesen Treffer: Strecke und Richtung; ohne knockback keiner.
func _push_for(direction: Vector2) -> Vector2:
	if knockback <= 0.0:
		return Vector2.ZERO
	var push := push_direction if push_direction != Vector2.ZERO else direction
	return push.normalized() * knockback
