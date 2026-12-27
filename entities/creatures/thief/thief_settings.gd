class_name ThiefSettings
extends Resource
## ThiefSettings - Bauplan einer Werte-Datei für einen Dieb (L3a): data/creatures/baby_dragon.tres.

@export_group("Beute")
## Was er stiehlt, das Liebste zuerst.
@export var wanted: Array[ItemData] = []
## So viel nimmt er höchstens auf einmal.
@export_range(1, 99, 1) var steal_amount := 2
## Erst ab so vielen Stück lohnt es sich für ihn.
@export_range(1, 99, 1) var min_amount := 1
## Verschwindet er mit der Beute, wenn er sie heimbringt und kein Nest hat (L3c)? So der
## Babydrache in der Küche: Was er hinausträgt, ist weg. Aus: Er legt sie auf den Boden.
@export var vanish_with_loot := false

@export_group("Bemerken")
## So weit sieht er eine Figur, die etwas für ihn hat, in Kacheln.
@export_range(1.0, 40.0, 0.5) var notice_tiles := 6.0
## Hat jemand im Revier etwas für ihn, fliegt er mit dieser Wahrscheinlichkeit als
## Nächstes in dessen Nähe; 0: nur aus Zufall.
@export_range(0.0, 1.0, 0.05) var lure_chance := 0.8
## So lange zögert er, bevor er losfliegt, in Sekunden.
@export_range(0.0, 5.0, 0.05) var windup_time := 0.7
## So lange jagt er höchstens, in Sekunden.
@export_range(0.5, 20.0, 0.5) var chase_time := 3.0
## Pause nach einem Versuch, der danebenging, in Sekunden.
@export_range(0.0, 60.0, 0.5) var miss_pause := 5.0
## Näher als so viele Pixel an der Figur greift er zu.
@export_range(2.0, 40.0, 1.0) var grab_distance := 9.0

@export_group("Fliegen")
## Tempo beim Umherstreifen, in Pixeln pro Sekunde.
@export_range(5.0, 300.0, 1.0) var roam_speed := 42.0
## Tempo beim Anflug auf die Figur. Sprinten ist schneller.
@export_range(5.0, 300.0, 1.0) var swoop_speed := 112.0
## Tempo mit Beute - langsamer als eine laufende Figur, damit man ihn einholt.
@export_range(5.0, 300.0, 1.0) var carry_speed := 68.0
## Tempo auf der Flucht nach einem Treffer.
@export_range(5.0, 300.0, 1.0) var flee_speed := 105.0
## So hoch schwebt er, in Pixeln.
@export_range(0.0, 40.0, 0.5) var hover_height := 11.0
## So weit wippt er dabei auf und ab, in Pixeln.
@export_range(0.0, 10.0, 0.5) var bob_height := 2.0
## So oft wippt er, in Schwüngen pro Sekunde.
@export_range(0.1, 10.0, 0.1) var bob_rate := 1.6

@export_group("Pausen")
## Zwischen zwei Flügen schwebt er so lange auf der Stelle: mindestens, in Sekunden.
@export_range(0.0, 20.0, 0.1) var hover_min := 0.6
## Höchstens so lange, in Sekunden.
@export_range(0.0, 20.0, 0.1) var hover_max := 2.2
## So lange trudelt er nach einem Treffer, in Sekunden.
@export_range(0.0, 5.0, 0.05) var daze_time := 0.8
## So lange bleibt er im Nest, wenn er Beute gebracht hat, in Sekunden.
@export_range(0.0, 300.0, 1.0) var rest_time := 12.0
## So lange schmollt er dort nach einem Treffer, in Sekunden.
@export_range(0.0, 300.0, 1.0) var sulk_time := 25.0
