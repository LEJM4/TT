class_name LookStats
extends Resource
## LookStats - wann die Maus den Blick der Spielfigur führt (Wunsch des Nutzers vom 05.12.2026).
##
## Die Figur blickt in Laufrichtung. Bewegt sich die Maus, blickt sie zur Maus -
## die Maus geht vor. Ebenso bei Hieb und Wurf: Sie gehen zur Maus.
## Gelesen vom Kind PlayerInput der Spielfigur; die Werte stehen in data/player/look.tres.
## Ändern: die .tres-Datei im Dateisystem doppelklicken und im Inspektor anpassen.

## So viele Sekunden nach der letzten Mausbewegung blickt die Figur noch zur Maus,
## auch wenn sie läuft. Ebenso lange nach einem Hieb oder Wurf. 0: nur im Moment der Bewegung.
@export_range(0.0, 5.0, 0.05) var mouse_hold_time := 1.0
## So viele Pixel des Bildschirms muss die Maus zurücklegen, damit sie zählt.
## Kleines Zittern der Hand dreht die Figur so nicht herum.
@export_range(0.0, 100.0, 0.5) var mouse_min_motion := 6.0
## In ungefähr so vielen Sekunden muss das geschehen; was langsamer dazukommt, verfällt.
@export_range(0.01, 2.0, 0.01) var mouse_motion_window := 0.25
