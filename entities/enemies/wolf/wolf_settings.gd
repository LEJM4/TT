class_name WolfSettings
extends Resource
## WolfSettings - Werte für den Wolf, der nachts zum Werwolf wird (T2).
##
## Die Werte stehen in data/enemies/wolf.tres: beide Bilder, der Wolf am Tag, die
## Verwandlung und der Hinweis, wenn der Fluch bricht. Der Werwolf hat wie jeder
## Gegner eigene Werte-Dateien daneben: werewolf.tres (Tempo, Zeiten),
## werewolf_health.tres (Leben), werewolf_perception.tres (Sehen und Hören),
## werewolf_bite.tres (Biss) und werewolf_attack.tres (Pause nach dem Biss).
## Abstände in Kacheln (1 Kachel = 16 Pixel), Tempo in Pixeln pro Sekunde - die
## Spielfigur geht 80.
## Ändern: die .tres-Datei im Dateisystem doppelklicken und im Inspektor anpassen.

@export_group("Bild")
## Skin am Tag: der Wolf.
@export var wolf_skin: CharacterSkin
## Skin in der Nacht: der Werwolf.
@export var werewolf_skin: CharacterSkin

@export_group("Wolf am Tag")
## Tempo beim Umherstreifen.
@export var wander_speed := 25.0
## So weit liegt das nächste Ziel beim Streifen höchstens entfernt, in Kacheln.
## Ohne Revier streift er höchstens so weit um seinen Startpunkt.
@export var wander_tiles := 4.0
## So lange wartet er an einem Ziel mindestens, in Sekunden.
@export var wander_wait_min := 1.0
## So lange wartet er an einem Ziel höchstens, in Sekunden.
@export var wander_wait_max := 3.0
## Kommt ihm eine Spielfigur näher als das, weicht er aus, in Kacheln.
@export var keep_away_tiles := 3.0
## Erst ab diesem Abstand streift er wieder, in Kacheln - etwas mehr als
## keep_away_tiles, damit er nicht hin und her zappelt.
@export var calm_tiles := 4.0
## Tempo beim Ausweichen.
@export var evade_speed := 70.0

@export_group("Verwandlung")
## So lange dauert die Verwandlung, in Sekunden. Er steht still und ist nicht zu treffen.
@export var transform_time := 1.5
## So oft wechselt das Bild während der Verwandlung zwischen beiden Gestalten - immer schneller.
@export_range(0, 40) var transform_flickers := 9
## So weit zittert er während der Verwandlung, in Pixeln. 0: gar nicht.
@export_range(0.0, 3.0, 1.0) var transform_shake := 1.0

@export_group("Fluch")
## Überschrift des Hinweises oben in der Mitte, wenn der Fluch bricht.
@export var cure_notice_kind := "Werwolf"
## Text des Hinweises. Ohne ß, Gedankenstrich und unteres Anführungszeichen - die
## Schrift hat sie nicht. Leer: kein Hinweis.
@export var cure_notice_title := "Der Fluch ist gebrochen"
