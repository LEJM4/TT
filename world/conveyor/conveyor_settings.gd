class_name ConveyorSettings
extends Resource
## ConveyorSettings - Werte eines Förderbands (L4b): wie schnell es trägt und wie es anläuft.
##
## Dateien: data/world/conveyor.tres für die normalen Bänder, conveyor_fast.tres für die schnellen,
## gegen die niemand anläuft.

## So schnell trägt es, in Pixeln je Sekunde. Zum Vergleich: Die Figur läuft 80 und sprintet 130.
@export_range(0.0, 400.0, 1.0) var speed := 60.0
## So schnell läuft es an und aus, in Pixeln je Sekunde, je Sekunde.
@export_range(10.0, 4000.0, 10.0) var acceleration := 420.0

@export_group("Zur Mitte")
## Auf diesem Stück am Anfang schiebt es alles zur Mitte, in Pixeln - sonst bliebe man nach einer
## Ecke am Geländer hängen.
@export_range(0.0, 200.0, 1.0) var centering_length := 32.0
## So schnell schiebt es dort, in Pixeln je Sekunde.
@export_range(0.0, 300.0, 1.0) var centering_speed := 70.0
## Liegt etwas so nah an der Mitte, lässt es das in Ruhe, in Pixeln.
@export_range(0.0, 32.0, 0.5) var centering_width := 6.0
