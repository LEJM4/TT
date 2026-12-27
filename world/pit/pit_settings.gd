class_name PitSettings
extends Resource
## PitSettings - Bauplan der Werte-Datei für einen Abgrund (L4c): data/world/pit.tres.

## So viel Leben kostet ein Sturz. 20 ist ein Herz.
@export_range(0.0, 1000.0, 1.0) var damage := 10.0
## So lange darf man über dem Rand stehen, bevor man fällt, in Sekunden.
@export_range(0.0, 1.0, 0.01) var grace_time := 0.09
## So lange fällt man, in Sekunden.
@export_range(0.05, 3.0, 0.05) var fall_time := 0.4
## So lange steht man danach noch still, in Sekunden.
@export_range(0.0, 3.0, 0.05) var rest_time := 0.15
## So weit vom Rand muss festen Boden haben, wer dort wieder stehen soll, in Pixeln.
@export_range(0.0, 40.0, 1.0) var safe_margin := 8.0
## So klein wird man beim Fallen, 1 ist unverändert.
@export_range(0.0, 1.0, 0.05) var fall_size := 0.2
