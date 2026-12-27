class_name BellSettings
extends Resource
## BellSettings - Bauplan der Werte-Datei für eine Glocke (L2b): data/world/bell*.tres.

## So weit hört man sie, in Kacheln.
@export_range(0.0, 60.0, 0.5) var noise_tiles := 16.0
## So lange bleibt sie nach dem Läuten an, in Sekunden. 0: für immer.
@export_range(0.0, 120.0, 0.5) var ring_time := 0.0
## Solange sie auf Zeit an ist, schlägt sie alle so viele Sekunden noch einmal. 0: nur einmal.
@export_range(0.0, 20.0, 0.1) var toll_pause := 1.6
@export_group("Schwingen")
## So weit schwingt sie am Anfang, in Grad.
@export_range(0.0, 60.0, 1.0) var swing_angle := 22.0
## So schnell schwingt sie.
@export_range(1.0, 40.0, 0.5) var swing_speed := 11.0
## So lange schwingt sie mindestens, in Sekunden.
@export_range(0.1, 20.0, 0.1) var swing_time := 2.6
