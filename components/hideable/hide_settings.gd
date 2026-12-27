class_name HideSettings
extends Resource
## HideSettings - Bauplan einer Werte-Datei fürs Verstecken (L3a): data/player/hide.tres.

## So lange bleibt die Figur mindestens im Versteck, in Sekunden - sonst käme sie mit
## demselben Tastendruck gleich wieder heraus.
@export_range(0.0, 2.0, 0.05) var min_time := 0.35
## So lange federt das Versteck beim Hinein und Heraus, in Sekunden.
@export_range(0.0, 1.0, 0.05) var squash_time := 0.25
## So stark federt es: 0,15 heißt 15 Prozent breiter und flacher.
@export_range(0.0, 0.5, 0.01) var squash := 0.12
