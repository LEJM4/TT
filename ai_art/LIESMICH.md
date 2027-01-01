# Bilder aus der Bild-KI

Alle Prompts zum Kopieren: https://claude.ai/artifact/Ascd7nszEpcS43KS96ofkz – 181 Karten, sortiert nach Orten. Oben steht, was als Nächstes dran ist. 67 Karten sind schon im Spiel. Antike und Zeitkapsel sind fertig, in der Industriezeit fehlen acht Karten, im Dorf die Mühle.

**Nur Gebäude und Umgebung.** Menschen, Tiere, Gegner und Bosse bleiben, wie sie sind; fehlt eine Figur, macht Claude sie aus dem Paket.

Hier liegen das Stil-Bild in `anhang/` und die Aufträge in `jobs.json`. Die fertigen Bilder kommen nach `assets/art_new/` oder `assets/assets_new/`, gern in Unterordner je Ort. Alle drei Ordner übergeht Godot (`.gdignore`).

Falls bei dir noch `ai_art/style.png`, `ai_art/templates/` oder `ai_art/anhang/stil.png` liegen: Alles drei ist überholt und kann gelöscht werden. Das Stil-Bild heißt jetzt `stil_2.png`.

## So geht es

1. In der Bild-KI einen neuen Chat öffnen, für jedes Bild einen eigenen.
2. `ai_art/anhang/stil_2.png` anhängen, immer dasselbe. Nicht mehr das ältere `stil.png`, dort sind die Häuser auf Augenhöhe gemalt. Nennt die Karte ein zweites Bild, auch das: aus `anhang/` oder eins, das du schon gemacht hast. Nie das alte Bild aus dem Spiel, sonst malt die KI es fast unverändert ab.
3. Prompt einfügen. Passt das Ergebnis nicht, einen der fünf Sätze von der Seite dazuschreiben.
4. Unter dem Namen auf der Karte speichern, zum Beispiel `smithy.png`. JPEG geht auch.
5. Im Chat schicken oder in einen der beiden Ordner legen und Claude Code sagen: „Setz die neuen Bilder ein.“

## Der Cozy-Stil

Maß sind deine drei Häuser: Wirtshaus, kleine Hütte, Haus mit Giebel. Claude hat sie am 28.12.2026 aus deinen Bildern umgebaut, damit man sie von oben sieht wie alles andere.

- **Eine Kamera für alles:** Das Spiel schaut von oben, etwa 40 Grad steil, und gerade von vorn.
  - Häuser: Die Front steht gerade zu uns, eine Seitenwand sieht man nicht. Das Dach ist groß, bei einem Geschoss etwas mehr als die halbe Höhe, bei zweien knapp die Hälfte. Unter das Dach schaut man nie.
  - Oberseiten sieht man immer: den offenen Schornstein, Vordach, Fensterbank, Stufe, den Inhalt von Fass und Kessel.
- **Materialien, die man erkennt:** Holz an der Maserung, Stein an einzelnen Blöcken mit heller Oberkante. 4 bis 6 Töne je Material.
- **Rand** fast schwarz, `#08070e`, ein Bildpunkt breit.
- **Licht** von links oben, rechte Seiten im kühlen, braunvioletten Schatten.
- **Eine Pixelgröße für alles:** 2 Bildpunkte sind 1 Pixel der Welt, in `assets/nature/` 10. Eine Tür ist etwa 36 Bildpunkte hoch.
- **Ein großes Ding je Bild,** Kleines zu viert, eins je Viertel.
- **Nur der Tag.** Scheiben und Lampenglas sind hellblau, Feuer, Rauch und Dampf fehlen. Das alles macht das Spiel.

## Für Claude Code

**Rechnen**

- `python3 tools/fit_images.py --probe NAME` rechnet nur nach `ai_art/probe/`. Das Ergebnis neben den drei Häusern in `assets/cozy/village/` ansehen: Ist ein Ding abgeschnitten, leer, im falschen Viertel, in einem anderen Stil oder ein Haus auf Augenhöhe oder über Eck gemalt, taugt das Bild nicht. Dann sag es Jan, statt daran zu flicken.
- Passt es, ohne `--probe`. Vorhandene Dateien behalten Name, Größe und Platz. Ist das neue Ding schmaler oder höher als das alte, die Fußfläche in der Szene anpassen.
- Folgebilder, etwa ein Gebäude mit offener Tür, brauchen das erste mit im Ordner, wenn der Auftrag `like` nennt: Beide werden im selben Maßstab gerechnet.
- Kommt eine Figur, erst Jan fragen: Seit dem 30.12.2026 bleiben alle Figuren im Stil des Pakets, ihre Aufträge stehen nicht mehr in `jobs.json`.
- Bilder ohne Karte sind willkommen. Passt eins in Stil und Blick, bekommt es einen eigenen Auftrag in `jobs.json` und einen Platz, an dem es Abwechslung bringt.
- Heißt eine Datei anders als ihr Auftrag, meldet das Werkzeug sie. In `jobs.json` den Namen unter `also_named` eintragen, nicht die Datei umbenennen.

**Einbauen,** wenn das Werkzeug „neu, muss noch eingebaut werden“ meldet. Mehr dazu in der Asset-Liste, Spalte „So kommt es ins Spiel“.

- **Häuser:** eine Zeile in `HOUSES` in `tools/make_cozy_house.py`, dann das Skript mit dem Namen der Szene aufrufen. Es schreibt Fußfläche, Durchsicht, leuchtende Scheiben, Lichter und Rauch. Vorbild ist `world/village/tavern.tscn`. Die Szene behält ihren Namen und ihre Knotennamen, dann bleibt sie im Level stehen.
- **Alles andere,** Fässer, Zäune, Möbel, Truhen, Hebel: eine Zeile in `tools/make_cozy_things.py`, dann das Skript aufrufen. Unter `SCENES` tauscht es Bild, Lage und Fuß einer vorhandenen Szene, unter `SKINS` schreibt es Dinge mit zwei Zuständen, unter `DERIVED` rechnet es Bilder, die niemand eigens malen muss: der umgelegte Hebel, das offene Fass, Zaunstücke. Das alte Bild bleibt liegen. Zäune und Mauern müssen links und rechts nahtlos weitergehen.
- **Reihenfolge:** `fit_images`, dann `make_cozy_things`, dann `make_cozy_house`.
- **Danach gehen lassen:** Neue Häuser sind meist größer. Zwischen festen Dingen gar keine oder 26 Pixel Lücke. Die Prüfläufe des Levels zeigen, ob ein Weg zu ist, zum Beispiel `play_village.gd` und `play_castle.gd`.
- **Nachtlicht:** Aus hellblauen Scheiben und Gläsern macht das Werkzeug `NAME_glow.png`, das Blatt für `components/window_glow`. Dazu je Laterne ein `NightLight`. Nachts ansehen, Taste N.
- **Schilder** sind auf den Bildern leer. Die Schrift setzt `write()` aus `tools/cozy_paint.py`, Vorbilder in `tools/cozy_city.py`.
- **Türen, durch die man geht:** Das offene Tor rechnet `swung()` in `cozy_city.py` aus dem geschlossenen. Der Ort des Hauses liegt dann 6 Pixel hinter der Front, `ground` in `HOUSES`, sonst verdeckt es, wer in der Tür steht.
- **Natur:** eine Zeile in `THINGS` in `tools/make_nature_scenes.py`, dann das Skript aufrufen.
- **Gegenstände:** `icon` und das Bild am Boden in `data/items/NAME.tres` auf die neuen Dateien stellen.
- **Was schwimmt,** malt Jan mit ganzem Rumpf; die Wasserlinie rechnet `afloat()` in `make_cozy_things.py`.
- **Abgeleitete Bilder** nachziehen: etwa die vier anderen Farben des Reihenhauses, das offene Stadiontor, das Schiff nach links. Antike, Zeitkapsel und Stadt rechnen die Werkzeuge schon von allein. Hat ein Ding zwei Zustände, müssen beide zusammenpassen, wie bei `castle/laundry_kids_empty.png`.
- **Samuraizeit** nach `assets/test_art/samurai/`, **Zukunft** nach `assets/test_art/future/`: Die Level sind noch nicht gebaut, die Bilder warten dort. Abläufe im Plan-Dokument.
- **Ganze Bilder,** `prologue_…`, `travel_…`, `mountain_…` und `ending`: Prolog, Reise und Abspann zeigen heute noch keine Bilder. Das ist ein eigener kleiner Schritt, vorher mit Jan abstimmen.
- **Nicht aus der Bild-KI:** alle Figuren und Gesichter, Böden und die Oberfläche. Boden färbt `tools/make_cozy_ground.py`.

**Danach** `in_kopie.sh import` und `laden`, ein Bild aus dem Spiel bei Tag und bei Nacht, dann Grafik-Katalog und Asset-Liste nachtragen.

**`jobs.json`** sagt je Auftrag, welches Feld des Bilds in welche Datei kommt; ein neuer Auftrag ist ein neuer Eintrag. `box` ist der Platz des Dings, zugleich seine Größe in Bildpunkten. Mit `canvas` wird ein vorhandenes Bild ersetzt, ohne `canvas` ist das neue Bild so groß wie das Ding. Ein Feld ohne `file` wird übergangen.

| Schalter | Wirkung |
| --- | --- |
| `cozy` | die Farben des Bilds bleiben, Rand `#08070e`; ohne ihn gilt noch der Mittelweg vom 27.12.2026 mit den Farben des Pakets |
| `like` | Folgebild: Maßstab des genannten Auftrags |
| `same` | alle Dinge des Bilds im selben Maßstab |
| `panes` | hellblaue Scheiben und Gläser kommen auf ein Nachtblatt. `true` sucht im ganzen Bild; sind auch Türen, Läden oder Stoffe blau, stehen hier die Felder mit den Scheiben: links, oben, rechts, unten als Anteile am fertigen Bild |
| `darkest_pane` | Scheiben bis zu dieser Helligkeit leuchten mit, für dunkel gemaltes Glas |
| `raster` | Rasterweite des Bilds in Bildpunkten, wenn das Werkzeug sie nicht selbst trifft |
| `peel` | nimmt grob gemalten Rand weg, bevor der eigene kommt |
| `embers` | Felder mit dem Loch von Ofen oder Esse: Daraus wird die Glut, `NAME_embers.png`. Sie brennt auch am Tag |
| `wide` | feste Breite in Bildpunkten, im Spiel erprobt; ein neu gemaltes Bild wird wieder so groß |
| `no_pink` | füllt kleine rosa Reste, etwa zwischen Speichen und Blättern |
| `frame`, `copies`, `mirrors` | Feld in einem Bogen mit Bewegungen, dazu Kopien und gespiegelte Kopien |
| `single` | nur das größte Stück, ohne Funken und Krümel |
| `fill`, `edges` | das Feld ganz füllen; am Rand keine Linie, damit es nahtlos weitergeht |
| `outline` `none`, `ropes` | ohne Rand; dünne Seile behalten ihre Farbe |
| `full`, `scene` | Bild ohne freien Hintergrund, etwa das Titelbild; mit `scene` mehr Töne |
| `glow` | nimmt rosa Schimmer vom Hintergrund weiter innen weg |
| `icon` | dazu ein kleines Symbol, 16 × 16 |
