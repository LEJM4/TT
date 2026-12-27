class_name Hurtbox
extends Area2D
## Hurtbox - nimmt Treffer an und reicht den Schaden an Health weiter.
##
## Benutzung: die Szene hurtbox.tscn als Kind an eine Figur hängen, darunter
## eine CollisionShape2D legen und im Inspektor die Ebene wählen:
## "player_hurtbox" für Spieler, "enemy_hurtbox" für Gegner.
## Ob und wie viel Schaden ankommt, entscheidet das Geschwister "Health".
## Welche Arten von Treffern sie annimmt, steht in accepted_kinds (M9); die
## übrigen prallen ab und melden hit_blocked - so nimmt ein Stein nur Explosionen.
## Bringt ein Treffer Rückstoß mit und macht er Schaden, meldet sie knocked_back
## (Nachbesserung C1, 12.12.2026); schieben lässt sich nur eine Figur mit dem
## Baustein Knockback daneben.
##
## Abschalten: Knoten löschen - die Figur ist dann nicht mehr zu treffen.

## Ein Treffer hat Schaden gemacht. direction zeigt vom Angreifer zum Ziel.
signal hit_received(damage: float, direction: Vector2)
## Ein Treffer ist abgeprallt, weil seine Art nicht angenommen wird (M9).
## direction zeigt vom Angreifer zum Ziel.
signal hit_blocked(direction: Vector2)
## Ein Treffer mit Rückstoß hat Schaden gemacht: offset ist Richtung und Strecke in
## Pixeln, duration die Dauer in Sekunden (Nachbesserung C1, 12.12.2026).
signal knocked_back(offset: Vector2, duration: float)

## Arten von Treffern, die Schaden machen; die übrigen prallen ab (M9).
## Die Reihenfolge passt zu Hitbox.Kind.
@export_flags("Blade", "Projectile", "Explosion") var accepted_kinds := 7
## Füllt ein Treffer hier beim Angreifer etwas auf, etwa die Energie beim
## Schwerthieb? Bei Zerstörbarem nicht (M9).
@export var feeds_attacker := true
## Hält ein Geschoss hier an, auch wenn es noch mehr Ziele durchschlagen dürfte (L2a)? So
## bei einer Zielscheibe: Der Wurfstern bleibt stecken, statt hindurchzufliegen.
@export var stops_projectiles := false

var _health: Health


func _ready() -> void:
	_health = get_parent().get_node_or_null("Health") as Health


## Nimmt diese Hurtbox Treffer dieser Art an (Hitbox.Kind)? (M9)
func accepts(kind: int) -> bool:
	return (accepted_kinds & (1 << kind)) != 0


## Meldet einen abgeprallten Treffer; Schaden gibt es keinen (M9).
func block_hit(direction: Vector2 = Vector2.ZERO) -> void:
	hit_blocked.emit(direction)


## Nimmt einen Treffer an und liefert, ob er Schaden gemacht hat.
## direction zeigt vom Angreifer zum Ziel. push ist der Rückstoß - Richtung und
## Strecke in Pixeln, Vector2.ZERO: keiner -, push_time seine Dauer in Sekunden.
func receive_hit(damage: float, direction: Vector2 = Vector2.ZERO, push := Vector2.ZERO, push_time := 0.0) -> bool:
	if _health == null:
		return false
	var dealt := _health.apply_damage(damage)
	if dealt <= 0.0:
		return false
	hit_received.emit(dealt, direction)
	if push != Vector2.ZERO and push_time > 0.0:
		knocked_back.emit(push, push_time)
	return true
