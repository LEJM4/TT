class_name CompanionStats
extends Resource
## CompanionStats - Werte für einen Begleiter: Tempo und Abstände (L1a).
##
## Beispiel: data/companions/bear.tres. Ändern: die .tres-Datei im Dateisystem
## doppelklicken und im Inspektor anpassen.

@export_group("Tempo")
## Gehen, in Pixeln pro Sekunde.
@export var walk_speed := 70.0
## Aufholen, wenn die Figur weit voraus ist, in Pixeln pro Sekunde.
@export var run_speed := 125.0
## So schnell nimmt er Tempo auf (Pixel pro Sekunde, je Sekunde).
@export var acceleration := 500.0
## So schnell kommt er zum Stehen (Pixel pro Sekunde, je Sekunde).
@export var friction := 700.0

@export_group("Abstände")
## Weiter als so viele Pixel von der Figur entfernt, geht er los.
@export var follow_distance := 36.0
## Näher als so viele Pixel bleibt er stehen.
@export var stop_distance := 24.0
## Weiter als so viele Pixel entfernt, holt er im Laufschritt auf.
@export var run_distance := 96.0
## Weiter als so viele Pixel entfernt, springt er neben die Figur - etwa wenn er
## hängen geblieben ist. Das Bild zeigt 240 x 135 Pixel der Welt.
@export var warp_distance := 220.0
## So viele Sekunden ohne Fortschritt, dann springt er neben die Figur.
@export var stuck_time := 1.5

@export_group("Begrüßung")
## So weit neben der Figur, auf ihrer Höhe, stellt er sich zur Begrüßung hin, in Pixeln.
@export var greet_distance := 26.0
## Ist er nach so vielen Sekunden nicht bei der Figur, springt er vor sie.
@export var greet_timeout := 6.0
