class_name NavigationSettings
extends Resource
## NavigationSettings - Werte der Wegfindung (N1), etwa data/world/navigation.tres.
##
## Die begehbare Fläche rechnet LevelNavigation beim Start jedes Levels aus; die
## Wege darauf geht jeder Navigator. Beide lesen dieselbe Datei.

@export_group("Fläche")
## Größenklassen: Abstand der Wege zu Wänden und Hindernissen in Pixeln, je Klasse
## eine eigene Fläche. Jede Figur geht auf der kleinsten Klasse, die mindestens so
## groß ist wie ihr halber Körper plus margin. 7: normale Figuren mit Körpern bis
## 12 Pixel - so bleiben Durchgänge von einer Kachel (16 Pixel) offen. 12: große
## Figuren mit Körpern bis 22 Pixel, etwa der Bär. Eine Klasse mehr: einfach einen
## Wert anhängen, etwa für einen großen Endgegner.
@export var agent_radii := PackedFloat32Array([7.0, 12.0])
## Spielraum in Pixeln, der mindestens zwischen Körper und Hindernis bleibt.
@export var margin := 1.0
## Ebenen, deren feste Körper und Kacheln Hindernisse sind: "world" - Wände,
## Felsen, NPCs, die Zeitkapsel -, "enemy" - Töpfe, Kisten, Bäume, Übungspuppen -
## und "water". Figuren, Gegner und Begleiter zählen nie, sie bewegen sich.
@export_flags_2d_physics var obstacle_layers := 1 | 4 | 128
## So lange wartet LevelNavigation nach einer Änderung - eine Tür geht auf, eine
## Kiste zerbricht -, bevor sie neu rechnet, in Sekunden. Mehrere Änderungen kurz
## hintereinander rechnet sie einmal.
@export var rebuild_delay := 0.15

@export_group("Wege")
## Ab diesem Abstand zu einem Wegpunkt geht ein Navigator zum nächsten, in Pixeln -
## für Figuren mit Schwung wie den Begleiter. Kleiner: Sie könnten um einen
## Wegpunkt kreisen, statt ihn zu treffen.
@export var point_distance := 2.0
## Dasselbe für Figuren, die genau gehen, wie Gegner: Sie erreichen jede Ecke ganz,
## bevor sie abbiegen, und streifen so keine Kanten.
@export var exact_point_distance := 0.5
## Erst wenn das Ziel so weit gewandert ist, sucht ein Navigator einen neuen Weg,
## in Pixeln.
@export var repath_distance := 8.0
