class_name MissionWindowSettings
extends Resource
## MissionWindowSettings - die Werte des Missionsfensters auf M (Nachbesserung von L1a).
##
## Benutzt von MissionWindow; die Datei liegt unter data/ui/mission_window.tres.

## So viele Pixel blättern W, S und die Pfeiltasten.
@export_range(4, 96, 1) var scroll_step := 24
## Erfüllte Missionen erscheinen so blass (1 = gar nicht).
@export_range(0.2, 1.0, 0.05) var done_alpha := 0.6
