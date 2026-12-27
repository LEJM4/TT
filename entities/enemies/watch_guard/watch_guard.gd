class_name WatchGuard
extends Enemy
## WatchGuard - eine Wache auf ihrer Runde (L3b): in der Burg des Königs.
##
## Ein Gegner wie jeder andere - er geht, sieht, hört und verfolgt -, nur verletzt er
## niemanden: Holt er eine Figur ein, packt er sie (Attacks/Catch, Baustein Catcher) und
## setzt sie bei release_spot ab. Man kann ihn nicht besiegen, die Rüstung hält alles ab;
## ein Treffer sagt ihm nur, aus welcher Richtung er kam - er dreht sich um und sucht.
## Ihm entgeht, wer schleicht, sich versteckt, unsichtbar ist oder eine Verkleidung trägt,
## auf die er hereinfällt (Perception.fooled_by). Sprinten ist schneller als er.
## Wachen halten einander nicht auf (collision_mask ohne "enemy"): Sonst bleiben zwei, deren
## Runden sich in einem engen Gang treffen, dort für immer stehen.
##
## Benutzung: watch_guard.tscn ins Level ziehen, route wählen - ein Knoten mit Marker2D als
## Kindern -, dazu release_spot und am besten ein Revier (territory).
##
## Abschalten: Knoten löschen - die Burg ist unbewacht.

## Knoten mit den Wegpunkten (Marker2D) als Kindern. Leer: Er steht und wacht.
@export var route: Node2D
## Nach dem letzten Wegpunkt beim ersten weiter? Aus: hin und zurück.
@export var loop_route := true
## Dort setzt er ab, wen er gepackt hat.
@export var release_spot: Node2D


func _ready() -> void:
	super()
	var catcher := get_node_or_null("Catcher") as Catcher
	if catcher != null and release_spot != null:
		catcher.release_spot = release_spot


## Merkt er die Figur? Die Rüstung hält in jedem Fall alles ab.
func set_aware(value: bool) -> void:
	super(value)
	if health != null:
		health.damage_factor = 0.0
