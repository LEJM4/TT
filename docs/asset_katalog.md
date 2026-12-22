# Grafik-Katalog – Ninja Adventure Asset Pack

Stand: 22.12.2026 · erstellt aus der Dateiliste (Namen und Pixelgrößen) · **vom 16.11. bis 22.12.2026 teilweise am Bild geprüft** – siehe „Prüfstand am Bild“ am Ende · eigene Grafik des Nutzers unter „Eigene Testgrafik“ und „Eigene Grafik – Natur der Steinzeit“, seit C4 dort auch zwei Symbole von Claude

- Quelle: https://pixel-boy.itch.io/ninja-adventure-asset-pack – Lizenz CC0
- Ablage im Projekt: `assets/ninja_adventure/` (alle Pfade unten sind relativ dazu)
- Umfang: 2.234 Dateien – 1.915 PNG, 128 GIF (nur Vorschauen), 147 WAV, 41 OGG, 1 TTF
- Stil: Pixelart in Draufsicht, Grundraster 16 × 16 Pixel

**Lesehilfe:** „4 × 4 à 16“ heißt 4 Spalten × 4 Zeilen, jedes Bild 16 × 16 Pixel.
Ein ⚠ markiert eine Annahme, die nur aus den Maßen abgeleitet ist. „Geprüft“ heißt: Claude hat das Bild vergrößert angesehen; „gesichtet“ heißt: Inhalt grob angesehen, Einzelheiten offen.

## Überblick

| Bereich | Ordner | Anzahl | Grundmaß |
| --- | --- | --- | --- |
| Figuren | `Actor/Character/` | 92 | 16 × 16 je Bild |
| Animierte Hauptfigur | `Actor/CharacterAnimated/` | 1 Figur, 5 Waffen | 32 × 32 je Bild |
| Monster | `Actor/Monster/` | 66 | 16 × 16 je Bild |
| Bosse | `Actor/Boss/` | 20 | 40 bis 96 je Bild |
| Tiere | `Actor/Animal/` | 26 | meist 16 × 16 je Bild |
| Kacheln | `Backgrounds/Tilesets/` | 23 Tilesets | 16 × 16 je Kachel |
| Animierte Kacheln | `Backgrounds/Animated/` | 9 Gruppen | meist 16 × 16 |
| Effekte | `FX/` | 75 Bilder | Streifen |
| Gegenstände | `Items/` | 140 Bilder | bis 16 × 16 |
| Oberfläche | `Ui/` | 359 Bilder | gemischt |
| Ton | `Audio/` | 41 Musik, 147 Geräusche | OGG, WAV |

## Figuren – `Actor/Character/<Name>/`

Jede Figur hat ein Gesamtblatt, dieselben Animationen einzeln und ein Porträt.

| Datei | Größe | Aufteilung | Inhalt |
| --- | --- | --- | --- |
| `SpriteSheet.png` | 64 × 112 | 4 × 7 à 16 | alles in einem Blatt: Zeilen 1–4 Laufen, 5 Angriff, 6 Sprung, 7 Tod, Gegenstand und zwei Sonderposen – geprüft |
| `SeparateAnim/Walk.png` | 64 × 64 | 4 × 4 à 16 | Laufen: 4 Blickrichtungen × 4 Bilder – geprüft |
| `SeparateAnim/Idle.png` | 64 × 16 | 4 × 1 à 16 | Stehen: ein Bild je Blickrichtung |
| `SeparateAnim/Attack.png` | 64 × 16 | 4 × 1 à 16 | Angriff: ein Bild je Blickrichtung |
| `SeparateAnim/Jump.png` | 64 × 16 | 4 × 1 à 16 | Sprung: ein Bild je Blickrichtung |
| `SeparateAnim/Dead.png` | 16 × 16 | 1 Bild | Tod |
| `SeparateAnim/Item.png` | 16 × 16 | 1 Bild | Gegenstand hochhalten |
| `SeparateAnim/Special1.png`, `Special2.png` | 16 × 16 | je 1 Bild | Sonderposen |
| `Faceset.png` | 38 × 38 | 1 Bild | Porträt für Dialoge |

Die vier Spalten sind die Blickrichtungen, von links: unten, oben, links, rechts – geprüft am 16.11.2026 an NinjaGreen und Caveman.

Am 17.11.2026 an `Caveman/SeparateAnim/` gemessen: Die Figur steht unten im Bild, die Füße in Zeile 15 (von 0 gezählt), 13 bis 14 Pixel breit. Daraus ist der Probe-Skin `data/skins/caveman.tres` gebaut.

Am 18.11.2026 für den Vorschlag zu M13 angesehen: `Caveman` (hellhäutig, orange) und `Caveman2` (braun) haben dieselben Blätter in `SeparateAnim/` – Idle 64 × 16, Walk 64 × 64, Attack 64 × 16 (ein Schlag mit der Faust), Dead 16 × 16 –, ohne Waffe in der Hand. `Cavegirl` trägt grünes Haar, `CaveLion` ein Löwenfell. Eingebaut mit M13: `Caveman2` als erster Gegner, Skin `data/skins/caveman_brown.tres` – er unterscheidet sich so vom Probe-Skin der Spielfigur.

Am 18.11.2026 für M14 geprüft: `Cavegirl` hat dieselben Blätter wie `Caveman` – Idle, Walk, Attack, Dead –, die Füße in Zeile 15. Ihr `Attack.png` zeigt einen Wurf mit vorgestrecktem Arm. Eingebaut mit M14 als Steinwerferin, Skin `data/skins/cavegirl.tres`; `Attack.png` dient dort als Wurf (`shoot`).

**Nach Thema**

- **Steinzeit:** Caveman, Caveman2, Cavegirl, Cavegirl2, CaveLion, CaveLion2
- **Antike, Orient:** GladiatorBlue, RedGladiator, Sultan, Sultan2
- **Mittelalter:** Knight, KnightGold, Noble, Princess, Hunter, Monk, Monk2, Shaman, ShamanLion, SorcererBlack, SorcererOrange, Skeleton, SkeletonDemon, Vampire
- **Dorfbewohner:** Villager, Villager2 bis Villager6, Village6, Boy, Child, Woman, OldWoman, OldMan, OldMan2, OldMan3, ManGreen
- **Japan:** NinjaBlue, NinjaBlue2, NinjaBomb, NinjaDark, NinjaEskimo, NinjaFire, NinjaGray, NinjaGreen, NinjaLeaf, NinjaMageBlack, NinjaMageOrange, NinjaMasked, NinjaRed, NinjaRed2, NinjaThunder, NinjaWater, NinjaYellow, RedNinja3, Samurai, SamuraiBlue, SamuraiRed, Master, Tengu, Tengu2, FighterRed, FighterWhite
- **Modern, Zukunft:** RobotGreen, RobotGrey, RobotCamouflage, CamouflageGreen, CamouflageRed, Inspector
- **Fabelwesen und Sonstige:** DemonGreen, DemonRed, EggBoy, EggGirl, Eskimo, Flam, GoldStatue, Statue, GreenPig, Pig, Lion, LionBoy, LionOrange, LionYellow, MaskFrog, MaskRacoon, MaskGoldRacoon, Monkey, MonkeyBoxerBlue, MonkeyBoxerRed, Spirit

**Abweichungen**

- `Child` und `OldWoman`: nur `SpriteSheet.png` mit 64 × 32, kein `SeparateAnim/`
- `NinjaFire`, `NinjaLeaf`, `NinjaThunder`, `NinjaWater`: kein `SeparateAnim/Idle.png`
- `MaskFrog`: `Dead14.png` liegt neben dem Gesamtblatt, `SeparateAnim/Dead.png` fehlt
- `SamuraiRed`: das Gesamtblatt heißt `redsamurai.png`
- `ManGreen`: das Porträt heißt `Faceset1.png`
- `Cavegirl2`: Porträt 37 × 38

Am 18.11.2026 für den Vorschlag zu M15 die Porträts angesehen: `Shaman` trägt eine Totenkopf-Maske und Fell – passend zur Steinzeit –, `ShamanLion` dasselbe mit Löwenfell; dazu OldMan, OldMan2, OldMan3, Monk, Master, Villager, CaveLion, CaveLion2, Cavegirl2 und Caveman. Alle Porträts sind 38 × 38 und passen genau in das Porträt-Feld von `Ui/Dialog/DialogBoxFaceset.png`. Eingebaut mit M15 am 21.11.2026: `Shaman` als Schamane und `CaveLion` – ein Jäger mit Löwenfell über dem Kopf – als NPC, der nur Auskunft gibt; beide mit `SeparateAnim/Idle.png` 64 × 16 und `Walk.png` 64 × 64 im selben Raster wie `Caveman` und mit ihrem `Faceset.png` als Porträt im Dialog.

Am 22.11.2026 für M17 geprüft: `Cavegirl2` trägt violettes Haar mit einem Knochen darin und hat dieselben Blätter wie `Cavegirl` – `SeparateAnim/Idle.png` 64 × 16, `Walk.png` 64 × 64, die Füße in Zeile 15. Ihr `Faceset.png` ist 37 × 38; im 38 Pixel breiten Porträt-Feld des Dialogfensters zieht Godot es um 1 Pixel in die Breite – am Bild kaum zu sehen. Eingebaut mit M17 als Sammlerin, Skin `data/skins/cavegirl2.tres`, Porträt im Sprecher `data/dialogs/speakers/gatherer.tres`.

Am 19.12.2026 für N2 geprüft: `CaveLion2` hat dieselben Blätter wie `CaveLion` – `SeparateAnim/Idle.png` 64 × 16, `Walk.png` 64 × 64, Attack, Jump 64 × 16, Dead, Item, Special1 und Special2 16 × 16 –, im selben Raster wie `Caveman`. Sein Löwenfell ist orange, Gesicht und Arme sind blaugrau; `CaveLion` trägt ein rotes Fell, sein Gesicht ist grün. Eingebaut mit N2 als Statist der Sippe, Skin `data/skins/cave_lion2.tres` – wie `cave_lion.tres`, mit den Blättern von `CaveLion2`. Ebenfalls seit N2 trägt ein Statist `Caveman` – kahl, mit oranger Haut – mit dem Probe-Skin `data/skins/caveman.tres`. Beide in Godot unter Xvfb im Lager der Testkammer angesehen, tags und nachts.

## Animierte Hauptfigur – `Actor/CharacterAnimated/NinjaGreen/`

Die einzige Figur mit vollem Bewegungsumfang – seit A1 die Spielfigur. Am 22.12.2026 gemessen: In `Idle.png` und `Walk.png` ist die Figur sichtbar höchstens 15 × 16 Pixel groß, in Bildern von 32 × 32.
Gesamtblatt `SpriteSheet.png` mit 256 × 544; einzeln unter `Separate/`:

| Datei | Größe | Aufteilung à 32 | Nutzen im Spiel |
| --- | --- | --- | --- |
| `Idle.png` | 128 × 128 | 4 × 4 | Stehen |
| `Walk.png` | 128 × 128 | 4 × 4 | Laufen |
| `Attack.png` | 128 × 128 | 4 × 4 | Nahkampf |
| `Roll.png` | 128 × 96 | 4 × 3 | Dash |
| `Push.png` | 128 × 128 | 4 × 4 | Kisten schieben |
| `Jump.png` | 96 × 128 | 3 × 4 | Sprung |
| `Hit.png` | 128 × 64 | 4 × 2 | Treffer |
| `Dead.png` | 32 × 64 | 1 × 2 | Tod |
| `Item.png` | 32 × 64 | 1 × 2 | Gegenstand hochhalten |
| `Pickup.png` | 32 × 64 | 1 × 2 | Aufheben |
| `Climb.png` | 32 × 128 | 1 × 4 | Klettern |
| `Swim.png` | 128 × 128 | 4 × 4 | Schwimmen |

Waffen dazu in `Actor/CharacterAnimated/Weapon/`: `Axe.png`, `Hammer.png`, `Katana.png`, `Net.png`, `Pickaxe.png`, je 256 × 256.
Geprüft am 16.11.2026: Jedes Bild ist 32 × 32. Bei Blättern mit vier Spalten sind die Spalten die Blickrichtungen – unten, oben, links, rechts –, die Zeilen die Bilder der Animation. `Katana.png` hat 4 × 4 Bilder à 64 im Raster von `Attack.png`. ⚠ Wie die Waffe über der Figur liegt, zeigt erst Godot.

Am 17.11.2026 gemessen und gelesen:

- Die Figur steht mittig im 32er-Bild, gut 15 Pixel breit und hoch; die Füße liegen in Zeile 23 (von 0 gezählt). `Dead.png` zeigt sie liegend, `Roll.png` als Kugel.
- `Attack.png`: Zeile 1 Ausholen, Zeile 2 Schlag, Zeilen 3 und 4 gleich – das Nachschwingen.
- Bildzeiten laut den Vorschau-GIFs in `Preview/`: Stehen 200 ms, Laufen 150 ms, Rolle 60 ms, Treffer 100 bis 200 ms, Tod 200 ms je Bild; der Angriff 200, 60, 60 und 100 ms – Ausholen, Schlag, zweimal Nachschwingen. Die Vorschau zeigt dazu eine Axt und einen Hieb-Effekt.
- Eingebaut mit A1 über den Skin `data/skins/ninja_green.tres`: Idle, Walk, Attack, Roll, Hit, Dead.

## Monster – `Actor/Monster/<Name>/`

66 Monster. Blatt mit 64 × 64 = 4 × 4 à 16: Spalten = Blickrichtungen wie bei den Figuren, Zeilen = 4 Laufbilder – geprüft an Slime, am 17.11.2026 auch an BambooYellow; dazu `Faceset.png` mit 38 × 38.
`BambooYellow` ist eine orange Fassung von `Bamboo` im gleichen Raster; beide füllen das 16er-Bild bis zur Unterkante. Eingebaut mit A1 als Bild der Übungspuppen: `data/skins/bamboo_yellow.tres` und `bamboo.tres`.
Das Blatt heißt `SpriteSheet.png` oder wie das Monster (`Beast.png`, `Slime.png`, `mushroom.png` …).
Ausnahme `Bear`, am 02.12.2026 vergrößert angesehen: rotbrauner Bär im Raster 4 × 4 à 16, aber die Spalten stehen in der Reihenfolge unten, links, oben, rechts – `Racoon` und `Slime` halten sich an die übliche. Als Skin bräuchte der Bär eine umgestellte Kopie des Blatts oder eine Erweiterung von `SkinAnimation`. Noch nicht eingebaut: Der Begleiter Bär aus L1a ist ein Platzhalter, bis der Nutzer seine Grafik bringt.
Am 11.12.2026 für den Vorschlag L1c vergrößert angesehen: `BlueBat/SpriteSheet.png` und `YellowsBat/SpriteSheet.png` im üblichen Raster 4 × 4 à 16 – Fledermäuse mit Flügelschlag, blau und gelb –, vorgesehen für die Fledermäuse in C3; `Snake/Snake.png` 64 × 64 – eine rote Kobra mit hellem Kopf, vier Richtungen –; `Lizard/Lizard.png` 64 × 64 – eine grüne Echse mit Schädelmaske. Schlange und Echse sind nicht verwendet. Am 12.12.2026 gemessen und mit C3 eingebaut: `BlueBat/SpriteSheet.png` als Fledermaus, `data/skins/bat.tres` – Spalten unten, oben, links, rechts wie üblich, je vier Bilder Flügelschlag; das Bild füllt die Zelle fast ganz, 16 Pixel breit und 15 bis 16 hoch. `offset` (0, −12), damit sie über ihrem Schatten fliegt. Ein Bild einer hängenden Fledermaus gibt es nicht; beim Hängen schlägt sie langsam mit den Flügeln. Seit dem zweiten Test am 12.12.2026 zurückgestellt: Die Fledermäuse stehen in keinem Level mehr, Skin und Szene bleiben.
`Beast2`, am 10.12.2026 vergrößert angesehen: graugrünes Ungeheuer mit hellen Stacheln und weißen Augen im üblichen Raster 4 × 4 à 16, das Bild bis zur Unterkante gefüllt; `Beast` gleich aufgebaut, in Rot. Eingebaut mit T2 als Platzhalter für den Werwolf: `data/skins/werewolf.tres` – Stehen das erste Bild je Richtung, Laufen 4 à 8/s. Nachts ist er dunkel, im Schein der Figur gut zu sehen.

Axolot, AxolotBlue, Bamboo, BambooYellow, Bear, Beast, Beast2, BlueBat, Butterfly, ButterflyBlue, Cyclope, Cyclope2, Dragon, DragonYellow, Eye, Eye2, Fish, FishRed, Flam, Flam2, GoldRacoon, GreenOctopus, Grey Trex, HeartGreen, HeartRed, KappaGreen, KappaRed, LanternGreen, LanternRed, Larva, Larva2, Lizard, Lizard2, Mole, Mole2, Mollusc, Mollusc2, Mouse, MouseBlack, Mushroom, Mushroom2, Octopus, Octopus2, Owl, Owl2, Panda, Racoon, RedOctopus, Reptile, Reptile2, Skull, SkullBlue, Slime, Slime2, Slime3, Slime4, Snake, Snake2, Snake3, Snake4, SpiderRed, SpiderYellow, Spirit, Spirit2, TRex, YellowsBat

## Bosse – `Actor/Boss/<Name>/`

Jede Animation ist ein waagerechter Streifen. Die Bildgröße stammt aus der zugehörigen Vorschau-GIF, die Bildzahl aus Streifenbreite ÷ Bildbreite.

| Boss | Bild | Animationen (Bilder) |
| --- | --- | --- |
| DemonCyclop, DemonCyclop2 | 50 × 50 | Idle 5, Walk 6, Hit 3 |
| GiantFlam, GiantSpirit | 50 × 50 | Idle 5, Hit 3 |
| GiantBamboo, GiantBamboo2 | 62 × 62 | Idle 6, Walk 12, Attack 5, Charge 3, Hit 4 |
| GiantFrog, GiantFrog2 | 40 × 40 | Idle 5, Jump 6, Attack 3, Charge 7, Hit 3 |
| GiantRacoon, GiantRacoonGold | 60 × 60 | Idle 6, Jump 5, Attack 4, Charge 2 |
| GiantSlime, GiantSlime2 | 62 × 52 | Idle 5, Jump 13, Hit 5 |
| GiantBlueSamurai, GiantRedSamurai | 96 × 48, Angriff 96 × 96 | Idle 6, Walk 6, Hit 4, AttackLeft/Right 4, ChargeLeft/Right 3 |
| SquidGreen, SquidRed | 76 × 79 | Idle 4, Walk 4, Attack 6, AttackLoop 4, Shoot 5, Hit 4 |
| TenguRed | 82 × 82 | Idle 6, Walk 10, Attack 15, Trans 11, Hit 8 |
| TenguBlue | 68 × 68, Walk und Attack 82 × 82 | Idle 6, Walk 10, Attack 15, Trans 11, Hit 8 |
| DragonBlue, DragonGreen | Einzelteile | `Head` 44 × 46, `Body1` und `Body2` 31 × 27, `BodyEnd` 29 × 40, `Wing` 57 × 57 – ein Boss aus Gliedern |

Hinweis: Bei `GiantFrog` heißt die Datei `Idle40x40.png`, bei `GiantFrog2` `Idle.png`.

## Tiere – `Actor/Animal/<Name>/`

26 Tiere, meist mehrere Farben. Regelfall: `SpriteSheet<Farbe>.png` mit 32 × 16 = 2 Bilder à 16; dazu `Faceset<Farbe>.png` mit 38 × 38.

Cat, CatBlack, CatCyclop, CatOrange, CatWhite, Chicken, Cow, Dog, Dog2, DogBlack, DogOrange, DogYellow, Donkey, Fish, Frog, Hamster, Horse, Hyena, Lion, LionCub, Lioness, Monkey, Parrot, Pig, Racoon, WildBoar

Abweichende Maße (⚠ jeweils 2 Bilder nebeneinander): CatOrange 44 × 17, CatWhite 34 × 15, DogBlack 36 × 17 (am 10.12.2026 geprüft: 2 à 18 × 17, Blick nach rechts – Stehen und Laufen, die Pfoten in der letzten Zeile; eingebaut mit T2 als Platzhalter für den Wolf: `data/skins/wolf.tres`, nur von der Seite, nach links gespiegelt, `offset` (0, −3)), DogOrange 36 × 16, DogYellow 42 × 17, Hamster 30 × 13 bis 15, Hyena 28 × 13, WildBoar 34 × 16 (am 11.12.2026 geprüft: 2 à 17 × 16, Blick nach rechts – Stehen und Laufen, ein rotbraunes Wildschwein mit dunkler Mähne und hellem Hauer, die Hufe in Zeile 15; `SpriteSheetGray.png` derselbe in Graugrün; eingebaut mit C1 als Wildschwein: `data/skins/wild_boar.tres`, nur von der Seite, nach links gespiegelt, `offset` (0, −2)), Lion und Lioness 32 × 23.

Am 11.12.2026 für den Vorschlag L1c vergrößert angesehen: `Monkey/SpriteSheetBrown.png`, `SpriteSheetGrey.png` und `SpriteSheetBlack.png` im Regelmaß 32 × 16 – ein kleiner Affe von der Seite mit langem Schwanz, 2 à 16 × 16, Blick nach rechts; vorgesehen für den Affen in C3. Am 12.12.2026 gemessen und mit C3 eingebaut: `SpriteSheetBrown.png` als Affe, `data/skins/monkey.tres` – Bild 1 sitzend, der Schwanz links eingerollt, die Füße in Zeile 12; Bild 2 gestreckt, es endet in Zeile 10. Stehen ist Bild 1, der Wurf Bild 2; `offset` (−2, 1), weil der Körper rechts im Bild liegt; nach links gespiegelt. Zum Vergleich `Actor/Character/Monkey/` – ein Affenmensch mit gelbem Kamm im Raster der Figuren, `Attack.png` ein Stoß zur Seite –, als Tier zu groß.
Seitenansichten: Cow 48 × 16, Donkey und Horse 46 × 16, Lion und Lioness 60 × 16.

## Kacheln – `Backgrounds/Tilesets/`

Alle im 16er-Raster. Der Inhalt ist aus dem Namen geschlossen, außer wo „gesichtet“ steht.

| Datei | Größe | Kacheln | Inhalt laut Name |
| --- | --- | --- | --- |
| `TilesetNature.png` | 384 × 336 | 24 × 21 | Bäume, Felsen, Büsche – gesichtet; am 17.11.2026 geprüft, Zellen als (Spalte, Zeile): Bäume 32 × 32 bei (0,0) rund, (2,0) Tanne, (4,0) kahl, (6,0) mit Wurzeln; große Stümpfe 32 × 32 bei (0,8) braun und (2,8) orange; kleiner Stumpf (4,8), Holzklotz (5,8); Büsche (7,10) bis (9,11); Steine (7,12) blaugrün, (8,12) rund blau, (9,12) Eiszacken weiß-blau, (11,13) hell und rund, eher ein Schneeball; Schnee (10,12), (10,13). Für M9 genauer angesehen: braune Felsen 32 × 32 bei (15,10) und (15,12), klein bei (17,13), (18,13), (19,13); graugrüne Felsen 32 × 32 bei (15,14) und (15,16), klein bei (17,17), (18,17), (19,17) – sie passen zum Symbol `Items/Resource/Rock.png`; Kiesel in Zeile 18 ab (15,18); ein schmaler Baum in Spalte 13 von Zeile 16 bis 18, die Krone 24 Pixel breit und 4 Pixel über die Nachbarspalten, dazu ein fallender Stamm (14,17) und ein Stumpf mit Kerbe (14,18); große Bäume 48 × 48 bei (0,18) rosa, (3,18) grün, (6,18) weiß, (9,18) orange. Eingebaut mit M9: Baum (0,0) und Stumpf (2,8) in `data/skins/tree.tres`, Stein (17,17) in `rock.tres`. Am 28.11.2026 für M21 angesehen: (4,14) und (5,14) graugrüne Büsche mit roten und orangen Beeren, (6,14) derselbe Busch ohne Beeren – darunter in Zeile 15 braune Felsen mit Erz; eingebaut mit M21 als Beerenbusch, voll (4,14) und abgeerntet (6,14), in `data/skins/berry_bush.tres` |
| `TilesetRelief.png` | 320 × 192 | 20 × 12 | Klippen, Höhenstufen – gesichtet |
| `TilesetReliefDetail.png` | 192 × 192 | 12 × 12 | Details für Felsen |
| `TilesetFloor.png` | 352 × 417 | 22 × ⚠ 26 | Böden: Gras, Erde, Sand, Schnee – gesichtet; Höhe kein Vielfaches von 16 |
| `TilesetFloorB.png` | 176 × 112 | 11 × 7 | Böden |
| `TilesetFloorDetail.png` | 256 × 80 | 16 × 5 | Bodendetails – am 11.12.2026 vergrößert angesehen: oben Laub, Steinchen, eine weiße Blume (2, 0), gelbe Punkte, Äste, Knochen, ein Schädel; in Zeile 2 und 3 Gras und Kräuter, grün und weiß, darunter rote Blumen (5, 2). Eingebaut mit T3 als Platzhalter für Blumen: `world/flower/flower.tscn` (5, 2) und `flower_white.tscn` (2, 0). Am 18.12.2026 für C4 genauer angesehen, Zeile 0: (5, 0) bis (8, 0) Äste und Zweige als Bodendetail, (11, 0) und (12, 0) orange Scherben, (13, 0) ein Schädel, (14, 0) ein Knochen, (15, 0) ein runder Stein – kein Zahn, kein Fell |
| `TilesetField.png` | 80 × 240 | 5 × 15 | Felder |
| `TilesetWater.png` | 448 × 272 | 28 × 17 | Wasser, Ufer – am 28.11.2026 für M21 angesehen: oben links Becken mit sandigem Rand, ab Zeile 6 dieselben auf Gras; ein runder Teich auf Gras füllt 48 × 48 ab Pixel (0, 96), als 48er-Zelle (0,2) – eingebaut mit M21 als Quelle in `data/skins/water_spring.tres`; sein Gras hat die Farbe (173, 188, 58), daraus der Boden der Steinzeit |
| `TilesetHole.png` | 176 × 80 | 11 × 5 | Löcher, Gruben |
| `TilesetDesert.png` | 320 × 192 | 20 × 12 | Wüste |
| `tileset_camp.png` | 368 × 144 | 23 × 9 | Lager – geprüft am 10.12.2026 für T1: Zelte, Säcke, Fässer, Kessel; drei Feuerstellen 32 × 32 ab Pixel (160, 48) eckig mit Brett, (192, 48) Steinring mit Asche, (192, 80) Steinring mit aufgeschichtetem Holz – unangezündet; ein Pfosten mit Laterne 16 × 32 ab (96, 80). Eingebaut mit T1: (192, 80) als Lagerfeuer `world/campfire/`; seit C4 steht es auch in der Steinzeit. Am 18.12.2026 für C4 angesehen: ein gegerbtes Fell 32 × 32 ab (160, 80) – hellbraun mit dunkleren Streifen, drei Farben, ohne dunklen Rand –, links daneben ab (128, 80) ein helles, geflecktes Fell; Zelte aus Fellen und Schlafrollen. Als Symbol für den Fellumhang zu groß, auf 16 × 16 verkleinert nur ein Fleck – das Symbol ist deshalb gezeichnet, siehe „Eigene Testgrafik“ |
| `tileset_bed.png` | 224 × 192 | 14 × 12 | Betten |
| `TilesetHouse.png` | 528 × 368 | 33 × 23 | Häuser; Türen geprüft am 17.11.2026, Zellen als (Spalte, Zeile): Schiebetür (0,3), Gittertür mit Schloss (1,3), Holztür (2,3), Bogentür (8,3), dazu offene Türöffnungen (1,2) und (5,2) als Teil einer Hauswand; ein Eisenzaun mit Tor liegt in (9,10) bis (13,12). Eingebaut mit M8: Holztür (2,3) in `data/skins/door_wood.tres` |
| `TilesetTowers.png` | 384 × 96 | 24 × 6 | Türme |
| `TilesetVillageAbandoned.png` | 320 × 192 | 20 × 12 | verlassenes Dorf |
| `TilesetDungeon.png` | 192 × 64 | 12 × 4 | Dungeon – geprüft am 17.11.2026, Zellen als (Spalte, Zeile): Schlüsselloch-Block (0,0) und (1,0), roter Knopf oben (0,1) und gedrückt (1,1), Druckplatte oben (2,1) und gedrückt (3,1), Stacheln oben (4,1) und unten (5,1), Glasblöcke (0,2) und (1,2), Kugeln auf Sockeln (2,2) bis (7,2), Farbblöcke (0,3) und (1,3), leerer Sockel (2,3), Schalter rot (3,3) und blau (4,3), kleine Schalter (5,3) und (6,3), Kristall (7,3), Steinblock (8,3). Türen gibt es hier keine. Eingebaut mit M8: Druckplatte (2,1) und (3,1), Hebel (3,3) und (4,3). Am 21.11.2026 vergrößert angesehen: (3,2) graue, (4,2) blaue Kugel auf einem Sockel, der die ganze Zelle füllt; eingebaut mit M16 als Zeitanker – grau, bis man dort rastet, blau als Rückkehrpunkt. Am 22.11.2026 vergrößert angesehen: (7,3) ist ein weiß-grüner Kristall mit sechs Kanten auf einem Sockel; eingebaut mit M18 als Zeitsteuerung in der Zeitkapsel (`data/skins/time_console.tres`) |
| `TilesetElement.png` | 256 × 240 | 16 × 15 | einzelne Objekte: Kisten, Fässer, Möbel – gesichtet; am 17.11.2026 geprüft, Zellen als (Spalte, Zeile): Kiste (0,0), Topf (1,0), Fass offen (4,0), Truhe (3,1); Gittertor (1,11), Gitterzaun (2,11) bis (4,11), Zellentür (5,11), offene Luken mit Treppe (6,11) bis (9,11), Treppen (6,12) bis (9,12), geschlossene Luken (6,13) bis (9,13) – je in vier Farben. Eingebaut mit M8: Gittertor (1,11) in `data/skins/gate_bars.tres`; mit M9: Kiste (0,0) in `crate.tres`, Topf (1,0) in `pot.tres`; mit M17: die beige offene Luke mit Treppe (6,11) als Ausgang in `level_exit.tres`. Am 28.11.2026 für M21 angesehen: (5,0) dasselbe Fass wie (4,0), oben mit blauem Wasser; (0,2) ein Holzschild mit hellen Schriftzeilen; (2,6) eine blaugrüne Tafel. Eingebaut mit M21: das Fass als Kühlsystem der Zeitkapsel, leer (4,0) und gefüllt (5,0), in `cooling_system.tres`, das Schild (0,2) in `sign_post.tres` |
| `TilesetLogic.png` | 128 × 160 | 8 × 10 | geprüft am 17.11.2026: keine Spielobjekte, sondern Markierungen in acht Farben – Flächen, Schlüssel, Auge, Truhe, Fragezeichen, Kreuz, Buchstaben A bis D; wohl für den Leveleditor. Seit M20 ist das rote Kreuz (4,5) das Lösch-Symbol in der Spielstand-Auswahl, unter der Maus das weiße (7,5) – geprüft und eingebaut am 22.11.2026 |
| `Pipes.png` | 240 × 48 | 15 × 3 | Rohre |
| `Interior/TilesetInterior.png` | 256 × 320 | 16 × 20 | Möbel, Innenräume |
| `Interior/TilesetInteriorFloor.png` | 352 × 272 | 22 × 17 | Innenböden |
| `Interior/TilesetWallSimple.png` | 160 × 176 | 10 × 11 | Wände: vier Mauer-Rahmen – gesichtet |
| `Interior/Elements.png` | 144 × 48 | 9 × 3 | Kleinteile |

Fahrzeuge in `Backgrounds/Vehicles/`: `Boat.png` 80 × 32, `Crane.png` 33 × 36, `FishNet.png` und `FishNetFull.png` 33 × 25, `Sail.png` 30 × 43.

## Animierte Kacheln – `Backgrounds/Animated/`

| Ordner | Datei | Größe | Bilder |
| --- | --- | --- | --- |
| `Flag/` | `Flag<Farbe>16x16.png`, 8 Farben | 64 × 16 | 4 à 16 |
| `Plant/` | `SpriteSheet16x16.png` | 64 × 16 | 4 à 16 |
| `Water Ripples/` | `SpriteSheet16x16.png`, `SpriteSheetPurple.png` | 64 × 16 | 4 à 16 |
| `Waterfall/` | `TopSheet16x16.png`, `MiddleSheet16x16.png` | 80 × 16 | 5 à 16 |
| `Waterfall/` | `BottomSheet16x16.png` | 48 × 16 | 3 à 16 |
| `Conveyor Belt/` | `Left.png`, `Middle.png`, `Right.png` | 32 × 16 | 2 à 16 |
| `QuickSand/` | `QuickSand32x32.png` | 256 × 32 | 8 à 32 |
| `MillPropeller/` | `MillPropeller_A_64x64.png`, `_B_` | 256 × 64 | 4 à 64 |
| `WaterMill/` | `Watermill_A_34x36.png`, `_B_` | 102 × 36 | 3 à 34 × 36 |
| `Flower/` | `SpriteSheet16x16.png` | 20 × 8 | 2 à 10 × 8 – am 11.12.2026 angesehen: blasse, wehende Blümchen als Bodendetail |

## Effekte – `FX/`

| Ordner | Blätter | Größe | Bilder |
| --- | --- | --- | --- |
| `Attack/CircularSlash`, `Claw`, `ClawDouble`, `Cut`, `CutX`, `SlashCurved`, `SlashDoubleCurved` | `SpriteSheet.png` | 128 × 32 | 4 à 32 – am 18.11.2026 alle angesehen: `Claw` sind drei Krallenspuren, die von unten nach oben ziehen – dieselbe Lage im Bild wie `SlashCurved`; eingebaut mit M13 als Schlag des Gegners |
| `Attack/CutDouble` | `SpriteSheet.png` | 160 × 32 | 5 à 32 |
| `Smoke/Smoke` | `SpriteSheet.png` | 192 × 32 | 6 à 32 |
| `Magic/Circle` | `SpriteSheetOrange.png`, `SpriteSheetWhite.png` | 128 × 32 | 4 à 32 |
| `Magic/Circle` | `SpriteSheetSpark.png` / `SpriteSheetSpark2.png` | 192 × 32 / 160 × 32 | 6 / 5 à 32 |
| `Magic/Spirit` | `SpriteSheet.png`, `SpriteSheetBlue.png`, `SpriteSheetDouble.png` | 160 × 32 | 5 à 32 |
| `Elemental/Explosion` | `SpriteSheet.png` | 360 × 40 | 9 à 40 – geprüft am 17.11.2026: Blitz, Feuerball, Rauch, mittig im Bild |
| `Elemental/Ice` | `SpriteSheet.png` / `SpriteSheetB.png`, `SpriteSheetFlake.png` | 320 × 32 / 288 × 32 | ⚠ 10 / 9 à 32 |
| `Elemental/Rock` | `SpriteSheet.png`, `SpriteSheetB.png` | 420 × 30 | ⚠ 14 à 30 |
| `Magic/Aura` | `SpriteSheet.png` | 125 × 24 | ⚠ 5 à 25 × 24 |
| `Elemental/Flam`, `Plant`, `RockSpike`, `Thunder`, `Water`, `WaterPillar` | `SpriteSheet.png` | 200 × 30, 240 × 28 und 210 × 26, 540 × 48, 160 × 28, 440 × 33, 270 × 41 | ⚠ unklar |
| `Magic/Boost`, `Shield` | `SpriteSheet*.png` | 424 × 35, 144 × 26 | `Boost` am 22.11.2026 angesehen: ein Kraftschub um eine Figur – Funken fliegen heran, die Figur leuchtet weiß auf; die Bilder liegen ungleich breit im Streifen, das Vorschau-GIF hat 11 Bilder à 80 ms, das letzte 200 ms; ungenutzt. `Shield` ⚠ unklar, laut Vorschau-GIF 6 Bilder à 60 ms |
| `Magic/Spark` | `SpriteSheet.png` | 270 × 35 | 10 à 27 × 35 – goldenes Funkeln, großer Stern im dritten Bild; das Vorschau-GIF hat 10 Bilder à 0,1 s. Geprüft am 17.11.2026, eingebaut mit M10 als Funkeln beim Öffnen einer Truhe; seit M16 auch beim Rasten am Zeitanker und seit M18 an der Tür der bereiten Zeitkapsel (`data/effects/capsule_ready.tres`). Seit G2 am 28.11.2026 funkeln Zeitanker und Zeitkapsel auf Wunsch des Nutzers nicht mehr – nur noch die Truhen |
| `Smoke/SmokeCircular` | `SpriteSheet.png` | 240 × 14 | 8 à 30 × 14 – geprüft am 22.11.2026: ein brauner Staubring, der aus der Mitte flach auseinanderläuft und verweht; das Vorschau-GIF hat 8 Bilder à 60 ms. Eingebaut mit M18 als Staub bei der Landung der Zeitkapsel (`data/effects/capsule_dust.tres`); seit T2 auch am Ende der Verwandlung des Wolfs, mit 14 Bildern je Sekunde (`data/effects/wolf_transform.tres`); seit C1 beim Ansturm – hinter dem Gegner bei der Vorwarnung mit 12 Bildern je Sekunde (`data/effects/charge_windup.tres`), vor ihm beim Aufprall mit 16 (`charge_crash.tres`) |
| `Slash/` | `SpriteSheetArc.png`, `Circular`, `Multi`, `Slash01`, `Slash02`, `Slash03` | 228 × 34 bis 396 × 50 | ⚠ unklar |
| `Projectile/Kunai`, `Projectile/Shuriken` | `SpriteSheet.png` | 650 × 59, 690 × 54 | ⚠ unklar |

Geprüft am 16.11.2026: `Attack/SlashCurved`, `Attack/Cut`, `Smoke/Smoke` und `Magic/Circle/SpriteSheetWhite.png` – Bildzahl wie angegeben. Am 17.11.2026 für A2 Bild für Bild vermessen und eingebaut, Werte in `data/effects/`: `SlashCurved` – ein Bogen schwingt von unten über rechts nach oben um die Bildmitte, die Sichel liegt rechts davon in den Spalten 14 bis 31; `Cut` – ein schräger Schnitt mit Funken von links unten nach rechts oben, fast über das ganze Bild; `Smoke/Smoke` – eine Wolke wächst aus der unteren Mitte auf knapp 30 Pixel; `Circle/SpriteSheetWhite.png` – ein weißer Ring wächst von 10 auf 28 Pixel Durchmesser, mittig. Alle Bilder sind nicht leer.

**Geschosse** in `FX/Projectile/`: `Arrow.png` 13 × 5 (zeigt nach rechts – geprüft), `Kunai.png` 14 × 5 (zeigt nach rechts – geprüft am 17.11.2026), `BigKunai.png` 35 × 9, `Shuriken.png` und `ShurikenMagic.png` 32 × 16 (2 à 16; bei `Shuriken.png` zwei Drehbilder – geprüft am 17.11.2026), `BigShuriken.png` 46 × 23 (2 à 23), `Fireball.png`, `EnergyBall.png` und `SpriteSheetRock.png` 64 × 16 (4 à 16; `SpriteSheetRock.png` geprüft am 18.11.2026: vier Drehbilder eines großen Felsbrockens, fast 16 × 14 – als geworfener Stein zu groß), `BigEnergyBall.png` 96 × 24 (4 à 24), `CanonBall.png` 80 × 16 (5 à 16), `IceSpike.png` 144 × 10, `PlantSpike.png` 96 × 20.

**Partikel** in `FX/Particle/` als schmale Streifen: Bamboo, Clouds, Fire, Grass, Leaf, LeafPink, Rain, RainOnFloor, Rock, RockGray, Snow, Spark, Vase, Wood. Geprüft am 17.11.2026: Die meisten sind keine Animationen, sondern einzelne Bruchstücke nebeneinander – `Wood.png` 6 à 16, `Vase.png` 6 à 14, `Leaf.png` und `LeafPink.png` 6 à 12 × 7, `Grass.png` 6 à 12 × 13, `Rock.png` und `RockGray.png` 5 à 16, `Bamboo.png` 6 à 16; `Spark.png` sind 7 à 10 × 8 Funken von klein über groß zu klein. Geprüft am 10.12.2026: `Fire.png` sind 8 à 12 × 12 – eine Flamme von schmal und hoch über groß zu klein; Bild 3 bis 6 (Index 2 bis 5) ergeben eine lodernde Flamme. `FX/Elemental/Flam/` ist ein Feuerstoß wie eine Explosion, kein Feuer, das brennt. `AllPreview.png` zeigt alle zusammen. Eingebaut mit M9: `Vase.png`, `Wood.png`, `Leaf.png` und `RockGray.png` als Splitter in `data/effects/debris_*.tres` – `RockGray.png` ist beige und wird dort graugrün gefärbt –, `Spark.png` als Funke beim Abprallen in `data/effects/spark.tres`. Eingebaut mit M14: Bild 5 von `Rock.png` (Index 4) – ein runder orangefarbener Stein, etwa 10 × 10 Pixel – als geworfener Stein der Steinwerferin in `data/enemies/stone_thrower_throw.tres`. Seit M19 funkelt `Spark.png` auch an den Fundstücken, langsamer mit 12 Bildern je Sekunde (`data/effects/unlock_twinkle.tres`).

**Umgebung** in `FX/Environment/`: `Fog.png` 320 × 180, `Raylight.png` 216 × 102.

## Gegenstände – `Items/`

| Ordner | Inhalt |
| --- | --- |
| `Treasure/` | `LittleTreasureChest.png` 32 × 16 und `BigTreasureChest.png` 32 × 14 (je 2 Bilder: zu und offen – geprüft), `GoldKey.png`, `SilverKey.png`, `GoldCoin.png`, `SilverCoin.png`, `Coin2.png` 40 × 10 (4 à 10), `GoldCup.png`, `SilverCup.png`. Am 17.11.2026 für den Vorschlag zu M10 genauer angesehen: die kleine Truhe türkis mit Goldrand, 2 à 16 × 16, links zu, rechts offen; die große rot, 2 à 16 × 14; die Schlüssel 12 × 8, golden und silbern. Eingebaut mit M10: beide Truhen in `data/skins/chest_small.tres` und `chest_big.tres`, `GoldKey.png` als Goldschlüssel |
| `Potion/` | `LifePot.png`, `MilkPot.png`, `WaterPot.png`, `EmptyPot.png`, `Heart.png`, `Medipack.png` |
| `Weapons/<Name>/` | 23 Waffen, je `Sprite.png` und meist `SpriteInHand.png`: Axe, AxeTool, BigSword, Bone, Book, Bow, Bow2, Club, Fishing Rod, Fork, Hammer, Katana, Lance, Lance2, MagicWand, Ninjaku, Pickaxe, Rapier, Sai, Stick, Sword, Sword2, Whip. Am 17.11.2026 vermessen: die `Sprite.png` sind schmal und hochkant, etwa BigSword 7 × 16, Katana 6 × 14, Sword 6 × 17, Ninjaku 7 × 12; Bow liegt quer, 15 × 7. Eingebaut mit M11 als Symbole: Katana, BigSword als Breitschwert, Bow als Bogen |
| `Projectile/` | Arrow, Bomb, Caltrop, CrateDynamite, Dynamite, Kunai, Shuriken – Symbole fürs Inventar; Arrow, Kunai und Dynamite 16 × 16, Shuriken 15 × 15, geprüft am 17.11.2026. Für Dynamit gibt es kein eigenes Flugbild |
| `Resource/` | BarCopper, BarGold, BarIron, BarMithril, BarPurple, BarSilver, Branch, feather, GemGreen, GemPurple, GemRed, GemYellow, Grass, Rock, Water – je 16 × 16; Water ist 14 × 14, ein oranger Krug mit blauem Wasser, eingebaut mit M21 als Wasser in `data/items/water.tres`; Branch und Rock eingebaut mit M9 als Ast und Stein, GemRed 15 × 15 mit M11 als Rubin-Anhänger; GemYellow 14 × 14, ein gelber Edelstein mit hellem Wirbel, eingebaut mit T3 als Bienenwabe in `data/items/honeycomb.tres` |
| `Food/` | Beaf, Calamari, Fish, FortuneCookie, Honey, Meat, Noodle, Nut, Nut2, Octopus, Onigiri, Seed1–3, SeedBig1–3, SeedLarge, SeedLargeWhite, Shrimp, Sushi, Sushi2, TeaLeaf, Yakitori. Am 28.11.2026 angesehen: Seed1–3 sind 8 × 8 – runde Früchte orange, weiß, dunkelrot; SeedBig1–3 10 × 13 – dieselben mit grünem Blatt, wie Rüben; Nut und Nut2 15 × 15. Eingebaut mit M21: `SeedBig3.png`, rot mit Blatt, als Beeren in `data/items/berries.tres`. `Honey.png` am 02.12.2026 angesehen: 16 × 16, ein bauchiger goldgelber Honigtopf; eingebaut mit L1a als Honig in `data/items/honey.tres`. `Seed1.png`, die orange Frucht, ist seit C3 die Frucht, die der Affe wirft – das Bild des Wurfs in `data/enemies/monkey_throw.tres`, es dreht sich im Flug |
| `Tool/` | Anvil, Axe, Hammer, Hoe, Pickaxe, Shovel, Sickle, WateringCan |
| `Scroll/` | Scroll, ScrollEmpty, ScrollFire, ScrollIce, ScrollPlant, ScrollRock, ScrollThunder. Am 22.11.2026 vergrößert angesehen: `Scroll.png` ist 14 × 14 – eine eingerollte, hellbraune Rolle, schräg von links unten nach rechts oben; die anderen sind 16 × 16 – eine offene Rolle zwischen zwei Stäben, leer oder mit Feuer, Tropfen, Blatt, Stein oder Blitz. Eingebaut mit M19: `Scroll.png` als Fundstück einer Freischaltung (`world/unlock_pickup/`) |
| `Object/` | Bag, Book, CrateEmpty, Dice, Gourd, Hourglass, MoneyBag, PanFlute |
| `Other/` | Letter, Letter2, Letter3, Stamp |
| `Action/` | `Hit.png`, `Interact.png` |

## Oberfläche – `Ui/`

| Ordner | Inhalt |
| --- | --- |
| `Dialog/` | `DialogBox.png` und `DialogBoxFaceset.png` 300 × 58, `DialogueBoxSimple.png` 316 × 60, `ChoiceBox.png`, `FacesetBox.png`, `YesButton.png`, `NoButton.png`, `DialogInfo.png`. Am 18.11.2026 für den Vorschlag zu M15 vermessen: `DialogBoxFaceset.png` 300 × 58 – oben links ein brauner Reiter für den Namen (x 4 bis 69, gut 9 Pixel hoch), links ein dunkles Feld für das Porträt bei (6, 14) mit 38 × 38, rechts der helle Textbereich von (50, 14) bis (293, 51); `DialogBox.png` gleich, ohne Porträt; `DialogueBoxSimple.png` ohne Reiter; `FacesetBox.png` 48 × 48 der Porträt-Rahmen allein; `ChoiceBox.png` 64 × 20 mit 5 Pixeln Rand, innen hell – als Nine-Patch dehnbar; `DialogInfo.png` 4 Sprechblasen à 20 × 16: leer, „.“, „..“, „...“. `YesButton.png` und `NoButton.png` tragen die englischen Wörter „Yes“ und „No“ – für deutsche Texte nicht brauchbar. Am 21.11.2026 für M15 genauer vermessen und eingebaut: Der Reiter ist in den Zeilen 1 bis 8 durchgehend braun, x 5 bis 70 – der Name steht dort mit den Großbuchstaben in den Zeilen 2 bis 7. `ChoiceBox.png`: Rand je Seite 5 Pixel – dunkle Kante, Braun, zwei Reihen Orange, eine Reihe Hellbraun –, innen hell von (5, 5) bis (58, 14). `DialogInfo.png`: Bild 0 die leere Blase, 1 bis 3 mit einem, zwei, drei Punkten; die Spitze zeigt nach unten in die Mitte. Eingebaut: `DialogBoxFaceset.png`, `DialogBox.png` für Sprecher ohne Porträt, `ChoiceBox.png` als Nine-Patch für die Antworten, `DialogInfo.png` als Sprechblase über NPCs. Ungenutzt: `DialogueBoxSimple.png`, `FacesetBox.png`, `YesButton.png`, `NoButton.png` |
| `Emote/` | `emote1.png` bis `emote30.png`, 14 × 13 – Sprechblasen; am 18.11.2026 angesehen: 1 bis 19 Gesichter, 20 „…“, 21 „!“ dunkel, 22 „!“ rot, 23 „?“ dunkel, 24 eine Figur, 25 „?“ rot, 26 gebrochenes und 27 ganzes Herz, 28 Schlaf, 29 Stern, 30 Kreuz. Eingebaut mit M13: 22 beim Entdecken, 23 beim Suchen, je 24 Pixel über dem Gegner; seit T1 bleiben beide nachts hell. 28 „zZ“ steht seit C1 über schlafenden Tieren, bleibt nachts hell (`data/effects/emote_sleep.tres`). Seit der Nachbesserung von C1 am 12.12.2026 steht 23 „?“ über dem wachsamen Wildschwein, solange es wachsam ist, und 22 „!“ erscheint erst, wenn es losstürmt |
| `Font/` | `NormalFont.ttf` (Probe gerendert: Ziffern, Großbuchstaben und Umlaute da, das ß fehlt; am 17.11.2026 vermessen: gebaut für 9 Pixel – 2.048 Einheiten je Geviert, ein Pixel sind 227,6 Einheiten –, Ziffern 6 Pixel hoch, Vorschub 6 Pixel; eingebaut mit A2 für die Schadenszahlen in Größe 9; nachgezählt: Klein- und Großbuchstaben, Umlaute, Ziffern und die üblichen Satzzeichen sind da, es fehlen ß, der Gedankenstrich – und das untere Anführungszeichen „; am 21.11.2026 für M15 nachgemessen: Das Leerzeichen ist nur 1 Pixel breit (227 Einheiten), Oberlänge 10 und Unterlänge 2 Pixel bei Größe 9, also 12 Pixel je Zeile; Großbuchstaben 6 Pixel hoch, Punkte der großen Umlaute 2 Pixel darüber; es fehlt auch das Zeichen für drei Punkte …. Im Dialog nutzt M15 sie als `FontVariation` mit 3 Pixeln mehr Wortabstand), `font8x8.png` 120 × 64, `font24x30.png` 360 × 240; seit M17 auch in der Missionsanzeige, dort wie im Dialog mit 3 Pixeln mehr Wortabstand (`ui/missions/mission_font.tres`); am 22.11.2026 nachgesehen: `/` und `+` sind da, der Mittelpunkt `·` fehlt |
| `Receptacle/` | `Heart.png` 80 × 16 (5 à 16: leer bis voll in Viertelschritten – geprüft), `Heart2.png` 64 × 16 (4 à 16: Kästchen mit 0 bis 3 Streifen), `Heart3.png` 64 × 16 (4 à 16: Dreieck aus 0 bis 3 Teilen), `LifeBarMiniUnder.png` und `LifeBarMiniProgress.png` je 18 × 4 (1 Pixel dunkler Rand mit runden Ecken, innen 2 Pixel graugrün oder rot), `IconHeart.png` 14 × 12. Geprüft am 17.11.2026; eingebaut mit M12: `Heart.png` für das Leben, `LifeBarMiniUnder.png` als Rahmen der Ausdauer-Leiste; mit M13 beide Mini-Leisten als Lebensleiste über Gegnern |
| `Receptacle/Receptacle Rectangle/`, `Receptacle Sphere/` | Behälter, die von unten volllaufen. Kugeln: Rahmen `Background*.png` 32 × 32 – Bamboo, Flask, Iron, Iron2, Metal, Red, Wood – mit dunklem Inneren; Füllungen `Progress*.png` 22 × 22 – Black, Green, Health (rot), Mana (hellblau), Purple, White, Yellow –, sie sitzen bei (5, 5); `Over.png` 32 × 32 ist ein weißer Glanzpunkt obendrauf. Rechtecke: stehende Rahmen – Bag 42 × 58, Bamboo 34 × 56, Bottle 32 × 63, Scroll 38 × 66, Wood 34 × 56 –, Füllungen `ProgressHealth.png` und `ProgressWhite.png` 22 × 40, dazu `AmmoSkill.png` 22 × 10, `AmmoSpecial.png` 11 × 10 und `Ammokunai.png` 22 × 10 als Einlagen. `Preview.png` zeigt jeweils alle. Geprüft am 17.11.2026; eingebaut mit M12: die Kugel `BackgroundRed.png` mit `ProgressMana.png` und `Over.png` für die Energie |
| `Skill Icon/Spell/` | 34 Symbole à 24 × 24, fast alle auch als `…Disabled.png` – eine graue Fassung; nur die fünf `Orb…` haben keine. Darunter Camouflage (geprüft), Mist, Vision, Fireball, Heal, Counter, Cut, BookThunder. Am 17.11.2026 alle angesehen; eingebaut mit M12: `Camouflage.png` für Unsichtbarkeit, `BookThunder.png` für Stun |
| `Skill Icon/Items & Weapon/`, `Job & Action/`, `Meteo/` | weitere 28 Symbole à 24 × 24 mit `…Disabled.png`: darunter Interact, Talk, Punch, Potion, Kunai, Shuriken. In `Items & Weapon/` am 17.11.2026 angesehen: Amulet, Armor, Arrow, Boot, Guard, Helmet, Hook, Kunai, Money, Ring, Scroll, Shuriken – Gegenstände auf farbigem Quadrat; eine Rüstung als Gegenstand ohne Hintergrund hat das Paket nicht. `Armor.png` ist mit M11 das Symbol der Lederrüstung; eingebaut mit M12: `Boot.png` für Schnelligkeit. In `Meteo/` am 10.12.2026 angesehen: Sonne, Mond, Regen, Schnee auf farbigem Quadrat; eingebaut mit T1: `Sun.png` und `Moon.png` unten rechts im HUD |
| `Input/Keyboard/` | Tastensymbole: Buchstaben, Ziffern, F1–F12, Pfeile, Shift, Ctrl, Alt, Space, Tab, Enter, Escape, Delete. Die Dateien heißen `Key<Name>.png`, etwa `KeyE.png` – geprüft am 17.11.2026. Am 22.11.2026 für M20 nachgemessen: Buchstaben, Ziffern und die Pfeile `KeyUp`, `KeyDown`, `KeyLeft`, `KeyRight` 13 × 13, F1 bis F12 14 × 13, `KeyEscape` 18 × 13, `KeyAlt` und `KeyDelete` 20 × 13, `KeyTab` 22 × 13, `KeyCtrl` 26 × 13, `KeyShift` 30 × 13, `KeySpace` 33 × 13, `KeyEnter` 17 × 17; kein Bild haben Pos1, Ende, Bild auf und Bild ab. Seit M20 zeigt die Tastenbelegung im Menü jede Taste mit Bild; `KeyE.png` ist seit M8 die Taste über der Figur; `Key1.png` bis `Key3.png` stehen seit M12 im HUD unter den Fähigkeiten; `KeyJ.png` seit M17 in der Überschrift der Missionsliste |
| `Arrow.png` | 13 × 13, ein Pfeil nach unten, hell mit dunklem Rand und blauem Schatten – geprüft am 21.11.2026; mit M15 der Pfeil „weiter“ unten rechts im Dialogfenster; seit M17 vorn in der Überschrift der Missionsliste – ausgeklappt nach unten, eingeklappt um 90° nach rechts gedreht; die Drehung um die Mitte bleibt auf ganzen Pixeln |
| `Input/Mouse/`, `Input/Gamepad/` | Maus mit linker, rechter, mittlerer Taste und Rad – 15 × 20, das Rad nach oben 15 × 24, geprüft am 17.11.2026: `Mouse.png`, `MouseButtonLeft.png`, `MouseButtonRight.png`, `MouseButtonMiddle.png`, `MouseWheelDown.png`, `MouseWheelUp.png`, `MouseDisabled.png`; die Seitentasten haben kein Bild. Seit M20 in der Tastenbelegung im Menü; Gamepad-Tasten |
| `Theme/Theme Wood/` | fertiges Oberflächen-Thema: Knöpfe, Rahmen als Nine-Patch, `inventory_cell.png`, Schieberegler, Reiter, Häkchen. Am 17.11.2026 für den Vorschlag zu M11 angesehen, nur PNG-Dateien, kein fertiges Godot-Thema: `inventory_cell.png` 16 × 16 graugrün mit dunklem Rand; `nine_path_panel.png`, `_2`, `_3` je 16 × 16, orange Rahmen – leer, mit grauem und mit weißem Inneren; `nine_path_panel_interior.png` braun, `nine_path_bg.png` und `_2` dunkel; `nine_path_focus.png` 8 × 8; Knöpfe 16 × 8, Reiter 16 × 12, Pfeile 16 × 16. Eingebaut mit M11 im Thema `ui/theme/wood_theme.tres`: Rahmen `nine_path_panel.png` mit den Rändern 6, 6, 5, 5, Inneres `nine_path_panel_interior.png` mit 2, Zelle `inventory_cell.png` mit 3, 3, 1, 1, Auswahl `nine_path_focus.png` mit 3 ohne Mitte, Knöpfe mit 2. Seit M12 auch im HUD: die Zelle für das gewählte Geschoss, der Auswahl-Rahmen um eine wirkende Fähigkeit. Am 22.11.2026 für M17 geprüft und eingebaut, im eigenen Thema `ui/missions/mission_theme.tres`: `checked.png` und `unchecked.png` je 16 × 16 – ein Kästchen mit hellem Kreuz und ein leeres, graugrün mit 1 Pixel Rand rundum, beschnitten auf 14 × 14 – für die Ziele; `nine_path_bg_2.png` dunkelgrau, zu 75 % deckend, als Grund der Missionsliste; `nine_path_panel.png` mit `nine_path_panel_interior.png` für die Hinweise oben in der Mitte. Am 22.11.2026 für M20 nachgemessen und eingebaut, im eigenen Thema `ui/menus/menu_theme.tres`: Knöpfe `button_normal.png`, `button_hover.png`, `button_pressed.png`, `button_disabled.png` je 16 × 8, Ränder 2. `button_normal.png` hat von oben eine dunkle Kante, einen hellen Streifen, Orange, wieder einen hellen Streifen und unten einen braunen Schatten. `button_pressed.png` liegt 1 Pixel tiefer – oben eine durchsichtige Zeile, dann dunkle Kante und Orange, innen Rotbraun, unten Orange –; als Nine-Patch braucht es die Ränder 3 oben und 1 unten, sonst zieht Godot den orangen Streifen über die Fläche. Schieberegler: Spur `nine_path_bg.png`, Füllung `slider_progress.png` und gewählt `slider_progress_hover.png` je 16 × 16 mit Rändern 3, Griff `h_slidder_grabber.png` mit `_hover` und `_disabled` je 13 × 11. Häkchen `checked.png` und `unchecked.png` samt `_disabled` je 16 × 16, gewählt mit dem Rahmen `nine_path_focus.png`. Der gewählte Spielstand-Platz nutzt `button_pressed.png`, der ungewählte `nine_path_bg.png`. Am 25.11.2026 für M20b vermessen und eingebaut, im selben Thema: die Reiter `tab_unselected.png`, `tab_selected.png` und `tab_hover.png` je 16 × 12, unten offen – dunkle Kante, Orange, innen ein Feld, das bei `tab_selected.png` und `tab_hover.png` weiß ist, bei `tab_unselected.png` braun; `tab_unselected.png` liegt 1 Pixel tiefer, oben eine durchsichtige Zeile. Als Nine-Patch die Ränder 4 links, 6 rechts, oben 5 beim ungewählten und 4 bei den anderen, unten 0. `tab.png` ist Pixel für Pixel gleich `tab_selected.png`, `tab_disabled.png` graugrün. Die Spur der Bildlaufleiste ist `nine_path_bg.png` mit Rändern 3, der Griff `slider_progress.png`, unter der Maus `slider_progress_hover.png`; ebenso war die Kartenfläche gemacht, bis die Karte mit der Nachbesserung von L1a am 02.12.2026 entfiel. Die Reiter sind seitdem ungenutzt, bleiben aber im Thema. `v_slidder_grabber.png` 11 × 13 – ein orangefarbener Griff mit zwei Querstrichen – ist ungenutzt, weil er sich nicht dehnen lässt. Ungenutzt: `button_checked*`, `button_unchecked*`, `radio_*`, `tab.png`, `tab_disabled.png`, `arrow_*`, `v_slidder_grabber*`, `nine_path_panel_2.png`, `_3`, `_disabled`; `ThemePreview.gif` ist eine Vorschau des Themas |
| `Theme/Wip/` | 12 weitere Rahmen als Entwurf |

## Ton – `Audio/`

- **Musik** in `Musics/`: 41 Stücke als OGG, darunter „Adventure Begin“, „The Cave“, „Village“, „Dark Castle“, „Temple“, „Fight“, „Dungeon“, „Ruins“, „Dark Forest“, „Crypt“
- **Jingles** in `Jingles/`: GameOver (4), LevelUp (3), Secret (4), Success (4)
- **Geräusche** in `Sounds/`: Alert (6), Ambient (9), Bonus (10), Creature (5), Elemental (26), Hit & Impact (13), Jump & Bounce (8), Magic & Skill (11), Menu (25), Voice (10), Whoosh & Slash (9)

## Lose Dateien

- Im Stamm des Pakets: `Example 1.gif` bis `Example 4.gif`, `Example 5 ( Old Version).png`, `preview-part-1.png`, `preview-part-2.png`, `MusicCover.png`, `Palette.png` – laut Name Vorschauen, Musik-Cover und Farbpalette.
- In `Actor/Character/`: `Shadow.png` 12 × 7, ein Schatten für Figuren – geprüft, mit A1 unter allen Figuren eingebaut; `AllPreview.png` und `AllPreview2.png`, laut Name Übersichten aller Figuren.

## Eigene Testgrafik – `assets/test_art/`

Bilder, die der Nutzer selbst ins Projekt legt, seit C4 auch zwei Symbole, die Claude gezeichnet hat, weil das Paket keine passenden hat. Sie gehören nicht zum Paket und stehen vorerst für spätere Pixelgrafik; Pfade relativ zu `assets/test_art/`.

| Datei | Größe | Inhalt | Stand |
| --- | --- | --- | --- |
| `objects/time_capsule.jpg` – bis zum Hochladen von M18 `zeitkapsel.jpg` | 2048 × 2048, JPG | die Zeitkapsel des Nutzers als Pixelgrafik: ein silberner Kegel auf vier Beinen, rechts vorn eine Luke, darüber ein türkises Bullauge, Kabel und Lampen | geprüft am 22.11.2026: Die Pixel liegen in einem Raster von 10,24 Bildpunkten, also 200 × 200 Pixel; die Kapsel selbst ist 179 × 173 davon. Das graue Schachbrett im Hintergrund – 40 × 40 Felder – ist Teil des Bildes, nicht durchsichtig; dazu ein paar Funken um die Kapsel. Liegt im Repo als Original; das Spiel benutzt es nicht. Am 28.11.2026 nachgesehen: Die Funken stecken nur in diesem JPG – `time_capsule.png` ist eine einzige Fläche ohne gelbe Pixel; entfernt der Nutzer sie hier, ändert sich im Spiel nichts |
| `objects/time_capsule.png` | 66 × 64, PNG mit durchsichtigem Rand | die Zeitkapsel im Spiel, aus dem JPG gewonnen: aufs Raster gebracht, das Schachbrett und die Funken entfernt, auf 64 Pixel Höhe verkleinert, mit dunklem Rand und gespiegelt – die Luke liegt links, damit HUD und Missionsliste die Kapsel nicht verdecken. Die Luke ist rund 13 × 16 Pixel groß, etwa so hoch wie die Spielfigur | gemacht und eingebaut mit M18 am 22.11.2026: `data/skins/time_capsule.tres`, eine Zelle 66 × 64, `offset` (0, −24) – der Ort der Zeitkapsel ist die Mitte ihres Fußes am Boden. Seit M20 auch auf dem Startbildschirm unter dem Titel, in voller Größe |
| `items/fur_cloak.png` | 16 × 16, PNG mit durchsichtigem Rand | Symbol des Fellumhangs, von Claude gezeichnet in den Farben des Pakets: ein weißer Fellkragen mit oranger Spange, darunter der braune Umhang mit Falten und einem Saum aus Fellzotteln, dunkler Rand wie bei den Gegenständen des Pakets | gemacht und eingebaut mit C4 am 18.12.2026: `data/items/fur_cloak.tres`. Das Paket hat einen Umhang nur als Fähigkeits-Symbol mit farbigem Grund (`Ui/Skill Icon/Items & Weapon/Armor.png`, schon die Lederrüstung) und das Fell in `tileset_camp.png` nur in 32 × 32. In Godot unter Xvfb im Inventar angesehen. Platzhalter, bis der Nutzer ein eigenes bringt |
| `items/wolf_tooth.png` | 16 × 16, PNG mit durchsichtigem Rand | Symbol des Wolfszahns, von Claude gezeichnet: ein heller, gebogener Reißzahn mit grauem Schatten an einer braunen Schnur mit orangem Knoten | gemacht und eingebaut mit C4 am 18.12.2026: `data/items/wolf_tooth.tres`. Im Paket gibt es keinen Zahn – nur Knochen, einen Schädel und das Amulett mit blauem Stein als Fähigkeits-Symbol. In Godot unter Xvfb im Inventar angesehen. Platzhalter, bis der Nutzer ein eigenes bringt |

## Eigene Grafik – Natur der Steinzeit – `assets/nature/`

Bilder des Nutzers, hochgeladen am 10.12.2026 mit Commit `98a3204` – „erstmal nur sprites“, noch keine Kacheln. Quelle und Lizenz nennt er noch. Pfade relativ zu `assets/nature/`, aufgeteilt in `trees/`, `medium/` und `small/`.

Alle sehen aus wie Pixelgrafik, sind es aber nicht im Maßstab 1:1: Ein „Pixel“ ist mehrere Bildpunkte groß – die Spalte „Raster“ nennt, wie viele. Die großen Bilder stammen aus Bildern mit 100 Pixeln Kantenlänge, die auf 1024, 768, 384 oder 256 Bildpunkte gebracht sind; die kleinen haben eigene, teils unregelmäßige Raster. Im Original hatten sie weiche Kanten und bis zu 34.457 Farbtöne. „Ding“ ist die Größe des Dings in Pixeln des Rasters – so groß wäre es bei 1 Pixel = 1 Spielpixel.

Am 10.12.2026 hat Claude die 22 nicht leeren Bilder mit `tools/clean_pixel_art.py` bereinigt: gleiche Maße und Form, eine Farbe je Rasterzelle, wo das Raster sauber ist, sonst je Bildpunkt; eigene Palette je Bild – Bäume höchstens 32 Farben, `medium/` 24, `small/` 16 –; durchsichtig ganz oder gar nicht. Die Originale liegen im Git-Verlauf (`98a3204`). Welche Größe die Bilder im Spiel bekommen, ist auf Wunsch des Nutzers offen, bis die Spielfigur feststeht; eingebaut ist noch keins.

| Datei | Bildpunkte | Raster | Ding | Farben vorher → nachher | Inhalt |
| --- | --- | --- | --- | --- | --- |
| `trees/oak_big.png` | 1024 × 1024 | 10,8 | 94 × 72 | 33.319 → 29 | große Eiche: breite Krone, dicker Stamm mit Wurzeln; ohne dunklen Rand |
| `trees/tree_normal_1.png` | 1024 × 1024 | 10,24 | 78 × 86 | 34.457 → 31 | runder Laubbaum |
| `trees/tree_skinny.png` | 768 × 768 | 7,67 | 38 × 88 | 21.620 → 32 | schmaler, hoher Laubbaum |
| `trees/tree_small.png` | 384 × 384 | 3,84 | 74 × 86 | 12.103 → 31 | Laubbaum mit krummem Stamm |
| `medium/bush.png` | 256 × 256 | 2,56 | 66 × 61 | 6.892 → 24 | runder Busch mit Grasfuß – derselbe wie `bush_berries_red.png`, ohne Beeren |
| `medium/bush_berries_red.png` | 256 × 256 | 2,56 | 66 × 61 | 8.332 → 24 | derselbe Busch mit roten Beeren |
| `medium/bush_2.png` | 256 × 256 | 5,11 | 28 × 22 | 1.663 → 5 | flacher, hellgrüner Busch mit braunem Rand |
| `medium/bush_3.png` | 256 × 256 | 2,56 | 66 × 56 | 4.738 → 20 | runder Busch ohne Grasfuß |
| `medium/fern.png` | 256 × 256 | unregelmäßig, etwa 3,1 | – | 5.798 → 24 | Farn |
| `medium/stone_big.png` | 256 × 256 | 2,56 | 78 × 72 | 7.195 → 24 | großer bemooster Felsen aus mehreren Steinen |
| `medium/tree_stump.png` | 256 × 256 | 2,56 | 68 × 51 | 4.170 → 24 | Baumstumpf mit Wurzeln |
| `small/bush_small.png` | 128 × 128 | 2,56 | 34 × 22 | 921 → 7 | kleiner, flacher Busch |
| `small/flower_blue_single.png` | 64 × 64 | – | – | 292 → 13 | blaue Blume mit Stiel |
| `small/flower_purple_single.png`, `flower_red_single.png`, `flower_yellow_single.png` | 64 × 64 | – | – | leer | ganz durchsichtig – der Nutzer exportiert sie neu |
| `small/flowers.png` | 128 × 128 | – | – | leer | ganz durchsichtig – der Nutzer exportiert sie neu |
| `small/gras.png` | 64 × 64 | – | – | 269 → 10 | Grasbüschel |
| `small/gras_big.png` | 128 × 128 | waagerecht 2,56 | – | 946 → 12 | hohes Gras |
| `small/mushroom_group.png` | 64 × 64 | 2 | 28 × 27 | 336 → 15 | braune Pilze, Gruppe |
| `small/mushroom_group_red.png` | 128 × 128 | – | – | 1.387 → 15 | Fliegenpilze, Gruppe |
| `small/mushroom_red_single.png` | 64 × 64 | – | – | 369 → 11 | ein Fliegenpilz |
| `small/stone_1.png` | 128 × 128 | unregelmäßig, etwa 4,5 | – | 1.558 → 16 | bemooster grauer Stein |
| `small/stone_2.png` | 64 × 64 | – | – | 884 → 15 | runder brauner Stein |
| `small/stone_3.png` | 64 × 64 | – | – | 672 → 13 | flacher blaugrauer Stein |
| `small/stone_4.png` | 64 × 64 | etwa 2 | – | 760 → 16 | spitzer grauer Stein |

Bis auf die Bäume und die Eiche haben alle einen dunklen Rand. Ohne sauberes Raster – „–“ oder „unregelmäßig“ – bleibt beim Bereinigen jeder Bildpunkt für sich; bei `stone_1.png` bekommen einzelne Ausreißer die Farbe ihrer Nachbarn.

Vorschlag vom 10.12.2026 für die jetzige Spielfigur, zurückgestellt: Eiche 96 × 74 Spielpixel, Bäume 32 bis 46 Pixel hoch, Büsche, Farn, Stumpf und großer Stein gut 1,5 Kacheln, Kleines bis eine Kachel – jeweils mit dunklem Rand. Entscheid vom 22.12.2026: Die Bilder behalten ihre Größe, angepasst wird die Spielfigur – Einzelheiten in der Stand-Datei unter A4b. Es fehlen noch Bilder für Boden, Wasser, Felsen, Höhle, Bär, Bienenstock, Ameise und Ameisenhaufen, Höhlenzeichen, Baumstamm, Äste, Schilf, Knochen, Fell und Spuren.

## Prüfstand am Bild

Am 16.11.2026 hat Claude die Blätter vergrößert angesehen, die A1 bis A4 des Grafik-Plans brauchen; am 17.11.2026 dazu die Blätter für M8 – Interaktion; was M8 davon nutzt, steht bei den Kacheln und der Oberfläche. Ebenfalls am 17.11.2026 für M9 – Zerstörbares: Kiste, Topf, Baum, Stumpf, Felsen, die Splitter in `FX/Particle/` und die Symbole aus `Items/Resource/`; was M9 davon nutzt, steht bei den Kacheln, den Effekten und den Gegenständen. Für M10 – Truhen & Beute: die beiden Truhen, die Schlüssel und das Funkeln in `FX/Magic/Spark/`. Für M11 – Inventar & Ausrüstung: das Holz-Thema in `Ui/Theme/Theme Wood/`, die Symbole in `Ui/Skill Icon/Items & Weapon/` und die Waffen-Bilder in `Items/Weapons/`; was M11 davon nutzt, steht bei der Oberfläche und den Gegenständen. Für M12 – HUD: die Behälter in `Ui/Receptacle/`, alle Fähigkeits-Symbole samt grauer Fassung und die Maus in `Ui/Input/`; das HUD hat Claude als Bild nachgestellt, was es nutzt, steht bei der Oberfläche. Am 18.11.2026 für den Vorschlag zu M13 – Erster Gegner: die Höhlenmenschen in `Actor/Character/`, die Emotes in `Ui/Emote/` und die Angriffs-Effekte in `FX/Attack/`. Für den Vorschlag zu M15 – NPCs & Dialog: die Dialog-Bilder in `Ui/Dialog/` und die Porträts möglicher NPCs. Ebenfalls am 18.11.2026 für M14 – Gegnertypen: `Cavegirl` als Steinwerferin und die Steine in `FX/Projectile/SpriteSheetRock.png` und `FX/Particle/Rock.png`; was M14 davon nutzt, steht bei den Figuren und den Effekten. Am 21.11.2026 für M15 – NPCs & Dialog: die Dialog-Bilder in `Ui/Dialog/` Pixel für Pixel, `Ui/Arrow.png`, die Tasten 1 bis 3 und die Blätter von `Shaman` und `CaveLion`; das Fenster hat Claude mit Schrift und Antworten als Bild nachgestellt. Was M15 nutzt, steht bei den Figuren und der Oberfläche. Ebenfalls am 21.11.2026 für M16 – Speichern & Laden: die Kugeln auf Sockeln in `TilesetDungeon.png`; was M16 nutzt, steht bei den Kacheln. Am 22.11.2026 für M17 – Missionen: die Kästchen und dunklen Gründe im Holz-Thema, `Ui/Arrow.png`, `KeyJ.png`, `Cavegirl2` und die Luken in `TilesetElement.png`; was M17 nutzt, steht bei den Figuren, den Kacheln und der Oberfläche. Die Missionsanzeige hat Claude dabei zum ersten Mal in Godot gezeichnet gesehen – mit einem virtuellen Bildschirm. Ebenfalls am 22.11.2026 für M18 – Räume & Levelwechsel: das Bild der Zeitkapsel, der Kristall in `TilesetDungeon.png`, Staub und Funken in `FX/` und als Vergleich `FX/Magic/Boost`; was M18 nutzt, steht bei den Kacheln, den Effekten und unter „Eigene Testgrafik“. Zeitkapsel, Landung, Gespräche, Zeitkapsel innen, Testfeld und Ostraum hat Claude in Godot mit virtuellem Bildschirm angesehen. Für M19 – Freischaltungen: die Rollen in `Items/Scroll/`; eingebaut ist `Scroll.png` als Fundstück, als Symbole der Freischaltungen dienen die Fähigkeits-Symbole aus M12 und `Ui/Skill Icon/Items & Weapon/Arrow.png` für den Fernkampf. Für M20a – Menüs: Knöpfe, Schieberegler und Häkchen im Holz-Thema, alle Tasten in `Ui/Input/Keyboard/` und `Ui/Input/Mouse/` und die Kreuze in `TilesetLogic.png`; was M20a nutzt, steht bei den Kacheln, der Oberfläche und unter „Eigene Testgrafik“. Alle Menüs hat Claude in Godot mit virtuellem Bildschirm angesehen. Am 25.11.2026 für M20b – Karte & Missionsfenster: Reiter, Griffe und Pfeile im Holz-Thema und `Ui/Arrow.png` als möglicher Pfeil für die Figur – er ist mit 13 × 13 und seinem Schatten unten rechts zu groß und lässt sich nicht drehen; die Figur ist deshalb ein eigener Pfeil aus Pixeln. Dazu das kleine Bild der Zeitkapsel, in Godot mit virtuellem Bildschirm angesehen.

| Prüfung | Stand |
| --- | --- |
| Reihenfolge der vier Blickrichtungen bei Figuren und Monstern | erledigt: unten, oben, links, rechts – Ausnahme `Actor/Monster/Bear/`: unten, links, oben, rechts (02.12.2026) |
| Holz-Thema als Fenster | erledigt am 17.11.2026 für M11: Rahmen, Inneres, Zelle und Auswahl als Bild nachgestellt; die Ränder stehen beim Holz-Thema in der Oberfläche |
| Aufbau der animierten Hauptfigur und der Waffen-Blätter | erledigt für die Figur und `Katana.png`; offen sind die übrigen Waffen und die Lage der Waffe über der Figur |
| Die beiden Zustände der Truhen | erledigt: zu und offen |
| Alle mit ⚠ „unklar“ markierten Effekt-Streifen | offen |
| `TilesetFloor.png`: Höhe 417 ist kein Vielfaches von 16 | offen |
| Inhalt der Tilesets | teilweise: Floor, Nature, Relief und WallSimple gesichtet; am 17.11.2026 geprüft: Dungeon und Logic ganz, in House die Türen, in Element Gitter, Luken und Treppen; Regeln für Übergänge offen |
| `Actor/Monster/BambooYellow/` als Bild der Übungspuppe | erledigt am 17.11.2026: orange Fassung von Bamboo, gleiches Raster; eingebaut mit A1 |
| Bäume, Stümpfe, Felsen in `TilesetNature.png` und die Streifen in `FX/Particle/` | erledigt am 17.11.2026 für M9: Lage der Bäume und Felsen siehe Kacheln; die Streifen sind Bruchstücke nebeneinander, nur `Spark.png` ist eine Bildfolge |
| Symbole für Schnelligkeit und Stun in `Ui/Skill Icon/` | erledigt am 17.11.2026, eingebaut mit M12: `Items & Weapon/Boot.png` und `Spell/BookThunder.png`, beide mit grauer Fassung; `OrbLight` hätte gepasst, hat aber keine |
| Behälter für Leben, Energie und Ausdauer | erledigt am 17.11.2026: Herzen, Kugel mit Füllung und Glanzpunkt, kleine Leiste als Bild nachgestellt; eingebaut mit M12 |
| Höhlenmensch als Gegner | erledigt am 18.11.2026: `Caveman2` hat dieselben Blätter wie `Caveman`; die Kralle liegt im Bild wie der Hieb-Bogen; eingebaut mit M13 |
| Steinwerferin als Gegner | erledigt am 18.11.2026: `Cavegirl` hat dieselben Blätter wie `Caveman`, `Attack.png` ist ein Wurf; der Stein ist Bild 5 von `FX/Particle/Rock.png`; eingebaut mit M14 |
| Dialogfeld und NPCs | erledigt am 21.11.2026: Fenster, Reiter, Porträt-Feld, Antwort-Kästchen und Sprechblase vermessen und als Bild nachgestellt; `Shaman` und `CaveLion` haben dieselben Blätter wie `Caveman`; eingebaut mit M15 |
| Zeitanker | erledigt am 21.11.2026: graue Kugel (3,2) und blaue (4,2) in `TilesetDungeon.png`, je mit Sockel über die ganze Zelle; eingebaut mit M16 |
| Missionsanzeige, Sammlerin und Ausgang | erledigt am 22.11.2026: Kästchen `checked.png` und `unchecked.png`, Grund `nine_path_bg_2.png`, Pfeil und Taste J; `Cavegirl2` wie `Cavegirl`; die offene Luke (6,11); in Godot mit virtuellem Bildschirm gezeichnet und angesehen; eingebaut mit M17 |
| Bild der Zeitkapsel (`assets/test_art/objects/time_capsule.jpg`, vorher `zeitkapsel.jpg`) | erledigt am 22.11.2026: 2048 × 2048 mit eingebranntem Schachbrett, Pixelraster 200 × 200, Luke rechts vorn; daraus `time_capsule.png` 66 × 64 mit durchsichtigem Rand, gespiegelt; eingebaut mit M18 |
| Fundstück einer Freischaltung (M19) | erledigt am 22.11.2026: die Rollen in `Items/Scroll/`; `Scroll.png` liegt als Fundstück am Boden, mit Schatten und dem Funkeln aus `FX/Particle/Spark.png`; in Godot mit Bild angesehen |
| Menüs (M20) | erledigt am 22.11.2026: Knöpfe, Schieberegler und Häkchen des Holz-Themas, Tasten- und Mausbilder nachgemessen, das rote und das weiße Kreuz in `TilesetLogic.png`; `button_pressed.png` liegt 1 Pixel tiefer als die anderen Knöpfe; in Godot mit Bild angesehen |
| Karte und Missionen (M20b) | erledigt am 25.11.2026: Reiter `tab_*` vermessen – `tab_unselected.png` liegt 1 Pixel tiefer; Kartenfläche und Bildlaufleiste aus `nine_path_bg.png` und `slider_progress.png`; `time_capsule_icon.png` 16 × 16; in Godot mit Bild angesehen. Am 02.12.2026 mit der Nachbesserung von L1a ist die Karte auf Wunsch des Nutzers ganz entfallen, mit ihr `time_capsule_icon.png`; das Missionsfenster auf M bleibt |
| Zeitsteuerung, Staub und Funkeln (M18) | erledigt am 22.11.2026: Kristall (7,3) in `TilesetDungeon.png`, `FX/Smoke/SmokeCircular` 8 à 30 × 14, `FX/Magic/Spark` wie bei den Truhen; in Godot mit Bild angesehen. Das Funkeln an der Zeitkapsel ist seit G2 entfernt |
| Spielverlauf (M21) | erledigt am 28.11.2026: Beerenbusch (4,14) und abgeerntet (6,14) in `TilesetNature.png`, Teich 48 × 48 bei Pixel (0, 96) in `TilesetWater.png`, Fass leer (4,0) und gefüllt (5,0) und Schild (0,2) in `TilesetElement.png`, `Items/Food/SeedBig3.png` als Beeren, `Items/Resource/Water.png` als Wasser; in Godot unter Xvfb als Bild geprüft – der Teich passt auf den grünen Boden der Steinzeit, die Beeren sind am Busch gut zu sehen |
| Logik der Steinzeit (L1a) | erledigt am 02.12.2026: `Items/Food/Honey.png` als Honig; `Actor/Monster/Bear/` angesehen, nicht eingebaut – Spalten abweichend, siehe Monster. Bär, Eiche, Bienenstock, Zeichen, Fluss, Furt und See sind Platzhalter, bis der Nutzer seine Grafiken bringt. Mit der Nachbesserung am selben Tag kein neues Bild; der Teich `TestPond` der Testkammer ist eine blaue Fläche |
| Eigene Natur-Grafiken (A4b) | erledigt am 10.12.2026: alle 26 Bilder unter `assets/nature/` vergrößert angesehen und ihr Raster gemessen, 4 leer; die 22 übrigen bereinigt – gleiche Maße, 5 bis 32 Farben –, vorher und nachher als Bild verglichen; in Godot geladen. Größe im Spiel: am 22.12.2026 entschieden – die Bilder bleiben, angepasst wird die Spielfigur |
| Tag & Nacht (T1) | erledigt am 10.12.2026: `Ui/Skill Icon/Meteo/` Sonne und Mond; die Feuerstellen in `tileset_camp.png`; `FX/Particle/Fire.png` und `FX/Elemental/Flam/`; Emotes noch einmal. In Godot unter Xvfb als Bild geprüft: Tönung in Testkammer und Steinzeit zu allen Tageszeiten, Höhle, Lichter an Zeitkapsel, Figur und Lagerfeuer, Sonne und Mond im HUD |
| Platzhalter für Wolf & Werwolf (T2) | erledigt am 10.12.2026, vergrößert: `Actor/Animal/DogBlack/SpriteSheet.png` 36 × 17 – zwei Bilder à 18 × 17, Stehen und Laufen, ein graugrüner Hund mit spitzen Ohren von der Seite, Blick nach rechts; `SpriteSheetWhite.png` derselbe Hund in Weiß mit Halsband. `Actor/Monster/Beast2/Beast2.png` 64 × 64 – graugrünes Ungeheuer mit hellen Stacheln und weißen Augen, 4 × 4 à 16, Spalten unten, oben, links, rechts wie üblich; `Beast` gleich aufgebaut, in Rot. Eingebaut mit T2 und in Godot unter Xvfb als Bild geprüft: der Hund am Tag und beim Ausweichen, nach links gespiegelt; die Verwandlung in zehn Bildern – Wechsel der beiden Bilder, Werwolf, Staubwolke aus `FX/Smoke/SmokeCircular` –; der Werwolf nachts mit „!“ und beim Biss, in der Testkammer und an der Furt der Steinzeit |
| Platzhalter für Bienen (T3) | erledigt am 11.12.2026, vergrößert: Im Paket gibt es keine Biene – `Butterfly` ist ein 16 × 16 großer Falter, viel zu groß; die Bienen malt deshalb der Code, drei mal zwei Pixel mit Flügeln. Blumen aus `TilesetFloorDetail.png`: rote Blumen (5, 2), weiße Blume (2, 0); die Blume aus `Backgrounds/Animated/Flower/` ist ein blasses Bodendetail 2 à 10 × 8, ohne Kontrast. Bienenwabe: `Items/Resource/GemYellow.png`, sechseckig und gelb – näher an einer Wabe als `BarGold` oder `Honey`. Mit Bild im Spiel angesehen, in der Testkammer und auf der Wiese der Steinzeit |
| Platzhalter für Ameisen (T4) | erledigt am 11.12.2026: Laut Dateiliste gibt es im Paket keine Ameise und keinen Ameisenhaufen; die kleinsten Krabbler unter `Actor/Monster/` – `SpiderRed`, `SpiderYellow`, `Larva` – haben Bilder mit 16 × 16, viel zu groß für eine Ameise. Die Ameisen malt deshalb der Code, zwei dunkelbraune Pixel – den hellen Krümel auf dem Rückweg gibt es seit der Nachbesserung „Statisten“ nicht mehr –; der Hügel ist aus sechs Flächen gebaut, 14 × 8 Pixel. Kein Bild aus dem Paket verwendet. Mit Bild im Spiel angesehen, auf der Wolfswiese der Testkammer und an der Eiche der Steinzeit, bei Tag und Nacht |
| Kandidaten für L1c | angesehen am 11.12.2026, vergrößert: `Actor/Animal/WildBoar/` – Wildschwein, 2 à 17 × 16 von der Seite –, `Actor/Animal/Monkey/` – kleiner Affe, 2 à 16 von der Seite –, `Actor/Character/Monkey/` – Affenmensch, zu groß –, `Actor/Monster/BlueBat/` und `YellowsBat/` – Fledermäuse, 4 × 4 à 16 –, `Actor/Monster/Snake/` und `Lizard/`; als Geschoss für den Affen eher `Items/Food/Seed1.png` (8 × 8, eine orange Frucht) als `Nut.png` (15 × 15, zu groß) |
| Wildschwein (C1) | erledigt am 12.12.2026: `Actor/Animal/WildBoar/SpriteSheet.png` gemessen – Hufe in Zeile 15, Bild 1 ab Spalte 1, Bild 2 ab Spalte 0 –, `Ui/Emote/emote28.png` „zZ“, `FX/Smoke/SmokeCircular` als Staub. Eingebaut mit C1 und in Godot unter Xvfb als Bild geprüft: das Wildschwein streifend, bei der Vorwarnung mit „!“ und Staub, im Ansturm, benommen am Fels mit dem weißen Ring, nachts mit „zZ“; nach links gespiegelt; in der Testkammer und in der Steinzeit. Nach dem Test am 12.12.2026 neu angesehen, ebenso unter Xvfb: wachsam mit „?“, beim Losstürmen mit „!“ und Staub, im Anlauf, nach dem Ausweichen ins Leere gelaufen; die Fledermaus im Anflug und im Sturzflug. Nach dem zweiten Test am selben Tag noch einmal unter Xvfb: das Wildschwein nach dem Ausweichen am Endpunkt, die Figur beim Treffer weiß aufblitzend im Rückstoß und danach blinkend gut 2 Kacheln vor ihm |
| Affe & Fledermäuse (C3) | erledigt am 12.12.2026: `Actor/Animal/Monkey/SpriteSheetBrown.png` gemessen – die Füße von Bild 1 in Zeile 12, Bild 2 endet in Zeile 10 –, `Actor/Monster/BlueBat/SpriteSheet.png` – vier Richtungen à vier Bilder, fast die ganze Zelle –, `Items/Food/Seed1.png` als Frucht. Eingebaut mit C3 und in Godot unter Xvfb als Bild geprüft: der Affe vor seinem Baum, mit „!“ und der Frucht im Flug, nachts schlafend mit „zZ“; die Fledermäuse über ihren Schatten in der Höhle, beim Zittern mit „!“ und im Sturzflug; in der Testkammer und in der Steinzeit. Die Fledermäuse sind seit dem zweiten Test am 12.12.2026 in keinem Level mehr – zurückgestellt |
| Sippe (C4) | erledigt am 18.12.2026: `tileset_camp.png` und `TilesetFloorDetail.png` nach Fell und Zahn durchgesehen, `Items/Object/Bag.png` – ein brauner Beutel –, `Items/Weapons/Bone/Sprite.png`, `Ui/Skill Icon/Items & Weapon/Amulet.png` und `Armor.png` verglichen: nichts passt als Fellumhang oder Wolfszahn. Die beiden Symbole sind deshalb gezeichnet, 16 × 16 in den Farben des Pakets, siehe „Eigene Testgrafik“. Die Äste am Boden zeigen das Symbol `Items/Resource/Branch.png`; die NPCs tragen ihre Skins aus M15 und M17; das Lagerfeuer ist das aus T1. In Godot unter Xvfb als Bild geprüft: das Lager am Tag und in der Nacht mit brennendem Feuer, der Jäger unterhalb der Furt, ein Ast am Boden, die Gespräche – jede Zeile passt in drei Zeilen des Fensters –, das Inventar mit beiden Symbolen, das Missionsfenster mit beiden Nebenmissionen; in der Testkammer der Durchgang auf der Wolfswiese und das Lager |
| Statisten der Sippe (N2) | erledigt am 19.12.2026: `CaveLion2` hat dieselben Blätter wie `CaveLion`, Löwenfell orange, Gesicht blaugrau; `Caveman` war schon geprüft. Zwei Skins, die keiner der NPCs trägt, mit denen man spricht. In Godot unter Xvfb im Lager der Testkammer angesehen: tags gehen beide, nachts stehen sie vor dem Feuer |
| Töne | nur die Namen bekannt; anhören kann nur der Nutzer |
