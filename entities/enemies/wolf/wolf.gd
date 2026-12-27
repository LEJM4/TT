class_name Wolf
extends Enemy
## Wolf - ein Tier, zwei Gestalten (T2): am Tag ein friedlicher Wolf, nachts ein Werwolf.
##
## Gesteuert von der Uhr aus T1, über sein Kind "NightGate" - ein DayPhaseGate mit den
## Tageszeiten "dusk" und "night", das ihn nicht ausblendet, sondern nur Bescheid
## sagt: Zu Beginn des Abends verwandelt er sich (Zustand "Transform", etwa 1,5 s,
## am Ende eine Staubwolke), zu Beginn des Morgens wird er wieder zum Wolf - auch
## mitten in der Jagd. Ist es beim Erscheinen schon Abend oder Nacht, ist er gleich
## der Werwolf. Jede Verwandlung füllt sein Leben auf.
##
## Revier: territory (Territory). Ohne Eintrag nimmt er das Revier, in dem er steht.
## Wolf am Tag - Zustand "Calm": streift im Revier, weicht Spielfiguren aus, greift
## nie an, ist nicht zu treffen und nicht zu betäuben.
## Werwolf in der Nacht - ein Nahkämpfer aus dem Baukasten (M13, M14): "Patrol" mit
## dem Skript roam_state.gd - er streift im Revier -, dann Alert, Chase, Attack,
## Search und Return wie jeder Gegner. Er sieht nachts so weit wie am Tag
## (night_sight_factor 1) und jagt nur im Revier: Verlässt die Figur es, sucht er kurz
## an der Grenze und kehrt um. Ohne Revier jagt er gar nicht. Den Bären greift er nicht
## an - er sucht nur Spielfiguren, und sein Biss trifft nur sie.
##
## Besiegt - sein Leben fällt auf 0 - stirbt er nicht: Der Fluch bricht. Er bittet
## GameState, den Merker curse_flag zu setzen (EventBus.flag_requested); ist er
## gesetzt, steht oben in der Mitte "Der Fluch ist gebrochen" (curse_broken), und er
## wird wieder zum Wolf - für immer friedlich, auch nachts und nach dem Laden. Dann ist
## er zutraulich: Er läuft nicht mehr weg, und mit E kann man ihn einladen (Kind
## CompanionOffer, Z). Kommt er mit, ist er der Begleiter "wolf", und dieser hier verschwindet.
## In der Steinzeit hat die Figur nur den Dash: Dort weicht man ihm aus; besiegen
## lässt er sich erst bei einer späteren Reise mit Nahkampf oder Fernkampf.
##
## Werte: settings (WolfSettings, data/enemies/wolf.tres) für Bilder, den Wolf, die
## Verwandlung und den Hinweis; für den Werwolf wie bei jedem Gegner stats,
## Perception, Health, MeleeAttack und Attacks/Melee.
## Mehrspieler: eine Uhr für alle; er jagt jede Spielfigur im Revier; über Schaden
## entscheidet Health, über den Fluch GameState.
##
## Abschalten: Knoten löschen. Ohne NightGate oder ohne Uhr ist immer Tag - er bleibt
## der friedliche Wolf.

## Die Verwandlung beginnt; to_beast: zum Werwolf (true) oder zum Wolf (false).
signal transformation_started(to_beast: bool)
## Die Verwandlung ist vorbei; is_beast: Er ist jetzt der Werwolf. Für die Staubwolke.
signal transformed(is_beast: bool)
## Der Fluch ist gebrochen - gerade eben, nicht schon beim Laden. Für Missionen
## (MissionCue "werewolf_cured") und Beute.
signal curse_broken

## Werte für Bilder, Wolf, Verwandlung und Hinweis.
@export var settings: WolfSettings
## Merker im Spielstand, der sagt, dass sein Fluch gebrochen ist - für das ganze
## Spiel. Der Wolf der Testkammer hat einen eigenen, damit Tests die Steinzeit
## nicht verändern.
@export var curse_flag := &"werewolf_curse_broken"

## Ist er gerade der Werwolf?
var is_beast := false
## Ist sein Fluch gebrochen? Dann bleibt er der Wolf.
var is_cured := false
## Verwandelt er sich gerade?
var is_transforming := false

# Er wurde gerade besiegt und wartet auf den Merker - nur dann gibt es den Hinweis.
var _breaking := false

@onready var _night_gate := get_node_or_null("NightGate") as DayPhaseGate
@onready var _view := get_node_or_null("CharacterView") as CharacterView


func _ready() -> void:
	if settings == null:
		push_warning("Wolf: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = WolfSettings.new()
	super()
	if territory == null:
		territory = Territory.find_at(get_tree(), global_position)
	is_cured = _flag_is_set()
	EventBus.flag_changed.connect(_on_flag_changed)
	if _night_gate != null:
		_night_gate.active_changed.connect(_on_night_changed)
	# Gleich in der richtigen Gestalt, ohne Verwandlung - auch nach dem Laden in der Nacht.
	_set_form(wants_beast())
	if brain != null:
		brain.transition_to(rest_state())


## Soll er gerade der Werwolf sein? Nur am Abend und in der Nacht, solange der Fluch
## nicht gebrochen ist.
func wants_beast() -> bool:
	return not is_cured and _night_gate != null and _night_gate.is_active()


## Der Zustand für seine Gestalt, wenn nichts los ist: als Werwolf "Patrol" (Streifen),
## als Wolf "Calm".
func rest_state() -> StringName:
	return &"Patrol" if is_beast else &"Calm"


## Ohne Revier bemerkt der Werwolf niemanden; der Wolf sucht ohnehin niemanden.
func look_for_target(aware := false) -> Node2D:
	if not is_beast or is_transforming or territory == null:
		return null
	return super(aware)


## Wie bei jedem Gegner: Ahnungslos zählen Treffer doppelt. Dazu nimmt nur der
## Werwolf Schaden - als Wolf und während der Verwandlung macht kein Treffer etwas,
## auch keiner, der im selben Augenblick noch ankommt.
func set_aware(value: bool) -> void:
	super(value)
	if health != null and not is_vulnerable():
		health.damage_factor = 0.0


## Gefährlich ist er nur als Werwolf (Z).
func is_threat() -> bool:
	return super() and is_beast


## Ist er zutraulich (Z)? Ja, sobald sein Fluch gebrochen und er wieder ganz der Wolf ist.
## Dann weicht er niemandem mehr aus, und man kann ihn ansprechen (CompanionOffer).
func is_tame() -> bool:
	return is_cured and not is_beast and not is_transforming


## Ist er gerade zu treffen? Nur als Werwolf und nicht während der Verwandlung.
func is_vulnerable() -> bool:
	return is_beast and not is_transforming


## Die Verwandlung beginnt - vom Zustand "Transform": Er ist nicht zu treffen,
## nicht zu betäuben und kennt niemanden mehr.
func begin_transformation(to_beast: bool) -> void:
	is_transforming = true
	target = null
	set_aware(false)
	_set_vulnerable(false)
	if perception != null:
		perception.visible = false
	transformation_started.emit(to_beast)


## Zeigt während der Verwandlung die eine oder die andere Gestalt.
func show_form(beast: bool) -> void:
	if _view != null:
		_view.set_skin(_skin_for(beast))


## Lässt das Bild während der Verwandlung zittern: so viele Pixel zur Seite.
func shake_view(offset_x: float) -> void:
	if _view != null:
		_view.position.x = offset_x


## Die Verwandlung ist vorbei - vom Zustand "Transform": Die neue Gestalt gilt, das
## Leben ist voll, und es geht im passenden Zustand weiter. Hat sich die Tageszeit
## inzwischen wieder geändert, folgt gleich die nächste Verwandlung.
func finish_transformation(to_beast: bool) -> void:
	is_transforming = false
	shake_view(0.0)
	_set_form(to_beast)
	transformed.emit(to_beast)
	if brain != null:
		brain.transition_to(rest_state())
	_sync_form()


# Besiegt (T2): Er stirbt nicht - der Fluch bricht, und er wird wieder zum Wolf.
# Ohne GameState bleibt der Fluch: Er wird bis zur nächsten Nacht wieder zum Wolf.
func _on_died() -> void:
	_breaking = true
	EventBus.flag_requested.emit(curse_flag)
	_breaking = false
	if health != null:
		health.reset()
	if not is_transforming and brain != null:
		brain.transition_to(&"Transform", {"to_beast": false})


# Treffer zählen nur beim Werwolf; während der Verwandlung prallt alles ab.
func _on_hit_received(damage: float, direction: Vector2) -> void:
	if not is_vulnerable():
		return
	super(damage, direction)


func _on_stunned(seconds: float) -> void:
	if not is_vulnerable():
		return
	super(seconds)


func _on_recovered() -> void:
	if not is_vulnerable():
		return
	super()


func _on_night_changed(_is_night: bool) -> void:
	_sync_form()


func _on_flag_changed(flag_id: StringName) -> void:
	if flag_id != curse_flag or is_cured:
		return
	is_cured = true
	if _breaking:
		curse_broken.emit()
		if not settings.cure_notice_title.is_empty():
			EventBus.notice_requested.emit(settings.cure_notice_kind, settings.cure_notice_title)
	_sync_form()


# Passt die Gestalt nicht zur Tageszeit, beginnt die Verwandlung - nicht mitten in einer.
func _sync_form() -> void:
	if is_transforming or brain == null:
		return
	var wanted := wants_beast()
	if wanted == is_beast:
		return
	brain.transition_to(&"Transform", {"to_beast": wanted})


# Setzt die Gestalt sofort: Bild, Verwundbarkeit, Sichtkegel, volles Leben.
func _set_form(beast: bool) -> void:
	is_beast = beast
	show_form(beast)
	_set_vulnerable(beast)
	if perception != null:
		perception.visible = beast
	if health != null:
		health.reset()


# Nur der Werwolf ist zu treffen und zu betäuben.
func _set_vulnerable(value: bool) -> void:
	if _hurtbox != null:
		_hurtbox.set_deferred("monitorable", value)
	if _stunnable != null:
		if value:
			_stunnable.add_to_group(Stunnable.GROUP)
		else:
			_stunnable.remove_from_group(Stunnable.GROUP)
	# Der Faktor auf Treffer folgt: 0, solange er nicht zu treffen ist.
	set_aware(is_aware)


func _skin_for(beast: bool) -> CharacterSkin:
	return settings.werewolf_skin if beast else settings.wolf_skin


func _flag_is_set() -> bool:
	var state := get_node_or_null("/root/GameState")
	return state != null and state.call("has_flag", curse_flag) == true
