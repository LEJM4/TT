class_name PaperRoundSettings
extends Resource
## PaperRoundSettings - Bauplan der Werte-Datei für die Zeitungsrunde (L4a):
## data/world/paper_round.tres.

## So heißt sie in der Anzeige.
@export var title := "Zeitungen"
## So viel Zeit ist, in Sekunden.
@export_range(5.0, 600.0, 1.0) var time_limit := 45.0
## So viele Zeitungen bekommt man mehr, als es Türen gibt.
@export_range(0, 30) var spare := 4
## Ist keine Zeitung mehr da und seit so vielen Sekunden keine mehr geflogen, ist es vorbei.
@export_range(0.2, 10.0, 0.1) var empty_time := 1.2
