class_name ChargeStats
extends Resource
## ChargeStats - Werte für den Ansturm eines Gegners (L1c): Vorwarnung, Anlauf, Tempo,
## Lenken, Strecke, Schaden, Rückstoß und wie lange er nach einem Aufprall benommen ist.
##
## Werte-Datei für das Angriffs-Modul EnemyChargeAttack. Wann er angreift - freie
## Sicht, Verschnaufen danach -, steht wie bei jedem Angriff in EnemyAttackStats.
## Beispiele: data/enemies/wild_boar_charge.tres (Wildschwein), bat_dive.tres
## (Sturzflug der Fledermaus).
## Abstände stehen in Kacheln (1 Kachel = 16 Pixel der Grafik), Tempo in Pixeln pro
## Sekunde - so lässt es sich mit der Spielfigur vergleichen (Gehen 80, Sprinten 130).
## Ändern: die .tres-Datei im Dateisystem doppelklicken und im Inspektor anpassen.

@export_group("Abstand")
## So nah muss die Figur sein, damit er losstürmt, in Kacheln - beim Wildschwein der
## Abstand, ab dem sie ihm "zu nah" ist.
@export var reach_tiles := 3.0
## So weit läuft er bei jedem Ansturm, vom Loslaufen bis zum Endpunkt, in Kacheln -
## der Anlauf zählt mit. Den Endpunkt errechnet er beim Loslaufen; weicht die Figur
## aus, läuft er bis dorthin. Trifft er sie, endet der Ansturm bei ihr; ein Fels, eine
## Wand oder der Rand seines Reviers halten ihn vorher auf.
@export var run_tiles := 8.0

@export_group("Ablauf")
## So lange steht er vorher, dreht sich zur Figur und zittert - die Vorwarnung -, in Sekunden.
@export var windup_time := 0.4
## So weit zittert er dabei hin und her, in Pixeln. 0: gar nicht.
@export_range(0.0, 3.0, 1.0) var windup_shake := 1.0
## Anlauf: So weit läuft er erst im Trab los, bevor er losstürmt, in Kacheln.
## 0: Er stürmt sofort mit vollem Tempo los.
@export_range(0.0, 2.0, 0.125) var runup_tiles := 0.0
## Tempo beim Anlauf, in Pixeln pro Sekunde.
@export var runup_speed := 50.0
## Tempo beim Ansturm, in Pixeln pro Sekunde.
@export var speed := 190.0
## So lange kann er nach einem Ansturm nicht wieder losstürmen, in Sekunden. Die Zeit
## läuft ab dem Ende des Ansturms, das Verschnaufen (recover_time) zählt mit.
@export var cooldown := 1.8

@export_group("Lenken")
## Sichtfeld beim Ansturm, ganzer Winkel in Grad: Solange die Figur darin ist, lenkt
## er nach - der Endpunkt wandert mit. Verlässt sie es, lenkt er nicht mehr und rennt
## geradeaus bis zum Endpunkt - ins Leere. 0: Er lenkt nie.
@export_range(0.0, 180.0, 1.0) var steer_angle := 0.0
## So schnell lenkt er höchstens nach, in Grad pro Sekunde - eine leichte Korrektur.
@export var steer_rate := 90.0

@export_group("Treffer")
## Schaden, wenn er die Figur trifft. 20 sind ein Herz.
@export var damage := 10.0
## Rückstoß: So weit stößt ein Treffer die Figur weg, in seine Laufrichtung, in Kacheln.
## 0: kein Rückstoß. Schieben lässt sich nur, wer den Baustein Knockback hat.
@export var knockback_tiles := 0.0
## So lange dauert der Rückstoß, in Sekunden.
@export var knockback_time := 0.2
## So lange ist er nach einem Aufprall an Fels, Baum oder Wand benommen, in Sekunden.
## 0: Er prallt ab, ohne benommen zu sein.
@export var daze_time := 2.5
