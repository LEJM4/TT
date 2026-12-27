class_name AdminWindowSettings
extends Resource
## AdminWindowSettings - Werte-Datei des Admin-Fensters (27.12.2026): data/ui/admin_window.tres.

## So viel schneller läuft das Spiel, solange man T hält.
@export_range(1.0, 8.0, 0.5) var time_lapse := 4.0
## Diese Level stehen nicht zur Wahl, etwa "future", solange es nur ein Platzhalter ist.
@export var hidden_levels: Array[String] = []
## Was "Alles frei, Waffen, Münzen" ins Inventar legt, etwa data/loot/debug_items.tres.
@export var test_items: LootTable
## Schaden, mit dem "Gegner hier besiegen" jeden Gegner im Raum trifft.
@export_range(1.0, 99999.0, 1.0) var defeat_damage := 9999.0
## Wer gerade nicht zu treffen ist, fällt innerhalb dieser Zeit, in Sekunden.
@export_range(0.0, 60.0, 1.0) var defeat_time := 15.0
## Beim Sprung zum nächsten Ziel steht die Figur so weit daneben, in Pixeln - davor, damit E gleich wirkt.
@export var goal_offset := Vector2(0.0, 16.0)
