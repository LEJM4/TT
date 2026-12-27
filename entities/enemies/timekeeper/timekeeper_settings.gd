class_name TimekeeperSettings
extends EnemyStats
## TimekeeperSettings - Bauplan der Werte-Datei für den Taktgeber (L4c): data/enemies/timekeeper.tres.
##
## Gekämpft wird in Runden. Wo eine Liste steht, gilt der erste Eintrag für die erste Runde, der
## zweite für die zweite und so weiter; sind es mehr Runden als Einträge, gilt der letzte.
## Sein Leben in der ersten Runde steht in data/enemies/timekeeper_health.tres.

@export_group("Runden")
## So viel mehr Leben hat er in jeder Runde.
@export var extra_health: Array[float] = [0.0, 24.0, 48.0]

@export_group("Takt")
## Von Tick bis Tack: So lange leuchtet ein Feld, bevor es einschlägt, in Sekunden.
@export var tick_time: Array[float] = [1.35, 1.2, 1.1]
## Bei half so viel länger, denn dort ist der Weg hinaus am weitesten, in Sekunden.
@export_range(0.0, 3.0, 0.05) var half_extra := 0.3
## Von Tack bis zum nächsten Tick, in Sekunden.
@export var pause_time: Array[float] = [1.0, 0.85, 0.75]
## So viele Felder leuchten auf, wenn er zielt.
@export var fields: Array[int] = [3, 4, 5]
## Was er schlägt, der Reihe nach und dann von vorn: aim - dorthin, wo jemand steht, und noch
## einige; other - jedes zweite Feld, danach die übrigen; half - ein halbes Zifferblatt; round -
## einmal reihum.
@export var tunes: Array[PackedStringArray] = [["aim"], ["aim", "aim", "other", "other"], ["aim", "other", "other", "half", "aim", "round"]]
## Beim Reihum schlägt es im nächsten Feld so viel später ein, in Sekunden.
@export_range(0.02, 2.0, 0.01) var round_step := 0.17
## So viele Felder schlagen beim Reihum ein.
@export_range(1, 12) var round_fields := 9

@export_group("Zeiger")
## So lange braucht der Minutenzeiger für eine Runde, in Sekunden.
@export var hand_turn: Array[float] = [9.5, 8.0, 7.0]
## Ab dieser Runde läuft er mal so, mal andersherum: Er wechselt nach jedem Durchgang. 1 ist die erste.
@export_range(1, 9) var hand_turns_from := 2
## Ab dieser Runde fegt auch der Stundenzeiger, gegen den Minutenzeiger.
@export_range(1, 9) var hour_hand_from := 3
## So lange braucht er für eine Runde, in Sekunden.
@export_range(0.5, 60.0, 0.5) var hour_hand_turn := 13.0

@export_group("Tür")
## Fällt seine Tür nach einem Stun zu, schubst sie alle weg, die näher sind, in Pixeln.
@export_range(0.0, 200.0, 1.0) var slam_distance := 32.0
## So weit, in Pixeln.
@export_range(0.0, 200.0, 1.0) var slam_push := 30.0
## So lange dauert das, in Sekunden.
@export_range(0.05, 1.0, 0.01) var slam_time := 0.18
## So lange, bevor sie zufällt, zittert er, in Sekunden.
@export_range(0.0, 3.0, 0.05) var shake_time := 0.6


## Der Eintrag einer Liste für diese Runde, ab 0 gezählt.
static func at(list: Array, round_index: int, fallback: Variant) -> Variant:
	if list.is_empty():
		return fallback
	return list[clampi(round_index, 0, list.size() - 1)]
