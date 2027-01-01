# assets

Hier liegen Grafik und Ton.

## Ninja Adventure Asset Pack

Kopiere den **Inhalt** des Ordners `Ninja Adventure - Asset Pack` nach
`assets/ninja_adventure/`, sodass diese Struktur entsteht:

```
assets/ninja_adventure/Actor/...
assets/ninja_adventure/Audio/...
assets/ninja_adventure/Backgrounds/...
assets/ninja_adventure/FX/...
assets/ninja_adventure/Items/...
assets/ninja_adventure/Ui/...
assets/ninja_adventure/LICENSE.txt
```

Die Unterordner bitte nicht umbenennen – der Grafik-Katalog in
`docs/asset_katalog.md` verweist auf genau diese Pfade.

Beim nächsten Start liest Godot alle Bilder ein und legt neben jede Datei
eine `.import`-Datei. Diese `.import`-Dateien gehören mit ins Repo.

Quelle: https://pixel-boy.itch.io/ninja-adventure-asset-pack – Lizenz CC0.

## Feine Bilder – `assets/ninja_adventure_fine/`

Figuren, Geschosse und seit A4c auch Dinge, Effekte, Splitter und Beute aus dem Paket mit doppelt
so vielen Bildpunkten, unter denselben Unterordnern wie im Paket. In `props/` liegen Dinge, die im
Paket nur eine Zelle in einem großen Blatt sind: Truhen, Schild, Fass, Töpfe, Lagerfeuer, Blumen,
Bienenstock, Dornen. Gemacht mit `tools/refine_sprites.py`, nicht von Hand – wer einen neuen Skin,
Effekt oder Gegenstand anlegt, ruft das Skript auf. In `village/` liegen seit L3a Häuser, Buden,
Zäune und Kleinkram fürs Dorf, zusammengesetzt aus Kacheln des Pakets von `tools/make_village.py`;
in `interior/` seit L3b Möbel von `tools/make_interior.py`; in `town/` seit L2a Häuser, Stände, Schiffe,
Palmen und Felsen der Hafenstadt von `tools/make_town.py`; in `Backgrounds/Tilesets/` die Blätter für Wege, Pflaster,
Wände, Meer, Stege und Felswände, Kacheln zu 32 Bildpunkten. Die Bilder im Paket bleiben unverändert; die
Oberfläche – Symbole, Tasten, Herzen, Sprechblasen – nimmt weiter die aus dem Paket.

## Neue Bilder aus der Bild-KI – `assets/art_new/` und `assets/assets_new/`

Hierhin kommen Bilder aus der Bild-KI, so wie sie sind, benannt wie auf der Prompt-Seite; welcher der beiden Ordner
oder Unterordner, ist gleich. Gemalt werden nur Gebäude und Umgebung, alle Figuren bleiben im Stil des Pakets. Godot übergeht beide
Ordner. `tools/fit_images.py` macht daraus die Bilder in `cozy/`, `test_art/` und `nature/`; wie, steht in
`ai_art/LIESMICH.md`.

## Cozy-Stil – `assets/cozy/`

Neue Dinge im Stil der drei Häuser des Nutzers, seit dem 28.12.2026. 2 Bildpunkte sind 1 Pixel der Welt, der Rand ist
fast schwarz, gemalt ist nur der Tag, gesehen wird alles von oben. `village/` Häuser und Dinge des Dorfs: `inn` Wirtshaus, `small_hut` kleine Hütte,
`cottage` Haus mit Giebel, die anderen heißen wie ihre Szene. `interior/` Möbel, `harbor/` die Hafenstadt, `capsule/` die Zeitkapsel
innen, `city/` die Industriestadt, `props/` Dinge aus allen Leveln: Truhen, Zeitanker, Schalter, Türen. Ein Bild mit `_glow` zeigt nur die Scheiben und Laternen,
die nachts leuchten, eins mit `_embers` die Glut in Ofen und Esse. Zweite Zustände und Zaunstücke rechnet
`tools/make_cozy_things.py` aus den gemalten, ebenso Schiffe im Wasser, Schrift auf Schildern und Tore, die aufgehen. `ground/` Böden, umgefärbt aus dem Paket von `tools/make_cozy_ground.py`.

## Natur – `assets/nature/`

Eigene Bilder des Projekts: `trees/`, `medium/`, `small/`. Alle haben denselben Maßstab: 10 Bildpunkte
sind 1 Pixel der Welt, jeder gemalte Pixel ist 5 × 5 Bildpunkte groß. Ins Level kommen sie als fertige
Szenen aus `world/nature/`, nicht als Bild; `tools/make_nature_scenes.py` macht aus einem neuen
Bild eine Szene. `cave/cave_mouth.png` und `small/ant_hill.png` haben 2 Bildpunkte je Pixel der Welt.

## Eigene Testgrafik – `assets/test_art/`

Bilder, die nicht aus dem Paket stammen und vorerst für spätere Pixelgrafik stehen.

- `objects/time_capsule.jpg` – das Original der Zeitkapsel, 2048 × 2048; bis M18 hieß es `zeitkapsel.jpg`. Das Schachbrett im Hintergrund ist Teil des Bildes, nicht durchsichtig; im Spiel wird es nicht benutzt.
- `objects/time_capsule.png` – die Zeitkapsel im Spiel (seit M18) und von M20 bis zum 27.12.2026 auf dem Startbildschirm, 66 × 64 Pixel mit durchsichtigem Rand: aus dem Original gewonnen, verkleinert und gespiegelt, damit die Tür links liegt. Ein neues Bild in derselben Größe ersetzt sie ohne weitere Änderung; die Lage steht in `data/skins/time_capsule.tres`.
- `objects/time_capsule_fine.png` – die Zeitkapsel in den Leveln seit A4c: aus demselben Original, in seiner vollen Auflösung von 179 × 173 Pixeln, ohne Schachbrett und Funken, gespiegelt, jeder Pixel 3 × 3 Bildpunkte – 537 × 519. 8 Bildpunkte sind 1 Pixel der Welt, die Kapsel ist so groß wie vorher.
- `animals/bear.png`, `bear_shadow.png`, `bear_faceset.png` – Zwischenbild des Bären (A4c): der Bär aus dem Paket, braun umgefärbt, vierfach so fein, die Blickrichtungen in der üblichen Reihenfolge; 3 Bildpunkte sind 1 Pixel der Welt.
- `cave/cave_sign_1.png` bis `cave_sign_3.png` – die drei Malereien an der Höhlenwand, seit dem 28.12.2026 vom Nutzer: Eiche mit Pilzen, Mensch klopft an die Eiche, Mensch und Bär stehen sich gegenüber. 76 × 48, 2 Bildpunkte sind 1 Pixel der Welt.
- `items/fur_cloak.png`, `items/wolf_tooth.png` – Symbole für Fellumhang und Wolfszahn, dazu `…_fine.png` für den Boden (A4c).
- `castle/castle_wall.png`, `castle_tower.png`, `castle_gate.png`, `banner.png` – Burgmauer, Turm, Tor zu und offen, Banner (L3a), gezeichnet von Claude, Zwischenbilder. 2 Bildpunkte sind 1 Pixel der Welt, wie bei allem fürs Dorf.
- `objects/village_well.png`, `footbridge.png`, `wheat.png`, `hiding_eyes.png` – Brunnen, Steg, Getreide mit Stoppeln, zwei Augen im Versteck (L3a), gezeichnet von Claude.
- `items/wheat.png`, `wheat_fine.png` – Getreide als Symbol und am Boden (L3a).
- `animals/dragon_wings.png` – drei Bilder Flügelschlag für den Babydrachen (L3a); das Paket hat ihn nur ohne Flügel.
- `castle/guardhouse.png`, `stage_floor.png`, `stage_back.png`, `pennants.png`, `fountain.png`, `wall_top_side.png`, `wall_top_front.png`, `gate_post.png`, `window.png`, `plan_flat.png`, `juggling_balls.png` – Wachhaus, Bühne, Springbrunnen, Mauer von oben und Kleinkram der Burg (L3b), gezeichnet von Claude.
- `castle/jester_hat_*.png`, `boy_hat_*.png`, `laundry_kids.png` – Dorfnarr und Kind aus dem Paket mit gezeichneter Narrenmütze, Leine mit Kinderkleidern (L3b).
- `items/jester_hat.png`, `child_clothes.png`, `castle_plan.png`, je mit `…_fine.png` – Symbole der Burg (L3b).
- `characters/king.png`, `cook_idle.png`, `cook_walk.png`, dazu die Porträts `king_face.png`, `cook_face.png`, `mother_dragon_face.png` – König und Koch (L3c); den König hat Claude gezeichnet, der Koch ist `FighterWhite` aus dem Paket mit Kochmütze.
- `dragon/` – die Drachenmutter in Teilen (L3c), aus `Actor/Boss/DragonGreen` des Pakets, mit neuen Augen, offenem Maul und Eisenbändern.
- `castle/` mit L3c: Herd, Kessel, Pfannen, Regal, Mehlsack, Küchentisch; Thron, Podest, Läufer, Tafel, Schlüsselständer, Säulen, Statue, Fackel; Weinfass, Treppen, dicke Tür mit Schloss; Kettenpfeiler, Kettenglied und Goldhaufen, gezeichnet von Claude.
- `items/vault_key.png`, `dragon_scale.png`, `servant_clothes.png`, je mit `…_fine.png` – Symbole (L3c).
- `capsule/` – die Zeitkapsel innen (Z), gezeichnet von Claude nach dem Bild der Kapsel: der Raum als ein Bild, das Fenster mit zwölf Bildern des Zeitstrudels, der Zeitraum draußen, Lagerkiste, Kissen und Korb der Begleiter, Podest und Pult, Sessel, Tank, Regal, Schaltwand, Lampe, Bodenluke, Werkbank unter dem Tuch, Luke des Händlers. Mit Z2 dazu: die Werkbank ohne Tuch, das fallende Tuch, der Zettel und die offene Luke in zwei Bildern, hinter und vor dem Händler.
- `ui/` – die Zeitkarte (Z): Zeichen der fünf Epochen, Rahmen der Stationen, Haken und der Zeitstrom, in Pixeln der Oberfläche.
- `harbor/` – die Hafenstadt der Antike (L2a), 2 Bildpunkte sind 1 Pixel der Welt. Gezeichnet von Claude: Tempel, Treppe, Stadion, Fass, Eule, Feuerschale, Zielscheibe mit Schiene, Korb, Spritzer und Aufblitzen. Aus Teilen des Pakets umgebaut: Werkstatt, Kran mit Boot, Gatter, Nest, Gras auf Sand und grüne Felskante; Felsbrocken und Aufprall sind aus dem Paket, nur feiner. Seit dem 30.12.2026 zeigt das Spiel davon nur noch Boden, Felskante, Felsbrocken, Schiene, Seil und Effekte; alles andere kommt aus `cozy/harbor/`.
- `animals/sheep.png`, `sheep_gold.png`, `gull.png` – Schaf, goldenes Schaf und Möwe (L2a), gezeichnet von Claude, Blick nach rechts.
- `characters/bronze_guard_idle.png`, `bronze_guard_walk.png` – Bronzewächter (L2a), der Gladiator des Pakets in Bronze.
- `items/gear.png`, `wool.png`, `lantern.png`, je mit `…_fine.png` – Zahnrad, Wolle und Laterne (L2a).
- `temple/` – der Tempel der Eule innen (L2b), gezeichnet von Claude, 2 Bildpunkte sind 1 Pixel der Welt: die drei Räume als ein Bild, Mauern und Brüstungen, Säule, Kerze, Gitter, Glocke mit Klangwellen, Bronzeschild aus acht Richtungen, Schild des Wächters, die steinerne Eule mit und ohne Auge.
- `arena/` – das Stadion innen (L2b): Raum, Wurflinie, Schiene, goldene Scheibe und Wurfstern des Herkules, gezeichnet von Claude; die Zuschauer sind Figuren des Pakets, verfeinert.
- `items/bronze.png`, `bronze_ring.png`, `owl_crystal.png`, je mit `…_fine.png` – Bronze, Reif und Auge der Eule (L2b).
- `cyclops/` – der Zyklop aus der Nähe (L2c), 2 Bildpunkte sind 1 Pixel der Welt: Körper, Gesichter, Pupille und Glanz einzeln, dazu ein Blatt, in dem er winkt. Der Körper stammt aus `DemonCyclop` im Paket, ohne Gesicht und verfeinert; Rückseite, Sitzen, Gesichter, Höhle, roter Kreis, Staubwelle und Sterne sind von Claude.
- `sea/` – die Überfahrt (L2c), gezeichnet von Claude: Ruderboot von oben, Ruder, Schaum, Tinte mit Klecks, Blasen, Ring im Wasser. Das offene Meer ist aus `TilesetWater.png` zusammengesetzt.
- `harbor/crane_bare.png`, `boat_hanging.png`, `crate_hanging.png`, `rope.png`, `kunai_basket.png` – Kran, Boot und Kiste am Seil, Korb mit Kunai (L2c). `boat_crane.png` aus L2a wird nicht mehr benutzt.
- `animals/sheep_shorn.png`, `portrait_sheep_gold.png`, `cyclops/portrait_glass.png`, `ui/boss_rounds.png` – geschorenes Schaf, zwei Sprecherbilder und die Anzeige der Runden (L2c).
- `items/cyclops_glasses.png`, `pebble.png`, `shears.png`, `golden_fleece.png`, je mit `…_fine.png` – Brille, Kiesel-Anhänger, Schere und Goldenes Vlies (L2c).
- `items/amber.png`, `throwing_glove.png`, je mit `…_fine.png` – Bernstein und Wurfhandschuh (Z2).
- `ui/upgrade_star.png`, `upgrade_arrow.png`, `effects/heal.png` – Sterne und Pfeil im Fenster der Werkbank, aufsteigende Herzen beim Heiltrank (Z2), gezeichnet von Claude.
- `industry/` – die Industriestadt (L4a), gezeichnet von Claude, 2 Bildpunkte sind 1 Pixel der Welt: Böden, Fabrik mit Uhrturm und Tor, Reihenhäuser, Bäckerei, Bahnhof, Zug, Straßenbahn, Denkmal, Zäune, Schrott, Magnetkran in Teilen, drei Maschinen, Ladesäule, Kehrer, Zeitungen, Dunst und Sprecherbilder. Zu jedem Bild mit hellen Fenstern gehört eins mit `_glow` für die Nacht. Seit dem 31.12.2026 kommen Häuser, Fabrik, Zäune und der Kleinkram der Straße aus `cozy/city/`; von hier zeigt das Spiel noch Böden, Zug, Denkmal, Schrott, Kran, Maschinen, Zeitungen und alles, was sich bewegt.
- `characters/fritzi_idle.png`, `fritzi_walk.png`, `porter_idle.png`, `porter_walk.png` – Fritzi und die Pförtner (L4a), aus dem Paket umgefärbt.
- `effects/stun_burst.png`, `stun_sparks.png`, `scrap_crash.png` – Ring aus Blitzen, Funken, aufschlagender Schrott (L4a).
- `items/copper_coil.png`, `newspaper.png`, `roller_skates.png`, je mit `…_fine.png` – Kupferspule, Zeitung und Rollschuhe (L4a).
- `factory/` – die Fabrik (L4b), gezeichnet von Claude, 2 Bildpunkte sind 1 Pixel der Welt: vier Räume als je ein Bild, Förderbänder mit Klappen, Pakete, Dampf, Presse und Stempel in Teilen, Zeitschloss, Stechuhr, Türen, Kessel, Möbel und Sprecherbilder.
- `characters/mother_work.png`, `director_idle.png`, `director_walk.png`, `watch_robot_….png`, `loudspeaker_idle.png` – Fritzis Mama, der Direktor, die Wachroboter und der Lautsprecher (L4b); bis auf den Lautsprecher aus dem Paket umgefärbt und ergänzt.
- `items/punch_card.png`, `sandwich.png`, `tower_key.png`, je mit `…_fine.png` – Stechkarte, Pausenbrot, Turmschlüssel (L4b).
- `tower/` – der Uhrturm (L4c), gezeichnet von Claude, 2 Bildpunkte sind 1 Pixel der Welt: zwei Räume als je ein Bild, Zahnräder als Bildfolge, Pendel, Zifferblatt mit Zeigern, Taktgeber, Kuckuck, Aufzug, Türen, Beet, Schaukel, Rufe und Sprecherbilder.
- `characters/mouse_….png`, `mother_idle.png`, `mother_walk.png` – die Mäusefamilie und Fritzis Mama zu Fuß (L4c); Mäuse-Eltern und Mama aus dem Paket umgefärbt und ergänzt.
- `effects/gong_ring.png`, `dial_strike.png` – Glockenschlag und Einschlag auf dem Zifferblatt (L4c).
- `items/pocket_watch.png`, `acorn.png`, je mit `…_fine.png` – Taschenuhr und Eichel; `ui/boss_clock_rounds.png` – kleine Uhr je Runde (L4c).
