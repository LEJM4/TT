class_name AdminModeSettings
extends Resource
## AdminModeSettings - Werte-Datei des Admin-Modus (27.12.2026): data/player/admin_mode.tres.

## Faktor auf Laufen, Sprinten und Schleichen.
@export_range(1.0, 5.0, 0.1) var speed_factor := 2.5
## Faktor auf Anlauf und Bremsen. Größer als speed_factor, damit sie trotz des Tempos dort stehen bleibt,
## wo man loslässt.
@export_range(1.0, 20.0, 0.5) var grip_factor := 10.0
## Beim Gleiten bleibt die Mitte der Figur so viele Pixel innerhalb der Räume des Levels.
@export_range(0.0, 32.0, 1.0) var room_margin := 2.0


## Die Werte der Figur, nur schneller; Sprinten kostet nichts. Die Werte-Datei selbst bleibt, wie sie ist.
func faster(normal: MovementStats) -> MovementStats:
	var result := normal.duplicate() as MovementStats
	result.walk_speed *= speed_factor
	result.sprint_speed *= speed_factor
	result.sneak_speed *= speed_factor
	result.acceleration *= grip_factor
	result.friction *= grip_factor
	result.sprint_cost_per_second = 0.0
	return result
