class_name NapperSettings
extends Resource
## NapperSettings - Bauplan einer Werte-Datei für einen leichten Schläfer (L3c), etwa
## data/npcs/king_nap.tres.

@export_group("Schlafen")
## So lange schläft er mindestens, bis er sich regt, in Sekunden.
@export_range(0.2, 60.0, 0.1) var sleep_min := 1.8
## So lange schläft er höchstens, in Sekunden.
@export_range(0.2, 60.0, 0.1) var sleep_max := 3.0
## So lange regt er sich, bevor er aufwacht - die Warnung, in Sekunden.
@export_range(0.0, 10.0, 0.05) var stir_time := 0.75
## So lange ist er danach wach, in Sekunden.
@export_range(0.1, 20.0, 0.05) var awake_time := 1.3

@export_group("Merken")
## So lange nach dem Aufwachen sieht er noch nichts - Gnadenfrist, in Sekunden.
@export_range(0.0, 2.0, 0.05) var react_time := 0.25
## Schneller als das, in Pixeln pro Sekunde, und er merkt es, wenn er wach ist.
@export_range(0.0, 100.0, 1.0) var still_speed := 8.0
## Schneller als das macht man Lärm, ausser man schleicht.
@export_range(0.0, 200.0, 1.0) var loud_speed := 12.0
## So viel schneller ist sein Schlaf bei Lärm vorbei; 1: Lärm stört ihn nicht.
@export_range(1.0, 20.0, 0.1) var noise_factor := 2.5
