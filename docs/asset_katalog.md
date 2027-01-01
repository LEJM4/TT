# Grafik-Katalog – Ninja Adventure Asset Pack

Stand: 31.12.2026 · erstellt aus der Dateiliste (Namen und Pixelgrößen) · **vom 16.11. bis 26.12.2026 teilweise am Bild geprüft** – siehe „Prüfstand am Bild“ am Ende · eigene Grafik des Nutzers unter „Eigene Testgrafik“ und „Eigene Grafik – Natur der Steinzeit“, seit C4 dort auch zwei Symbole von Claude, seit A4c drei Höhlenmalereien und der umgefärbte Bär, seit L3a Burg, Brunnen, Steg, Getreide und Drachenflügel, seit Z die Zeitkapsel innen und die Zeitkarte, seit L2a die Antike, seit L4a die Industriestadt; seit dem 28.12.2026 Bilder des Nutzers aus der Bild-KI, siehe dort, zuletzt seine drei Häuser im Cozy-Stil. Am selben Tag für die Samuraizeit durchgesehen, was das Paket schon hat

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
  Am 22.12.2026 für den Ablauf „Mittelalter“ alle Porträts angesehen: `Woman` – blond, verärgerter Blick – passt zur Dorfmagd, `Knight` und `KnightGold` zu den Wachen, `Boy`, `Child`, `EggBoy` und `EggGirl` zu den Kindern; `Actor/Monster/Dragon` und `DragonYellow` – 4 × 4 à 16 – zum Babydrachen, `Actor/Boss/DragonGreen` zum großen Drachen, `Backgrounds/Animated/WaterMill` zur Wassermühle. Einen König und einen Dorfnarren mit Mütze gibt es im Paket nicht.
  Eingebaut mit L3a am 24.12.2026: `Woman` Dorfmagd, `Monk2` Schmied, `OldMan2` Fischhändler, `OldMan3` Bauer, `OldMan` Müller, `Villager4` Wirt, `Villager5` Marktfrau, `Knight` Wache, `Boy`, `EggBoy`, `EggGirl` Kinder, `Villager` und `Villager3` Dorfbewohner; dazu `Actor/Monster/Dragon/SpriteSheet.png` als Babydrache mit eigenen Flügeln.
- **Dorfbewohner:** Villager, Villager2 bis Villager6, Village6, Boy, Child, Woman, OldWoman, OldMan, OldMan2, OldMan3, ManGreen
- **Japan:** NinjaBlue, NinjaBlue2, NinjaBomb, NinjaDark, NinjaEskimo, NinjaFire, NinjaGray, NinjaGreen, NinjaLeaf, NinjaMageBlack, NinjaMageOrange, NinjaMasked, NinjaRed, NinjaRed2, NinjaThunder, NinjaWater, NinjaYellow, RedNinja3, Samurai, SamuraiBlue, SamuraiRed, Master, Tengu, Tengu2, FighterRed, FighterWhite
  Am 28.12.2026 für die Samuraizeit vergrößert angesehen, noch nicht eingebaut: `Samurai` – Strohhut, langes schwarzes Haar, rotes Gewand; der Körper endet am unteren Bildrand, Füße sieht man nicht – und `SamuraiRed` – gelber Strohhut mit weißem Punkt, langes weißes Haar, ein Auge zu, mit Füßen –, beide 4 × 4 à 16 wie üblich, dazu `Attack` 64 × 16: vorgesehen als Samurai ohne Herrn und als Angeber Gonbei. Für das Dorf sind `Hunter`, `ManGreen` und die `Villager` vorgesehen, umgefärbt. `Monk2` ist ein Mönch mit Glatze, trägt im Mittelalter aber schon den Schmied; in Schwarz oder Violett umgefärbt taugt er für die Mönche im Hintergrund
- **Modern, Zukunft:** RobotGreen, RobotGrey, RobotCamouflage, CamouflageGreen, CamouflageRed, Inspector
- **Fabelwesen und Sonstige:** DemonGreen, DemonRed, EggBoy, EggGirl, Eskimo, Flam, GoldStatue, Statue, GreenPig, Pig, Lion, LionBoy, LionOrange, LionYellow, MaskFrog, MaskRacoon, MaskGoldRacoon, Monkey, MonkeyBoxerBlue, MonkeyBoxerRed, Spirit

**Abweichungen**

- `Child` und `OldWoman`: nur `SpriteSheet.png` mit 64 × 32, kein `SeparateAnim/`
  Eingebaut mit L3b am 24.12.2026: `FighterRed` als Dorfnarr – blond mit roter Nase –, `Child` als Verkleidung der Figur (Zeile 0 Stehen, Zeile 0 und 1 Gehen), `Knight` dazu mit `Attack` und `Dead` als kämpfende Wache
  Eingebaut mit L3c am 24.12.2026: `FighterWhite` als Koch – weiße Jacke, die Mütze hat Claude gezeichnet –, `Noble` als Diener und als Verkleidung der Figur, `KnightGold` als Hauptmann, auch mit `Attack` und `Dead`. Einen König hat das Paket nicht
  Eingebaut mit L2a am 25.12.2026: `SorcererOrange` Erfinderin, `LionBoy` Herkules, `Princess` Priesterin, `Sultan2` Händler, `Village6` Hirte, `CamouflageGreen` Fischer – mit Strohhut –, `OldWoman` Olivenverkäuferin, `Villager2`, `Villager6` und `FighterWhite` Bürger, `Master` nur als Porträt des Philosophen; `GladiatorBlue` in Bronze umgefärbt als Wächter vor dem Tempel
  Eingebaut mit L2b am 25.12.2026: `Villager5` als Ausrufer vor dem Stadion; auf den Rängen `Villager` bis `Villager6`, `Village6`, `Woman`, `OldMan`, `OldMan2`, `OldWoman`, `Boy`, `EggBoy`, `EggGirl`, `Child`, `Hunter`, `Sultan`, jede nur mit dem Bild von vorn oder von hinten, in `arena/`
  Eingebaut mit L4a am 26.12.2026: `SorcererBlack` Frau Funke, `Inspector` Kommissar, `Child` Kalle, `OldMan2` Schaffner, `OldMan3` Gärtner – er ist der Nachfahre des Bauern und hat dessen Gesicht –, `Villager4` Bäcker, `Monk` und `FighterRed` Arbeiter; umgefärbt `ManGreen` als Fritzi, jetzt rot, und `RobotGreen` als Pförtner, stahlblau mit roter Mütze. In Grün sahen beide der Spielfigur zu ähnlich
  Eingebaut mit L4b am 26.12.2026: `SamuraiBlue` Packer; umgefärbt oder ergänzt `RobotGrey` als Wachroboter, violett mit gelbem Band, `Woman` als Fritzis Mama mit Kopftuch und Schaufel, `Noble` als Direktor mit Zylinder
  Eingebaut mit L4c am 26.12.2026: `Monster/MouseBlack` und `Monster/Mouse` als Mäusevater mit Mütze und Mäusemutter mit Kopftuch, `Woman` als Fritzis Mama zu Fuß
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
Ausnahme `Bear`, am 02.12.2026 vergrößert angesehen: rotbrauner Bär im Raster 4 × 4 à 16, aber die Spalten stehen in der Reihenfolge unten, links, oben, rechts – `Racoon` und `Slime` halten sich an die übliche. Seit A4c trägt der Begleiter Bär eine umgestellte, braun gefärbte und feinere Kopie davon, `assets/test_art/animals/bear.png`, bis der Nutzer seine Grafik bringt.
Am 11.12.2026 für den Vorschlag L1c vergrößert angesehen: `BlueBat/SpriteSheet.png` und `YellowsBat/SpriteSheet.png` im üblichen Raster 4 × 4 à 16 – Fledermäuse mit Flügelschlag, blau und gelb –, vorgesehen für die Fledermäuse in C3; `Snake/Snake.png` 64 × 64 – eine rote Kobra mit hellem Kopf, vier Richtungen –; `Lizard/Lizard.png` 64 × 64 – eine grüne Echse mit Schädelmaske. Schlange und Echse sind nicht verwendet. Am 12.12.2026 gemessen und mit C3 eingebaut: `BlueBat/SpriteSheet.png` als Fledermaus, `data/skins/bat.tres` – Spalten unten, oben, links, rechts wie üblich, je vier Bilder Flügelschlag; das Bild füllt die Zelle fast ganz, 16 Pixel breit und 15 bis 16 hoch. `offset` (0, −12), damit sie über ihrem Schatten fliegt. Ein Bild einer hängenden Fledermaus gibt es nicht; beim Hängen schlägt sie langsam mit den Flügeln. Seit dem zweiten Test am 12.12.2026 zurückgestellt: Die Fledermäuse stehen in keinem Level mehr, Skin und Szene bleiben.
`Beast2`, am 10.12.2026 vergrößert angesehen: graugrünes Ungeheuer mit hellen Stacheln und weißen Augen im üblichen Raster 4 × 4 à 16, das Bild bis zur Unterkante gefüllt; `Beast` gleich aufgebaut, in Rot. Eingebaut mit T2 als Platzhalter für den Werwolf: `data/skins/werewolf.tres` – Stehen das erste Bild je Richtung, Laufen 4 à 8/s. Nachts ist er dunkel, im Schein der Figur gut zu sehen.

Axolot, AxolotBlue, Bamboo, BambooYellow, Bear, Beast, Beast2, BlueBat, Butterfly, ButterflyBlue, Cyclope, Cyclope2, Dragon, DragonYellow, Eye, Eye2, Fish, FishRed, Flam, Flam2, GoldRacoon, GreenOctopus, Grey Trex, HeartGreen, HeartRed, KappaGreen, KappaRed, LanternGreen, LanternRed, Larva, Larva2, Lizard, Lizard2, Mole, Mole2, Mollusc, Mollusc2, Mouse, MouseBlack, Mushroom, Mushroom2, Octopus, Octopus2, Owl, Owl2, Panda, Racoon, RedOctopus, Reptile, Reptile2, Skull, SkullBlue, Slime, Slime2, Slime3, Slime4, Snake, Snake2, Snake3, Snake4, SpiderRed, SpiderYellow, Spirit, Spirit2, TRex, YellowsBat

Eingebaut mit L2a: `Cyclope` als einäugige Krabbe, übliches Raster 4 × 4 à 16, `data/skins/crab.tres`

## Bosse – `Actor/Boss/<Name>/`

Jede Animation ist ein waagerechter Streifen. Die Bildgröße stammt aus der zugehörigen Vorschau-GIF, die Bildzahl aus Streifenbreite ÷ Bildbreite.

| Boss | Bild | Animationen (Bilder) |
| --- | --- | --- |
| DemonCyclop, DemonCyclop2 | 50 × 50 | Idle 5, Walk 6, Hit 3 – eingebaut mit L2a: `Idle` und `Hit` als Zyklop, der aus der Ferne wirft, `world/boulder/cyclops_thrower.tscn`; mit L2c: `Faceset` als Sprecherbild, aus `Idle`, `Walk` und `Hit` das Blatt `cyclops/body.png`, siehe unten |
| GiantFlam, GiantSpirit | 50 × 50 | Idle 5, Hit 3 |
| GiantBamboo, GiantBamboo2 | 62 × 62 | Idle 6, Walk 12, Attack 5, Charge 3, Hit 4 |
| GiantFrog, GiantFrog2 | 40 × 40 | Idle 5, Jump 6, Attack 3, Charge 7, Hit 3 |
| GiantRacoon, GiantRacoonGold | 60 × 60 | Idle 6, Jump 5, Attack 4, Charge 2 |
| GiantSlime, GiantSlime2 | 62 × 52 | Idle 5, Jump 13, Hit 5 |
| GiantBlueSamurai, GiantRedSamurai | 96 × 48, Angriff 96 × 96 | Idle 6, Walk 6, Hit 4, AttackLeft/Right 4, ChargeLeft/Right 3 – `GiantRedSamurai` am 28.12.2026 angesehen: rund, rote Rüstung, goldener Mond am Helm, in jeder Hand ein Schwert, Blick nach vorn; `Charge` hebt ein Schwert, `Attack` schlägt einen weiten Bogen mit weißer Spur. Vorgesehen als Akagane, Gegner am Ende der Samuraizeit |
| SquidGreen, SquidRed | 76 × 79 | Idle 4, Walk 4, Attack 6, AttackLoop 4, Shoot 5, Hit 4 |
| TenguRed | 82 × 82 | Idle 6, Walk 10, Attack 15, Trans 11, Hit 8 |
| TenguBlue | 68 × 68, Walk und Attack 82 × 82 | Idle 6, Walk 10, Attack 15, Trans 11, Hit 8 |
| DragonBlue, DragonGreen | Einzelteile | `Head` 44 × 46, `Body1` und `Body2` 31 × 27, `BodyEnd` 29 × 40, `Wing` 57 × 57 – ein Boss aus Gliedern. Geprüft und eingebaut mit L3c am 24.12.2026: `DragonGreen` als Drachenmutter – Teile doppelt so fein, dazu von Claude offene, müde und geschlossene Augen, ein aufgerissenes Maul, Eisenbänder und die Flügel in drei Haltungen, siehe `dragon/` unter „Eigene Testgrafik“ |

Hinweis: Bei `GiantFrog` heißt die Datei `Idle40x40.png`, bei `GiantFrog2` `Idle.png`.

## Tiere – `Actor/Animal/<Name>/`

26 Tiere, meist mehrere Farben. Regelfall: `SpriteSheet<Farbe>.png` mit 32 × 16 = 2 Bilder à 16; dazu `Faceset<Farbe>.png` mit 38 × 38.

Cat, CatBlack, CatCyclop, CatOrange, CatWhite, Chicken, Cow, Dog, Dog2, DogBlack, DogOrange, DogYellow, Donkey, Fish, Frog, Hamster, Horse, Hyena, Lion, LionCub, Lioness, Monkey, Parrot, Pig, Racoon, WildBoar

Abweichende Maße (⚠ jeweils 2 Bilder nebeneinander): CatOrange 44 × 17, CatWhite 34 × 15, DogBlack 36 × 17 (am 10.12.2026 geprüft: 2 à 18 × 17, Blick nach rechts – Stehen und Laufen, die Pfoten in der letzten Zeile; eingebaut mit T2 als Platzhalter für den Wolf: `data/skins/wolf.tres`, nur von der Seite, nach links gespiegelt, `offset` (0, −3)), DogOrange 36 × 16, DogYellow 42 × 17, Hamster 30 × 13 bis 15, Hyena 28 × 13, WildBoar 34 × 16 (am 11.12.2026 geprüft: 2 à 17 × 16, Blick nach rechts – Stehen und Laufen, ein rotbraunes Wildschwein mit dunkler Mähne und hellem Hauer, die Hufe in Zeile 15; `SpriteSheetGray.png` derselbe in Graugrün; eingebaut mit C1 als Wildschwein: `data/skins/wild_boar.tres`, nur von der Seite, nach links gespiegelt, `offset` (0, −2)), Lion und Lioness 32 × 23.

Am 11.12.2026 für den Vorschlag L1c vergrößert angesehen: `Monkey/SpriteSheetBrown.png`, `SpriteSheetGrey.png` und `SpriteSheetBlack.png` im Regelmaß 32 × 16 – ein kleiner Affe von der Seite mit langem Schwanz, 2 à 16 × 16, Blick nach rechts; vorgesehen für den Affen in C3. Am 12.12.2026 gemessen und mit C3 eingebaut: `SpriteSheetBrown.png` als Affe, `data/skins/monkey.tres` – Bild 1 sitzend, der Schwanz links eingerollt, die Füße in Zeile 12; Bild 2 gestreckt, es endet in Zeile 10. Stehen ist Bild 1, der Wurf Bild 2; `offset` (−2, 1), weil der Körper rechts im Bild liegt; nach links gespiegelt. Zum Vergleich `Actor/Character/Monkey/` – ein Affenmensch mit gelbem Kamm im Raster der Figuren, `Attack.png` ein Stoß zur Seite –, als Tier zu groß.
Seitenansichten: Cow 48 × 16, Donkey und Horse 46 × 16, Lion und Lioness 60 × 16. Eingebaut mit L3a: `Chicken` weiß und braun, `Pig/SpriteSheetPink`, `Cow/SpriteSheetWhiteSide`, `Donkey/SpriteSheeGreySide` – der Tippfehler steht so im Paket –, `Cat/SpriteSheet`. Alle Blätter haben nur eine Blickrichtung; die andere spiegelt der Skin. Eine Möwe und ein Schaf hat das Paket nicht, beide sind gezeichnet, siehe „Eigene Testgrafik“.

## Kacheln – `Backgrounds/Tilesets/`

Alle im 16er-Raster. Der Inhalt ist aus dem Namen geschlossen, außer wo „gesichtet“ steht.

| Datei | Größe | Kacheln | Inhalt laut Name |
| --- | --- | --- | --- |
| `TilesetNature.png` | 384 × 336 | 24 × 21 | Bäume, Felsen, Büsche – gesichtet; am 17.11.2026 geprüft, Zellen als (Spalte, Zeile): Bäume 32 × 32 bei (0,0) rund, (2,0) Tanne, (4,0) kahl, (6,0) mit Wurzeln; große Stümpfe 32 × 32 bei (0,8) braun und (2,8) orange; kleiner Stumpf (4,8), Holzklotz (5,8); Büsche (7,10) bis (9,11); Steine (7,12) blaugrün, (8,12) rund blau, (9,12) Eiszacken weiß-blau, (11,13) hell und rund, eher ein Schneeball; Schnee (10,12), (10,13). Für M9 genauer angesehen: braune Felsen 32 × 32 bei (15,10) und (15,12), klein bei (17,13), (18,13), (19,13); graugrüne Felsen 32 × 32 bei (15,14) und (15,16), klein bei (17,17), (18,17), (19,17) – sie passen zum Symbol `Items/Resource/Rock.png`; Kiesel in Zeile 18 ab (15,18); ein schmaler Baum in Spalte 13 von Zeile 16 bis 18, die Krone 24 Pixel breit und 4 Pixel über die Nachbarspalten, dazu ein fallender Stamm (14,17) und ein Stumpf mit Kerbe (14,18); große Bäume 48 × 48 bei (0,18) rosa, (3,18) grün, (6,18) weiß, (9,18) orange. Eingebaut mit M9: Baum (0,0) und Stumpf (2,8) in `data/skins/tree.tres`, Stein (17,17) in `rock.tres`. Am 28.11.2026 für M21 angesehen: (4,14) und (5,14) graugrüne Büsche mit roten und orangen Beeren, (6,14) derselbe Busch ohne Beeren – darunter in Zeile 15 braune Felsen mit Erz; eingebaut mit M21 als Beerenbusch, voll (4,14) und abgeerntet (6,14), in `data/skins/berry_bush.tres` |
| `TilesetRelief.png` | 320 × 192 | 20 × 12 | Klippen, Höhenstufen – gesichtet; geprüft am 25.12.2026 für L2a: Felswände in Zellen (4,5) bis (6,7) – linke Kante, Mitte, rechte Kante; oben, Mitte, unten –, Oberseite dazu ab (1,5). Eingebaut als Quelle 3 in `data/tiles/antiquity.tres` |
| `TilesetReliefDetail.png` | 192 × 192 | 12 × 12 | Details für Felsen; am 25.12.2026 angesehen: Höhleneingang mit Brettern, einzelne Brocken. Eingebaut mit L2a: `world/town/cyclops_cave.tscn`, `rock_…` |
| `TilesetFloor.png` | 352 × 417 | 22 × 26, dazu 1 Bildpunkt Rand | Böden: Gras, Erde, Sand, Schnee. Weg auf Gras in Zellen (0,7) bis (10,11), geprüft am 24.12.2026 für L3a: alle 47 Fälle, die ein Weg an seinen Nachbarn haben kann; volle Kachel (1,8), mit Ast (0,11) und (1,11), Gras allein (0,12) bis (4,12). Eingebaut als Terrain „Weg“ in `data/tiles/middle_ages.tres` |
| `TilesetFloorB.png` | 176 × 112 | 11 × 7 | Böden |
| `TilesetFloorDetail.png` | 256 × 80 | 16 × 5 | Bodendetails – am 11.12.2026 vergrößert angesehen: oben Laub, Steinchen, eine weiße Blume (2, 0), gelbe Punkte, Äste, Knochen, ein Schädel; in Zeile 2 und 3 Gras und Kräuter, grün und weiß, darunter rote Blumen (5, 2). Eingebaut mit T3 als Platzhalter für Blumen: `world/flower/flower.tscn` (5, 2) und `flower_white.tscn` (2, 0). Am 18.12.2026 für C4 genauer angesehen, Zeile 0: (5, 0) bis (8, 0) Äste und Zweige als Bodendetail, (11, 0) und (12, 0) orange Scherben, (13, 0) ein Schädel, (14, 0) ein Knochen, (15, 0) ein runder Stein – kein Zahn, kein Fell |
| `TilesetField.png` | 80 × 240 | 5 × 15 | Felder |
| `TilesetWater.png` | 448 × 272 | 28 × 17 | Wasser, Ufer – am 28.11.2026 für M21 angesehen: oben links Becken mit sandigem Rand, ab Zeile 6 dieselben auf Gras; ein runder Teich auf Gras füllt 48 × 48 ab Pixel (0, 96), als 48er-Zelle (0,2) – eingebaut mit M21 als Quelle in `data/skins/water_spring.tres`; sein Gras hat die Farbe (173, 188, 58), daraus der Boden der Steinzeit. Geprüft am 25.12.2026 für L2a: Meer mit Sandufer in den Zeilen 0 bis 4 und Stege aus Planken in den Zeilen 12 bis 16, je alle 47 Fälle; volle Kachel (1,1) und (1,13), Lichter (11,2) und (11,4), Fels im Wasser (12,0). Eingebaut als Quelle 0 in `data/tiles/antiquity.tres` |
| `TilesetHole.png` | 176 × 80 | 11 × 5 | Löcher, Gruben |
| `TilesetDesert.png` | 320 × 192 | 20 × 12 | Wüste – geprüft am 25.12.2026 für L2a: helle Häuser mit Flachdach, lang, über Eck, mit Terrasse und mit Kuppel, Leuchtturm – die Kuppeln sind im Paket grün, hier blau und rot umgefärbt –, vier Marktstände, Brunnen mit Gesicht, Löwe, Palmen, Agaven, Felsen. Die Zellen stehen in `THINGS` in `tools/make_town.py`; eingebaut als `world/town/` |
| `tileset_camp.png` | 368 × 144 | 23 × 9 | Lager – geprüft am 10.12.2026 für T1: Zelte, Säcke, Fässer, Kessel; drei Feuerstellen 32 × 32 ab Pixel (160, 48) eckig mit Brett, (192, 48) Steinring mit Asche, (192, 80) Steinring mit aufgeschichtetem Holz – unangezündet; ein Pfosten mit Laterne 16 × 32 ab (96, 80). Eingebaut mit T1: (192, 80) als Lagerfeuer `world/campfire/`; seit C4 steht es auch in der Steinzeit. Am 18.12.2026 für C4 angesehen: ein gegerbtes Fell 32 × 32 ab (160, 80) – hellbraun mit dunkleren Streifen, drei Farben, ohne dunklen Rand –, links daneben ab (128, 80) ein helles, geflecktes Fell; Zelte aus Fellen und Schlafrollen. Als Symbol für den Fellumhang zu groß, auf 16 × 16 verkleinert nur ein Fleck – das Symbol ist deshalb gezeichnet, siehe „Eigene Testgrafik“. Eingebaut mit L3a in `world/village/`: Holzstapel (0,0) 2 × 1, Strohballen (1,3) 2 × 2, Laterne (6,5) 1 × 2; Nest (12,3) 2 × 2 für den Babydrachen |
| `tileset_bed.png` | 224 × 192 | 14 × 12 | Betten; geprüft am 24.12.2026 für L3b: Einzelbetten 1 × 2 – rot (5,3), blau (12,3), geflickt (6,0) –, Doppelbetten 2 × 3 und quer 3 × 2, dazu Matratzen, Gestelle und dasselbe in Stein. Eingebaut in `world/interior/` |
| `TilesetHouse.png` | 528 × 368 | 33 × 23 | Häuser; Türen geprüft am 17.11.2026, Zellen als (Spalte, Zeile): Schiebetür (0,3), Gittertür mit Schloss (1,3), Holztür (2,3), Bogentür (8,3), dazu offene Türöffnungen (1,2) und (5,2) als Teil einer Hauswand; ein Eisenzaun mit Tor liegt in (9,10) bis (13,12). Eingebaut mit M8: Holztür (2,3) in `data/skins/door_wood.tres`. Am 24.12.2026 für L3a ganz vergrößert angesehen. Eingebaut in `world/village/`, Zelle links oben und Größe: Haus mit Strohdach und Fachwerk (0,0) 4 × 3, mit Steinwänden (8,0) 4 × 3, Schmiede (19,0) 4 × 3, Backhaus (23,0) 3 × 3, Giebelhaus (26,0) 3 × 3, Bauernhaus (25,7) 4 × 3 und (25,12) 4 × 2, Wirtshaus (25,14) 4 × 5, Stall (22,14) 3 × 2, Schuppen (19,19) 3 × 3; Marktbuden (16,16) und (19,16) je 3 × 2, Ladentisch (17,18) 3 × 1; Fässer mit Fisch, Kohl, Äpfeln (16,13) bis (18,13), Mehl, leer und mit Deckel (16,14) bis (18,14) je 1 × 2; Kisten mit Rüben, Möhren (19,14), (20,14), Brot (20,15); Amboss (29,15), Schmelzofen (29,13) 2 × 2, Ständer mit Werkzeug (14,10) und Schwertern (14,12) je 2 × 2, Hackklotz (32,18); Holzzaun (11,7), Enden (10,6) und (10,7), senkrecht (11,6) |
| `TilesetTowers.png` | 384 × 96 | 24 × 6 | Türme |
| `TilesetVillageAbandoned.png` | 320 × 192 | 20 × 12 | verlassenes Dorf |
| `TilesetDungeon.png` | 192 × 64 | 12 × 4 | Dungeon – geprüft am 17.11.2026, Zellen als (Spalte, Zeile): Schlüsselloch-Block (0,0) und (1,0), roter Knopf oben (0,1) und gedrückt (1,1), Druckplatte oben (2,1) und gedrückt (3,1), Stacheln oben (4,1) und unten (5,1), Glasblöcke (0,2) und (1,2), Kugeln auf Sockeln (2,2) bis (7,2), Farbblöcke (0,3) und (1,3), leerer Sockel (2,3), Schalter rot (3,3) und blau (4,3), kleine Schalter (5,3) und (6,3), Kristall (7,3), Steinblock (8,3). Türen gibt es hier keine. Eingebaut mit M8: Druckplatte (2,1) und (3,1), Hebel (3,3) und (4,3). Am 21.11.2026 vergrößert angesehen: (3,2) graue, (4,2) blaue Kugel auf einem Sockel, der die ganze Zelle füllt; eingebaut mit M16 als Zeitanker – grau, bis man dort rastet, blau als Rückkehrpunkt. Am 22.11.2026 vergrößert angesehen: (7,3) ist ein weiß-grüner Kristall mit sechs Kanten auf einem Sockel; eingebaut mit M18 als Zeitsteuerung in der Zeitkapsel (`data/skins/time_console.tres`) |
| `TilesetElement.png` | 256 × 240 | 16 × 15 | einzelne Objekte: Kisten, Fässer, Möbel – gesichtet; am 17.11.2026 geprüft, Zellen als (Spalte, Zeile): Kiste (0,0), Topf (1,0), Fass offen (4,0), Truhe (3,1); Gittertor (1,11), Gitterzaun (2,11) bis (4,11), Zellentür (5,11), offene Luken mit Treppe (6,11) bis (9,11), Treppen (6,12) bis (9,12), geschlossene Luken (6,13) bis (9,13) – je in vier Farben. Eingebaut mit M8: Gittertor (1,11) in `data/skins/gate_bars.tres`; mit M9: Kiste (0,0) in `crate.tres`, Topf (1,0) in `pot.tres`; mit M17: die beige offene Luke mit Treppe (6,11) als Ausgang in `level_exit.tres`. Am 28.11.2026 für M21 angesehen: (5,0) dasselbe Fass wie (4,0), oben mit blauem Wasser; (0,2) ein Holzschild mit hellen Schriftzeilen; (2,6) eine blaugrüne Tafel. Eingebaut mit M21: das Fass als Kühlsystem der Zeitkapsel, leer (4,0) und gefüllt (5,0), in `cooling_system.tres`, das Schild (0,2) in `sign_post.tres`. Eingebaut mit L3a: Brunnen (7,1) 1 × 2, Vogelscheuche (15,0), Wäscheleine (11,2) bis (15,3), Wagen leer (0,3) und beladen (2,3) je 2 × 2, gespiegelt; seit L3b die Möbel in `world/interior/`: langer Tisch (2,10) 3 × 1, kleiner Tisch (3,9), Stuhl (0,9), Bücherregal (8,7) und leeres Regal (10,7) je 2 × 2, Schrank (1,7) 1 × 2, Kommode (6,7) 2 × 2, Topfpflanze (0,7) 1 × 2, Truhe (3,1), Krug (0,10), Vorhänge (7,9) und (8,9) 3 × 1, Strohmatte (13,4) 3 × 3 |
| `TilesetLogic.png` | 128 × 160 | 8 × 10 | geprüft am 17.11.2026: keine Spielobjekte, sondern Markierungen in acht Farben – Flächen, Schlüssel, Auge, Truhe, Fragezeichen, Kreuz, Buchstaben A bis D; wohl für den Leveleditor. Seit M20 ist das rote Kreuz (4,5) das Lösch-Symbol in der Spielstand-Auswahl, unter der Maus das weiße (7,5) – geprüft und eingebaut am 22.11.2026 |
| `Pipes.png` | 240 × 48 | 15 × 3 | Rohre |
| `Interior/TilesetInterior.png` | 256 × 320 | 16 × 20 | Möbel, Innenräume |
| `Interior/TilesetInteriorFloor.png` | 352 × 272 | 22 × 17 | Innenböden. Pflaster in Zellen (0,12) bis (10,16), geprüft am 24.12.2026: dieselbe Anordnung wie der Weg in `TilesetFloor.png`, alle 47 Fälle. Eingebaut mit L3a als Terrain „Pflaster“ in `data/tiles/middle_ages.tres`, im Burghof; seit L3b alle sechs Böden als Terrains in `data/tiles/interior.tres`: Ziegel hell (0,0), Ziegel orange (0,6), Platten sandfarben (11,0), Platten grün (11,6), Pflaster hell (0,12), Pflaster dunkel (11,12), je 47 Fälle |
| `Interior/TilesetWallSimple.png` | 160 × 176 | 10 × 11 | Wände: vier Rahmen zu 5 × 5 – creme ab (0,0), orange ab (5,0), brauner Stein ab (0,6), grüner Stein ab (5,6) –, geprüft am 24.12.2026. Im Rahmen, von seiner Ecke aus: Ecken (0,0), (4,0), (0,4), (4,4); gerade oben (3,0), unten (3,4), links (0,1), rechts (4,1); mit Ende neben einer Lücke oben (1,0) und (2,0), unten (1,4) und (2,4), links und rechts Zeile 2 und 3. In der Mitte eine Säule 2 × 2. Eingebaut mit L3b als Quelle „Wände“ in `data/tiles/interior.tres` |
| `Interior/Elements.png` | 144 × 48 | 9 × 3 | Kleinteile |

Fahrzeuge in `Backgrounds/Vehicles/`: `Boat.png` 80 × 32, `Crane.png` 33 × 36, `FishNet.png` und `FishNetFull.png` 33 × 25, `Sail.png` 30 × 43. Eingebaut mit L2a: Boot mit und ohne Segel, Kran, Netz – `world/town/ship`, `rowboat`, `boat_crane`, `fish_net`.

## Animierte Kacheln – `Backgrounds/Animated/`

| Ordner | Datei | Größe | Bilder |
| --- | --- | --- | --- |
| `Flag/` | `Flag<Farbe>16x16.png`, 8 Farben | 64 × 16 | 4 à 16 |
| `Plant/` | `SpriteSheet16x16.png` | 64 × 16 | 4 à 16 |
| `Water Ripples/` | `SpriteSheet16x16.png`, `SpriteSheetPurple.png` | 64 × 16 | 4 à 16 – eingebaut mit L2a als Spiegelung im Meer, Quelle 4 in `data/tiles/antiquity.tres` |
| `Waterfall/` | `TopSheet16x16.png`, `MiddleSheet16x16.png` | 80 × 16 | 5 à 16 |
| `Waterfall/` | `BottomSheet16x16.png` | 48 × 16 | 3 à 16 |
| `Conveyor Belt/` | `Left.png`, `Middle.png`, `Right.png` | 32 × 16 | 2 à 16 |
| `QuickSand/` | `QuickSand32x32.png` | 256 × 32 | 8 à 32 |
| `MillPropeller/` | `MillPropeller_A_64x64.png`, `_B_` | 256 × 64 | 4 à 64 |
| `WaterMill/` | `Watermill_A_34x36.png`, `_B_` | 102 × 36 | 3 à 34 × 36 – eingebaut mit L3a: `_A_` als Wasserrad der Mühle, `world/village/water_wheel.tscn` |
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
| `Elemental/Water` | `SpriteSheet.png` | 440 × 33 | 10 à 44 × 33 – vermessen am 25.12.2026: Wasser spritzt hoch und fällt auseinander; eingebaut mit L2a als Fontäne, `data/effects/boulder_splash.tres` |
| `Magic/Boost`, `Shield` | `SpriteSheet*.png` | 424 × 35, 144 × 26 | `Boost` am 22.11.2026 angesehen: ein Kraftschub um eine Figur – Funken fliegen heran, die Figur leuchtet weiß auf; die Bilder liegen ungleich breit im Streifen, das Vorschau-GIF hat 11 Bilder à 80 ms, das letzte 200 ms; ungenutzt. `Shield` ⚠ unklar, laut Vorschau-GIF 6 Bilder à 60 ms |
| `Magic/Spark` | `SpriteSheet.png` | 270 × 35 | 10 à 27 × 35 – goldenes Funkeln, großer Stern im dritten Bild; das Vorschau-GIF hat 10 Bilder à 0,1 s. Geprüft am 17.11.2026, eingebaut mit M10 als Funkeln beim Öffnen einer Truhe; seit M16 auch beim Rasten am Zeitanker und seit M18 an der Tür der bereiten Zeitkapsel (`data/effects/capsule_ready.tres`). Seit G2 am 28.11.2026 funkeln Zeitanker und Zeitkapsel auf Wunsch des Nutzers nicht mehr – nur noch die Truhen |
| `Smoke/SmokeCircular` | `SpriteSheet.png` | 240 × 14 | 8 à 30 × 14 – geprüft am 22.11.2026: ein brauner Staubring, der aus der Mitte flach auseinanderläuft und verweht; das Vorschau-GIF hat 8 Bilder à 60 ms. Eingebaut mit M18 als Staub bei der Landung der Zeitkapsel (`data/effects/capsule_dust.tres`); seit T2 auch am Ende der Verwandlung des Wolfs, mit 14 Bildern je Sekunde (`data/effects/wolf_transform.tres`); seit C1 beim Ansturm – hinter dem Gegner bei der Vorwarnung mit 12 Bildern je Sekunde (`data/effects/charge_windup.tres`), vor ihm beim Aufprall mit 16 (`charge_crash.tres`) |
| `Slash/` | `SpriteSheetArc.png`, `Circular`, `Multi`, `Slash01`, `Slash02`, `Slash03` | 228 × 34 bis 396 × 50 | ⚠ unklar |
| `Projectile/Kunai`, `Projectile/Shuriken` | `SpriteSheet.png` | 650 × 59, 690 × 54 | ⚠ unklar |

Geprüft am 16.11.2026: `Attack/SlashCurved`, `Attack/Cut`, `Smoke/Smoke` und `Magic/Circle/SpriteSheetWhite.png` – Bildzahl wie angegeben. Am 17.11.2026 für A2 Bild für Bild vermessen und eingebaut, Werte in `data/effects/`: `SlashCurved` – ein Bogen schwingt von unten über rechts nach oben um die Bildmitte, die Sichel liegt rechts davon in den Spalten 14 bis 31; `Cut` – ein schräger Schnitt mit Funken von links unten nach rechts oben, fast über das ganze Bild; `Smoke/Smoke` – eine Wolke wächst aus der unteren Mitte auf knapp 30 Pixel; `Circle/SpriteSheetWhite.png` – ein weißer Ring wächst von 10 auf 28 Pixel Durchmesser, mittig. Alle Bilder sind nicht leer.

**Geschosse** in `FX/Projectile/`: `Arrow.png` 13 × 5 (zeigt nach rechts – geprüft), `Kunai.png` 14 × 5 (zeigt nach rechts – geprüft am 17.11.2026), `BigKunai.png` 35 × 9, `Shuriken.png` und `ShurikenMagic.png` 32 × 16 (2 à 16; bei `Shuriken.png` zwei Drehbilder – geprüft am 17.11.2026), `BigShuriken.png` 46 × 23 (2 à 23), `Fireball.png`, `EnergyBall.png` und `SpriteSheetRock.png` 64 × 16 (4 à 16; `SpriteSheetRock.png` geprüft am 18.11.2026: vier Drehbilder eines großen Felsbrockens, fast 16 × 14 – als geworfener Stein zu groß), `BigEnergyBall.png` 96 × 24 (4 à 24), `CanonBall.png` 80 × 16 (5 à 16), `IceSpike.png` 144 × 10, `PlantSpike.png` 96 × 20.

**Partikel** in `FX/Particle/` als schmale Streifen: Bamboo, Clouds, Fire, Grass, Leaf, LeafPink, Rain, RainOnFloor, Rock, RockGray, Snow, Spark, Vase, Wood. Geprüft am 17.11.2026: Die meisten sind keine Animationen, sondern einzelne Bruchstücke nebeneinander – `Wood.png` 6 à 16, `Vase.png` 6 à 14, `Leaf.png` und `LeafPink.png` 6 à 12 × 7, `Grass.png` 6 à 12 × 13, `Rock.png` und `RockGray.png` 5 à 16, `Bamboo.png` 6 à 16; `Spark.png` sind 7 à 10 × 8 Funken von klein über groß zu klein. Geprüft am 10.12.2026: `Fire.png` sind 12 à 8 × 12 – eine Flamme von schmal und hoch über groß zu klein; Bild 3 bis 7 (Index 2 bis 6) ergeben eine lodernde Flamme. So nachgemessen am 24.12.2026: Vorher standen hier 8 à 12 × 12, und das Lagerfeuer zeigte je Bild anderthalb Flammen. `FX/Elemental/Flam/` ist ein Feuerstoß wie eine Explosion, kein Feuer, das brennt. `AllPreview.png` zeigt alle zusammen. Eingebaut mit M9: `Vase.png`, `Wood.png`, `Leaf.png` und `RockGray.png` als Splitter in `data/effects/debris_*.tres` – `RockGray.png` ist beige und wird dort graugrün gefärbt –, `Spark.png` als Funke beim Abprallen in `data/effects/spark.tres`. Eingebaut mit M14: Bild 5 von `Rock.png` (Index 4) – ein runder orangefarbener Stein, etwa 10 × 10 Pixel – als geworfener Stein der Steinwerferin in `data/enemies/stone_thrower_throw.tres`. Für die Samuraizeit am 28.12.2026 gemessen: `Rain.png` und `RainOnFloor.png` je 24 × 8, drei Bilder à 8 – ein fallender Tropfen, ein Ring am Boden, der aufplatzt –, noch nicht eingebaut. Seit M19 funkelt `Spark.png` auch an den Fundstücken, langsamer mit 12 Bildern je Sekunde (`data/effects/unlock_twinkle.tres`).

**Umgebung** in `FX/Environment/`: `Fog.png` 320 × 180, `Raylight.png` 216 × 102.

## Gegenstände – `Items/`

| Ordner | Inhalt |
| --- | --- |
| `Treasure/` | `LittleTreasureChest.png` 32 × 16 und `BigTreasureChest.png` 32 × 14 (je 2 Bilder: zu und offen – geprüft), `GoldKey.png`, `SilverKey.png`, `GoldCoin.png`, `SilverCoin.png`, `Coin2.png` 40 × 10 (4 à 10), `GoldCup.png`, `SilverCup.png`. Am 17.11.2026 für den Vorschlag zu M10 genauer angesehen: die kleine Truhe türkis mit Goldrand, 2 à 16 × 16, links zu, rechts offen; die große rot, 2 à 16 × 14; die Schlüssel 12 × 8, golden und silbern. Eingebaut mit M10: beide Truhen in `data/skins/chest_small.tres` und `chest_big.tres`, `GoldKey.png` als Goldschlüssel |
| `Potion/` | `LifePot.png`, `MilkPot.png`, `WaterPot.png`, `EmptyPot.png`, `Heart.png`, `Medipack.png`; `LifePot.png`, 9 × 11, ist seit Z2 am 25.12.2026 der Heiltrank, `data/items/healing_potion.tres` |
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
| `Emote/` | `emote1.png` bis `emote30.png`, 14 × 13 – Sprechblasen; am 18.11.2026 angesehen: 1 bis 19 Gesichter, 20 „…“, 21 „!“ dunkel, 22 „!“ rot, 23 „?“ dunkel, 24 eine Figur, 25 „?“ rot, 26 gebrochenes und 27 ganzes Herz, 28 Schlaf, 29 Stern, 30 Kreuz. Eingebaut mit M13: 22 beim Entdecken, 23 beim Suchen, je 24 Pixel über dem Gegner; seit T1 bleiben beide nachts hell. 28 „zZ“ steht seit C1 über schlafenden Tieren, bleibt nachts hell (`data/effects/emote_sleep.tres`). Seit der Nachbesserung von C1 am 12.12.2026 steht 23 „?“ über dem wachsamen Wildschwein, solange es wachsam ist, und 22 „!“ erscheint erst, wenn es losstürmt; mit L3b: 3 außer Puste, 1 erwischt, 8 der Drache kichert |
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

## Bilder des Nutzers aus der Bild-KI

Der Nutzer macht sie mit den Prompts unter https://claude.ai/artifact/Ascd7nszEpcS43KS96ofkz und schickt sie im Chat oder legt sie nach `assets/art_new/` oder `assets/assets_new/`; Godot übergeht beide Ordner. **Seit dem 30.12.2026 nur Gebäude und Umgebung:** Alle Figuren bleiben im Stil des Pakets. `tools/fit_images.py` rechnet daraus die Bilder im Spiel. 2 Bildpunkte sind 1 Pixel der Welt. **Seit dem 28.12.2026 im Cozy-Stil:** Die Farben des Bilds bleiben, Rand fast schwarz, `#08070e`, 20 bis 64 Töne, gemalt ist nur der Tag, gesehen wird alles etwa 40 Grad von oben. Was hier steht, ist kein Zwischenbild mehr, auch wenn weiter unten noch „von Claude gezeichnet“ dabeisteht; Maße und Einbau dort gelten weiter, außer wo hier andere stehen. Quelle und Lizenz trägt der Nutzer in der Asset-Liste ein.

Eingebaut vom 28. bis 31.12.2026, angesehen in Godot unter Xvfb. Die ersten 16 Bögen sind am 28.12.2026 noch einmal mit ihren eigenen Farben gerechnet; Dateien und Maße blieben gleich.

| Bogen | Nr. | Bilder im Spiel | Bemerkung |
| --- | --- | --- | --- |
| `inn.png` | 91 | `cozy/village/inn`, 166 × 173, und `inn_glow` | `world/village/tavern.tscn`; Claude hat sein Bild „Wirtshaus“ umgebaut, damit man das Haus von oben sieht: gerade Front, großes Dach, ohne die kleinen Kisten; Scheiben hellblau, die Laterne stammt aus dem Nachtbild |
| `small_hut.png` | 91 | `cozy/village/small_hut`, 144 × 124, und `small_hut_glow` | `world/village/house_thatch.tscn`; ebenso umgebaut |
| `cottage.png` | 91 | `cozy/village/cottage`, 162 × 134, und `cottage_glow` | `world/village/house_gable.tscn`; ebenso umgebaut, das Giebelfenster ist kleiner; war 400 × 400 gemalt und ist halbiert |
| `castle.png` | 53–57 | `test_art/castle/`: `castle_wall`, `castle_tower`, `banner`, `castle_gate`, `guardhouse` | Maße wie bisher; die Mauer hat links und rechts keinen Rand und lässt sich aneinandersetzen |
| `castle_yard.png` | 59–61, 64 | `test_art/castle/`: `stage_back`, `stage_floor`, `pennants`, `fountain`, `laundry_kids`, `window` | dazu `laundry_kids_empty`, 78 × 44, von Claude: die Leine ohne Kleider |
| `kitchen.png` | 65–70 | `test_art/castle/`: `hearth`, `cauldron`, `spice_shelf`, `kitchen_table`, `pans`, `flour_sack` | Herd, Tisch, Regal und Pfannen sind schmaler als ihre Vorgänger, die Dateien gleich groß |
| `throne_room.png` | 71, 74–78 | `test_art/castle/`: `throne`, `royal_table`, `key_stand`, `pillar`, `pillar_dark`, `statue`, `torch` | `torch` jetzt 16 × 32; die Statue ist ein ganzer Ritter, 12 × 32 Pixel der Welt |
| `cellar.png` | 79–83 | `test_art/castle/`: `wine_barrel`, `stairs_down`, `stairs_up`, `vault_door`, `vault_lock`, `chain_post` | Maße wie bisher |
| `treasure.png` | 85 | `test_art/castle/`: `gold_small`, `gold_medium`, `gold_large` | Maße wie bisher |
| `village.png` | 49–51, 350 | `test_art/objects/`: `village_well`, `footbridge`, `wheat`; `test_art/tower/oak_bed` | Maße wie bisher |
| `cave_paintings.png` | 30 | `test_art/cave/`: `cave_sign_1` bis `cave_sign_3` | Maße wie bisher |
| `brambles.png` | 25, 26 | `test_art/nature/`: `bramble`, `bramble_branch`, `beehive`, je 40 × 44 | ersetzen die Paketbilder in `ninja_adventure_fine/props/`; 13 Ranken in zwei Reihen in `world/thorns/thorns.tscn` |
| `cave_entrance.jpeg` | 9 | `nature/cave/cave_mouth`, 176 × 128 | `world/nature/cave_mouth.tscn`, Maßstab 0,5 |
| `Furt.jpeg` | 6 | `nature/small/`: `step_stone_1` bis `step_stone_3` | je Stein eine Szene; sieben liegen in `Clearing/Water/Ford` |
| `waldboden.jpeg` | 15, 18–20, 24 | `nature/medium/`: `log`, `fur`, `reed`; `nature/small/`: `skull`, `bones`, `ant_hill` | `ant_hill` 48 × 32 mit Maßstab 0,5, die anderen wie alle Natur-Bilder |
| `tree_2.jpeg` | 23 | `nature/trees/tree_normal_2`, 1024 × 1024 | 47 Bäume in der Steinzeit, 47 im Dorf |
| `ancient_oak.jpeg` | 349 | `test_art/tower/ancient_oak`, 256 × 256 | `world/city/ancient_oak.tscn`; die Schaukel ist weiter von Claude |
| `6_small_items.jpeg` | 131–136 | `test_art/items/`: `honeycomb`, `scythe`, `royal_soup`, `berries`, `spice`, `leather_armor`, je 16 × 16 und `_fine` 32 × 32 | `data/items/`; ersetzen Bilder aus dem Paket |
| `titelbild.jpeg` | 138 | `test_art/ui/title_background`, 480 × 270 | `ui/menus/main_menu/main_menu.tscn`; 1 Bildpunkt ist 1 Pixel der Oberfläche |

**Vom 29.12.2026,** 26 Bilder, im Repo seit `a6f096f`. Maße in Bildpunkten, die Szene heißt wie das Bild und liegt in `world/village/`, `world/interior/` oder `world/town/`, wenn nichts anderes dabeisteht. `_glow` ist das Nachtblatt, `_embers` die Glut.

| Bogen | Nr. | Bilder in `assets/cozy/` | Bemerkung |
| --- | --- | --- | --- |
| `smithy.png` | 91 | `village/smithy` 175 × 170, `_embers` | offene Werkstatt, man geht nicht hinein |
| `bakery.jpeg` | 91 | `village/bakery` 190 × 156, `_glow`, `_embers` | daraus `village/kitchen_house`: Tür offen, Kessel auf dem Schild, `world/castle/kitchen_house.tscn` |
| `farmhouse.png` | 91 | `village/farmhouse` 212 × 192, `_glow` | |
| `house_stone.png` | 91 | `village/house_stone` 184 × 141, `_glow` | auch Gesindehaus der Burg und vorläufig die Mühle |
| `stable.png`, `shed.png` | 91 | `village/stable` 218 × 128, `village/shed` 100 × 99 | |
| `jester_hut.png` | 91 | `village/jester_hut` 150 × 164, `_glow` | daraus `village/jester_hut_open`, `world/castle/jester_house.tscn` |
| `market.png` | 92, 93 | `village/`: `stall_light`, `stall_dark` 102 × 79, `counter` 102 × 54, `cart_loaded` 90 × 63 | aus dem Wagen `wagon_loaded` und `wagon_empty`, gespiegelt, `world/wagon/wagon.tscn` |
| `barrels.png`, `crates.png` | 92 | `village/`: `barrel_apple`, `barrel_cabbage`, `barrel_fish`, `barrel_flour`, `barrel_closed` 36 breit, `crate_bread`, `crate_carrot`, `crate_beet` 40 × 43 | aus dem geschlossenen Fass `barrel_open`, das Versteck `world/hide_spot/hiding_barrel.tscn`; `barrel_closed` ist der Skin `barrel` |
| `yard.png` | 92 | `village/`: `hay_bale` 52 × 41, `woodpile` 54 × 34, `chopping_block` 34 × 38, `scarecrow` 42 × 56 | |
| `forge_things.png` | 92 | `village/`: `anvil` 33 × 37, `furnace` 62 × 69 mit `_embers`, `weapon_rack` 54 × 45, `sword_rack` 54 × 34 | |
| `fences.png` | 92, 458 | `village/`: `fence` 64 × 26, `fence_post` 8 × 26, `lantern` 31 × 52 mit `_glow`; `props/sign_post` 30 × 36 | aus dem Zaun `fence_long`, `fence_short`, `fence_end_left`, `fence_end_right`, `fence_side`, `pen_gate_closed`, `pen_gate_open`; die Laterne steckt in `street_lamp.tscn` |
| `yard_2.png` | 92, 93 | `village/`: `laundry_full` 120 × 55, `laundry` 80 × 50, `cart_empty` 74 × 66, `nest` 79 × 59 | `hand_cart.tscn`, `world/hoard/dragon_nest.tscn`; die leere Leine steht in keinem Level |
| `beds.png`, `tables.png` | 94 | `interior/`: `bed_blue`, `bed_red`, `bed_patched` 34 × 59, `cabinet` 34 × 49, `table_long` 96 × 52, `table_small` 42 × 52, `chair` 24 × 39, `trunk` 40 × 35 | `chair_right` ist gespiegelt |
| `shelves.png`, `room_things.png` | 94 | `interior/`: `shelf`, `bookshelf` 54 × 52, `dresser` 54 × 44, `plant` 32 × 46, `jug` 22 × 24, `straw_mat` 94 × 96, `curtain_wide` 64 × 30, `curtain_small` 34 × 26 | |
| `camp.png` | 34, 458 | `props/`: `campfire_pit` 63 × 57, `cooling_jar`, `cooling_jar_full` 40 × 44, `pot` 36 × 41 | `world/campfire/campfire.tscn`, Skins `cooling_system` und `pot` |
| `chests.png` | 457 | `props/`: `chest_big_closed`, `_open` 48 × 51, `chest_small_closed`, `_open` 40 × 43 | Skins `chest_big`, `chest_small`; zu und offen haben denselben Rahmen |
| `common.png` | 115, 458 | `props/`: `time_anchor_off`, `_on` 42 × 49, `rock` 42 × 41, `crate` 36 × 44 | Skins gleichen Namens |
| `switches.png` | 458 | `props/`: `lever` 26 × 31, `pressure_plate` 34 × 29, `door_wood`, `gate_bars` 40 × 45 | daraus `lever_off`, `lever_on`, `pressure_plate_down`; Skins `lever`, `pressure_plate`, `door_wood`, `gate_bars` |
| `house_flat.png`, `house_long.png` | 219 | `harbor/house_flat` 160 × 152, `harbor/house_long` 220 × 162, je `_glow` | |
| `house_corner.png`, `house_terrace.png` | 219 | `harbor/house_corner` 220 × 176, `harbor/house_terrace` 170 × 179, je `_glow` | |

**Vom 30.12.2026,** 22 Bilder für die Antike, im Repo seit `01b2b72` unter `assets/assets_new/`. Alle Bilder in `assets/cozy/harbor/`, Maße in Bildpunkten; die Szene heißt wie das Bild und liegt in `world/town/`, wenn nichts anderes dabeisteht.

| Bogen | Nr. | Bilder in `assets/cozy/harbor/` | Bemerkung |
| --- | --- | --- | --- |
| `house_dome.png`, `house_dome_corner.png` | 219 | `house_dome` 116 × 151, `house_dome_corner` 172 × 168, je `_glow` | |
| `workshop.png` | 203 | `workshop` 196 × 149, `_glow` | Werkstatt der Erfinderin |
| `lighthouse.png` | 219 | `lighthouse` 96 × 235, `_glow` | `lighthouse_lit.tscn` mit Feuer und Licht |
| `temple.png`, `temple_open.png` | 200 | je 274 × 303 | daraus `temple_open_front`, das Vorderteil mit Durchgang, und `temple_stairs` 132 × 176 |
| `stadium.png` | 202 | `stadium` 544 × 399 | fast das alte Bild; daraus `stadium_clean` mit sauberem Sand, das zeigt `stadium.tscn`, und `stadium_open` |
| `cyclops_cave.png` | 249 | `cave` 204 × 154 | `cyclops_cave_big.tscn`; daraus `cave_far` 102 × 77 für `cyclops_cave.tscn` und `boarded_cave` 78 × 59 |
| `ferry.png` | 251 | `ferry` 310 × 131 | `world/sea_crossing/sea_crossing.tscn`; daraus `ferry_foam` 1760 × 164, 4 Bilder zu 440 |
| `ship.png` | 219 | `ship` 190 × 156 | daraus `ship_afloat`, `ship_afloat_left`; `ship`, `ship_left`, `sailing_ship` |
| `harbour_stalls.png` | 219 | `stall_blue`, `stall_green`, `stall_red`, `stall_yellow` je 84 × 79 | |
| `fountains.png` | 219 | `fountain_face` 74 × 108, `lion_statue` 54 × 109, `well_arch` 64 × 80, `basin` 72 × 70 | |
| `harbour_trees.png` | 219 | `tree_olive` 94 × 92, `tree_pine` 96 × 99, `tree_round` 74 × 84 ein Orangenbaum, `agave` 46 × 36 | `agave_wide` ist gespiegelt |
| `palms.png` | 219 | `palm` 75 × 91, `palm_dark` 75 × 93, `palm_group` 106 × 101, `palm_group_wide` 118 × 85 | daraus `sprout` 34 × 33 und `sprout_small` 27 × 26 |
| `harbour_rocks.png`, `harbour_small.png` | 219 | `rock_big` 68 × 70, `rock_round` 68 × 60, `rock_tall` 68 × 101, `rock_wide` 122 × 89, `rock_small_a` 33 × 33, `_b` 39 × 30, `_c` 39 × 34, `cushion_bush` 37 × 32 | `rock_big` und `rock_round` sind doppelt so grob gemalt, `raster` steht im Auftrag |
| `baskets.png` | 210, 219, 254 | `basket_figs` 36 × 35, `basket_fruit` 36 × 33, `basket_gears` 40 × 34, `basket_kunai` 36 × 45 | die letzten zwei in `world/ammo_basket/` |
| `harbour_work.png` | 207, 219 | `crane` 84 × 111, `boat_hanging` 72 × 59, `rowboat` 80 × 38, `fish_net` 72 × 50 | daraus `crane_right` für `crane_bare.tscn`, `boat_sling`, `rowboat_afloat` 80 × 41 |
| `philosopher.png` | 204, 205, 206 | `jar_home`, `jar_home_peek` je 84 × 77, `owl_statue` 44 × 72, `fire_bowl` 34 × 34 | der Tonkrug in `entities/npcs/barrel_man/` |
| `targets.png` | 208, 234 | `target`, `target_hit` je 34 × 57, `golden_target` 32 × 55, `rival_star` 26 × 26 | `world/throw_target/`, `world/contest/` |
| `owl_idol.png` | 150, 226, 228 | `owl_idol`, `owl_idol_empty` je 70 × 115, `column` 34 × 114, `bell_frame` 68 × 64 | `world/temple/`, `world/bell/`, Skin `owl_idol` |
| `temple_small.png` | 150, 215, 228, 251 | `bell` 28 × 31, `candle` 18 × 23, `gull_nest` 64 × 51, `oar` 58 × 10 | daraus `oar_long` 102 × 10 |

**Vom 31.12.2026,** 21 Bilder, im Repo seit `92076b5`. Maße in Bildpunkten; die Szene heißt wie das Bild, wenn nichts anderes dabeisteht. `_glow` ist das Nachtblatt.

Zeitkapsel, Originale in `assets/art_new/timecapsula/`:

| Bogen | Nr. | Bilder in `assets/cozy/capsule/` | Bemerkung |
| --- | --- | --- | --- |
| `capsule_window.png` | 100 | `window_frame` 252 × 88 | `world/capsule/time_window.tscn`, der Strudel dahinter bleibt |
| `capsule_parts.png` | 101, 111, 112, 114 | `dais` 132 × 86, `lamp` 28 × 31, `floor_hatch` 111 × 45, `trader_hatch` 92 × 70 | dazu `lamp_glow` für die Birne |
| `capsule_console.png` | 102, 103, 109, 110 | `console_base` 72 × 51, `crystal` 24 × 37, `switch_panel` 60 × 68, `water_tank` 44 × 84 | Kristall in `data/skins/time_console.tres` |
| `capsule_rest.png` | 104, 105, 106 | `chest_closed`, `chest_open` je 56 × 57, `bear_cushion` 62 × 43, `wolf_basket` 58 × 39 | `data/skins/storage_chest.tres`, `world/companion_place/` |
| `capsule_furniture.png` | 107, 108, 113, 116 | `shelf` 82 × 50, `seat` 46 × 61, `workbench_covered` 102 × 68, `workbench` 100 × 74 | daraus `workbench_cloth` 1408 × 128 – 8 à 176: das liegende Tuch gemalt, das Fallen von Claude |
| `trader_shop.png` | 117 | `shop_back` 100 × 69, `shop_front` 98 × 84 | `entities/npcs/capsule_trader/capsule_trader.tscn` |

Industriestadt, Originale in `assets/art_new/industrial/`; Szenen in `world/city/`:

| Bogen | Nr. | Bilder in `assets/cozy/city/` | Bemerkung |
| --- | --- | --- | --- |
| `terrace_house.png` | 280 | `terrace_red` 96 × 182 | daraus `terrace_yellow`, `_green`, `_blue`, `_plum`, je mit `_home_glow` |
| `house_different.png`, `house_without_door.png` | 280 | `house_bay` 176 × 196, `house_plain` 176 × 191, je `_glow` | ohne Karte von ihm dazugelegt |
| `city_bakery.png`, `kiosk.png`, `station.png`, `tram_home.png` | 281, 277, 283, 288 | `bakery` 164 × 194, `kiosk` 84 × 134, `station` 256 × 217, `tram_home` 248 × 152 | im Spiel mit Schrift: `bakery_sign`, `kiosk_sign`, `station_sign`, `tram_sign`, je `_glow`; `tram_mice` 240 × 24 – 2 à 120 |
| `factory_hall.png` | 271, 316 | `factory_hall` 356 × 319, `_glow` | daraus `hall_door` 216 × 68 – 3 à 72, `world/factory/hall_door.tscn` |
| `clock_tower.png` | 272, 337 | `clock_tower` 126 × 490 | im Spiel `tower` 126 × 467 ohne das Kreuz, `tower_glow`; daraus `tower_door` 99 × 60 – 3 à 33, dazu `tower_lock` 10 × 13 |
| `chimney.png` | 273 | `chimney` 52 × 236 | |
| `gate_arch.png` | 274 | `gate_arch` 200 × 180 | im Spiel mit Schrift: `gate_sign`, `_glow` |
| `factory_walls.png` | 275, 285 | `factory_wall` 128 × 94, `iron_fence` 79 × 52, `scrap_fence` 128 × 69, `buffer_stop` 52 × 48 | daraus je `_strip`, nahtlos und mit Pfosten am Anfang, und `_side`, nach hinten: 28 × 317, 12 × 174, 10 × 191 |
| `street_things.png` | 279 | `bench` 67 × 42, `mailbox` 27 × 52, `oil_barrel` 30 × 48, `crate` 40 × 43 | im Spiel `crate_takt` mit Aufkleber |
| `street_ground.png` | 279, 285 | `coal_heap` 92 × 60, `empty_bed` 86 × 64, `manhole` 37 × 21, `luggage` 55 × 36 | |
| `boiler.png` | 312 | `boiler` 294 × 246 | `world/factory/boiler.tscn`; `boiler_fire` 224 × 52 – 4 à 56 – von Claude |
| aus `station.png` | 278 | `gas_lamp` 19 × 102, `street_clock` 41 × 124, je `_glow` | von Claude aus Laterne und Uhr gebaut |

Alte Bilder für dieselben Dinge in `test_art/capsule/`, `test_art/industry/`, `factory/` und `tower/` liegen noch da, benutzt werden sie nicht mehr. Aus `test_art/capsule/` braucht das Spiel nur noch `room`, `time_space`, `time_window_vortex` und `workbench_note`.

Was „daraus“ entstand, rechnet `tools/make_cozy_things.py`, für Zeitkapsel und Stadt mit `tools/cozy_city.py`. Die Bilder des Pakets für dieselben Dinge in `ninja_adventure_fine/village/`, `interior/`, `props/` und `town/` liegen noch da, das Spiel benutzt sie nicht mehr, außer dem Mühlrad. Von den Bildern in `test_art/harbor/` und `test_art/temple/` sind noch im Spiel: Boden und Felskante, Felsbrocken, Seil, Schiene, Spritzer, Aufblitzen, Kerzenflamme, Schilde, Gitter, Mauern und Boden des Tempels.

**Boden im Dorf und im Burghof:** `cozy/ground/village_floor.png`, 704 × 834, ist das Blatt `ninja_adventure_fine/Backgrounds/Tilesets/TilesetFloor.png` mit vier anderen Farben, gemacht von `tools/make_cozy_ground.py`: Gras `#8aa84a` und `#6d8b3c` statt `#adbc3a` und `#a8a129`, Weg `#bd9264` und `#a87d54` statt `#d3865f` und `#bd7959`. Kacheln und Zellen sind dieselben.

## Eigene Testgrafik – `assets/test_art/`

Bilder, die der Nutzer selbst ins Projekt legt, seit C4 auch zwei Symbole, die Claude gezeichnet hat, weil das Paket keine passenden hat, seit A4c dazu Zwischenbilder für Bär und Höhlenzeichen, seit L3a für Burg und Dorf. Sie gehören nicht zum Paket und stehen vorerst für spätere Pixelgrafik; Pfade relativ zu `assets/test_art/`.

Was davon ersetzt werden soll und was noch ganz fehlt, steht mit Nummern in der Asset-Liste: https://claude.ai/artifact/JoLH2veyFRVAKy2oKQw5US

| Datei | Größe | Inhalt | Stand |
| --- | --- | --- | --- |
| `objects/time_capsule.jpg` – bis zum Hochladen von M18 `zeitkapsel.jpg` | 2048 × 2048, JPG | die Zeitkapsel des Nutzers als Pixelgrafik: ein silberner Kegel auf vier Beinen, rechts vorn eine Luke, darüber ein türkises Bullauge, Kabel und Lampen | geprüft am 22.11.2026: Die Pixel liegen in einem Raster von 10,24 Bildpunkten, also 200 × 200 Pixel; die Kapsel selbst ist 179 × 173 davon. Das graue Schachbrett im Hintergrund – 40 × 40 Felder – ist Teil des Bildes, nicht durchsichtig; dazu ein paar Funken um die Kapsel. Liegt im Repo als Original; das Spiel benutzt es nicht. Am 28.11.2026 nachgesehen: Die Funken stecken nur in diesem JPG – `time_capsule.png` ist eine einzige Fläche ohne gelbe Pixel; entfernt der Nutzer sie hier, ändert sich im Spiel nichts |
| `objects/time_capsule.png` | 66 × 64, PNG mit durchsichtigem Rand | die Zeitkapsel im Spiel, aus dem JPG gewonnen: aufs Raster gebracht, das Schachbrett und die Funken entfernt, auf 64 Pixel Höhe verkleinert, mit dunklem Rand und gespiegelt – die Luke liegt links, damit HUD und Missionsliste die Kapsel nicht verdecken. Die Luke ist rund 13 × 16 Pixel groß, etwa so hoch wie die Spielfigur | gemacht und eingebaut mit M18 am 22.11.2026: `data/skins/time_capsule.tres`, eine Zelle 66 × 64, `offset` (0, −24) – der Ort der Zeitkapsel ist die Mitte ihres Fußes am Boden. Seit M20 auch auf dem Startbildschirm unter dem Titel, in voller Größe |
| `objects/time_capsule_fine.png` | 537 × 519, PNG mit durchsichtigem Rand | die Zeitkapsel in den Leveln, in der vollen Auflösung des Originals: 179 × 173 Pixel, jeder 3 × 3 Bildpunkte, ohne Schachbrett – auch in Griff und Beinen – und ohne Funken, gespiegelt; Kabel, Nieten, Lampen und Luke sind zu erkennen | gemacht und eingebaut am 24.12.2026 mit A4c: `data/skins/time_capsule.tres`, `pixel_density` 8, `offset` (0, −196) – im Spiel 67 × 65 Pixel der Welt, so groß wie vorher. Das Bullauge leuchtet nachts weiter an derselben Stelle. Auf dem Startbildschirm bleibt `time_capsule.png`, weil er in 480 × 270 zeichnet |
| `animals/bear.png` | 256 × 256, 4 × 4 à 64 | Zwischenbild des Begleiters Bär: `Actor/Monster/Bear/SpriteSheet.png` aus dem Paket, braun umgefärbt, zweimal verdoppelt mit Licht und Schatten, die Spalten in der üblichen Reihenfolge unten, oben, links, rechts; vier Laufbilder untereinander | gemacht und eingebaut am 24.12.2026 mit A4c: `data/skins/bear.tres`, `pixel_density` 3 – 21 Pixel der Welt, ein gutes Stück größer als die Figur. Bis der Nutzer ein eigenes bringt |
| `animals/bear_shadow.png`, `bear_faceset.png` | 60 × 24, 38 × 38 | Schatten des Bären und sein Porträt fürs Dialogfenster – `Faceset.png` aus dem Paket, braun umgefärbt | eingebaut am 24.12.2026 mit A4c, das Porträt in `data/dialogs/speakers/bear.tres` |
| `cave/cave_sign_1.png` bis `cave_sign_3.png` | je 76 × 48, PNG, durchsichtig | die drei Zeichen an der Höhlenwand als Malerei in Ocker, Rot und Kohle, von Claude gezeichnet: 1 große Eiche mit roten Pilzen, 2 ein Mensch klopft an den Stamm, 3 Mensch und Bär stehen sich vor dem Baum gegenüber – so, wie der Nutzer die Zeichen beschrieben hat | eingebaut am 24.12.2026 mit A4c: `painting` an `Cave/CaveSign1` bis `CaveSign3`, 2 Bildpunkte sind 1 Pixel der Welt. Bis der Nutzer eigene bringt |
| `items/fur_cloak.png` | 16 × 16, PNG mit durchsichtigem Rand | Symbol des Fellumhangs, von Claude gezeichnet in den Farben des Pakets: ein weißer Fellkragen mit oranger Spange, darunter der braune Umhang mit Falten und einem Saum aus Fellzotteln, dunkler Rand wie bei den Gegenständen des Pakets | gemacht und eingebaut mit C4 am 18.12.2026: `data/items/fur_cloak.tres`. Das Paket hat einen Umhang nur als Fähigkeits-Symbol mit farbigem Grund (`Ui/Skill Icon/Items & Weapon/Armor.png`, schon die Lederrüstung) und das Fell in `tileset_camp.png` nur in 32 × 32. In Godot unter Xvfb im Inventar angesehen. Platzhalter, bis der Nutzer ein eigenes bringt. Seit A4c für den Boden doppelt so fein: `items/fur_cloak_fine.png` 32 × 32 |
| `items/wolf_tooth.png` | 16 × 16, PNG mit durchsichtigem Rand | Symbol des Wolfszahns, von Claude gezeichnet: ein heller, gebogener Reißzahn mit grauem Schatten an einer braunen Schnur mit orangem Knoten | gemacht und eingebaut mit C4 am 18.12.2026: `data/items/wolf_tooth.tres`. Im Paket gibt es keinen Zahn – nur Knochen, einen Schädel und das Amulett mit blauem Stein als Fähigkeits-Symbol. In Godot unter Xvfb im Inventar angesehen. Platzhalter, bis der Nutzer ein eigenes bringt. Seit A4c für den Boden doppelt so fein: `items/wolf_tooth_fine.png` 32 × 32 |
| `castle/castle_wall.png`, `castle_tower.png` | 156 × 128, 92 × 184 | Burgmauer mit Zinnen und Schießscharten und Turm, sandfarbener Stein, von Claude gezeichnet; das Paket hat keine Burg | eingebaut am 24.12.2026 mit L3a: `world/castle/`, 2 Bildpunkte sind 1 Pixel der Welt. Bis der Nutzer eigene bringt |
| `castle/castle_gate.png` | 320 × 168, zwei Bilder à 160 × 168 | Torhaus mit Holztor, links zu, rechts offen, darüber ein Wappen mit Krone | wie oben, `data/skins/castle_gate.tres` |
| `castle/banner.png` | 30 × 60 | rotes Banner mit goldener Krone | wie oben |
| `objects/village_well.png` | 68 × 90 | der große Brunnen auf dem Markt mit Ziegeldach | wie oben, `world/village/village_well.tscn` |
| `objects/footbridge.png` | 176 × 72 | Holzsteg mit Geländer | wie oben, `world/village/footbridge.tscn` |
| `objects/wheat.png` | 72 × 44, zwei Bilder à 36 × 44 | ein Büschel Getreide, rechts die Stoppeln | wie oben, `data/skins/wheat.tres` |
| `objects/hiding_eyes.png` | 18 × 8 | zwei Augen im Dunkeln, solange jemand in einem Versteck sitzt | wie oben, `world/hide_spot/` |
| `items/wheat.png`, `wheat_fine.png` | 16 × 16, 32 × 32 | Bündel Getreide als Symbol und am Boden | wie oben, `data/items/wheat.tres` |
| `animals/dragon_wings.png` | 204 × 40, drei Bilder à 68 × 40 | Flügelschlag für den Babydrachen, grün wie sein Blatt; im Paket hat er keine Flügel | wie oben, `entities/creatures/baby_dragon/` |
| `castle/guardhouse.png` | 188 × 150 | Wachhaus aus Stein mit offener Bogentür, Zinnen, Fackeln und rotem Schild, von Claude gezeichnet | eingebaut am 24.12.2026 mit L3b: `world/castle/guardhouse.tscn`, 2 Bildpunkte sind 1 Pixel der Welt. Bis der Nutzer eigene bringt |
| `castle/stage_floor.png`, `stage_back.png`, `pennants.png` | 224 × 80, 224 × 116, 224 × 32 | Bühne: Podest aus Brettern, roter Vorhang zwischen zwei Pfosten, Wimpelkette | wie oben, `world/castle/stage.tscn` |
| `castle/fountain.png` | 136 × 126 | Springbrunnen mit Schale | wie oben, `world/castle/fountain.tscn` |
| `castle/wall_top_side.png`, `wall_top_front.png`, `gate_post.png` | 32 × 128, 128 × 32, 56 × 56 | Burgmauer von oben, senkrecht und waagerecht zum Aneinandersetzen, und Eckturm | wie oben, `world/castle/` |
| `castle/laundry_kids.png` | 78 × 44 | Wäscheleine des Pakets, darauf Kittel und Kappe des `Child` | wie oben, `data/skins/laundry_kids.tres` |
| `castle/plan_flat.png`, `window.png`, `juggling_balls.png` | 32 × 20, 40 × 28, 30 × 10 | Burgplan auf dem Tisch, Fenster der Wachstube, drei Bälle des Narren | wie oben, `world/ambush/`, `levels/middle_ages/guardroom.tscn`, `entities/npcs/extras/juggler/` |
| `castle/jester_hat_idle.png`, `jester_hat_walk.png`, `boy_hat_idle.png`, `boy_hat_walk.png` | 160 × 40 und 160 × 160, Bilder zu 40 × 40 | Dorfnarr und Kind aus dem Paket mit der Narrenmütze, die Claude gezeichnet hat: rot und blau, goldener Rand mit Schellen | wie oben, `data/skins/jester_with_hat.tres`, `child_hat.tres` |
| `items/jester_hat.png`, `child_clothes.png`, `castle_plan.png`, je mit `_fine` | 16 × 16, 32 × 32 | Symbole für Narrenmütze, Kinderkleider und Burgplan – der Plan auf der leeren Rolle des Pakets | wie oben, `data/items/`, `data/costumes/` |
| `characters/king.png` | 480 × 60, 8 Bilder zu 60 × 60 | der dicke König mit Krone und Umhang: wartet, isst, ist satt, schläft, regt sich, schaut – von Claude gezeichnet | eingebaut am 24.12.2026 mit L3c: `entities/npcs/king/king.tscn`, 2 Bildpunkte sind 1 Pixel der Welt. Bis der Nutzer eigene bringt |
| `characters/cook_idle.png`, `cook_walk.png` | 160 × 40 und 160 × 160, Bilder zu 40 × 40 | Koch: `FighterWhite` mit gezeichneter Kochmütze | wie oben, `data/skins/cook.tres` |
| `characters/king_face.png`, `cook_face.png`, `mother_dragon_face.png` | 38 × 38 | Porträts fürs Dialogfenster | wie oben, `data/dialogs/speakers/` |
| `dragon/mother_head.png`, `mother_body_green.png`, `_cream.png`, `_iron.png`, `mother_tail.png`, `mother_wing.png` | 264 × 112 – drei Köpfe zu 88 × 112 –, 62 × 54, 58 × 80, 1152 × 288 | Drachenmutter in Teilen, aus `DragonGreen` | wie oben, `entities/creatures/mother_dragon/` |
| `castle/hearth.png`, `cauldron.png`, `pans.png`, `spice_shelf.png`, `flour_sack.png`, `kitchen_table.png` | 144 × 128, 68 × 60, 112 × 40, 64 × 58, 52 × 44, 144 × 68 | Küche: Herd, Suppenkessel, Pfannen, Gewürzregal, Mehlsack, Tisch mit Fisch und Fleisch | wie oben, `world/castle/` |
| `castle/throne.png`, `dais.png`, `carpet.png`, `royal_table.png`, `key_stand.png`, `pillar.png`, `statue.png`, `torch.png` | 88 × 120, 352 × 168, 80 × 32, 224 × 76, 28 × 40, 44 × 124, 40 × 72, 16 × 28 | Thronsaal: Thron, Podest, Läufer zum Aneinandersetzen, gedeckte Tafel, Ständer mit dem Schlüssel, Säule, Ritterstatue, Fackel | wie oben, `world/castle/`, `entities/npcs/king/` |
| `castle/wine_barrel.png`, `pillar_dark.png`, `stairs_down.png`, `stairs_up.png`, `vault_door.png`, `vault_lock.png` | 80 × 72, 44 × 124, 64 × 64, 64 × 64, 256 × 112 – zu und offen –, 56 × 28 | Keller: großes Weinfass, dunkle Säule, Treppen, dicke Tür mit Eisenbändern und ihr Schloss | wie oben, `world/castle/` |
| `castle/chain_post.png`, `chain_link.png`, `gold_small.png`, `gold_medium.png`, `gold_large.png` | 112 × 96 – ganz und zerbrochen –, 16 × 8, 56 × 36, 104 × 64, 168 × 96 | Schatzkammer: Kettenpfeiler, Kettenglied, Goldhaufen mit Bechern | wie oben, `world/castle/`, `world/chain/` |
| `items/vault_key.png`, `dragon_scale.png`, `servant_clothes.png`, je mit `_fine` | 16 × 16, 32 × 32 | Symbole für Schlüssel des Königs, Drachenschuppe und Dienerfrack | wie oben, `data/items/`, `data/costumes/` |
| `capsule/room.png` | 736 × 512 | die Zeitkapsel innen: Boden, Rückwand und Hülle in einem Bild, ringsum 24 Pixel der Welt Rand – von Claude gezeichnet, in Farbe und Strich nach dem Bild der Kapsel vom Nutzer | eingebaut am 25.12.2026 mit Z: Knoten `Hull` in `levels/time_capsule/time_capsule.tscn`, 2 Bildpunkte sind 1 Pixel der Welt. Bis der Nutzer eigene bringt |
| `capsule/time_window_vortex.png`, `time_window_frame.png` | 928 × 204 – 12 Bilder zu 232 × 68, vier je Zeile –, 252 × 88 | Fenster in den Zeitstrudel: Strudel und Rahmen | wie oben, `world/capsule/time_window.tscn` |
| `capsule/time_space.png` | 512 × 512, kachelbar | der Zeitraum um die Kapsel | wie oben, `world/capsule/time_space.tscn` |
| `capsule/storage_chest.png` | 160 × 72 – zu und offen, je 80 × 72 | Lagerkiste | wie oben, `data/skins/storage_chest.tres` |
| `capsule/bear_cushion.png`, `wolf_basket.png` | 100 × 72, 80 × 56 | Kissen des Bären, Korb des Wolfs | wie oben, `world/companion_place/` |
| `capsule/dais.png`, `console_base.png`, `seat.png`, `water_tank.png`, `shelf.png`, `switch_panel.png`, `lamp.png`, `floor_hatch.png` | 136 × 92, 72 × 52, 44 × 56, 48 × 80, 84 × 60, 60 × 68, 28 × 30, 112 × 36 | Podest und Pult für den Kristall, Sessel, Wassertank, Regal, Schaltwand, Lampe, Bodenluke | wie oben, `world/capsule/` |
| `capsule/workbench_covered.png`, `trader_hatch.png` | 112 × 78, 96 × 76 | Werkbank unter dem Tuch, geschlossene Luke des Händlers – so sieht es aus, bis die Antike geschafft ist | wie oben |
| `capsule/workbench.png` | 112 × 92 | Werkbank ohne Tuch: Schleifstein, Amboss, Lampe, Zahnräder der Erfinderin | von Claude gezeichnet, eingebaut am 25.12.2026 mit Z2: `world/workbench/workbench.tscn` |
| `capsule/workbench_cloth.png` | 1408 × 128 – 8 à 176 × 128 | das Tuch: liegt auf der Werkbank, fällt in sechs Bildern, liegt als Häufchen daneben | wie oben |
| `capsule/workbench_note.png` | 20 × 18 | der Zettel der Erfinderin am Tuch | wie oben |
| `capsule/trader_shop_back.png`, `trader_shop_front.png` | je 96 × 84 | die Luke offen: hinten Wand mit Regal, vorn Markise, Tresen, Münzen und Feigenkorb; dazwischen steht der Händler | wie oben, `entities/npcs/capsule_trader/capsule_trader.tscn` |
| `ui/epoch_stone_age.png`, `epoch_antiquity.png`, `epoch_middle_ages.png`, `epoch_industrial_age.png`, `epoch_future.png` | je 20 × 20 | Zeichen der Epochen auf der Zeitkarte, 1 Bildpunkt ist 1 Pixel der Oberfläche | eingebaut am 25.12.2026 mit Z: `data/world/epochs.tres` |
| `ui/station_open.png`, `station_chosen.png`, `station_locked.png`, `station_check.png`, `time_stream.png`, `time_stream_dim.png` | 40 × 40, Haken 12 × 11, Strom 400 × 88 | Zeitkarte: Rahmen der Stationen, Haken, leuchtender und dunkler Zeitstrom | wie oben, `ui/menus/time_map/` |
| `harbor/temple.png` | 264 × 236 | Tempel der Eule mit Stufen, sechs Säulen und Tür; `temple_open.png` mit offener Tür, eingebaut mit L2b: `world/town/temple_open.tscn` | eingebaut am 25.12.2026 mit L2a: `world/town/temple.tscn` |
| `harbor/temple_stairs.png` | 132 × 176 | Treppe zum Tempel | wie oben, `world/town/temple_stairs.tscn` |
| `harbor/stadium.png` | 544 × 400 | Stadion von oben, Tor unten; `stadium_open.png` mit offenem Tor, eingebaut mit L2b: `world/town/stadium_open.tscn` | wie oben, `world/town/stadium.tscn` |
| `harbor/workshop.png` | 128 × 128 | Werkstatt der Erfinderin: Haus aus dem Paket, dazu Loch im Dach und Zahnräder | wie oben, `world/town/workshop.tscn` |
| `harbor/barrel_home.png`, `barrel_home_peek.png` | je 76 × 72 | das Fass des Philosophen: im Dunkeln nur zwei Augen, dann der Kopf (`Master` aus dem Paket) | wie oben, `entities/npcs/barrel_man/` |
| `harbor/owl_statue.png`, `fire_bowl.png` | 40 × 58, 36 × 40 | steinerne Eule auf Sockel, Feuerschale | wie oben, `world/town/` |
| `harbor/boat_crane.png` | 108 × 102 | Kran aus dem Paket mit Boot am Seil | wie oben, `world/town/boat_crane.tscn`; seit L2c nirgends mehr benutzt, an seiner Stelle stehen `crane_bare.png` und `boat_hanging.png` |
| `harbor/target.png`, `target_hit.png`, `target_rail.png` | je 40 × 62, 164 × 20 | Zielscheibe, getroffen – ein Zahnrad steckt darin –, Schiene | wie oben, `world/throw_target/`, `world/town/target_rail.tscn` |
| `harbor/throwing_basket.png` | 40 × 36 | Korb voller Zahnräder | wie oben, `world/ammo_basket/` |
| `harbor/pen_gate.png` | 144 × 120 – 2 à 72 × 120 | Gatter des Pferchs aus dem Zaun des Pakets: zu, offen | wie oben, `data/skins/pen_gate.tres` |
| `harbor/gull_nest.png` | 64 × 58 | Nest der Möwe: das Nest des Pakets, heller, mit zwei Federn | wie oben, `world/hoard/gull_nest.tscn` |
| `harbor/boulder.png`, `boulder_crash.png` | 64 × 64, 360 × 60 – 6 à 60 | Felsbrocken aus `TilesetNature.png`, Aufprall an Land aus `FX/Elemental/Rock/SpriteSheetB.png`, beide verfeinert | wie oben, `world/boulder/`, `data/effects/boulder_crash.tres` |
| `harbor/splash_small.png`, `glint.png` | 280 × 40 – 7 à 40, 120 × 20 – 6 à 20 | kleiner Spritzer, Aufblitzen | wie oben, `data/effects/` |
| `harbor/ground.png`, `cliff_grass.png` | 352 × 256, 192 × 64 | Gras auf Sand in 47 Fällen, Rippeln, Halme, Muscheln; grüne Kante der Felsen | wie oben, Quellen 1 und 5 in `data/tiles/antiquity.tres` |
| `animals/sheep.png`, `sheep_gold.png` | 280 × 34 – 7 à 40 × 34 | Schaf von der Seite, Blick nach rechts: Stehen, Grasen, Laufen; dasselbe in Gold | wie oben, `data/skins/sheep.tres`, `sheep_gold.tres` |
| `animals/gull.png` | 240 × 36 – 5 à 48 × 36 | Möwe, Blick nach rechts: Fliegen 4, Sitzen 1 | wie oben, `entities/creatures/gull/` |
| `items/gear.png`, `wool.png`, `lantern.png` | je 16 × 16, dazu `_fine` 32 × 32 | Zahnrad, Wolle, Laterne | wie oben, `data/items/` |
| `characters/bronze_guard_idle.png`, `bronze_guard_walk.png` | 128 × 32, 128 × 128 | Bronzewächter, `GladiatorBlue` umgefärbt | wie oben, `data/skins/bronze_guard.tres` |
| `temple/temple_rooms.png` | 576 × 1248 | der Tempel der Eule innen: Boden, Rückwände und Seiten der drei Räume in einem Bild, mit Bronzeplatten und Bronzeadern im Boden – von Claude gezeichnet | eingebaut am 25.12.2026 mit L2b: Knoten `Image` in `levels/antiquity/owl_temple.tscn` |
| `temple/wall_side_52.png`, `_68`, `_76`; `wall_front_20.png`, `_28`, `_80`, `_104` | 16 × 152, 32 × 184, 32 × 200; 40, 56, 160, 208 × 72 | Mauern im Tempel; die Zahl ist die Länge am Boden in Pixeln der Welt | wie oben, `world/temple/` |
| `temple/parapet_side_44.png`, `_64` | 32 × 106, 32 × 146 | Brüstungen, über die man hinwegwirft | wie oben, `world/temple/` |
| `temple/column.png`, `candle.png`, `candle_flame.png` | 44 × 108, 16 × 30, 64 × 20 – 4 à 16 | Säule, Kerze, Flamme | wie oben, `world/temple/` |
| `temple/bars_32.png`, `bars_48.png` | 128 × 68, 192 × 68 – zu und offen nebeneinander | Gitter ganz aus Bronze, 32 und 48 Pixel breit | wie oben, `data/skins/temple_bars_32.tres`, `temple_bars_48.tres` |
| `temple/owl_idol.png` | 208 × 136 – 2 à 104 × 136 | die große steinerne Eule: mit Kristallauge, ohne | wie oben, `data/skins/owl_idol.tres` |
| `temple/bell.png`, `bell_frame.png`, `bell_ring.png` | 36 × 36, 52 × 60, 728 × 56 – 7 à 104 × 56 | Glocke, ihr Gestell, Klangwellen beim Läuten | wie oben, `world/bell/`, `data/effects/bell_ring.tres` |
| `temple/shield_front.png`, `shield_back.png`, `shield_left.png`, `shield_right.png`, `shield_front_left.png`, `shield_front_right.png`, `shield_back_left.png`, `shield_back_right.png` | je 48 × 60 | Bronzeschild auf Ständer aus acht Richtungen | wie oben, `world/bronze_shield/` |
| `temple/guard_shield_front.png`, `_side`, `_back` | je 28 × 28 | der Schild des Bronzewächters | wie oben, `entities/enemies/bronze_guard/` |
| `arena/arena.png` | 1200 × 960 | das Stadion innen: Sand, Bande, Ränge mit Zuschauern aus dem Paket, Tor | wie oben, `levels/antiquity/arena.tscn` |
| `arena/spectators.png` | 544 × 32 – 17 à 32 | Zuschauer von vorn, aus dem Paket und verfeinert, für die Reihen, die hüpfen | wie oben, Knoten `Crowd` |
| `arena/throw_line.png`, `long_rail.png`, `golden_target.png`, `rival_star.png` | 600 × 30, 432 × 10, 40 × 62, 32 × 32 | Seil der Wurflinie, lange Schiene, goldene Scheibe, Wurfstern des Herkules | wie oben, `world/contest/` |
| `items/bronze.png`, `bronze_ring.png`, `owl_crystal.png` | je 16 × 16, dazu `_fine` 32 × 32 | Bronze, Reif, Auge der Eule | wie oben, `data/items/` |
| `cyclops/body.png` | 1900 × 200 – 19 à 100 × 100, oben von vorn, darunter von hinten | der Zyklop ohne Gesicht: Stehen 5, Laufen 6, Hochheben 2, Werfen 2, Sitzen 2, Bein heben, Aufstampfen. Aus `DemonCyclop`, verfeinert; Gesicht entfernt, Rückseite und einige Haltungen von Claude | eingebaut am 25.12.2026 mit L2c: `entities/enemies/cyclops/cyclops_view.gd`, dort steht auch, wo in jedem Bild das Auge sitzt |
| `cyclops/face.png` | 720 × 160 – 9 à 80 × 80, oben von vorn, darunter schräg | seine Gesichter: horcht, Auge zu, weit offen, lacht, schwindelig 2, mit Brille, mit Brille und froh, wütend | wie oben |
| `cyclops/iris.png`, `glass_shine.png` | 48 × 48 – 2 × 2 à 24, 80 × 160 – 2 à 80 × 80 | die Pupille, klein und groß, darunter schräg; Glanz auf dem Glas | wie oben |
| `cyclops/waving.png` | 600 × 100 – 6 à 100 × 100 | winkt mit Brille, zusammengesetzt aus Körper und Gesicht | wie oben, `world/town/cyclops_waving.tscn` |
| `cyclops/cave_big.png` | 196 × 150 | große Höhle in braunem Fels | wie oben, `world/town/cyclops_cave_big.tscn` |
| `cyclops/target_ring.png`, `stomp_wave.png`, `dizzy_stars.png` | 544 × 36 – 8 à 68, 1984 × 132 – 8 à 248, 704 × 36 – 8 à 88 | roter Kreis unter einem Brocken, Staubwelle beim Aufstampfen, Sterne um den Kopf | wie oben, `world/boulder/boulder_strike.tscn`, `world/shockwave/`, `data/effects/dizzy_stars.tres` |
| `cyclops/portrait_glass.png`, `animals/portrait_sheep_gold.png` | je 38 × 38 | Sprecherbilder: Zyklop mit Brille – nach `Faceset` aus dem Paket –, goldenes Schaf | wie oben, `data/dialogs/speakers/` |
| `sea/ferry.png`, `oar.png`, `ferry_foam.png` | 328 × 176, 104 × 16, 1600 × 190 – 4 à 400 | Ruderboot von oben, Bug rechts; Ruder; Schaum am Rumpf | wie oben, `world/sea_crossing/` |
| `sea/open_sea.png`, `streaks.png` | 512 × 512, 256 × 256 | offenes Meer und dünne Wellen, beide nahtlos nach allen Seiten; Wasser aus `TilesetWater.png` | wie oben |
| `sea/ink.png`, `ink_splat.png`, `bubbles.png`, `ripple.png` | 40 × 20 – 2 à 20, 264 × 32 – 6 à 44, 160 × 28 – 4 à 40, 432 × 32 – 6 à 72 | Tinte, ihr Klecks, Blasen vor dem Auftauchen, Ring im Wasser | wie oben, `entities/enemies/octopus/`, `data/effects/` |
| `harbor/crane_bare.png`, `boat_hanging.png`, `crate_hanging.png`, `rope.png` | 66 × 104, 64 × 46, 36 × 48, 6 × 16 | Kran ohne Boot, Boot und Kiste am Haken, ein Stück Seil, das sich nach unten wiederholt | wie oben, `world/town/crane_bare.tscn`, `trader_boat.tscn`, `world/rope/` |
| `harbor/kunai_basket.png` | 40 × 46 | Korb voller Kunai | wie oben, `world/ammo_basket/kunai_basket.tscn` |
| `animals/sheep_shorn.png` | 280 × 34 – 7 à 40 × 34 | das goldene Schaf, geschoren; Aufteilung wie `sheep.png` | wie oben, `entities/creatures/golden_sheep/` |
| `items/cyclops_glasses.png`, `pebble.png`, `shears.png`, `golden_fleece.png` | je 16 × 16, dazu `_fine` 32 × 32 | Brille des Zyklopen, Kiesel-Anhänger, Schere, Goldenes Vlies | wie oben, `data/items/` |
| `items/amber.png`, `throwing_glove.png` | je 16 × 16, dazu `_fine` 32 × 32 | Bernstein mit einer Biene darin, Wurfhandschuh | eingebaut am 25.12.2026 mit Z2: `data/items/` |
| `ui/boss_rounds.png` | 26 × 13 – 2 à 13 | Einglas je Runde: offen, geschafft | wie oben, `ui/hud/boss_panel.tscn` |
| `ui/upgrade_star.png`, `upgrade_arrow.png` | 22 × 11 – 2 à 11, 12 × 13 | Stern je Stufe: offen, geschafft; Pfeil von „Jetzt“ zu „Danach“ | eingebaut am 25.12.2026 mit Z2: `ui/menus/workbench_window/` |
| `effects/heal.png` | 640 × 80 – 10 à 64 × 80 | Herzen und Lichtpunkte steigen auf, beim Heiltrank | wie oben, `data/effects/heal.tres` |
| `industry/ground.png` | 704 × 480 – Kacheln zu 32 × 32 | Böden der Industriestadt mit allen Übergängen: Gras, Kopfsteinpflaster, Platten, Backstein, Asche; dazu Kohlekrümel, Schrauben, Ölflecken, Pfützen, Papier | von Claude gezeichnet, eingebaut am 26.12.2026 mit L4a: `data/tiles/industrial_age.tres` |
| `industry/factory_hall.png`, `clock_tower.png`, `chimney.png` | 352 × 240, 144 × 400, 64 × 360 | Halle mit Sägezahndach, Uhrturm auf fünf vor sechs, Schornstein | wie oben, `world/city/` |
| `industry/gate_arch.png`, `gate_barrier.png` | 208 × 156, 432 × 88 – 3 à 144 × 88 | Fabriktor mit Schild; Schranke zu, halb offen, offen | wie oben, `world/city/gate_arch.tscn`, `world/door/gate_barrier.tscn` |
| `industry/factory_wall.png`, `iron_fence.png`, `scrap_fence.png` | 128 × 88, 64 × 48, 128 × 72, dazu je `_side` 10 × 128 | Fabrikmauer, Eisenzaun, Wellblech; links und rechts nahtlos, `_side` für die Seiten | wie oben, `world/city/` |
| `industry/terrace_red.png` … `_yellow`, `_green`, `_blue`, `_plum` | je 96 × 176 | Reihenhaus, die Tür in fünf Farben, Wand an Wand zu stellen | wie oben, `world/city/` |
| `industry/bakery.png`, `station.png`, `kiosk.png`, `tram_home.png` | 160 × 192, 256 × 200, 80 × 112, 248 × 152 | Bäckerei, Bahnhof, Zeitungskiosk, Frau Funkes Straßenbahn | wie oben, `world/city/` |
| `industry/…_glow.png` | so groß wie das Bild | nur die hellen Scheiben und Zifferblätter von 17 Bildern, für die Nacht; das erste Bild tauschen heißt auch dieses tauschen | wie oben, `components/window_glow/` |
| `industry/locomotive.png`, `coal_car.png`, `passenger_car.png`, `freight_car.png` | 300 × 156, 168 × 96, 264 × 140, 184 × 124 | Dampflok nach links, Nummer 1755, Kohle-, Personen- und Güterwagen | wie oben, `world/city/` |
| `industry/gravel.png`, `rails.png`, `buffer_stop.png`, `rail_signal.png`, `track_sign.png`, `luggage.png` | 64 × 56, 64 × 44, 52 × 60, 44 × 120, 48 × 60, 80 × 48 | Schotter und Schienen, nahtlos; Prellbock, Signal, Gleisschild, Koffer | wie oben, `world/city/` |
| `industry/monument.png` | 168 × 232 | Denkmal: Retter, Bär und Drache in grüner Bronze | wie oben, `world/city/` |
| `industry/gas_lamp.png`, `street_clock.png`, `bench.png`, `mailbox.png`, `manhole.png`, `poster.png`, `crate.png`, `oil_barrel.png`, `coal_heap.png`, `empty_bed.png` | 28 × 100, 48 × 124, 72 × 44, 28 × 52, 36 × 20, 44 × 60, 44 × 44, 36 × 48, 104 × 60, 88 × 64 | Laterne, Straßenuhr, Bank, Briefkasten, Gully, Plakat, Kiste, Ölfass, Kohle, leeres Beet | wie oben, `world/city/` |
| `industry/scrap_heap_big.png`, `_mid`, `_small` | 176 × 112, 120 × 80, 76 × 52 | Schrotthaufen | wie oben, `world/city/` |
| `industry/crane_beam.png`, `crane_leg.png`, `crane_trolley.png`, `magnet.png`, `scrap_lump.png` | 64 × 28, 36 × 128, 64 × 40, 120 × 44 – 2 à 60, 56 × 52 | Magnetkran in Teilen: Balken, nahtlos, Bein, Laufkatze, Magnet aus und an, Schrottklumpen | wie oben, `world/crane/` |
| `industry/machine_fan.png`, `machine_hammer.png`, `machine_gears.png` | 288 × 88 – 4 à 72, 456 × 100 – 6 à 76, 352 × 84 – 4 à 88 | Lüfter, Hammer, Zahnräder, laufend | wie oben, `world/machine/` |
| `industry/charge_post.png` | 160 × 80 – 4 à 40 | Ladesäule: drei Bilder mit Funken, eins leer | wie oben, `world/charge_post/` |
| `industry/sweeper.png` | 160 × 160 – 4 × 4 à 40 | Kehrer: Spalten unten, oben, links, rechts | wie oben, `data/skins/sweeper.tres` |
| `industry/doormat.png`, `newspaper_flight.png`, `paper_stack.png`, `front_page.png` | 104 × 24 – 2 à 52, 28 × 12, 36 × 52, 44 × 32 | Fußmatte leer und mit Zeitung, Zeitung im Flug, Fritzis Stapel, Extrablatt am Boden | wie oben, `world/paper_round/`, `data/items/newspaper.tres`, `world/city/` |
| `industry/smog_cloud.png`, `smoke_puff.png` | 220 × 110, 48 × 48 | Dunst, Rauchwolke für Schornsteine und Dampf | wie oben, `world/smog/`, `world/city/chimney_smoke.tscn` |
| `industry/portrait_fritzi.png`, `portrait_porter.png`, `portrait_newspaper.png`, `portrait_monument.png` | je 38 × 38 | Sprecherbilder | wie oben, `data/dialogs/speakers/` |
| `characters/fritzi_idle.png`, `fritzi_walk.png`, `porter_idle.png`, `porter_walk.png` | 128 × 32 und 128 × 128 – 4 Spalten à 32 | Fritzi und Pförtner, aus dem Paket umgefärbt, schon fein | wie oben, `data/skins/` |
| `effects/stun_burst.png`, `stun_sparks.png`, `scrap_crash.png` | 1904 × 272 – 7 à 272, 336 × 56 – 6 à 56, 784 × 88 – 7 à 112 × 88 | Ring aus Blitzen, Funken, Schrott schlägt auf | wie oben, `data/effects/` |
| `items/copper_coil.png`, `newspaper.png`, `roller_skates.png` | je 16 × 16, dazu `_fine` 32 × 32 | Kupferspule, Zeitung, Rollschuhe | wie oben, `data/items/` |
| `factory/packing_hall.png`, `boiler_house.png`, `press_hall.png`, `office.png` | 1056 × 1008, 800 × 720, 1120 × 608, 608 × 416 | Boden und Wände der vier Fabrikräume, je ein Bild; Türen, Maschinen und Möbel stehen einzeln darauf | von Claude gezeichnet, eingebaut am 26.12.2026 mit L4b: `levels/industrial_age/` |
| `factory/belt_rubber.png`, `belt_rubber_fast.png`, je mit `_v` | 32 × 64, `_v` 64 × 32 | Gummi der Förderbänder mit grauen oder roten Pfeilen, nahtlos, waagerecht und senkrecht | wie oben, `world/conveyor/` |
| `factory/belt_frame.png`, `belt_rail.png`, je mit `_v` | 32 × 64 und 64 × 32, 32 × 20 und 10 × 32 | Rahmen und Geländer, nahtlos | wie oben, `world/conveyor/` |
| `factory/flap_start.png`, `flap_returns.png`, `flap_plain.png`, `flap_coal.png`, `flap_wall.png` | drei je 96 × 116, zwei je 104 × 96 | Kästen am Ende der Bänder, Öffnungen in der Wand | wie oben, `world/conveyor/` |
| `factory/parcels.png`, `coal_lumps.png` | 144 × 72 – 4 × 2 à 36, 56 × 24 – 2 à 28 | vier Pakete, oben ohne, unten mit Stempel; zwei Stück Kohle | wie oben, `world/parcel/` |
| `factory/belt_motor.png` | 288 × 68 – 4 à 72 | Motor mit Zahnrad, laufend | wie oben, `world/machine/machine_motor.tscn` |
| `factory/vent_down.png`, `vent_side.png`, `valve.png`, `steam_jet.png`, `steam_puff.png` | 48 × 44, 44 × 44, 24 × 24, 288 × 120 – 6 à 48, 160 × 36 – 5 à 32 | Düse mit Rad, Dampfstrahl, Wölkchen als Vorwarnung | wie oben, `world/steam_vent/` |
| `factory/press_head.png`, `press_plate.png`, `press_bed.png`, `press_shadow.png`, `press_lamp.png` | 104 × 68, 88 × 124, 96 × 76, 80 × 52, 42 × 14 – 3 à 14 | Presse in Teilen; Lampe grün, rot, aus | wie oben, `world/press/press.tscn` |
| `factory/stamp_head.png`, `stamp_plate.png`, `stamp_bed.png` | 104 × 68, 72 × 120, 80 × 68 | Stempel in Teilen, mit der Aufschrift RETOURE | wie oben, `world/press/stamp.tscn` |
| `factory/time_lock_case.png`, `_face`, `_hand`, `_lamp` | 96 × 112, 72 × 72, 16 × 72, 28 × 14 – 2 à 14 | Zeitschloss: Kasten, Zifferblatt mit grüner Sechs, Zeiger, Lampe rot und grün | wie oben, `world/time_lock/` |
| `factory/time_clock.png` | 120 × 88 – 2 à 60 | Stechuhr, wartend und gestempelt | wie oben, `data/skins/time_clock.tres` |
| `factory/hall_door.png`, `roller_door.png`, `office_door.png`, `safe.png`, `grid_gate.png` | 216 × 120, 264 × 96, 240 × 96 und 360 × 128 – je 3 Bilder, 160 × 80 – 2 à 80 | Hallentor, Rolltor, Bürotür, Tresor, Gitter: zu, halb, offen | wie oben, `world/factory/` |
| `factory/boiler.png`, `boiler_fire.png`, `coal_hopper.png`, `coal_chute.png`, `wheelbarrow.png` | 304 × 240, 288 × 56 – 4 à 72, 104 × 108, 96 × 104, 64 × 48 | Dampfkessel, sein Feuer, Kohletrichter, Rutsche, Schubkarre | wie oben, `world/factory/` |
| `factory/packing_table.png`, `parcel_stack_a.png`, `_b`, `lost_shelf.png`, `sheet_coil.png`, `gear_pallet.png`, `hall_lamp.png` | 144 × 88, 76 × 82, 66 × 62, 96 × 104, 64 × 64, 80 × 64, 48 × 52 | Packtisch, Paketstapel, Regal der Fundsachen, Blechrolle, Palette mit Zahnrädern, Hängelampe | wie oben, `world/factory/` |
| `factory/desk.png`, `office_window.png`, `wall_clocks.png`, `file_shelf.png`, `coat_rack.png` | 168 × 108, 184 × 88, 152 × 84, 96 × 112, 48 × 116 | Büro: Schreibtisch mit Mikrofon, Fenster mit Uhrturm, neun Uhren auf fünf vor sechs, Ordner, Garderobe | wie oben, `world/factory/` |
| `factory/rivet.png`, `shout_halt.png` | 20 × 10, 52 × 32 | Niete im Flug, Sprechblase HALT! | wie oben, `data/enemies/watch_robot_shot.tres`, `data/effects/shout_halt.tres` |
| `factory/portrait_mother.png`, `portrait_director.png`, `portrait_loudspeaker.png` | je 38 × 38 | Sprecherbilder | wie oben, `data/dialogs/speakers/` |
| `characters/mother_work.png`, `director_idle.png`, `director_walk.png` | 224 × 224 – 4 × 4 à 56, 160 × 40 und 160 × 160 – 4 Spalten à 40 | Fritzis Mama schaufelt, wenn sie nach oben schaut; Direktor mit Zylinder. Aus `Woman` und `Noble`, schon fein | wie oben, `data/skins/` |
| `characters/watch_robot_idle.png`, `_walk`, `_attack`, `_dead` | 128 × 32, 128 × 128, 128 × 32, 32 × 32 | Wachroboter, umgefärbt aus `RobotGrey`, schon fein | wie oben, `data/skins/watch_robot.tres` |
| `characters/loudspeaker_idle.png` | 224 × 832 – 4 gleiche Spalten, 8 Bilder à 56 × 104 | Lautsprecher auf einem Pfosten, ab und zu knackt er | wie oben, `data/skins/loudspeaker.tres` |
| `items/punch_card.png`, `sandwich.png`, `tower_key.png` | je 16 × 16, dazu `_fine` 32 × 32 | Stechkarte, Pausenbrot, Turmschlüssel | wie oben, `data/items/` |
| `tower/clock_tower_room.png`, `master_clock_room.png` | 672 × 1448, 672 × 704 | Boden, Wände und Dunkel der beiden Turmräume, je ein Bild | von Claude gezeichnet, eingebaut am 26.12.2026 mit L4c: `levels/industrial_age/` |
| `tower/gear_48.png`, `gear_32.png`, `gear_24.png` | 2160 × 513 – 30 Bilder à 216 × 171, 1520 × 625 – 45 à 152 × 125, 1200 × 306 – 30 à 120 × 102, je 10 in einer Zeile | liegende Zahnräder mit 24, 16 und 12 Zähnen; alle Bilder zusammen drehen sie um 60, 90 und 60 Grad | wie oben, `world/gear_wheel/` |
| `tower/pendulum.png`, `pendulum_beam.png`, `pendulum_shadow.png` | 48 × 52, 64 × 28, 44 × 18 | Pendel, Balken, Schatten; die Stange malt der Code | wie oben, `world/pendulum/` |
| `tower/dial_dark.png`, `dial_lit.png`, `dial_gate.png` | je 496 × 392, 152 × 38 – 2 à 76 | Zifferblatt am Boden, dunkel und hell, deckungsgleich; Gitter zu, offen | wie oben, `world/clock_dial/` |
| `tower/hand_minute.png`, `hand_hour.png` | 32 × 222, 38 × 146 | Zeiger, nach oben zeigend | wie oben, `world/clock_dial/` |
| `tower/great_gear.png` | 992 × 150 – 4 à 248 | größtes Zahnrad mit der Wohnung der Mäuse: wie immer, eine Maus schaut heraus, Tür offen, leer | wie oben, `levels/industrial_age/master_clock.tscn` |
| `tower/tower_door.png`, `tower_lock.png`, `chain_lift.png`, `tiny_sign.png` | 168 × 64 – 3 à 56, 24 × 16, 160 × 116 – 2 à 80, 14 × 14 | Turmtür zu, halb, offen; Schloss; Aufzug zu, offen; winziges Schild | wie oben, `world/clock_tower/` |
| `tower/timekeeper.png` | 560 × 384 – 5 × 3 à 112 × 128 | Taktgeber: 3 Stehen, Heben, Schlagen; 3 Tür offen, abgelaufen, besorgt; 2 Aufziehen, traurig, 2 fröhlich | wie oben, `entities/enemies/timekeeper/` |
| `tower/cuckoo.png`, `timekeeper_bench.png` | 256 × 48 – 4 à 64, 192 × 140 – 2 à 96 | Kuckuck im Dach; Taktgeber auf der Bank | wie oben, `data/skins/timekeeper_bench.tres` |
| `characters/mouse_father.png`, `mouse_mother.png`, `mouse_children.png` | je 128 × 128 – 4 × 4 à 32, 320 × 64 – fünf Blätter mit 4 × 4 à 16 | Mäusefamilie, Spalten unten, oben, links, rechts; Eltern aus dem Paket, Kinder gezeichnet | wie oben, `entities/creatures/mouse_family/` |
| `characters/mother_idle.png`, `mother_walk.png` | 128 × 32, 128 × 128 | Fritzis Mama ohne Schaufel | wie oben, `data/skins/mother_walk.tres` |
| `tower/pigeon.png`, `tram_mice.png` | 240 × 36 – 5 à 48, 240 × 24 – 2 à 120 | Taube: 4 Fliegen, 1 Sitzen; Mäuse im Fenster der Straßenbahn | wie oben, `data/skins/pigeon.tres`, `world/city/tram_mice.tscn` |
| `tower/portrait_timekeeper.png`, `_cuckoo`, `_mouse`, `_pigeon` | je 38 × 38 | Sprecherbilder | wie oben, `data/dialogs/speakers/` |
| `tower/oak_bed.png`, `swing.png` | 144 × 72 – 2 à 72, 28 × 84 | Beet des Bauern leer, bepflanzt; Schaukel an der alten Eiche. Der Baum ist `trees/oak_big.png`, ein Drittel größer als sonst | wie oben, `world/village/oak_bed.tscn`, `world/city/ancient_oak.tscn` |
| `effects/gong_ring.png`, `dial_strike.png`, `tower/word_dong.png`, `shout_six.png`, `shout_squeak.png`, `paper_flutter.png` | 2048 × 184 – 8 à 256, 504 × 56 – 7 à 72, 66 × 31, 58 × 32, 46 × 32, 560 × 88 – 10 à 56 | Glockenschlag, Einschlag, „DONG!“, Rufe SECHS! und PIEP!, fliegende Zeitung | wie oben, `data/effects/` |
| `ui/boss_clock_rounds.png` | 26 × 13 – 2 à 13 | kleine Uhr je Runde: offen, geschafft | wie oben, `ui/hud/boss_panel.tscn` |
| `items/pocket_watch.png`, `acorn.png` | je 16 × 16, dazu `_fine` 32 × 32 | Taschenuhr, Eichel | wie oben, `data/items/` |
| `industry/clock_tower.png`, `station.png`, `street_clock.png`, je mit `_glow` | wie bisher | seit L4c ohne Zeiger: Die malt `world/town_clock/` | geändert am 26.12.2026 mit L4c |

## Eigene Grafik – Natur der Steinzeit – `assets/nature/`

Bilder des Nutzers, die ersten hochgeladen am 10.12.2026 mit Commit `98a3204`, am 28.12.2026 kamen neun aus der Bild-KI dazu. Quelle und Lizenz nennt er noch. Pfade relativ zu `assets/nature/`, aufgeteilt in `trees/`, `medium/` und `small/`; `cave/cave_mouth.png` und `small/ant_hill.png` haben einen anderen Maßstab und stehen oben unter „Bilder des Nutzers aus der Bild-KI“.

**Maßstab:** 10 Bildpunkte sind 1 Pixel der Welt, für alle gleich; jeder gemalte Pixel ist 5 × 5 Bildpunkte groß, im Spiel also so fein wie die feinen Paketbilder. „Im Spiel“ ist die sichtbare Größe in Pixeln der Welt; die Spielfigur ist dort 15 × 16. Ins Level kommen sie als Szenen aus `world/nature/` mit demselben Namen wie das Bild, der Beerenbusch als `world/harvestable/berry_bush.tscn`. Dazu gibt es Szenen aus mehreren Bildern: `gras_patch` (6 Büschel), `gras_patch_2` (9), `flower_patch` (7 Blumen in vier Farben, 4 Büschel), `reed_patch` (2 Schilf, 1 hohes Gras).

**Mittelweg seit dem 27.12.2026:** Die Bilder hatten vorher je Bild eine andere Pixelgröße, bis zu 32 Töne und teils keinen Rand. Jetzt haben alle dasselbe Raster, 3 bis 5 Töne je Material nah an den Farben des Pakets und einen dunklen Rand. Bäume, Büsche, Farn, Stumpf und großer Stein sind so groß wie vorher, Kleines ist etwas größer. Die Originale liegen im Git-Verlauf (`98a3204`), die bereinigten Fassungen vom 10.12.2026 im Stand `2c191a2`. Am 28.12.2026 haben die neun aus der Bild-KI ihre eigenen Farben zurückbekommen, die älteren sind wie am 27.12.2026; im Raster bleiben alle.

| Datei | Bildpunkte | Im Spiel | Farben | Inhalt |
| --- | --- | --- | --- | --- |
| `trees/oak_big.png` | 1024 × 1024 | 101,5 × 77,5 | 23 | große Eiche: breite Krone, dicker Stamm mit Wurzeln |
| `trees/tree_normal_1.png` | 1024 × 1024 | 80,5 × 88,5 | 23 | runder Laubbaum |
| `trees/tree_normal_2.png` | 1024 × 1024 | 81 × 88 | 15 | Laubbaum mit drei Kronen |
| `trees/tree_skinny.png` | 768 × 768 | 29 × 67,5 | 15 | schmaler, hoher Laubbaum |
| `trees/tree_small.png` | 384 × 384 | 28,5 × 33 | 17 | Laubbaum mit krummem Stamm |
| `medium/bush.png` | 256 × 256 | 17 × 15,5 | 15 | runder Busch mit Grasfuß – derselbe wie `bush_berries_red.png`, ohne Beeren |
| `medium/bush_berries_red.png` | 256 × 256 | 17 × 15,5 | 23 | derselbe Busch mit roten Beeren |
| `medium/bush_2.png` | 256 × 256 | 14,5 × 11,5 | 12 | flacher Busch |
| `medium/bush_3.png` | 256 × 256 | 17 × 14,5 | 15 | runder Busch ohne Grasfuß |
| `medium/fern.png` | 256 × 256 | 25 × 21,5 | 12 | Farn |
| `medium/fur.png` | 384 × 384 | 28 × 27,5 | 9 | Tierfell, flach am Boden |
| `medium/log.png` | 384 × 384 | 32 × 19,5 | 9 | liegender Baumstamm mit Moos |
| `medium/reed.png` | 384 × 384 | 21 × 28 | 8 | Schilf mit drei Kolben |
| `medium/stone_big.png` | 256 × 256 | 20 × 18,5 | 15 | großer bemooster Felsen aus mehreren Steinen |
| `medium/tree_stump.png` | 256 × 256 | 17,5 × 13 | 12 | Baumstumpf mit Wurzeln |
| `small/bones.png` | 256 × 256 | 15,5 × 12,5 | 11 | drei Knochen |
| `small/bush_small.png` | 160 × 160 | 13 × 9 | 12 | kleiner, flacher Busch |
| `small/flower_blue_single.png` | 128 × 128 | 5,5 × 8,5 | 8 | blaue Blume |
| `small/flower_purple_single.png` | 128 × 128 | 5,5 × 8,5 | 8 | lila Blume, von Claude nach der blauen |
| `small/flower_red_single.png` | 128 × 128 | 5,5 × 8,5 | 8 | rote Blume, von Claude nach der blauen |
| `small/flower_yellow_single.png` | 128 × 128 | 5,5 × 8,5 | 8 | gelbe Blume, von Claude nach der blauen |
| `small/flowers.png` | 200 × 200 | 16,5 × 14,5 | 28 | Blumengruppe, von Claude nach der blauen |
| `small/gras.png` | 128 × 128 | 7 × 5,5 | 7 | Grasbüschel |
| `small/gras_big.png` | 160 × 160 | 13 × 13 | 8 | hohes Gras |
| `small/mushroom_group.png` | 128 × 128 | 9,5 × 9,5 | 11 | braune Pilze, Gruppe |
| `small/mushroom_group_red.png` | 128 × 128 | 10,5 × 9,5 | 11 | Fliegenpilze, Gruppe |
| `small/mushroom_red_single.png` | 128 × 128 | 6,5 × 8 | 9 | ein Fliegenpilz |
| `small/skull.png` | 160 × 160 | 13 × 12,5 | 13 | Tierschädel |
| `small/step_stone_1.png` | 256 × 256 | 22 × 14 | 12 | Trittstein mit Wasserlinie |
| `small/step_stone_2.png` | 384 × 384 | 24 × 15 | 14 | Trittstein mit Moos |
| `small/step_stone_3.png` | 256 × 256 | 22 × 14 | 13 | Trittstein, kantig |
| `small/stone_1.png` | 128 × 128 | 12 × 10 | 13 | bemooster grauer Stein |
| `small/stone_2.png` | 128 × 128 | 8 × 6 | 7 | runder brauner Stein |
| `small/stone_3.png` | 128 × 128 | 8 × 6 | 8 | flacher blaugrauer Stein |
| `small/stone_4.png` | 128 × 128 | 7 × 8 | 9 | spitzer grauer Stein |

Es fehlen noch Bilder für Boden, Wasser, Ameise, Biene und Spuren. Äste zeigen das feine Symbol aus dem Paket.

## Feine Blätter – `assets/ninja_adventure_fine/`

Figuren, Geschosse, Dinge, Effekte, Splitter und Beute aus dem Paket mit doppelt so vielen Bildpunkten, unter denselben Pfaden wie im Paket. Gerechnet von `tools/refine_sprites.py` – verdoppelt mit Scale2x, die Kontur halb so dick, Licht von links oben –, nicht von Hand gezeichnet; die Aufteilung der Blätter ist dieselbe, jedes Einzelbild ist doppelt so groß.

Seit dem 23.12.2026 (A4b Teil 2):

- Figuren: `NinjaGreen` (Idle, Walk, Attack, Roll, Hit, Dead), `Caveman`, `Caveman2` und `Cavegirl` (Idle, Walk, Attack, Dead), `Cavegirl2`, `Shaman`, `CaveLion` und `CaveLion2` (Idle, Walk), `Bamboo`, `BambooYellow`, `BlueBat`, `Beast2`, `Monkey/SpriteSheetBrown`, `WildBoar`, `DogBlack`; dazu der Schatten `Actor/Character/Shadow.png`
- Geschosse: `FX/Projectile/Arrow.png`, `Kunai.png`, `Shuriken.png`, `Items/Projectile/Dynamite.png`, `FX/Particle/Rock.png`, `Items/Food/Seed1.png`

Seit dem 24.12.2026 (A4c):

- Dinge, je Skin ein eigenes kleines Blatt in `props/` – links der Zustand aus, rechts an –: `chest_small`, `chest_big`, `cooling_system`, `crate`, `door_wood`, `gate_bars`, `level_exit`, `lever`, `pot`, `pressure_plate`, `rock`, `sign_post`, `time_anchor`, `time_console`, `tree`. Woher die Zellen stammen, steht als Notiz `metadata/fine_source` im Skin. Nicht umgestellt: `water_spring` – die Wasserstelle hat ihren Boden mit im Bild und wird nicht mehr benutzt
- Einzelbilder für Szenen, ebenfalls in `props/`: `campfire_pit` aus `tileset_camp.png` bei (192, 80), `flower_red` und `flower_white` aus `TilesetFloorDetail.png`, `beehive` aus `TilesetNature.png`, Zelle (5, 13) – eine orange Kugel mit wabenähnlichem Muster –, `bramble` und `bramble_branch` ebenda (4, 9) und (5, 9) als Dornenranken
- Effekte, nur verdoppelt: `FX/Attack/SlashCurved`, `Cut`, `Claw`, `FX/Elemental/Explosion`, `FX/Magic/Circle/SpriteSheetWhite`, `Spark`, `FX/Smoke/Smoke`, `SmokeCircular`, `FX/Particle/Spark`, dazu das Feuer `FX/Particle/Fire.png`
- Splitter: `FX/Particle/Wood.png`, `Vase.png`, `RockGray.png`, `Leaf.png` – die Blätter fallen seit A4c auch aus der großen Eiche
- Beute am Boden: die Symbole aller Gegenstände in `data/items/` unter ihren Pfaden, dazu `Items/Scroll/Scroll.png` für Fundstücke. Im Inventar und in der Anzeige bleiben die Symbole aus dem Paket

Seit dem 24.12.2026 (L3a):

- Leute und Tiere des Dorfs, siehe „Figuren“ und „Tiere“, und `Actor/Monster/Dragon`
- Häuser, Buden, Zäune und Kleinkram in `village/`, 41 Bilder von `tools/make_village.py`, seit dem 29.12.2026 nur noch das Wasserrad im Spiel – die Zellen stehen dort in der Tabelle `THINGS` –, dazu das Wasserrad `village/water_wheel.png`
- Bodenblätter `Backgrounds/Tilesets/TilesetFloor.png` und `Interior/TilesetInteriorFloor.png`, nur verdoppelt, Kachel für Kachel: Kacheln zu 32 Bildpunkten, Tabelle `GROUNDS` in `tools/refine_sprites.py`
- Beute: `Items/Treasure/GoldCoin.png` Münze, `Items/Food/Fish.png` Fisch, `Items/Object/Bag.png` Gewürz, `Items/Tool/Sickle.png` Sense, `Items/Weapons/Sword/Sprite.png` Schwert vom Schmied

Mit L3b am 24.12.2026 dazu:

- `Actor/Character/FighterRed/`, `Child/SpriteSheet.png`, `Knight/` mit Hieb und Liegen
- Möbel in `interior/`, 17 Bilder von `tools/make_interior.py` – die Zellen stehen dort in der Tabelle `THINGS`; was flach liegt, ohne Licht und Schatten
- Wände `Backgrounds/Tilesets/Interior/TilesetWallSimple.png`, nur verdoppelt, Tabelle `GROUNDS`

Mit L3c am 24.12.2026 dazu:

- `Actor/Character/Noble/` und `KnightGold/` mit Hieb und Liegen, `Items/Food/Noodle.png` als Königssuppe
- `FX/Particle/Fire.png` neu gerechnet, jetzt mit der richtigen Bildbreite

Mit Z am 25.12.2026 kam nichts dazu: Der Wolf als Begleiter nutzt `DogBlack` wie der wilde, sein Porträt ist `Actor/Animal/DogBlack/Faceset.png`.

Mit L2a am 25.12.2026 dazu:

- Leute der Hafenstadt, siehe „Figuren“, `Actor/Monster/Cyclope/`, `Actor/Boss/DemonCyclop/` mit `Idle` und `Hit`
- Häuser, Stände, Schiffe, Palmen, Bäume und Felsen in `town/`, 42 Bilder von `tools/make_town.py`, seit dem 30.12.2026 keins mehr in einem Level; die Zellen stehen dort in der Tabelle `THINGS`
- Bodenblätter `TilesetWater.png`, `TilesetRelief.png`, `TilesetReliefDetail.png` und `Animated/Water Ripples/`, nur verdoppelt, Tabelle `GROUNDS`
- `FX/Elemental/Water/SpriteSheet.png` als Fontäne

Mit L2b am 25.12.2026 kam nichts dazu: `Villager5` war schon da, die Krüge im Stadion sind `props/pot.png`.

Mit L2c am 25.12.2026 dazu: `Actor/Monster/RedOctopus/`, der Tintenfisch der Überfahrt.

Mit Z2 am 25.12.2026 dazu: `Items/Potion/LifePot.png`, der Heiltrank am Boden und im Laden.

Mit L4a am 26.12.2026 dazu: `Actor/Character/SorcererBlack/`, `Inspector/` und `Monk/`, je Stehen und Gehen.

Mit L4b am 26.12.2026 dazu: `Actor/Character/SamuraiBlue/`, Stehen und Gehen.

Mit L4c kam aus dem Paket nichts dazu; Mäuse und Mama liegen fertig in `assets/test_art/characters/`.

## Prüfstand am Bild

Am 16.11.2026 hat Claude die Blätter vergrößert angesehen, die A1 bis A4 des Grafik-Plans brauchen; am 17.11.2026 dazu die Blätter für M8 – Interaktion; was M8 davon nutzt, steht bei den Kacheln und der Oberfläche. Ebenfalls am 17.11.2026 für M9 – Zerstörbares: Kiste, Topf, Baum, Stumpf, Felsen, die Splitter in `FX/Particle/` und die Symbole aus `Items/Resource/`; was M9 davon nutzt, steht bei den Kacheln, den Effekten und den Gegenständen. Für M10 – Truhen & Beute: die beiden Truhen, die Schlüssel und das Funkeln in `FX/Magic/Spark/`. Für M11 – Inventar & Ausrüstung: das Holz-Thema in `Ui/Theme/Theme Wood/`, die Symbole in `Ui/Skill Icon/Items & Weapon/` und die Waffen-Bilder in `Items/Weapons/`; was M11 davon nutzt, steht bei der Oberfläche und den Gegenständen. Für M12 – HUD: die Behälter in `Ui/Receptacle/`, alle Fähigkeits-Symbole samt grauer Fassung und die Maus in `Ui/Input/`; das HUD hat Claude als Bild nachgestellt, was es nutzt, steht bei der Oberfläche. Am 18.11.2026 für den Vorschlag zu M13 – Erster Gegner: die Höhlenmenschen in `Actor/Character/`, die Emotes in `Ui/Emote/` und die Angriffs-Effekte in `FX/Attack/`. Für den Vorschlag zu M15 – NPCs & Dialog: die Dialog-Bilder in `Ui/Dialog/` und die Porträts möglicher NPCs. Ebenfalls am 18.11.2026 für M14 – Gegnertypen: `Cavegirl` als Steinwerferin und die Steine in `FX/Projectile/SpriteSheetRock.png` und `FX/Particle/Rock.png`; was M14 davon nutzt, steht bei den Figuren und den Effekten. Am 21.11.2026 für M15 – NPCs & Dialog: die Dialog-Bilder in `Ui/Dialog/` Pixel für Pixel, `Ui/Arrow.png`, die Tasten 1 bis 3 und die Blätter von `Shaman` und `CaveLion`; das Fenster hat Claude mit Schrift und Antworten als Bild nachgestellt. Was M15 nutzt, steht bei den Figuren und der Oberfläche. Ebenfalls am 21.11.2026 für M16 – Speichern & Laden: die Kugeln auf Sockeln in `TilesetDungeon.png`; was M16 nutzt, steht bei den Kacheln. Am 22.11.2026 für M17 – Missionen: die Kästchen und dunklen Gründe im Holz-Thema, `Ui/Arrow.png`, `KeyJ.png`, `Cavegirl2` und die Luken in `TilesetElement.png`; was M17 nutzt, steht bei den Figuren, den Kacheln und der Oberfläche. Die Missionsanzeige hat Claude dabei zum ersten Mal in Godot gezeichnet gesehen – mit einem virtuellen Bildschirm. Ebenfalls am 22.11.2026 für M18 – Räume & Levelwechsel: das Bild der Zeitkapsel, der Kristall in `TilesetDungeon.png`, Staub und Funken in `FX/` und als Vergleich `FX/Magic/Boost`; was M18 nutzt, steht bei den Kacheln, den Effekten und unter „Eigene Testgrafik“. Zeitkapsel, Landung, Gespräche, Zeitkapsel innen, Testfeld und Ostraum hat Claude in Godot mit virtuellem Bildschirm angesehen. Für M19 – Freischaltungen: die Rollen in `Items/Scroll/`; eingebaut ist `Scroll.png` als Fundstück, als Symbole der Freischaltungen dienen die Fähigkeits-Symbole aus M12 und `Ui/Skill Icon/Items & Weapon/Arrow.png` für den Fernkampf. Für M20a – Menüs: Knöpfe, Schieberegler und Häkchen im Holz-Thema, alle Tasten in `Ui/Input/Keyboard/` und `Ui/Input/Mouse/` und die Kreuze in `TilesetLogic.png`; was M20a nutzt, steht bei den Kacheln, der Oberfläche und unter „Eigene Testgrafik“. Alle Menüs hat Claude in Godot mit virtuellem Bildschirm angesehen. Am 25.11.2026 für M20b – Karte & Missionsfenster: Reiter, Griffe und Pfeile im Holz-Thema und `Ui/Arrow.png` als möglicher Pfeil für die Figur – er ist mit 13 × 13 und seinem Schatten unten rechts zu groß und lässt sich nicht drehen; die Figur ist deshalb ein eigener Pfeil aus Pixeln. Dazu das kleine Bild der Zeitkapsel, in Godot mit virtuellem Bildschirm angesehen.

| Prüfung | Stand |
| --- | --- |
| Reihenfolge der vier Blickrichtungen bei Figuren und Monstern | erledigt: unten, oben, links, rechts – Ausnahme `Actor/Monster/Bear/`: unten, links, oben, rechts (02.12.2026) |
| Holz-Thema als Fenster | erledigt am 17.11.2026 für M11: Rahmen, Inneres, Zelle und Auswahl als Bild nachgestellt; die Ränder stehen beim Holz-Thema in der Oberfläche |
| Aufbau der animierten Hauptfigur und der Waffen-Blätter | erledigt für die Figur und `Katana.png`; offen sind die übrigen Waffen und die Lage der Waffe über der Figur |
| Die beiden Zustände der Truhen | erledigt: zu und offen |
| Alle mit ⚠ „unklar“ markierten Effekt-Streifen | offen |
| `TilesetFloor.png`: Höhe 417 ist kein Vielfaches von 16 | erledigt am 24.12.2026: 26 volle Zeilen und ein Bildpunkt Rand unten |
| Inhalt der Tilesets | teilweise: Floor, Nature, Relief und WallSimple gesichtet; am 17.11.2026 geprüft: Dungeon und Logic ganz, in House die Türen, in Element Gitter, Luken und Treppen; am 24.12.2026 House ganz und die Übergänge von Weg und Pflaster; Übergänge der übrigen Böden offen |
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
| Eigene Natur-Grafiken (A4b) | erledigt am 10.12.2026: alle 26 Bilder unter `assets/nature/` vergrößert angesehen und ihr Raster gemessen, 4 leer; die 22 übrigen bereinigt – gleiche Maße, 5 bis 32 Farben –, vorher und nachher als Bild verglichen; in Godot geladen. Größe im Spiel: am 22. und 23.12.2026 entschieden – die Bilder bleiben im Original –, eingebaut am 23.12.2026 und in Godot bei vier Fenstergrößen angesehen |
| Feine Figuren und Geschosse (A4b Teil 2) | erledigt am 23.12.2026: die Laufbilder aller 15 Figuren und die 6 Geschosse grob und fein nebeneinander angesehen, von NinjaGreen alle 70 Bilder |
| Feine Dinge, Effekte und Beute (A4c) | erledigt am 24.12.2026: alle 15 Dinge und 13 Effekt- und Splitterblätter grob, verdoppelt und verfeinert nebeneinander angesehen. In Godot alter und neuer Stand auf demselben Feld gemessen: 18 Dinge, 18 Gegenstände und 17 Effekte liegen auf einen halben Pixel genau gleich. `Actor/Monster/Bear/` umgefärbt und umsortiert, `TilesetNature.png` nach Bienenstock und Dornen durchgesehen |
| Tag & Nacht (T1) | erledigt am 10.12.2026: `Ui/Skill Icon/Meteo/` Sonne und Mond; die Feuerstellen in `tileset_camp.png`; `FX/Particle/Fire.png` und `FX/Elemental/Flam/`; Emotes noch einmal. In Godot unter Xvfb als Bild geprüft: Tönung in Testkammer und Steinzeit zu allen Tageszeiten, Höhle, Lichter an Zeitkapsel, Figur und Lagerfeuer, Sonne und Mond im HUD |
| Platzhalter für Wolf & Werwolf (T2) | erledigt am 10.12.2026, vergrößert: `Actor/Animal/DogBlack/SpriteSheet.png` 36 × 17 – zwei Bilder à 18 × 17, Stehen und Laufen, ein graugrüner Hund mit spitzen Ohren von der Seite, Blick nach rechts; `SpriteSheetWhite.png` derselbe Hund in Weiß mit Halsband. `Actor/Monster/Beast2/Beast2.png` 64 × 64 – graugrünes Ungeheuer mit hellen Stacheln und weißen Augen, 4 × 4 à 16, Spalten unten, oben, links, rechts wie üblich; `Beast` gleich aufgebaut, in Rot. Eingebaut mit T2 und in Godot unter Xvfb als Bild geprüft: der Hund am Tag und beim Ausweichen, nach links gespiegelt; die Verwandlung in zehn Bildern – Wechsel der beiden Bilder, Werwolf, Staubwolke aus `FX/Smoke/SmokeCircular` –; der Werwolf nachts mit „!“ und beim Biss, in der Testkammer und an der Furt der Steinzeit |
| Platzhalter für Bienen (T3) | erledigt am 11.12.2026, vergrößert: Im Paket gibt es keine Biene – `Butterfly` ist ein 16 × 16 großer Falter, viel zu groß; die Bienen malt deshalb der Code, drei mal zwei Pixel mit Flügeln. Blumen aus `TilesetFloorDetail.png`: rote Blumen (5, 2), weiße Blume (2, 0); die Blume aus `Backgrounds/Animated/Flower/` ist ein blasses Bodendetail 2 à 10 × 8, ohne Kontrast. Bienenwabe: `Items/Resource/GemYellow.png`, sechseckig und gelb – näher an einer Wabe als `BarGold` oder `Honey`. Mit Bild im Spiel angesehen, in der Testkammer und auf der Wiese der Steinzeit |
| Platzhalter für Ameisen (T4) | erledigt am 11.12.2026: Laut Dateiliste gibt es im Paket keine Ameise und keinen Ameisenhaufen; die kleinsten Krabbler unter `Actor/Monster/` – `SpiderRed`, `SpiderYellow`, `Larva` – haben Bilder mit 16 × 16, viel zu groß für eine Ameise. Die Ameisen malt deshalb der Code, zwei dunkelbraune Pixel – den hellen Krümel auf dem Rückweg gibt es seit der Nachbesserung „Statisten“ nicht mehr –; der Hügel ist aus sechs Flächen gebaut, 14 × 8 Pixel. Kein Bild aus dem Paket verwendet. Mit Bild im Spiel angesehen, auf der Wolfswiese der Testkammer und an der Eiche der Steinzeit, bei Tag und Nacht |
| Kandidaten für L1c | angesehen am 11.12.2026, vergrößert: `Actor/Animal/WildBoar/` – Wildschwein, 2 à 17 × 16 von der Seite –, `Actor/Animal/Monkey/` – kleiner Affe, 2 à 16 von der Seite –, `Actor/Character/Monkey/` – Affenmensch, zu groß –, `Actor/Monster/BlueBat/` und `YellowsBat/` – Fledermäuse, 4 × 4 à 16 –, `Actor/Monster/Snake/` und `Lizard/`; als Geschoss für den Affen eher `Items/Food/Seed1.png` (8 × 8, eine orange Frucht) als `Nut.png` (15 × 15, zu groß) |
| Wildschwein (C1) | erledigt am 12.12.2026: `Actor/Animal/WildBoar/SpriteSheet.png` gemessen – Hufe in Zeile 15, Bild 1 ab Spalte 1, Bild 2 ab Spalte 0 –, `Ui/Emote/emote28.png` „zZ“, `FX/Smoke/SmokeCircular` als Staub. Eingebaut mit C1 und in Godot unter Xvfb als Bild geprüft: das Wildschwein streifend, bei der Vorwarnung mit „!“ und Staub, im Ansturm, benommen am Fels mit dem weißen Ring, nachts mit „zZ“; nach links gespiegelt; in der Testkammer und in der Steinzeit. Nach dem Test am 12.12.2026 neu angesehen, ebenso unter Xvfb: wachsam mit „?“, beim Losstürmen mit „!“ und Staub, im Anlauf, nach dem Ausweichen ins Leere gelaufen; die Fledermaus im Anflug und im Sturzflug. Nach dem zweiten Test am selben Tag noch einmal unter Xvfb: das Wildschwein nach dem Ausweichen am Endpunkt, die Figur beim Treffer weiß aufblitzend im Rückstoß und danach blinkend gut 2 Kacheln vor ihm |
| Affe & Fledermäuse (C3) | erledigt am 12.12.2026: `Actor/Animal/Monkey/SpriteSheetBrown.png` gemessen – die Füße von Bild 1 in Zeile 12, Bild 2 endet in Zeile 10 –, `Actor/Monster/BlueBat/SpriteSheet.png` – vier Richtungen à vier Bilder, fast die ganze Zelle –, `Items/Food/Seed1.png` als Frucht. Eingebaut mit C3 und in Godot unter Xvfb als Bild geprüft: der Affe vor seinem Baum, mit „!“ und der Frucht im Flug, nachts schlafend mit „zZ“; die Fledermäuse über ihren Schatten in der Höhle, beim Zittern mit „!“ und im Sturzflug; in der Testkammer und in der Steinzeit. Die Fledermäuse sind seit dem zweiten Test am 12.12.2026 in keinem Level mehr – zurückgestellt |
| Sippe (C4) | erledigt am 18.12.2026: `tileset_camp.png` und `TilesetFloorDetail.png` nach Fell und Zahn durchgesehen, `Items/Object/Bag.png` – ein brauner Beutel –, `Items/Weapons/Bone/Sprite.png`, `Ui/Skill Icon/Items & Weapon/Amulet.png` und `Armor.png` verglichen: nichts passt als Fellumhang oder Wolfszahn. Die beiden Symbole sind deshalb gezeichnet, 16 × 16 in den Farben des Pakets, siehe „Eigene Testgrafik“. Die Äste am Boden zeigen das Symbol `Items/Resource/Branch.png`; die NPCs tragen ihre Skins aus M15 und M17; das Lagerfeuer ist das aus T1. In Godot unter Xvfb als Bild geprüft: das Lager am Tag und in der Nacht mit brennendem Feuer, der Jäger unterhalb der Furt, ein Ast am Boden, die Gespräche – jede Zeile passt in drei Zeilen des Fensters –, das Inventar mit beiden Symbolen, das Missionsfenster mit beiden Nebenmissionen; in der Testkammer der Durchgang auf der Wolfswiese und das Lager |
| Statisten der Sippe (N2) | erledigt am 19.12.2026: `CaveLion2` hat dieselben Blätter wie `CaveLion`, Löwenfell orange, Gesicht blaugrau; `Caveman` war schon geprüft. Zwei Skins, die keiner der NPCs trägt, mit denen man spricht. In Godot unter Xvfb im Lager der Testkammer angesehen: tags gehen beide, nachts stehen sie vor dem Feuer |
| Dorf im Mittelalter (L3a) | erledigt am 24.12.2026: `TilesetHouse.png`, `TilesetElement.png`, `tileset_camp.png` und die Wege vergrößert angesehen, alle Leute, Tiere und Häuser in Godot unter Xvfb im Level geprüft, tags und nachts. Nicht im Paket: Burg, großer Brunnen, Steg, Getreide zum Schneiden, Flügel für den Drachen, König, Dorfnarr |
| Burg im Mittelalter (L3b) | erledigt am 24.12.2026: `TilesetWallSimple.png`, `TilesetInteriorFloor.png`, `tileset_bed.png` und die Möbel in `TilesetElement.png` vergrößert angesehen; Burghof, Hütte und Wachstube in Godot unter Xvfb geprüft, tags und nachts. Nicht im Paket: Narrenmütze, Bühne, Wachhaus, Springbrunnen, Mauer von oben. |
| Küche, König und Schatzkammer (L3c) | erledigt am 24.12.2026: `FighterWhite`, `Noble`, `KnightGold`, `DragonGreen` und die Speisen in `Items/Food/` vergrößert angesehen; alle vier Räume, jede kurze Szene, der Kampf und der Heimflug in Godot unter Xvfb geprüft, tags und nachts. Nicht im Paket: König, Thron, Tafel, Herd, Kessel, Weinfass, dicke Tür, Ketten, Goldhaufen |
| Zeitkapsel innen (Z) | erledigt am 25.12.2026: Raum, Fenster, Kiste, Plätze, Zeitkarte und Lagerfenster in Godot unter Xvfb angesehen. Im Paket gibt es nichts Technisches außer `TilesetInteriorFloor` und einzelnen Kacheln – die ganze Einrichtung hat Claude gezeichnet. Fehlt weiter: ein richtiger Wolf statt des schwarzen Hunds |
| Hafenstadt der Antike (L2a) | erledigt am 25.12.2026: `TilesetDesert.png`, `TilesetWater.png`, `TilesetRelief.png` und die Fahrzeuge vergrößert angesehen, die Übergänge von Meer und Steg in allen 47 Fällen gerechnet; die ganze Stadt in Godot unter Xvfb geprüft, tags und nachts. Nicht im Paket: Tempel, Stadion, Zielscheibe, Schaf, Möwe, Zahnrad, Fass zum Wohnen |
| Stadion und Tempel der Eule (L2b) | erledigt am 25.12.2026: Das Paket hat nichts Griechisches für innen und nichts aus Bronze; Räume, Mauern, Glocken, Schilde und die Eule hat Claude gezeichnet. Beide Räume, das Wettwerfen, die Wächter und die Vorschau in Godot unter Xvfb als Bild geprüft, tags und nachts. Emotes `emote4`, `emote6` und `emote29` für Buhen, Jubel und Angeben |
| Überfahrt und Zyklop (L2c) | erledigt am 25.12.2026: `Boss/DemonCyclop` und `RedOctopus` vermessen; der Zyklop hat im Paket kein Bild von hinten, keines im Sitzen und nur ein Gesicht, das übrige hat Claude gezeichnet. Seil, Überfahrt, Insel, Kampf, Brille, Rückwurf und der winkende Zyklop in Godot unter Xvfb als Bild geprüft. Aus `FX/Elemental/Water/` und `Rock/` kommen Platscher und Aufprall wie in L2a |
| Werkbank und Laden (Z2) | erledigt am 25.12.2026: `LifePot`, `KeyQ`, `FacesetBox`, `ChoiceBox` und `GoldCoin` vermessen; der Händler ist wieder `Sultan2`. Kapsel vor und nach der Antike, beide Fenster, fallendes Tuch, Trank und Tastenliste in Godot unter Xvfb als Bild geprüft |
| Industriestadt (L4a) | erledigt am 26.12.2026: `SorcererBlack`, `Inspector`, `Child`, `Monk`, `ManGreen` und `RobotGreen` vermessen, die Porträts angesehen. Ganze Karte bei Tag, alle Orte bei Tag und Nacht, Kran, Blitz, Tor und Zeitungen in Godot unter Xvfb als Bild geprüft |
| Fabrik (L4b) | erledigt am 26.12.2026: `SamuraiBlue`, `RobotGrey`, `Woman` und `Noble` vermessen, die Porträts angesehen. Alle vier Räume ganz und im Ausschnitt des Spiels, mit Anzeigen, in Godot unter Xvfb als Bild geprüft |
| Uhrturm (L4c) | erledigt am 26.12.2026: beide Räume ganz und im Ausschnitt des Spiels, der Kampf in allen drei Runden, Mäusezug, Feierabend, Eiche und Beet, mit Anzeigen, in Godot unter Xvfb als Bild geprüft |
| Samuraizeit, vorgesehen | angesehen am 28.12.2026, nichts eingebaut: `Samurai`, `SamuraiRed`, `GiantRedSamurai`, `Rain`, `RainOnFloor`, siehe oben. In `TilesetHouse.png`, Zellen als (Spalte, Zeile): Haus mit rotem Ziegeldach (12,0) 4 × 3, rotes Tor (0,5) 3 × 2, Schild „DOJO“ (4,4) und liegendes Schwert (6,4) je 2 × 1, Papiertür (0,3), Steinfiguren in Beige ab (1,15) und in Grau ab (1,19) – großer Einäugiger, zwei sitzende Figuren, Frosch, Ninja mit Schwert –, sieben Banner ab (22,20) je 1 × 2; in `TilesetNature.png` ein Bambus (11,8) 1 × 3 und zwei Stücke (12,9), (12,10). Alles klein, gut für Kleinkram und für den Anfang in der Testkammer. Nicht im Paket: Pagode, Tempelhallen, Klostertor, Zedern, Steinlaternen, Soldaten mit Speer, Bogen oder Flinte. Was gebraucht wird, steht in der Asset-Liste, Nr. 397 bis 456 |
| Töne | nur die Namen bekannt; anhören kann nur der Nutzer |
