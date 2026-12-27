class_name ShockwaveSettings
extends Resource
## ShockwaveSettings - Bauplan der Werte-Datei für eine Welle am Boden (L2c):
## data/world/stomp_wave.tres.

## Schaden für jeden, über den sie läuft. Ein Herz sind 20.
@export_range(0.0, 200.0, 1.0) var damage := 20.0
## So groß beginnt sie, halbe Breite in Pixeln.
@export_range(0.0, 200.0, 1.0) var start_radius := 14.0
## So weit läuft sie, halbe Breite in Pixeln.
@export_range(1.0, 400.0, 1.0) var end_radius := 56.0
## So lange braucht sie dafür, in Sekunden.
@export_range(0.05, 5.0, 0.01) var time := 0.45
## So breit ist ihr Rand, in Pixeln: Innen ist man wieder sicher.
@export_range(1.0, 100.0, 1.0) var band := 11.0
## Verhältnis Höhe zu Breite: Sie läuft flach über den Boden.
@export_range(0.2, 1.0, 0.05) var flatness := 0.5
## So weit stößt sie weg, in Pixeln.
@export_range(0.0, 200.0, 1.0) var knockback := 38.0
## So lange dauert der Rückstoß, in Sekunden.
@export_range(0.05, 1.0, 0.01) var knockback_time := 0.22
