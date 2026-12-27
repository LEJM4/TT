class_name GroundThiefSettings
extends ThiefSettings
## GroundThiefSettings - Bauplan einer Werte-Datei für einen Dieb, der vom Boden stiehlt (L2a):
## data/creatures/gull.tres.

@export_group("Vom Boden")
## So lange muss etwas daliegen, bevor er es holt, in Sekunden - wer schnell ist, hebt es
## selbst auf.
@export_range(0.0, 60.0, 0.5) var patience := 6.0
## Näher als so viele Kacheln an einer Spielfigur traut er sich nicht heran.
@export_range(0.0, 20.0, 0.25) var shy_tiles := 2.5
