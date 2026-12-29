# Bilder aus der Bild-KI

Die fertigen Prompts stehen zum Kopieren auf dieser Seite: https://claude.ai/artifact/Ascd7nszEpcS43KS96ofkz

Hier liegen das Stil-Bild, die Vorlagen und die Aufträge. Die Bilder selbst kommen nach `assets/art_new/`. Beide Ordner übergeht Godot (`.gdignore`).

## So geht es

1. Prompt von der Seite kopieren.
2. In der Bild-KI das Stil-Bild `style.png` anhängen. Nennt die Karte eine Vorlage, auch die aus `templates/`.
3. Das Ergebnis nach `assets/art_new/` legen, unter dem Namen auf der Karte, zum Beispiel `wolf_walk.png`. JPEG geht auch.
4. Claude Code sagen: „Setz die neuen Bilder aus assets/art_new ein.“

## Der Mittelweg

Deine Formen und Details bleiben, Pixelgröße, Rand und Farben kommen vom Spiel:

- **Eine Pixelgröße für alles:** 2 Bildpunkte sind 1 Pixel der Welt. Die Bilder in `assets/nature/` haben 10 Bildpunkte je Pixel der Welt, dort ist jeder gemalte Pixel 5 × 5 groß. Im Spiel sieht beides gleich fein aus.
- **Wenige Töne:** 3 bis 5 je Material, in harten Stufen, ohne Pünktchen und Verläufe.
- **Dunkler Rand** `#141b1b` um jedes Ding.
- **Farben des Pakets:** Laub von Blaugrün bis Gelbgrün, Holz in warmem Braun, Stein in Graugrün.
- **Licht von links oben,** kein Schatten am Boden.

## Für Claude Code

- `python3 tools/fit_images.py --probe NAME` rechnet nur nach `ai_art/probe/`. Das Ergebnis neben dem Bogen ansehen: Ist ein Ding abgeschnitten, leer oder dem falschen Feld zugeordnet, taugt der Bogen nicht. Dann sag es Jan, statt am Bild zu flicken.
- Passt es, ohne `--probe`. Vorhandene Dateien behalten Name, Größe und Platz. Ist das neue Ding schmaler oder höher als das alte, die Fußfläche in der Szene anpassen.
- Meldet das Werkzeug „neu, muss noch eingebaut werden“, steht der Einbau in der Asset-Liste, Spalte „So kommt es ins Spiel“, und hier:
  - Natur: eine Zeile in `THINGS` in `tools/make_nature_scenes.py`, dann das Skript aufrufen.
  - Gegenstände: `icon` und das Bild am Boden in `data/items/NAME.tres` auf die neuen Dateien stellen.
  - Tiere: Skin wie `data/skins/bear.tres`. Spalten unten, oben, links, rechts.
  - Flächen aus `ground_textures` und `forest_canopy` sind 128 × 128 oder 256 × 256 und setzen sich nahtlos fort. Übergänge fehlen darin.
- Heißt eine Datei anders als ihr Auftrag, meldet das Werkzeug sie. In `jobs.json` den Namen unter `also_named` eintragen, nicht die Datei umbenennen.
- Hat ein Ding zwei Zustände, müssen beide zusammenpassen. Fehlt einer im Bogen, aus dem neuen Bild ableiten, wie bei `castle/laundry_kids_empty.png`.
- Häuser mit Nachtlicht haben ein zweites Bild mit `_glow`. Sie stehen deshalb nicht in den Aufträgen.
- Danach `in_kopie.sh import` und `laden`, ein Bild aus dem Spiel, dann Grafik-Katalog und Asset-Liste nachtragen.
- `jobs.json` sagt je Auftrag, welches Feld des Bogens in welche Datei kommt. Ein neuer Auftrag ist ein neuer Eintrag dort. Schalter: `single` nur das größte Stück, ohne Dampf und Funken; `fill` füllt das Feld ganz, auch wenn die Bild-KI schmaler gemalt hat; `glow` nimmt rosa Schimmer weiter innen weg; `outline` `none` lässt den Rand weg.
- Liegt hier noch eine `NACHTRAG.md` vom 27.12.2026: erledigt, löschen.
