extends Node2D
## Testkammer - der Raum, in dem jede Mechanik zuerst ausprobiert wird (M1).
##
## Aufbau der Szene:
##   Rooms           die Räume der Kammer (M18): MainRoom, die Halle - ihren Boden malt
##                   dieses Skript -, und EastRoom, der Ostraum hinter dem Durchgang in
##                   der rechten Wand, mit eigenem Boden, eigenen Wänden, einem Topf und
##                   einer kleinen Truhe; die Kamera bleibt im Raum der Figur. Seit A4
##                   oben rechts im Ostraum der Durchgang CaveEntrance in die Testhöhle
##                   TestCave weit unterhalb der Kammer, zurück über ihren Durchgang
##                   CaveExit. Seit L1a im Ostraum die große Eiche GreatOak und der
##                   Bienenstock Beehive, in der Testhöhle das Zeichen TestSign und die
##                   Fläche CaveVisit - sie meldet "cave_entered" für die Nebenmission
##                   "Das Rätsel der Eiche" -, seit der Nachbesserung von L1a im Ostraum
##                   der Teich TestPond auf der Ebene "water". Seit T2 unter der Halle die
##                   Wolfswiese WolfMeadow mit grünem Boden, erreichbar durch die Lücke in
##                   der unteren Wand: rechts das Revier WolfTerritory - im Spiel
##                   eingeblendet, F1 blendet es aus -, darin der Wolf, nachts der
##                   Werwolf; er hat einen eigenen Merker für den Fluch
##                   (test_werewolf_curse_broken), damit Tests die Steinzeit nicht ändern.
##                   Seit T3 ist Beehive der Stock aus world/beehive/ - Honig mit E,
##                   Bienen am Tag, mit jeder Waffe zu zerstören, dann der Schwarm -,
##                   um ihn die Blumen FlowerA bis FlowerD. Seit T4 links auf der
##                   Wolfswiese der Ameisenhaufen AntHill mit kurzer Ameisenstraße nach
##                   rechts unten - die Linie ist im Spiel eingeblendet, F1 blendet sie aus;
##                   seine Ameisen sind Statisten, wer hindurchläuft, stört sie nicht.
##                   Seit C1 links auf der Wolfswiese das gelbe Revier BoarTerritory -
##                   im Spiel eingeblendet, F1 blendet es aus - mit den Felsen BoarRockA
##                   und BoarRockB und dem Wildschwein WildBoar: Es grast am Tag, wird
##                   wachsam ("?"), wenn es die Figur bemerkt, stürmt los ("!"), wenn sie
##                   ihm zu nahe kommt - mit Anlauf und leichtem Nachlenken, eine feste
##                   Strecke bis zu seinem Endpunkt -, stößt die Figur bei einem Treffer
##                   zurück, prallt an den Felsen ab und schläft am Abend und in der
##                   Nacht. Seit C3 im Ostraum unten
##                   rechts der Durchgang GroveEntrance in den Affenhain MonkeyGrove: der
##                   Baum MonkeyTree, davor der Affe Monkey, links und rechts die Felsen
##                   GroveRockA und GroveRockB als Deckung; sein Sichtkreis ist im Spiel
##                   eingeblendet, F1 blendet ihn aus. Die Fledermäuse aus C3 sind seit
##                   dem 12.12.2026 aus der Testhöhle genommen - zurückgestellt.
##                   Seit C4 auf der Wolfswiese unten in der Mitte, zwischen den beiden
##                   Revieren, der Durchgang CampEntrance ins Lager der Sippe ClanCamp
##                   weit unter der Kammer, zurück über CampExit: am Lagerfeuer die
##                   Sammlerin ClanGatherer - Nebenmission "Feuerholz", die fünf Äste
##                   liegen unter Branches - und der Schamane ClanShaman, dazu der Jäger
##                   ClanHunter - Nebenmission "Der Fluch des Wolfes", bereit, sobald der
##                   Werwolf der Wolfswiese besiegt ist. CurseCue meldet den Merker
##                   test_werewolf_curse_broken als Ereignis "werewolf_cured".
##                   Seit N2 gehen dort unter Walkers zwei Statisten der Sippe:
##                   WalkerA zwischen den Wegpunkten von RouteA hin und her, WalkerB
##                   im Umkreis von 40 Pixeln; abends und nachts stehen beide an
##                   Camp/SleepSpotA und SleepSpotB am Lagerfeuer.
##                   Seit N1 im Affenhain unten rechts der Durchgang ParcoursEntrance in
##                   den Parcours für die Wegfindung, zurück über ParcoursExit: zwei
##                   Bahnen, oben der Höhlenmensch ParcoursCavemanA mit Wegfindung, unten
##                   ParcoursCavemanB ohne (Navigator aus) - zum Vergleich. Vor beiden der
##                   Felsbogen ArchA und ArchB, offen zum Höhlenmenschen hin, auf der
##                   Ebene "enemy" wie die Steine der Halle: Gegner sehen darüber hinweg.
##                   Wer geradewegs läuft, bleibt darin hängen. Das Schild ParcoursSign
##                   erklärt es.
##                   Seit A4b oben links in der Halle, zwischen Baum und Busch, der Durchgang
##                   NatureEntrance in die Naturecke NatureMeadow (nature_meadow.tscn), zurück
##                   über NatureExit: alle Bilder aus assets/nature/ im Original neben den
##                   Figuren, dazu zwei Beerenbüsche zum Ernten und zwei Statisten
##                   Seit Z oben in der Halle rechts der Durchgang CapsuleEntrance in den
##                   Kapselraum CapsulePractice (capsule_practice.tscn), zurück über
##                   CapsuleExit: Lagerkiste mit eigenem Inhalt, Kristall mit der Zeitkarte,
##                   Kissen und Korb der Begleiter, zwei zahme Tiere zum Anschließen.
##                   Seit L2a oben in der Halle, links neben dem Kapselraum, der Durchgang
##                   HarborEntrance in den Hafenhof HarborPractice (harbor_practice.tscn),
##                   zurück über HarborExit: Korb, drei Zielscheiben, eine Krabbe, drei
##                   Schafe mit Pferch, Möwe mit Nest, ein Teich und ein Brockenwerfer
##   Walls, Blocks   feste Körper auf der Ebene "world"; ihre Flächen malt PlaceholderView.
##                   Die rechte Wand hat seit M18 einen Durchgang zum Ostraum (y 256 bis 288),
##                   die untere seit T2 eine Lücke zur Wolfswiese (x 400 bis 448)
##   TimeCapsule     die Zeitkapsel links vom Jäger (M18): Landepunkt - davor erscheint
##                   die Figur -, Rückreise, wenn alle Pflichtmissionen erfüllt sind,
##                   sonst Reise abbrechen; ersetzt die Startpunkte und die Nische aus M17
##   WaterShore      Wasser schöpfen am ganzen Ufer (Nachbesserung von L1a) - hier am
##                   Teich im Ostraum
##   CapsuleArrival  Fläche an der Zeitkapsel (L1a): Kommt der Bär nach dem Rätsel
##                   hierher, zählt "Zurück zur Zeitkapsel"
##   DummyA          einzelne Übungspuppe (M4); Bild aus data/skins/bamboo_yellow.tres (A1)
##   DummyB, DummyC  Puppenpaar: ein Hieb kann beide treffen (M4)
##   DummyD          bewegliches Ziel: pendelt, ist nicht fest und lässt sich durchlaufen (M6);
##                   lässt sich betäuben (M7); trägt den Skin data/skins/bamboo.tres (A1)
##   DamageZone      Schadensfeld (M4)
##   DamageStrip     schmaler Schadensstreifen zum Durchdashen (M5); lässt sich betäuben (M7)
##   InteractionCorner  drei kleine Räume unten rechts (M8): Holztür mit E, Gittertor
##                   am Hebel (Kanal lever_gate), Gittertor an zwei Druckplatten (plate_gate) -
##                   eine davor, eine im Raum, damit niemand eingesperrt bleibt;
##                   hinter der Holztür liegt seit M10 ein Goldschlüssel (GoldKey)
##   DestructibleField  Zerstörbares unten links (M9): zwei Töpfe, zwei Kisten
##                   nebeneinander, zwei Steine und ein Baum
##   ChestSmall, ChestBig  Truhen unter dem langen Balken (M10): die kleine ist offen
##                   für jeden, die große braucht den Goldschlüssel
##   StartItems      Ausrüstung zum Aufsammeln unter dem Zeitanker (M11):
##                   Breitschwert, Bogen, Lederrüstung, Rubin-Anhänger
##   Caveman         Nahkämpfer (M13): ein Höhlenmensch patrouilliert rechts
##                   zwischen dem großen Block und dem rechten Pfeiler; sein
##                   Sichtkegel und Hörkreis sind eingeblendet (F1 blendet sie aus)
##   StoneThrower    Fernkämpferin (M14): eine Steinwerferin patrouilliert in der
##                   freien Fläche unten in der Mitte; sie hält Abstand und wirft
##                   Steine; Sichtkegel und Hörkreis wie beim Höhlenmenschen
##   Shaman          NPC mit Gespräch (M15): ein Schamane rechts vom Zeitanker;
##                   fragt, was dich herführt, gibt einmal 5 Pfeile
##   Hunter          NPC, der nur Auskunft gibt (M15): ein Jäger rechts neben der
##                   Zeitkapsel; warnt vor den Gegnern, ohne Antworten
##   TimeAnchor      Zeitanker rechts oberhalb der Zeitkapsel (M16): E rastet - Leben und
##                   Energie voll, hier erwacht die Figur wieder, das Spiel speichert
##   Gatherer        Auftraggeberin (M17): die Sammlerin neben dem Baum unten links;
##                   bittet um zwei Äste und gibt dafür 5 Kunai
##   MissionTracker  Missionen der Kammer aus data/missions/test_chamber.tres (M17):
##                   Höhlenmensch und grosse Truhe als Pflicht - dafür meldet die
##                   grosse Truhe ihr Öffnen mit einem MissionCue -, die Äste als
##                   Nebenmission; sind beide Pflichtmissionen erfüllt, ist die
##                   Zeitkapsel bereit (M18)
##   LootSpawner     legt alle Beute hin (M9)
##   PlayerSpawner   erzeugt die Spielfiguren (M2); ohne Zeitkapsel erscheinen sie an
##                   seinem Ort (240, 136)
##   CompanionSpawner  setzt die Begleiter neben die Figur, etwa den Bären (L1a)
##   ProjectileSpawner  erzeugt alle Geschosse (M6)
##   EnemySpawner   lässt gerufene Gegner erscheinen (T3), etwa den Schwarm aus dem
##                  zerstörten Bienenstock; in den Leveln steckt er im LevelFrame
##   LevelNavigation  die begehbare Fläche für die Wegfindung (N1), je Raum beim Start
##                   gerechnet; in den Leveln steckt sie im LevelFrame
##   PlayerCamera    folgt der Spielfigur (M3); die Grenzen meldet dieses Skript, mit
##                   Räumen gelten die des Raums (M18) - seit M20 nur mit der
##                   Einstellung ROOM, sonst folgt sie frei; den Zoom liest sie aus
##                   data/world/view.tres (M13)
##   SharpView       zeichnet in der vollen Auflösung des Fensters (A4b); in den Leveln
##                   steckt er im LevelFrame
##   RoomWatcher     merkt, in welchem Raum die Figur ist (M18)
##   PlayerTeleporter  versetzt die Figur durch die Durchgänge, mit Überblendung (A4)
##   DebugKeys       Test-Tasten F2, F4, Bild auf, Bild ab, Ende und die Debug-Zeile
##                   "Spielstand" (M18; vorher in diesem Skript)
##   Crosshair       Fadenkreuz am Mauszeiger (M4)
##   DebugOverlay    Entwickler-Anzeige
##   InventoryWindow Inventarfenster auf Tab (M11)
##   Hud             Leben, Energie, Ausdauer, Fähigkeiten und Geschoss der Figur 1 (M12)
##   MissionPanel    Missionsliste links unter den Herzen, J klappt sie ein und aus,
##                   dazu die Hinweise oben in der Mitte (M17)
##   DialogWindow    Dialogfenster der Figur 1 (M15); steht hinter dem Inventarfenster,
##                   damit es Tasten vor ihm hört
##   MissionWindow   das Fenster auf M mit allen Missionen (seit der Nachbesserung von
##                   L1a; vorher das Fenster mit Karte und Missionen aus M20b)
##   TimeMapWindow, StorageWindow  Zeitkarte und Lagerfenster (Z) für den Kapselraum
##   PauseMenu       das Pausenmenü auf Esc (M20)
## Alles außer Walls und Blocks lässt sich einzeln löschen, die Kammer läuft weiter.
## Neue Level bauen nicht auf dieser Kammer auf, sondern auf levels/level.gd mit
## dem LevelFrame (M18); die Kammer behält ihre einzelnen Knoten.
##
## Blöcke ändern: im 2D-Editor eine CollisionShape2D unter Walls oder Blocks
## verschieben oder an den Griffen ziehen - die Farbe folgt der Form.
## Tod einer Figur: nach death_restart_delay lädt der SceneManager die Kammer neu
## (M18), vorher wird gespeichert; der Fortschritt bleibt (M16), die Figur erwacht
## am Rückkehrpunkt - ohne ihn vor der Zeitkapsel -, Gegner stehen wieder, Beute am
## Boden ist weg. F2 macht dasselbe ohne Tod (DebugKeys).
## Zoom ausprobieren: Aktion "debug_cycle_zoom" (F3) schaltet 1 bis 4 durch (M13);
## Kamera und Gegner folgen sofort, die Datei view.tres bleibt, wie sie ist.
##
## Zeichnen nach Höhe (A4): Die Kammer und ihre Gruppen - Rooms, InteractionCorner,
## DestructibleField, StartItems, die Spawner - haben Y-Sort an. Wer weiter unten
## im Bild steht, wird später gezeichnet: Die Figur läuft hinter der Krone des Baums
## vorbei. Boden, Raster und Kreuze liegen ganz unten (Room.FLOOR_Z_INDEX), Druckplatten,
## Schadensfeld und Schadensstreifen flach darauf (-5).
##
## Spielstand (M16): Beim Betreten meldet sich die Kammer bei GameState als Level
## level_id - ein laufender Lauf geht weiter, sonst beginnt einer. Abschluss und
## Abbruch gehen seit M18 über die Zeitkapsel und den SceneManager.

## Kennung des Levels im Spielstand (M16).
@export var level_id := "test_chamber"

@export_group("Raum")
## Größe des Raums in Pixeln.
@export var room_size := Vector2i(480, 270)
## Kantenlänge einer Rasterzelle in Pixeln.
@export var cell_size := 16
## Raster einblenden?
@export var show_grid := true
## Sekunden vom Tod einer Figur bis zum Neustart des Raums.
@export var death_restart_delay := 1.0
## Ansicht mit dem Zoom der Welt (M13) - dieselbe Datei wie bei Kamera und Gegnern.
@export var view: ViewSettings

@export_group("Farben")
## Farbe des Bodens.
@export var floor_color := Color(0.13, 0.15, 0.2)
## Farbe der Rasterlinien.
@export var grid_color := Color(1.0, 1.0, 1.0, 0.06)
## Farbe der Kreuze an den Startpunkten - seit M18 vor der Zeitkapsel.
@export var spawn_color := Color(0.95, 0.76, 0.3)

var _room_time := 0.0
var _restarting := false
# Malt Boden, Raster und Kreuze auf der Zeichenebene des Bodens (A4).
var _floor_view: Node2D


func _enter_tree() -> void:
	# Vor allen Kindern: Dinge der Welt und Spielfigur fragen in ihrem _ready() nach dem Stand (M16).
	var state := get_node_or_null("/root/GameState")
	if state != null:
		state.call("enter_level", level_id)


func _ready() -> void:
	# Die Grenzen umfassen alle Räume, auch den Ostraum (M18). Mit RoomWatcher
	# gelten für die Kamera die Grenzen des Raums, in dem die Figur ist.
	EventBus.camera_bounds_changed.emit(Room.merge_bounds(get_tree(), Rect2(global_position, Vector2(room_size))))
	EventBus.player_died.connect(_on_player_died)
	_report_zoom()
	_floor_view = Node2D.new()
	_floor_view.name = "FloorView"
	_floor_view.z_index = Room.FLOOR_Z_INDEX
	_floor_view.draw.connect(_draw_floor)
	add_child(_floor_view, false, Node.INTERNAL_MODE_FRONT)


func _process(delta: float) -> void:
	_room_time += delta
	EventBus.debug_value_changed.emit("Raumzeit", "%.1f s" % _room_time)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_cycle_zoom"):
		_cycle_zoom()


# Boden, Raster und Kreuze - seit A4 auf eigener Zeichenebene ganz unten, damit
# Druckplatten und Schadensfelder (-5) darauf liegen und die Welt nach Höhe sortiert ist.
func _draw_floor() -> void:
	_floor_view.draw_rect(Rect2(Vector2.ZERO, Vector2(room_size)), floor_color)
	if show_grid and cell_size > 0:
		for x in range(0, room_size.x, cell_size):
			_floor_view.draw_rect(Rect2(x, 0, 1, room_size.y), grid_color)
		for y in range(0, room_size.y, cell_size):
			_floor_view.draw_rect(Rect2(0, y, room_size.x, 1), grid_color)
	# Kreuze an den Startpunkten - seit M18 die der Zeitkapsel.
	for node in get_tree().get_nodes_in_group("player_spawn"):
		var marker := node as Node2D
		if marker == null:
			continue
		var center := to_local(marker.global_position)
		_floor_view.draw_rect(Rect2(center.x - 3.0, center.y, 7.0, 1.0), spawn_color)
		_floor_view.draw_rect(Rect2(center.x, center.y - 3.0, 1.0, 7.0), spawn_color)


func _on_player_died(_player_id: int) -> void:
	# Tod (M16): nach einer Sekunde neu laden - die Figur erwacht am Rückkehrpunkt,
	# der Fortschritt bleibt, auch was nach dem letzten Rasten kam.
	# Hält mit der Pause an (M20): Erst wenn das Pausenmenü zu ist, lädt die Kammer neu.
	get_tree().create_timer(death_restart_delay, false).timeout.connect(_restart_room.bind("Tod"))


# Neu laden (M18): über den SceneManager mit Überblendung; ohne ihn direkt wie bisher.
func _restart_room(reason := "Neustart") -> void:
	if _restarting:
		return
	_restarting = true
	var manager := get_node_or_null("/root/SceneManager")
	if manager != null and manager.call("reload_level", reason):
		return
	if manager != null and manager.call("is_changing"):
		return
	EventBus.save_requested.emit(reason)
	get_tree().reload_current_scene()


# Zoom 1 bis 4 durchschalten (M13) - nur zum Ausprobieren, gespeichert wird nichts.
func _cycle_zoom() -> void:
	if view == null:
		return
	view.world_scale = view.world_scale % ViewSettings.MAX_SCALE + 1
	_report_zoom()


func _report_zoom() -> void:
	if view == null:
		return
	var tiles := view.visible_size(get_viewport_rect().size) / ViewSettings.TILE_SIZE
	var text := "%d - %.1f x %.1f Kacheln (F3)" % [view.world_scale, tiles.x, tiles.y]
	EventBus.debug_value_changed.emit("Zoom", text)
