class_name DayNightSettings
extends Resource
## DayNightSettings - Werte für Tag & Nacht (T1).
##
## Die Werte stehen in data/world/day_night.tres.
## Ändern: die .tres-Datei im Dateisystem doppelklicken und im Inspektor anpassen.
## Ein Tag hat vier Tageszeiten nacheinander: Morgen (dawn), Tag (day), Abend (dusk)
## und Nacht (night) - mit den Werten des Spiels zusammen 12 Minuten. Die Uhr
## (DayNightClock) zählt die Sekunden ab dem Beginn des Morgens; nach der Nacht
## beginnt der nächste Morgen.
## Die Farben tönen die Welt (DayNightView): Weiß lässt sie, wie sie ist; jede andere
## Farbe wird mit dem Bild malgenommen. Morgen und Abend sind Übergänge: In ihrer
## ersten Hälfte gleitet die Farbe zur eigenen Farbe, in der zweiten weiter zur
## nächsten Tageszeit. Die Dunkelheit - 0 am Tag, 1 in der Nacht - steigt am Abend
## und fällt am Morgen; nach ihr richten sich Lichter (NightLight) und die Sicht der
## Gegner (PerceptionStats.night_sight_factor).

## Die Tageszeiten in ihrer Reihenfolge.
const PHASES: Array[StringName] = [&"dawn", &"day", &"dusk", &"night"]

@export_group("Dauer")
## Morgen in Sekunden: der Übergang von der Nacht zum Tag.
@export var dawn_seconds := 30.0
## Tag in Sekunden.
@export var day_seconds := 420.0
## Abend in Sekunden: der Übergang vom Tag zur Nacht.
@export var dusk_seconds := 30.0
## Nacht in Sekunden.
@export var night_seconds := 240.0
## Uhrzeit, mit der jede Reise beginnt, in Sekunden ab dem Beginn des Morgens -
## 10 heißt: kurz nach Sonnenaufgang.
@export var start_seconds := 10.0

@export_group("Farben")
## Farbe der Welt mitten am Morgen.
@export var dawn_color := Color(1.0, 0.84, 0.86)
## Farbe der Welt am Tag; Weiß lässt sie, wie sie ist.
@export var day_color := Color(1.0, 1.0, 1.0)
## Farbe der Welt mitten am Abend.
@export var dusk_color := Color(1.0, 0.76, 0.58)
## Farbe der Welt in der Nacht - bläulich gedimmt, gut lesbar.
@export var night_color := Color(0.42, 0.5, 0.8)

@export_group("Hinweise")
## Überschrift der Hinweise oben in der Mitte.
@export var notice_kind := "Tageszeit"
## Hinweis, wenn der Morgen beginnt. Leer: kein Hinweis.
@export var dawn_notice := "Ein neuer Tag beginnt"
## Hinweis, wenn der Abend beginnt. Leer: kein Hinweis.
@export var dusk_notice := "Die Nacht bricht herein"
## Name des Morgens in der Debug-Zeile "Zeit".
@export var dawn_title := "Morgen"
## Name des Tages in der Debug-Zeile "Zeit".
@export var day_title := "Tag"
## Name des Abends in der Debug-Zeile "Zeit".
@export var dusk_title := "Abend"
## Name der Nacht in der Debug-Zeile "Zeit".
@export var night_title := "Nacht"

@export_group("Levels")
## In diesen Levels gibt es keine Tageszeiten - dort ist immer Tag. Kennungen der
## Levels, etwa "time_capsule".
@export var excluded_levels := PackedStringArray(["time_capsule"])


## Länge eines ganzen Tages in Sekunden.
func day_length() -> float:
	var total := 0.0
	for phase in PHASES:
		total += phase_length(phase)
	return maxf(total, 1.0)


## Länge einer Tageszeit in Sekunden.
func phase_length(phase: StringName) -> float:
	match phase:
		&"dawn":
			return maxf(dawn_seconds, 0.0)
		&"day":
			return maxf(day_seconds, 0.0)
		&"dusk":
			return maxf(dusk_seconds, 0.0)
		&"night":
			return maxf(night_seconds, 0.0)
	return 0.0


## Beginn einer Tageszeit in Sekunden ab dem Beginn des Morgens.
func phase_start(phase: StringName) -> float:
	var start := 0.0
	for each in PHASES:
		if each == phase:
			return start
		start += phase_length(each)
	return 0.0


## Die Tageszeit nach dieser - nach der Nacht der Morgen.
func next_phase(phase: StringName) -> StringName:
	var index := PHASES.find(phase)
	return PHASES[(index + 1) % PHASES.size()]


## Die Tageszeit zu einer Uhrzeit: &"dawn", &"day", &"dusk" oder &"night".
func phase_at(seconds: float) -> StringName:
	var rest := wrapf(seconds, 0.0, day_length())
	for phase in PHASES:
		var length := phase_length(phase)
		if rest < length:
			return phase
		rest -= length
	return PHASES[PHASES.size() - 1]


## So viel der Tageszeit zu dieser Uhrzeit ist schon vorbei: 0 am Anfang, 1 am Ende.
func phase_progress(seconds: float) -> float:
	var phase := phase_at(seconds)
	var length := phase_length(phase)
	if length <= 0.0:
		return 1.0
	return clampf((wrapf(seconds, 0.0, day_length()) - phase_start(phase)) / length, 0.0, 1.0)


## Farbe der Welt zu einer Uhrzeit.
func tint_at(seconds: float) -> Color:
	var progress := phase_progress(seconds)
	match phase_at(seconds):
		&"dawn":
			return _blend(night_color, dawn_color, day_color, progress)
		&"dusk":
			return _blend(day_color, dusk_color, night_color, progress)
		&"night":
			return night_color
	return day_color


## Dunkelheit zu einer Uhrzeit: 0 am Tag, 1 in der Nacht; am Abend steigt sie, am
## Morgen fällt sie.
func darkness_at(seconds: float) -> float:
	match phase_at(seconds):
		&"dawn":
			return 1.0 - phase_progress(seconds)
		&"dusk":
			return phase_progress(seconds)
		&"night":
			return 1.0
	return 0.0


## Name einer Tageszeit im Spiel, etwa "Nacht".
func title_of(phase: StringName) -> String:
	match phase:
		&"dawn":
			return dawn_title
		&"day":
			return day_title
		&"dusk":
			return dusk_title
		&"night":
			return night_title
	return String(phase)


## Gibt es in diesem Level keine Tageszeiten?
func is_excluded(level_id: String) -> bool:
	return excluded_levels.has(level_id)


# Erste Hälfte: von from zu middle; zweite Hälfte: von middle zu to.
func _blend(from: Color, middle: Color, to: Color, progress: float) -> Color:
	if progress < 0.5:
		return from.lerp(middle, progress * 2.0)
	return middle.lerp(to, progress * 2.0 - 1.0)
