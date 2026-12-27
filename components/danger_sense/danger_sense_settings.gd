class_name DangerSenseSettings
extends HintGiverSettings
## DangerSenseSettings - Werte für einen Begleiter, der Gefahr wittert (Z), etwa
## data/companions/wolf_sense.tres. Abstände in Kacheln (1 Kachel = 16 Pixel).

## Steht im Text für die Richtung, etwa "nach links oben".
const DIRECTION := "{richtung}"

@export_group("Wittern")
## So weit riecht er, von seiner Spielfigur aus. Das Bild zeigt 7,5 Kacheln nach links und
## rechts und gut 4 nach oben und unten.
@export_range(1.0, 40.0, 0.5) var sense_tiles := 13.0
## So viele Sekunden steht die Sprechblase über ihm, wenn er jemanden wittert, den man noch
## nicht im Bild hat.
@export_range(0.5, 20.0, 0.5) var bubble_time := 4.0
## Denselben meldet er frühestens nach so vielen Sekunden wieder.
@export_range(0.0, 300.0, 1.0) var repeat_time := 25.0
## So viele Sekunden Ruhe sind mindestens zwischen zwei Sprechblasen - in der Burg sind
## überall Wachen.
@export_range(0.0, 60.0, 1.0) var pause_time := 8.0

## Wie viel von der Welt auf dem Bild steht - dieselbe Datei wie bei Kamera und Gegnern.
@export var view: ViewSettings

@export_group("Texte")
## Wie die Richtungen heißen - dieselbe Datei wie bei den Tipps des Bären.
@export var words: HintSettings
## Ein wacher Gegner; {richtung} zeigt zu ihm.
@export_multiline var danger_text := "Grrr! Der Wolf knurrt {richtung}. Dort lauert jemand."
## Ein Gegner, der schläft oder gerade nichts tut; {richtung} zeigt zu ihm.
@export_multiline var asleep_text := "Der Wolf schnuppert {richtung} und geht auf leisen Pfoten. Dort schläft jemand."
## Niemand in der Nähe.
@export_multiline var quiet_text := "Der Wolf hebt die Nase in den Wind. Alles ist ruhig."


## Der fertige Text; offset zeigt vom Spieler zum Gegner, in Pixeln.
func fill(text: String, offset: Vector2) -> String:
	return text.replace(DIRECTION, words.describe(offset) if words != null else "")
