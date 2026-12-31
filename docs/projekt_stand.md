# TimeTraveller – Projektstand

Diese Datei führt Claude. Sie sagt, wo das Projekt steht, was es im Code gibt und welche Regeln gelten. Ein neuer Chat liest sie ganz, bevor er etwas tut.

| Was | Wo |
| --- | --- |
| Stand, Regeln, Überblick | diese Datei – im Repo `docs/projekt_stand.md`, gleich im Projektwissen |
| Einzelheiten und Geschichte | Archiv im Repo unter `docs/archiv/`, vier Dateien – siehe ganz unten |
| Plan, Fahrplan, Konzept, Grafik-Plan | Plan-Dokument: https://claude.ai/artifact/VsJhWxFHsnRPmCMFcH483R |
| Pfade, Maße, Aufteilung aller Grafiken | `docs/asset_katalog.md`, gleich im Projektwissen |
| Was an Bildern und Tönen fehlt | Asset-Liste, eine Tabelle: https://claude.ai/artifact/JoLH2veyFRVAKy2oKQw5US – 458 Einträge; Status, Quelle und Lizenz trägt der Nutzer ein |
| Prompts für eine Bild-KI | https://claude.ai/artifact/Ascd7nszEpcS43KS96ofkz – im Cozy-Stil, 181 Karten für Gebäude und Umgebung, 48 davon im Spiel |
| Code | https://github.com/LEJM4/TT – öffentlich, Zweig `main`, Claude liest nur |

Der Plan ist eine Richtlinie: Der Nutzer darf jederzeit vorziehen, einschieben, ändern. „Der Nutzer“ ist Jan; „Claude“ ist jeder Chat.

**Diese Datei bleibt kurz: höchstens 60.000 Zeichen.** Ein fertiger Schritt bekommt hier eine Zeile und, was sich an Regeln und Code ändert; alles andere steht als ein Abschnitt am Ende von `docs/archiv/schritte.md`.

## Stand

| | |
| --- | --- |
| Stand vom | 30.12.2026 |
| Fertig | Phasen 0 bis 4 mit Gate G1 und G2; aus Phase 5 M21, A4a, A4b, L1a, L1b, L1c und N |
| Beim Nutzer im Test | Neu: R1 bis R13, seine Bilder in Dorf und Burg und die ganze Antike. Dazu alles aus `pruefen_komplett.zip` vom 27.12.2026: G3, L3a bis L3c, Z, L2a bis L2c, Z2, L4a bis L4c, Admin-Modus, Wettwerfen. **Eine Prüfliste für alles** im Plan-Dokument, Tab „Prüfen“, und im Archiv, `schritte.md`, ganz unten. Was er nicht nennt, gilt als gut. Q1 bis Q8 sind bestanden: „passt alles“; ob das auch A1 bis P1 meint, ist gefragt |
| Als Nächstes | **Grafik im Cozy-Stil,** Ort für Ort: Die Antike ist fertig, im Dorf fehlt nur die Mühle, Karte `mill`; mit ihr macht Claude das Mühlrad neu. Danach die Zeitkapsel mit sechs Karten, dann die Industriezeit. Was er schickt, baut Claude ein. Noch alt in der Antike und Sache von Claude: Böden, Stege, Felskanten, die Räume innen. Auf „weiter“ ohne Bilder beginnt J1 der Samuraizeit, zuerst die Parade in der Testkammer. Rückmeldungen zur Prüfliste gehen vor |
| Danach | Level 5 – Zukunft, auf Wunsch des Nutzers vom 28.12.2026 erst später; dann Phase 7 mit dem Ton und der Mehrspieler |
| Repo | nachgesehen am 30.12.2026: `01b2b72`; es fehlt `cozy_stil.zip` vom 30.12.2026, darin steckt auch alles vom 28. und 29.12.2026 |

Die letzten Schritte, neueste zuerst; Einzelheiten je Schritt in `docs/archiv/schritte.md`:

| Datum | Schritt | Ergebnis |
| --- | --- | --- |
| 30.12.2026 | Antike im Cozy-Stil: 22 Bilder des Nutzers, vom Tempel bis zum Ruder. Alle Figuren bleiben, wie sie sind | im Test |
| 29.12.2026 | 26 Bilder des Nutzers: Dorf, Burg, Innenräume, vier Häuser der Hafenstadt, Truhen, Zeitanker und Schalter | im Test |

## So beginnt ein neuer Chat

1. Diese Datei ganz lesen, dann im Plan-Dokument den Tab, um den es geht.
2. Das Repo klonen und `git log` mit der Zeile „Repo“ oben vergleichen. Fehlt etwas, das hier als fertig steht, den Nutzer ums Hochladen bitten, statt es nachzubauen. Hat er eine Szene selbst geändert, gilt seine Fassung.
3. `project.godot` ist im Repo seit `f4e15d7` richtig. Was Prüfläufe davon brauchen, trägt `pruefen.sh` selbst ein.
4. Godot 4.7.2 für Linux holen, dann `docs/pruefung/pruefen.sh`, siehe „Prüfen mit Godot“.
5. Im Archiv nur nachschlagen, was der Schritt braucht: `grep -n` nach dem Modul, dann den Abschnitt lesen.

Vorlage für die erste Nachricht des Nutzers in einem neuen Chat:

> Neuer Chat für TimeTraveller. Lies zuerst die Stand-Datei und das Repo.
> [Hochgeladen: ja / nein] · [Ergebnis der Prüfliste oder der nächste Wunsch]

## Arbeitsweise

Die Projektanweisungen gelten immer. Dazu, was sich eingespielt hat:

- Antworten kurz und auf Deutsch, das Ergebnis zuerst. Auf „weiter“ geht es mit dem nächsten Schritt weiter, ohne Rückfrage.
- Ein neues Modul beginnt mit einem kurzen Vorschlag im Plan-Dokument. Sagt der Nutzer „weiter“ oder „mach weiter im Plan“, darf Claude gleich bauen und seine Entscheidungen offenlegen.
- Geliefert wird ein ZIP mit Projektpfaden, ohne `project.godot`, ohne `.uid`- und `.import`-Dateien. Einstellungen kommen als Klick-Anleitung. Ersetzt ein ZIP Szenen, muss Godot vorher geschlossen sein – das gehört in die Prüfliste.
- Die ausführliche Prüfliste steht im Plan-Dokument und im Abschnitt des Schritts, im Chat eine kurze.
- Nach einem bestandenen Test schließt Claude ab: Status hier, Abschnitt im Archiv, Plan-Dokument (Stand, nächste Schritte, Prüfliste, Verlauf), Projektwissen. Diese Datei und den Grafik-Katalog schreibt Claude selbst ins Projektwissen.
- Wünsche des Nutzers wörtlich festhalten, im Abschnitt des Schritts.
- **Plan-Dokument bearbeiten**, ohne es ganz zu lesen – es ist sehr lang: Projekt `e9c5fa65-09bf-4fa5-ba0b-f0edd7fca560`, Tabs „Plan & Status“ `373e412d-ae27`, „Grafik & Assets“ `e834d2a2-23be`, „Konzept“ `66a2310e-e284`, „Prüfen“ `3a0f0db3-bc69`, „Level 2 – Antike“ `35cac50c-40f1`, „Level 4 – Industriezeit“ `4465b23f-0b5e`, „Level 5 – Zukunft“ `a320deea-dd19` und „Samuraizeit“ `ee0e464f-5c2e`, die letzten fünf kurz genug zum Ganzlesen. Alle Blöcke beginnen mit `m8znyesz5bx`. Im ersten Tab: Stand `.63465`, nächste Schritte `.42802` mit dem offenen Test `.373307` und dem Cozy-Stil `.462448`, Phasen-Tabelle `.32265` und darunter der Bonus `.386398`, Asset-Liste `.414567`, Ende von „Außer der Reihe“ `.467801`, Entscheidungen – neue Zeilen unter `.458674`, der Cozy-Stil `.463717` –, Verlauf – neue Zeile über `.468889`. Die Stellen der älteren Schritte stehen im Archiv, `regeln.md`, „Stellen im Plan-Dokument“. Im Tab „Grafik & Assets“ die Tabelle `.3706`, neue Zeilen über `.26369`, ganz oben der Satz zur Asset-Liste `.17472`, Cozy-Stil `.22831`, neue Bilder `.23199`. Nach jeder Änderung hier nachziehen.
- **Asset-Liste lesen und nachtragen:** eine Tabelle, Projekt `9023733d-fbe5-4e4c-9d0c-e0eb484c8ae7`, Arbeitsmappe `d4e3d19f-3076`, Zugang über Claude Docs mit engine `workbook`, vorher die Anleitung `topic.sheets`. Blatt „Asset-Liste“, Kopf in Zeile 4, Einträge ab Zeile 5, Spalte A die Nummer, C Prio, D Status, E wer es macht, F die Karte, P Quelle und Lizenz. Ist ein Bild eingebaut: Status „im Spiel“, dazu eine Zeile im Grafik-Katalog. Neue Einträge in ihren Bereich einfügen, mit der nächsten freien Nummer – zuletzt vergeben ist 458 –; Nummern nie neu vergeben. Die Bilder dazu in `asset_bilder.pdf`, das nicht im Repo liegt.
- Nie sagen, etwas sei getestet: Claudes Prüfläufe ersetzen den Test des Nutzers nicht.
- `README.md` und `assets/README.md` mitpflegen, wenn sich Ordner ändern.

Umgebung des Nutzers: PC mit Windows, Projekt in `E:\GitHub\TT`, GitHub Desktop. Laptop mit Linux Mint 27 für Claude Code in VS Code: direkt im Ordner, abgeschottet in einem Docker-Container, siehe `CLAUDE.md`. Godot 4.7.2 stable ohne .NET, Commits als `LEJM4` mit privater Adresse. Er startet mit F5, das Spiel läuft meist im Editor eingebettet.

## Prüfen mit Godot

- Godot kommt von GitHub: `godotengine/godot`, Release `4.7.2-stable`, `Godot_v4.7.2-stable_linux.x86_64.zip`; die Prüfsumme gegen `SHA512-SUMS.txt` prüfen. Ist GitHub gesperrt, braucht Claude die Datei in einem verbundenen Ordner.
- **Fertige Prüfläufe:** `bash docs/pruefung/pruefen.sh` in einer Kopie des Repos, vorher `export GODOT=/pfad/zu/godot`. Allgemein: `import`, dann `laden` (alles laden, Warnungen als Fehler), `speichern` (verliert der Editor beim Speichern Werte? Am Ende muss `FEHLER GESAMT 0` stehen), `level` (jede Szene starten). Durchspielen mit echten Tasten: `play_….gd`, je Ort eins, dazu `play_industrial_age.gd` (Level 4 am Stück), `play_return.gd` (zurück in die Steinzeit, den Wolf mitnehmen) und `play_oak.gd` (die Eiche über vier Reisen). Im Einzelnen ein Skript je Ort oder Sache, etwa `castle.gd`, `admin.gd` (jeder Raum, jede Pflichtmission) und `contest.gd`; `pictures.gd` macht Bilder. Alle Aufrufe mit Szene und Angaben – etwa `ganz`, `kurz`, `sterben`, überall `admin` – stehen oben in `pruefen.sh`. Neue Skripte erben `check_base.gd`: warten, Tasten, gehen, zählen.
- Nur in einer Kopie des Repos arbeiten; im Ordner des Nutzers macht `docs/pruefung/in_kopie.sh` sie selbst, mit eigenen Spielständen. Eine `override.cfg` dort trägt Prüf-Autoload, Hauptszene, Pixel-Snap und Warnungen ein; sie wird nie geliefert, ebenso `.godot/`.
- Nach neuen Bildern immer zuerst `godot --headless --path . --import`, sonst fehlen sie im Lauf.
- Ohne Fenster: `godot --headless --fixed-fps 60 --path . res://levels/stone_age/stone_age.tscn`. Zeiten über die Summe der Schritte messen, nicht über die Uhr. Mausbewegungen prüft man nur ohne Fenster, zielen mit `aim()` und `strike()`.
- Mit Bild: `xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --audio-driver Dummy --rendering-driver opengl3 --fixed-fps 60 <Szene>`. Level kommen in 1440 × 810, Menüs und Prolog in 480 × 270. `frame_post_draw` gibt es nur mit Bildschirm. Viele Bilder gehen schnell, wenn `RenderingServer.render_loop_enabled` nur für das Foto an ist.
- Vor jedem Ablauf die Spielstände unter `~/.local/share/godot/app_userdata/TimeTraveller/saves` löschen.
- Ein Prüf-Spieler reagiert sofort, ein Mensch nicht. Alles, was gegen die Zeit geht, darum mit Bedenkzeit messen: erst eine Sekunde warten, dann gehen statt sprinten. In Wettkämpfen gehört einer dazu, der blind drückt: Er darf nicht gewinnen.
- Was vom Zufall abhängt – umherstreifende Tiere vor allem –, zwanzigmal hintereinander laufen lassen. Einen großen Kampf zehnmal, flink und langsam, und je Treffer mitschreiben, was es war.
- **Der Prüf-Spieler sieht nichts.** Er wirft auch auf Scheiben, die unter einer Anzeige oder außerhalb des Bildes liegen – so blieben eine falsch gelenkte Kamera (L2b) und ein Tresor unter der Missionsliste (L4b) unentdeckt, bis jemand die Bilder ansah. Nach der letzten Änderung am Ablauf immer noch einmal Bilder machen, und was man sehen muss, am Ausschnitt der Kamera prüfen, wie `temple.gd` es tut.
- Zu jeder Lieferung: alle Skripte, Szenen und Werte-Dateien mit Warnungen als Fehler laden; jede Level-Szene einige Sekunden laufen lassen; den neuen Ablauf mit echten Tasten; jedes neue Teil einmal löschen, vor dem Start und mitten im Spiel (abschaltbar); Bilder ansehen; das ZIP auf einer frischen Kopie wiederholen.

## Fahrplan

| Phase | Schritte | Status |
| --- | --- | --- |
| 0 bis 4 | M0 bis M20: Fundament, Spielfigur, Welt, Gegner & NPCs, Spielrahmen | fertig, Gate G1 am 17.11., Gate G2 am 28.11.2026 |
| 5 – Level 1, Steinzeit | M21 Spielverlauf; A4a Ebenen & Höhle; L1a Missionen, Rätsel, Bär; L1b Tag & Nacht, Wolf, Bienen, Ameisen; L1c Wildschwein, Affe, Sippe; N Wegfindung & Statisten; A4b Natur-Grafiken | fertig |
| | A4c Steinzeit eingerichtet; L1d Tipps des Bären | im Test |
| | Gate G3 – Level 1 am Stück, Werte abstimmen | im Test |
| 6 – Weitere Level | Level 3, Mittelalter, vorgezogen am 24.12.2026: L3a Das Dorf | im Test |
| | L3b Die Burg | im Test |
| | L3c Küche, König und Schatzkammer | im Test |
| | Z Zeitkapsel: Raum, Lagerkiste, Zeitkarte, Begleiter wählen | im Test |
| | Level 2, Antike: L2a Die Hafenstadt | im Test |
| | L2b Stadion und Tempel | im Test |
| | L2c Überfahrt und Zyklop | im Test |
| | Z2 Werkbank, Händler und Heiltrank für die Zeitkapsel | im Test |
| | Level 4, Industriezeit: L4a Die Stadt – Kupfer vom Schrottplatz, Stun, Fabriktor, Zeitungen | im Test |
| | L4b Die Fabrik – Förderbänder, Dampf, Pressen, Wachroboter, der Direktor | im Test |
| | L4c Uhrturm und Taktgeber, das Ende, die Eiche über drei Epochen | im Test |
| | Samuraizeit, nach dem Mittelalter: J1 Das Kloster bei Tag, J2 Die Nacht, J3 Flucht und Duell | Vorschlag liegt vor |
| | Level 5, Zukunft: L5a Die Stadt, L5b Das Museum, L5c Dächer, Argus und das Ende | Grundgerüst angenommen, später |
| 7 – Feinschliff | A3 Ton, Abstimmung über alle Level, Builds | offen |
| 8 – Mehrspieler | Online, jeder am eigenen PC | offen |

**Bonus**, ohne festen Platz im Fahrplan: der Fähigkeitsbaum – Vorschlag F steht im Plan-Dokument, auf Wunsch des Nutzers vom 24.12.2026 zurückgestellt –, Ameisen, die Blätter tragen, die Fledermäuse, weitere geheime Missionen, eine neue Animation beim Speichern am Zeitanker.

Grafik kommt mit jedem Level mit, der Ton (A3) auf Wunsch des Nutzers erst fast am Ende.

## Level 1 – Steinzeit

`levels/stone_age/stone_age.tscn`, ein Raum `Clearing` mit 960 × 960 Pixeln nach der Skizze des Nutzers und die Höhle `Cave` bei (0, 2048):

- **Ablauf:** Prolog, Landung mit beschädigter Zeitkapsel in der Mitte (480, 480). Drei Pflichtmissionen in `data/missions/stone_age.tres`: Wasser ins Kühlsystem; 5 Beeren und 1 Honig; Rätsel – Höhle betreten, einmal E vor der großen Eiche (176, 200), mit dem Bären zurück. Danach einsteigen.
- **Nebenmissionen:** „Feuerholz“ – fünf Äste für die Sammlerin, dafür der Fellumhang. „Der Fluch des Wolfes“ ist geheim und erst bei einer späteren Reise mit Waffen erfüllbar.
- **Bär:** kommt an der Eiche, folgt und gibt Tipps – Sprechblase oder ansehen und E. Texte in `data/hints/levels/stone_age.tres`, ein Vorschlag von Claude.
- **Figur:** nur der Dash, aus der Schriftrolle unter der Kapsel. Keine Waffen – ausweichen statt kämpfen. Nur Tiere sind Gegner, die Menschen der Sippe sind Freunde.
- **Natur:** `Clearing/Nature` mit 17 Gruppen nach Gegend und `Backdrop` hinter dem Rand; jedes Ding liegt einzeln im Level, der Nutzer kann alles verschieben. Rote Pilze stehen nur um die Eiche. Zwischen festen Dingen gar keine oder mindestens 26 Pixel Lücke.
- **Noch Platzhalter:** Boden und Wasser als Farbflächen.

Die Werte der Tiere stehen im Archiv, `regeln.md`, „Werte der Tiere in der Steinzeit“, die Orte aller Level dort unter „Orte in den Leveln“. Die Figur läuft 80, sprintet 130, dasht 64 Pixel in 0,2 s mit 0,8 s Pause. Alle Werte liegen in `data/enemies/`, `data/animals/` und `data/player/`.

## Level 2 – Antike

`levels/antiquity/antiquity.tscn`, ein Raum „Hafenstadt“ mit 1280 × 928 Pixeln, dazu vier eigene Räume. Seit L2c einmal ganz spielbar. Der Ablauf mit Karte steht im Plan-Dokument, Tab „Level 2 – Antike“, vom Nutzer am 25.12.2026 angenommen: „Alles passt“.

- **Handlung:** Ein kurzsichtiger Zyklop bewirft vor einer griechischen Hafenstadt jedes Schiff. Eine Erfinderin baut ihm eine Brille mit einem Glas, der Spieler setzt sie ihm auf.
- **Neun Pflichtmissionen** in `data/missions/antiquity.tres`: `find_inventor`, `gears`, `targets`, `suspicion`, dann `contest` und `owl_eye` in beliebiger Folge, `glasses`, `boat`, `cyclops`. Danach ist die Zeitkapsel bereit.

**Die Hafenstadt** (L2a): Landung (170, 664), die Erfinderin kommt angelaufen. `gears`: sechs Zahnräder am Strand bei den Krabben, danach ist der **Fernkampf** frei. `targets`: drei Scheiben im Hof der Werkstatt (238, 546). `suspicion`: Blick zum Zyklopen, der danebenwirft. Freiwillig: `sheep` – fünf Schafe mit Lärm in den Pferch –, `barrel_man` – drei Rätsel am Fass, dafür die Laterne. Geheim: das Nest der Möwe.

**Stadion und Tempel** (L2b): `arena.tscn` 320 × 220 bei (1820, 240), `owl_temple.tscn` 288 × 624 bei (2640, 160)

- **`contest`:** Wettwerfen gegen Herkules, 30 s, beliebig oft, je Niederlage lässt er nach. Ein Fehlwurf kostet einen Punkt, nie unter null; Krüge und alles bei Gleichstand am Ende kosten nichts (27.12.2026). Preis: Bronzereif und 10 Kunai. Werte in `data/world/contest.tres`.
- **`owl_eye`:** drei Räume mit Glocken, Bronzeschilden und Bronzewächtern, am Ende das Auge der steinernen Eule. Wächter: 30 Leben, 20 Schaden, vorn deckt der Schild.
- **`glasses`:** Reif und Kristall zur Erfinderin, dafür die Brille und 10 Münzen.

**Überfahrt und Zyklop** (L2c): `sea_crossing.tscn` 400 × 240 bei (2640, 1200), `cyclops_island.tscn` 384 × 448 bei (1820, 800)

- **`boat`:** Das Boot hängt am Kran, nur ein Kunai schneidet das Seil durch. Überfahrt 48 s: Felsbrocken mit rotem Kreis, 20 Schaden, drei Tintenfische; war man drüben, bleibt eine Blende. Werte in `data/world/sea_crossing.tres`.
- **Der Kampf,** drei Runden: Er wirft dorthin, wo es laut war, 20 Schaden; Glocken drehen ihn weg, von hinten zählt es doppelt. Ist er schwindlig, setzt man ihm mit E die Brille auf. Werte in `data/enemies/cyclops.tres`, Regie in `data/world/cyclops_fight.tres`.
- **Ende:** Kiesel-Anhänger und 30 Münzen, er wirft einen auf Wunsch zurück in den Hof. **Geheim, `golden_fleece`:** Schere beim Schmied im Mittelalter, dann das goldene Schaf auf der Insel: Goldenes Vlies, 7 Rüstung.
- **Danach** gibt es in der Zeitkapsel Werkbank und Händler. Die Pflicht bringt 40 Münzen, mit allem sind es bis etwa 95.

## Level 3 – Mittelalter

`levels/middle_ages/middle_ages.tscn`, nach dem Ablauf des Nutzers vom 22.12.2026 (Archiv, `schritte.md`, „Level 3 – Mittelalter: Ablauf des Nutzers“). Seit L3c ist es einmal ganz spielbar, vom Landen bis zur befreiten Drachenmutter.

**Das Dorf** (L3a), Raum `Village`, 1120 × 864: Landung links (120, 428). Pflicht in `data/missions/middle_ages.tres`: Dorfmagd am Brunnen finden; ihr einen Fisch für 5 Münzen und 8 Getreide bringen, dafür das Gewürz; im Wagen durch die Kontrolle in die Burg. Neben: die Sense des Bauern. **Nahkampf** und Schwert vom Schmied. Der Babydrache nimmt 2 Münzen und bringt sie ins Nest; ein Hieb, und er lässt alles fallen.

**Die Burg** (L3b): `castle_yard.tscn` 832 × 608 bei (1760, 64), `jester_hut.tscn` 256 × 160 bei (2912, 64), `guardroom.tscn` 288 × 176 bei (2912, 512)

- **Ablauf:** Am Tor die Magd, die Schriftrolle fürs **Schleichen** und ein Zeitanker. Den Dorfnarren finden; `jester_hat`: Kinderkleider anziehen, das Kind dreimal in 45 s fangen, dann tritt der Narr auf, und alle Wachen schauen zu. `castle_plan`: den Burgplan aus der Wachstube holen, Kampf gegen zwei Wachen.
- **Wachen im Hof:** sehen 5 Kacheln weit in 95°; wen sie packen, der steht wieder am Tor. Nicht zu besiegen. Als Kind verkleidet kommt man vorbei.

**Küche, König und Schatzkammer** (L3c): `kitchen.tscn` 320 × 192 bei (2912, 960), `throne_room.tscn` 384 × 224 bei (3600, 64), `cellar.tscn` 480 × 224 bei (3600, 560), `vault.tscn` 384 × 320 bei (3600, 1060)

- **`royal_dish`:** dem Koch das Gewürz geben, bevor der Babydrache es stiehlt, dafür Königssuppe und Dienerfrack. **`royal_key`:** mit beidem zum König; er schläft ein, der Schlüssel liegt neben dem Thron. Schaut er auf, nicht bewegen. Werte in `data/npcs/king_nap.tres`.
- **`free_dragon`:** durch den Weinkeller an zwei Wachen vorbei, dann drei Kettenpfeiler, die zerbrechen, wenn der Hauptmann dagegen rennt. Hauptmann: 150 Leben, Schwert 10, Ansturm 20. Dafür Drachenschuppe; zwei Truhen: Breitschwert, 10 Münzen.
- **Danach** fliegt die Mutter einen auf Wunsch ins Dorf und wohnt dort mit dem Kleinen, und die Zeitkapsel ist bereit.

Boden: echte Kacheln, Terrains „Weg“ und „Pflaster“, drinnen `interior.tres`. Gras und Weg färbt `tools/make_cozy_ground.py`; die `floor_color` von Dorf und Burghof ist dasselbe Grün.

## Level 4 – Industriezeit

`levels/industrial_age/industrial_age.tscn`, ein Raum „Industriestadt“ mit 1280 × 928 Pixeln, dazu vier Räume der Fabrik und zwei des Uhrturms. Seit L4c einmal ganz spielbar. Vorschlag, Karte und Bilder der Räume im Plan-Dokument, Tab „Level 4 – Industriezeit“; alle Werte im Archiv, `schritte.md`, L4a bis L4c.

- **Handlung:** Seit elf Tagen ist es fünf vor sechs. Die Uhr am Fabrikturm steht, also hat niemand Feierabend. Der Taktgeber hat sie angehalten, weil im größten Zahnrad Mäuse wohnen. Am Ende schlägt es sechs.
- **Drei Regeln:** Was stillsteht, tut dir nichts. Was stillsteht, hält nichts mehr fest. Förderbänder tragen alles, auch dich.
- **Pflicht** in `data/missions/industrial_age.tres`: `find_fritzi`, `copper` – sechs Spulen vom Schrottplatz, dafür der **Stun** –, nebeneinander `first_spark` – drei Maschinen zugleich anhalten – und `factory_gate` – beide Pförtner zugleich –, dann `find_mother`, `director`, `tower_key`, `clock_tower` und `mice`. Danach ist die Zeitkapsel bereit.
- **Freiwillig:** `newspapers` – in 45 s vor sechs Türen je eine Zeitung werfen, dafür Rollschuhe und 12 Münzen –, `lunch` – Mamas Brot zu Fritzi, 8 Münzen. Geheim: `five_hundred_years`.

**Die Fabrik** (L4b): `packing_hall.tscn` „Packhalle“ 528 × 504 bei (1600, 0), `boiler_house.tscn` „Kesselhaus“ 400 × 360 bei (1600, 800), `press_hall.tscn` „Presswerk“ 560 × 304 bei (2420, 0), `office.tscn` „Büro“ 304 × 208 bei (2420, 620). Begleiter warten im Hof.

- **Packhalle:** Band 1 zum Aufspringen; wer in die Klappe RETOUREN fährt, ist zurück am Eingang und kommt nur so an den Fundsachen vorbei. Band 2 läuft einem entgegen, man hält seinen Motor an. Band 3 fährt im Kreis unter einem Stempel, Band 4 mit der Kohle ins Kesselhaus.
- **`find_mother`:** Kesselhaus mit Dampf im Takt, eine Düse ohne Pause. Fritzis Mama (236, 240) gibt Stechkarte und Brot, ein Hebel öffnet das Tor zum Hof.
- **`director`:** Karte in die Stechuhr unten rechts in der Packhalle. Drei Pressen, zwei Wachroboter, Band 5 unter drei Pressen, dann das Zeitschloss an der Bürotür: den Zeiger auf der Sechs anhalten.
- **`tower_key`:** dasselbe schneller am Tresor (258, 84).
- **Wachroboter:** 30 Leben, sieht 6 Kacheln in 100°, Nieten mit 10 Schaden. Unter Pressen wird auch er platt.

**Der Uhrturm** (L4c): `clock_tower.tscn` 336 × 724 bei (3220, 0), `master_clock.tscn` „Mutteruhr“ 336 × 352 bei (3800, 0), Tür im Fabrikhof (816, 236)

- **Hinauf:** über ein großes und drei kleinere Zahnräder und an drei Pendeln vorbei, darunter ein Abgrund – ein Sturz kostet ein halbes Herz. Insel mit Truhe nur mit dem Dash. Oben Zeitanker und ein Hebel für den Aufzug.
- **Taktgeber,** drei Runden mit 72, 96 und 120 Leben: Bei Tick leuchten Felder, bei Tack schlägt es ein, 20 Schaden, die Zeiger 10. Nur ein Stun öffnet seine Tür, drei Sekunden lang. Gewonnene Runden bleiben nach dem Tod. Werte in `data/enemies/timekeeper.tres`, Regie in `data/world/timekeeper_fight.tres`.
- **Ende:** Um sechs erklärt der Kuckuck in seinem Dach alles; Lohn ist die Taschenuhr, 40 Energie mehr. `mice`: Sieben Mäuse laufen mit zur Straßenbahn (158, 531), 25 Münzen, dann schlägt es sechs (`data/world/closing_time.tres`), und alle in der Stadt stehen woanders.
- **Geheim:** Hat der Gärtner von seinem Baum erzählt, liegt in der Steinzeit eine Eichel (207, 209). In das Beet des Bauern im Mittelalter damit (236, 640), dann steht in der Stadt eine alte Eiche. Lohn: der Bogen und 12 Pfeile.

## Samuraizeit

Noch nicht gebaut. Vorschlag vom 28.12.2026 nach den Vorgaben des Nutzers; Karte, Regeln, Werte, Quellen und Bedarfsliste im Plan-Dokument, Tab „Samuraizeit“, Hinweise für den Bau im Archiv, `schritte.md`.

- **Platz:** nach dem Mittelalter, vor der Industriezeit, damit sechs Epochen. Kennung `samurai_age`.
- **Handlung:** Juni 1582, das Kloster Kumodera in Iga. Herr Take, in Wahrheit Tokugawa Ieyasu, flieht mit 34 Leuten vor Soldaten, und du bringst ihn über die Berge. Fast jeder dort ist ein Ninja, man sieht es nur keinem an.
- **Fähigkeit:** die **Parade**, ein Hieb im richtigen Moment, ohne neue Taste. Wurfsterne löschen Lichter, Kunai werden zu Stufen.
- **Bilder:** Nr. 397 bis 456, Prompts auf der Seite unter „Kloster 1582“ und „Dorf 1582“. Alle Figuren macht Claude aus dem Paket.

## Level 5 – Zukunft

Noch nicht gebaut, `levels/future/future.tscn` ist ein Platzhalter. Am 28.12.2026: „zukunft passt erstmal das Grundgerüst“, der Bau kommt auf seinen Wunsch später. Alles dazu im Plan-Dokument, Tab „Level 5 – Zukunft“.

- **Kurz:** In der Stadt aus Level 4, dreihundert Jahre später, spielen alle Verstecken gegen den Roboter Argus. Zählt er, darf man rennen, sucht er, muss man weg sein. Frei werden **Unsichtbarkeit** und **Schnelligkeit**.
- **Bilder:** Nr. 157 bis 160 und 365 bis 396, Prompts unter „Zukunft“; alle Figuren macht Claude.

## Zeitkapsel

`levels/time_capsule/time_capsule.tscn`, ein Raum mit 320 × 208 Pixeln (Z). Boden, Wand und Hülle sind ein Bild, alles andere steht unter `Inside/Things`; Bilder in `assets/test_art/capsule/`, Dinge in `world/capsule/`.

- **Lagerkiste** (42, 80): 36 Plätze, Inhalt im Spielstand unter `storages`. Fenster `ui/menus/storage_window/`.
- **Kristall** (160, 110) mit der **Zeitkarte**: Pflicht, Neben, „Hier ist noch etwas verborgen.“, Reise auch in alte Level, Knopf für den Begleiter. Fenster `ui/menus/time_map/`, Texte `data/ui/time_map.tres`.
- **Kissen** des Bären (272, 108) und **Korb** des Wolfs (264, 154): E tauscht den Begleiter.
- **Werkbank** (48, 142) und **Händler** in der Luke (276, 58) gibt es ab dem Abschluss der Antike (Z2), bis dahin Tuch und geschlossene Luke. Am Tuch hängt dann ein Zettel der Erfinderin, das erste E zieht es weg.
- **An der Werkbank** hat jedes Ding zwei Stufen, „Schwert +1“, für Münzen und Bronze oder Wolle. Kosten und Wirkung je Gegenstand in `data/upgrades/`, Fenster `ui/menus/workbench_window/`.
- **Im Laden:** Heiltrank 5, 10 Shuriken 4, 5 Kunai 4, Bronze 5, Wolle 4; je einmal Bernstein 20, Wurfhandschuh 25 und nach dem Mittelalter das Katana 35. Der erste Heiltrank ist geschenkt. Waren und Sprüche in `data/trades/capsule_shop.tres`, Fenster `ui/menus/shop_window/`.
- **Wolf:** kommt dazu, wenn man nachts mit einer Waffe seinen Fluch bricht – frühestens nach dem Mittelalter – und ihn danach mit E einlädt. Der Bär gibt Tipps, der Wolf wittert Gegner auf 13 Kacheln (`data/companions/wolf_sense.tres`).

## Festlegungen in Kürze

Entschieden vom Nutzer oder nach seinem Test bestätigt. Das Warum und die Zahlen stehen in `docs/archiv/regeln.md` unter „Festlegungen“.

- **Grundlage:** Godot 4.7, GDScript, Draufsicht mit vier Blickrichtungen, kein Springen. Spielfläche 480 × 270, Zoom 2 – sichtbar 15 × 8,4 Kacheln zu 16 Pixeln. Level zeichnen in der vollen Auflösung des Fensters, Menüs und Prolog in 480 × 270.
- **Steuerung:** WASD, Umschalt sprintet, Strg schleicht, Leertaste Dash, Maus zielt, Linksklick Hieb, Rechtsklick Geschoss, Mausrad wählt es, 1 bis 3 Fähigkeiten, E bedient, V verkleidet, Q Heiltrank, Tab Inventar, M Missionen, J Missionsliste, Esc Pause.
- **Blick:** in Laufrichtung; bewegt sich die Maus, 1 s zur Maus. Im Gespräch sehen sich beide an.
- **Epochen:** Steinzeit, Antike, Mittelalter, Industriezeit, Zukunft, in fester Reihenfolge; eine öffnet sich erst nach der vorigen. Frei werden Dash, dann Fernkampf, dann Nahkampf und Schleichen, dann Stun, dann Unsichtbarkeit und Schnelligkeit – spätestens mit dem Abschluss der Epoche. Der Tausch von Nah- und Fernkampf gilt seit dem 24.12.2026: „Ja das ist eine gute Idee“.
- **Zeitkapsel:** steht in jedem Level am Landepunkt. Nach den Pflichtmissionen bringt sie zurück, vorher bricht sie die Reise ab. Innen ist die Lobby mit Kristall, Lagerkiste und den Plätzen der Begleiter, nach der Antike auch mit Werkbank und Händler.
- **Speichern:** drei Plätze. Der Fortschritt im Level ist eine Kopie: Abschluss übernimmt sie, Abbruch verwirft sie, Tod und Beenden behalten sie. Nach dem Tod erwacht die Figur am letzten Zeitanker oder an der Kapsel. Löschen geht nur im Hauptmenü mit der Maus.
- **Missionen:** je Level eine Datei. Pflicht beginnt mit dem Level – im Mittelalter die erste, die nächsten kommen aus dem Gespräch oder von selbst nach der vorigen –, Neben gibt ein Auftraggeber. Geheime erscheinen erst, wenn sie erfüllt sind. Pflichtmissionen hängen nie an Tag, Nacht oder einer späteren Epoche.
- **Kampf:** Hiebe stufenlos zur Maus. Gegner bemerken nur, wer sie auf dem Bild hat, mit einer Kachel Rand. Ihre Schläge kommen ohne Ausholen und ohne Blinken. Angriff auf Ahnungslose zählt doppelt.
- **Beute:** Was E holt und Belohnungen kommen direkt ins Inventar, alles andere liegt am Boden. Über dem Kopf steht kurz, was dazukam. Zerstörtes kommt nicht wieder.
- **Münzen und Handel (L3a und Z2, im Test):** Münzen sind ein Gegenstand im Inventar. In den Leveln kauft man im Gespräch, nur der Händler der Zeitkapsel hat ein Fenster. Dort und an der Werkbank zahlt die Lagerkiste mit. Angekauft wird nichts. Der Babydrache stiehlt nur Münzen und bringt sie ins Nest – nichts geht verloren.
- **Verbessern (Z2, im Test):** Waffen, Rüstung, Anhänger, Shuriken und Kunai je zweimal. Eine Stufe gilt für die Sorte, nicht für das einzelne Stück. Preise und Werte sind von Claude.
- **Heiltrank (Z2, im Test):** zwei Herzen in 0,5 s, ohne stehen zu bleiben, höchstens drei dabei; bei vollem Leben bleibt er zu.
- **Werfen (L2a, im Test):** Shuriken, Kunai und Pfeile bleiben liegen und lassen sich aufheben, im Wasser versinken sie. Körbe füllen kostenlos auf zehn auf. Geschosse enden an Wänden – das taten sie bis L2a wegen eines Fehlers nicht.
- **Lärm (L2a bis L2c, im Test):** Jeder Wurf ist im Flug und beim Aufschlag zu hören, eine Glocke 16 Kacheln weit. Schafe laufen davon, Bronzewächter gehen nachsehen – von vorn sind sie nicht zu treffen –, der Zyklop wirft dorthin.
- **Abprallen (L2b, im Test):** Shuriken prallen bis zu dreimal von Bronze ab, Kunai und Pfeile nie. Zielt man auf Bronze, zeigen Punkte den Weg – die Punkte und eine Zielhilfe von 13 Grad sind von Claude.
- **Große Gegner (im Test):** Zyklop (L2c) und Taktgeber (L4c) werden nie verletzt und sind am Ende Freunde. Der Zyklop hört nur: Rennen, Dash, Aufschläge. Der Hauptmann (L3c) ist der einzige harte Kampf im Mittelalter.
- **Seile (L2c, im Test):** Kunai schneiden sie durch, Shuriken nicht.
- **Stun (L4a, im Test):** Taste 3, ein Blitz vier Kacheln rundum. Gegner stehen 2 s still, Maschinen und Pförtner 3 s. Blitz und Funken sieht man in allen Leveln.
- **Energie (L4a, im Test):** lädt sich langsam von selbst auf, 4 je Sekunde, dazu wie bisher 10 je Treffer; Ladesäulen füllen sie ganz. Noch zu bestätigen, siehe „Offene Punkte“.
- **Abgrund und Zahnräder (L4c, im Test):** Wer fällt, verliert ein halbes Herz und steht wieder am Rand. Zahnräder tragen im Kreis, der Dash trägt über Lücken. Beute fällt nie hinein, Geworfenes ist weg.
- **Missionsliste (L4c, im Test):** macht in großen Kämpfen, Wettkämpfen und bei einem gelenkten Blick Platz, in allen Leveln.
- **Verstecken (L3a, im Test):** mit E ins Versteck, mit E, Dash oder beim Loslaufen heraus. Versteckte bemerkt und trifft niemand.
- **Verkleiden (L3b, im Test):** Verkleidungen sind Gegenstände, V zieht sie an und aus. Hieb, Geschoss, Fähigkeit oder ein Treffer lassen sie auffliegen; wen eine Wache schon verfolgt, den erkennt sie trotzdem.
- **Wachen und König (L3b und L3c, im Test):** packen statt verletzen und setzen einen am Tor ab; der König schickt Ertappte zurück an die Tür, so oft man will.
- **Ein Pflicht-Gegenstand, der verloren gehen kann,** muss sich noch einmal finden lassen – so das Gewürz im Mehl, Reif und Kristall vor Stadion und Tempel, die Brille am Zeitanker der Insel.
- **Tag & Nacht:** 12 Minuten je Tag, davon 4 Nacht; jede Reise beginnt am Morgen.
- **Begleiter:** Einer kommt mit, gewählt in der Zeitkapsel (Z, im Test); ohne Wahl der Bär. Sie folgen überallhin – vor kleinen Räumen warten sie –, kämpfen nicht, lassen sich nicht verletzen. Der Bär gibt Tipps, der Wolf wittert Gefahr, nie mit einem Fenster von allein, nur mit einer Sprechblase. Wer sich unterwegs anschließt, bleibt bis zum Ende des Levels neben dem anderen.
- **NPC-Arten:** Statisten beleben nur, interaktive NPCs sprechen und geben Missionen, Gegner greifen an. Gehende NPCs zum Ansprechen kommen später für alle Epochen mit Menschen.
- **Karte:** gibt es nicht, auf Wunsch ganz entfernt. M zeigt nur Missionen.
- **Admin-Modus (27.12.2026, im Test):** P macht schnell, gleitend und unverletzlich, O öffnet das Admin-Fenster, T gehalten ist der Zeitraffer. Nur im Debug-Build. „Level von vorn“ setzt dieses Level und alle späteren zurück.
- **Grafik im Cozy-Stil (28.12.2026, Wunsch des Nutzers, im Test):** Maß sind seine drei Häuser: Materialien, die man erkennt, 4 bis 6 Töne je Material, fast schwarzer Rand `#08070e`, warmes Licht von links oben. **Eine Kamera für alles,** etwa 40 Grad von oben: Häuser mit gerader Front ohne Seitenwand, das Dach gut die halbe Höhe, Oberseiten sind zu sehen. **Gemalt wird nur der Tag;** Nacht, Licht, Feuer und Rauch macht das Spiel. 2 Bildpunkte bleiben 1 Pixel der Welt, in `assets/nature/` 10. **Nur Gebäude und Umgebung** (30.12.2026): Menschen, Tiere, Gegner und Bosse bleiben im Stil des Pakets, auch neue. Figuren, Böden und Bewegtes macht Claude, die Oberfläche bleibt grob.
- **Texte:** deutsch, ohne ß, „, – und …: Die Schrift `NormalFont` hat diese Zeichen nicht. Statt ß steht ss.

## Regeln beim Bauen

**Immer**

- Ein Modul ist ein Ordner mit eigener Szene und eigenem Skript. Neues kommt als neue Datei dazu. Zahlen stehen in Resource-Dateien unter `data/`.
- Vor jeder neuen Klasse nachsehen, ob es den Namen schon gibt: `grep -rn "class_name Name"`. In L4a ersetzte ein neuer `Gatekeeper` fast die Torwache der Burg.
- Module sprechen über Signale und den `EventBus`, nie direkt. Jedes Teil lässt sich löschen, ohne dass der Rest abstürzt.
- Jede Mechanik steht zuerst in der Testkammer.
- Mehrspieler mitdenken: nie von genau einem Spieler ausgehen, Eingaben über `IntentSource`, eine Stelle je Entscheidung. Erzeugt wird nur in den Spawnern des `LevelFrame`.
- Kein Modul ruft `change_scene_*` auf – nur der `SceneManager`. Keins hängt an der Pause – angehalten wird nur vom Pausenmenü, nur im Einzelspiel.

**Level**

- Ein Level ist ein `Node2D` mit `levels/level.gd`, mindestens einem `Room`, der Zeitkapsel, einem `MissionTracker` und als letztem Kind `levels/level_frame/level_frame.tscn`. Eingetragen wird es in `data/world/travel.tres` und `epochs.tres`.
- Y-Sort an der Wurzel, an jedem Raum und an jedem Knoten, der Dinge gruppiert. Der Ort eines Dings ist sein Fuß.
- Zeichenebenen: Boden -20, Bodenkacheln -10, Flaches -5, Welt 0, über der Figur 10, Splitter und Sprechblasen 40, Effekte 50, Hinweise 100. HUD 90, Debug 100, Inventar 105, Dialog 106, Menüs 107 bis 109, Fadenkreuz 110, Überblendung 120.
- Boden mit feinen Kacheln: TileSet mit 32 Bildpunkten, die Ebene hat den Maßstab 0,5; Ränder setzt der Terrain-Pinsel. Muster `data/tiles/middle_ages.tres`.
- Werte an inneren Teilen einer eingesetzten Szene und Knoten, die man darunter hängt, brauchen `[editable path="…"]` am Ende der `.tscn`, sonst wirft der Editor sie beim Speichern still weg. `pruefen.sh speichern` prüft das – in L4c waren es 78.
- Die erste Pflichtmission beginnt mit dem Level, damit die Liste nie leer ist.
- Kachel-Ebenen direkt unter der Wurzel: `Ground`, `Details`, `Objects`, `Objects2`, `Overhead`; sie gehören dem Nutzer. Kacheln mit Kollision nur auf `world` oder `water`.
- Eine Höhle oder ein Innenraum ist ein Raum weit weg im selben Level, erreichbar über zwei `Passage`. Größere bekommen eine eigene Szene; im Level stehen dann nur sie und die Durchgänge. Abstand zum nächsten Raum mindestens 240 Pixel.
- Innenräume: `companions_fit` aus, Boden und Wände mit `data/tiles/interior.tres`, Möbel aus `world/interior/`, feste Wände als Rechtecke. In der Fabrik sind Boden und Wände je Raum ein Bild; ob ein Raum dicht ist, prüft `factory.gd`.
- Wasser: ein `WaterShore` je Level macht jedes Ufer mit E bedienbar.
- Was der Spielstand kennt (`Persistent`, Zeitanker, Äste), nicht umbenennen oder umhängen: Seine Kennung ist der Pfad.
- Pflicht-Gegenstände als `Pickup` legen, nicht nur als Beute – Beute am Boden ist nach dem Tod weg.

**Wegfindung**

- Die Fläche rechnet `LevelNavigation` beim Start aus allem Festen auf `world`, `enemy` und `water`. Was sich ändert, meldet `state_changed(is_on)` mit genau diesem Wert; dann rechnet sie im Hintergrund neu. Seit L3c je Raum: Ein neuer Raum mit Abstand kostet fast nichts, Räume, die sich berühren, rechnet sie zusammen.
- Wachen gehen aneinander vorbei, und wer festhängt, sucht nach 0,6 s einen neuen Weg.
- Größenklassen 7 und 12 Pixel. Durchgänge brauchen 16 Pixel, für den Bären 24. Ein Körper über 22 Pixel braucht eine neue Klasse.
- Wer Hindernissen ausweichen soll, bekommt `Navigator`; wer von selbst geht, dazu `Wander` mit Wegpunkten (`Marker2D`). Einfache Tiere, Stürmer und Flieger bekommen keinen.

**Gegner und Tiere**

- Neue Gegner erben: `melee_enemy`, `ranged_enemy`, `charge_enemy` oder `flyer_enemy.tscn`; dazu Skin, Werte, Beute. Abstände in Kacheln. Wer zeitweise friedlich ist, sagt es in `is_threat()` – danach fragt der Wolf.
- `Territory` begrenzt ein Revier, `DayPhaseGate` eine Tageszeit, `SleepyEnemy` lässt schlafen, `Knockback` stößt die Figur zurück.
- Im Spiel entstehende Gegner bestellt `EventBus.enemy_requested`, Beute für eine Figur `loot_granted`.
- Statisten erben `ExtraNpc`: keine Kollision, entscheiden nichts.
- Ob jemand zu bemerken ist – unsichtbar oder versteckt –, sagt nur `Perception.is_out_of_sight()`. Wer auf eine Verkleidung hereinfällt, steht in `Perception.fooled_by`.
- Wachen auf Streife: `watch_guard.tscn` mit `route`, `territory`, `release_spot`, im Dunkeln `cellar_guard.tscn` mit Laterne. Von Türen, aus denen die Figur kommt, 80 Pixel Abstand halten.
- Ein Angriff, der den Vortritt hat, steht am Gegner vor den anderen – so der Ansturm des Hauptmanns vor dem Schwert. Was ein Ansturm kaputt machen soll, sagt `Rammer`.

**NPCs, Missionen, Merker**

- Auftraggeber erben `npc.tscn` mit `quest_giver.gd` und vier Gesprächen; die Mission steht in der Datei des Levels.
- Händler erben `npc.tscn` mit `trader.gd` und einem `TradeOffer`; der Kauf ist eine Gesprächszeile mit `action` „trade“. Ein Händler mit Fenster ist ein `ShopKeeper` mit einem `ShopStock`. Bezahlt wird überall mit `Purse`. Geht ein NPC nach einer Mission woandershin, bekommt er `SpotMover`; soll er dann von selbst sprechen, dazu `SpeakUp`.
- Ereignisse melden `MissionCue`, `MissionArea` oder `FlagCue`; ob ein Ziel erfüllt ist, fragt `MissionCondition`. Was vor oder nach einer Mission nicht da sein soll, bekommt `MissionGate`. Beginnt eine Mission von selbst nach einer anderen, steht das in `starts_after`.
- Eine Figur, die durch mehrere Missionen führt: `StagedNpc` mit einer Liste `stages` statt eines eigenen Skripts. Auf jemanden zulaufen: `RunUp`. Bei einer Gesprächszeile woanders hinblicken: `LookCue`.
- Was hören soll, hört auf `noise_made`; was Lärm macht, meldet ihn dort.
- Ein Gegner, der Lärm nachgeht: `NoiseEar` dazu und im `Brain` ein Zustand mit `states/investigate_state.gd`. Was ihn zum Stehen bringt, wenn sein Dienst endet, sagt sein Kind `Condition`.
- Blank wie Bronze macht ein Ding der `Reflector`; wie oft ein Wurf abprallt, steht beim Gegenstand unter `bounces`. Eine Mauer steht auf Ebene `world`, eine Brüstung zum Hinüberwerfen auf `enemy`.
- Glocke, Schild und Gitter eines Rätsels passen in einen Bildausschnitt, 15 × 8,4 Kacheln. Hinter einem Gitter, das wieder zufällt, hält das Ding selbst es mit einem `SwitchCue` offen.
- Was der Stun anhält, bekommt `Stunnable`, Maschinen mit `time_factor` 1,5. Müssen mehrere zugleich stillstehen, merkt das ein `StillCue`; darunter öffnet ein `SwitchCue` die Tür, oder ein `MissionCue` meldet es.
- Wen ein Ding zurückschicken soll: `SendBack`. Ein NPC, der arbeitet, bekommt `TurnBack`. Eine Gesprächsstufe mit `HAND_IN` gilt nur, bis etwas abgegeben ist.
- Dampf ohne Pause nie zweimal hintereinander, zwischen zwei Düsen 34 Pixel Platz; an Bändern entweder keine Lücke zur Wand oder mindestens 26 Pixel.
- Abgrund: ein `Pit` je Raum mit Vielecken unter `Holes`. Was hinüberträgt, steht in der Gruppe `pit_bridges`, was hinunterstößt, in `pit_dangers`. Eine Lücke für den Dash ist höchstens 42 Pixel breit, dahinter 20 Pixel Platz.
- Was am Boden warnt, trifft innen am Rand 7 Pixel schmaler: Es zählen die Füße.
- Ein großer Kampf: Der Gegner kämpft, ein eigener Knoten führt Regie – Begrüßung, Runden, Ende –, merkt sich gewonnene Runden und gibt Gitter, Kamera und Anzeige frei, wenn etwas fehlt. Muster: `TimekeeperFight`.
- Hat eine Geschichte ein Ende, jede Zeile lesen, die danach noch kommen kann. Figuren einer Szene heißen anders als die echten im Level.
- Ein Pflicht-Gegenstand bekommt eine Fundstelle, `LostItem`. Braucht eine Mission zwei andere, nennt `starts_after` die eine und `also_after` die übrigen.
- Ein Kampfplatz passt in einen Bildausschnitt; am unteren Rand stehen nur niedrige Felsen. Wo etwas einschlägt, zeigt `BoulderStrike` genau die Fläche, die trifft.
- Was man zu früh tun kann – ein Seil durchschneiden –, meldet ein `StateCue` nach, sobald die Mission beginnt.
- Zeigt ein `@export` auf einen Knoten einer anderen Szene, wird er im Level gesetzt, mit bearbeitbaren Kindern; in der inneren Szene bleibt er leer.
- Wo die Figur nach einer Fahrt oder Blende steht, ist daneben Platz für den Bären: 24 Pixel.
- Meer: Kacheln mit Kollision auf `water`. Unter einen Steg gehört dieselbe Kachel in der Fassung ohne Kollision, nicht eine abgeschaltete Ebene.
- Suchstellen: `SearchSpot`. Torwache, die nur Passende einlässt: `Gatekeeper`. Leichter Schläfer: `Napper`. Schloss an einer Tür: eine Abgabestelle mit `SwitchCue`.
- Eine Tür, die zwei Teile eines Levels trennt, hört auch auf ihre Mission: `MissionCondition` mit `SwitchCue`. Jeder Raum hat einen Durchgang oder Zeitanker, jede Pflichtmission einen Tipp mit Ziel – danach springt das Admin-Fenster.
- Wer umherläuft und ansprechbar ist, hat keine Kollision. Kurze Szenen führt ein Zustandsautomat mit `Puppet`, nie `await` mit Zeit. Steht der Sprecher nicht im Bild, blickt die Kamera mit `camera_focus_changed` hin. Eine lange Szene vor einem Kampf kommt nur einmal, nach dem Tod nur ein Satz.
- Der Name im Dialogfenster hat höchstens etwa zehn Buchstaben, eine Zeile höchstens 115 Zeichen.
- Was einmal im ganzen Spiel geschieht, ist ein Merker: `flag_requested`, abgelegt in `GameState`. `FlagMark` setzt ihn, `FlagGate` zeigt oder versteckt danach ein Ding, auch in einer anderen Epoche. Dinge der Testkammer haben eigene Merker.
- Jedes Level bekommt eine Tipp-Liste `data/hints/levels/<Kennung>.tres`, sonst gilt `default.tres`: Gefahr, Pflicht, Neben, Ratschläge. Der Text nennt `{richtung}` und als Ziel eine Szene, nie einen festen Ort; geheime Missionen kommen nicht vor.
- Liegen mehrere Dinge mit E beieinander, gilt das nächste; `focus_priority` am `Interactable` ändert die Reihenfolge – der Bär hat -1.
- Ein Tier, das Begleiter werden will: `CompanionOffer` mit einem Gespräch, dessen letzte Zeile die `action` „join“ hat; dazu ein Eintrag in `data/companions/companions.tres` und ein `CompanionPlace` in der Zeitkapsel.
- Freischalten geht nur über `unlock_requested`; gesperrte Mechaniken fragt `UnlockGate` ab.
- Neue Ausrüstung bekommt eine Datei in `data/upgrades/` und einen Eintrag in `catalog.tres`, sonst lässt sie sich nicht verbessern. Wer Werte eines Gegenstands braucht, fragt `Upgrades.shown(figur, ding)`; die Werte-Dateien ändert niemand.
- Was erst nach einem Level da ist oder nur bis dahin, bekommt ein `LevelGate`.

**Tag & Nacht**

- Es gibt eine Uhr je Level. Ohne Uhr ist Tag. Lichter sind `NightLight`, Räume drinnen bekommen `RoomAmbient`.
- Jede Anzeige in der Welt braucht ein Material „Unshaded“, sonst wird sie nachts dunkel.

**Menüs und Fenster**

- Menüs erben `MenuScreen` und liegen unter `ui/menus/`. Ein Fenster meldet `menu_changed` beim Öffnen und Schließen genau einmal und geht nur auf, wenn keins offen ist.
- Was Klicks annimmt, hat `mouse_filter` „Stop“, reine Anzeigen „Ignore“.
- Zwei Fenster für dieselbe Bitte: Es öffnet das, was im `LevelFrame` weiter oben steht; das andere merkt es und bleibt zu.
- Soll nach einem Gespräch ein Fenster aufgehen, bestellt man es mit `call_deferred`: Bis dahin zählt das Dialogfenster noch als offen.
- Oben links liegt die Missionsliste, außer in großen Kämpfen und Szenen. Sie verdeckt gut 85 × 35 Pixel links über der Figur. Was man im Auge behalten muss, steht rechts von ihr oder darunter.

**Grafik**

- Das Paket unter `assets/ninja_adventure/` wird nie verändert. Feine Fassungen rechnet `tools/refine_sprites.py` nach `assets/ninja_adventure_fine/` – nach jedem neuen Skin, Ding, Effekt oder Gegenstand aufrufen, sonst zeigt eine Figur halbe Bilder.
- Bilder aus der Bild-KI: Der Nutzer schickt sie im Chat oder legt sie nach `assets/art_new/` oder `assets/assets_new/`, benannt wie auf der Prompt-Seite. `tools/fit_images.py` macht daraus Bilder in Spielgröße, siehe `ai_art/LIESMICH.md`; neue Dinge kommen nach `assets/cozy/`. Aus hellblauen Scheiben wird das Nachtblatt `…_glow.png` für `WindowGlow`, aus Ofenlöchern die Glut `…_embers.png`. Natur braucht eine Zeile in `tools/make_nature_scenes.py`. Nie ein Bild aus `assets/nature/` direkt ins Level.
- Im Cozy-Stil bekommt ein Haus eine Zeile in `HOUSES` in `tools/make_cozy_house.py`, alles andere eine in `tools/make_cozy_things.py`. Reihenfolge: `fit_images`, `make_cozy_things`, `make_cozy_house`. Danach die Abläufe der Level laufen lassen: Größere Häuser versperren Wege. Aus dem Paket bauen `make_village`, `make_interior` und `make_town`, Tabelle `THINGS`; Szenen mit eigenen Bildern lassen sie in Ruhe.
- Hohe Dinge bekommen `SeeThrough`. Was an einem Bild mit `pixel_density` hängt, erbt dessen Maßstab und braucht den Gegenwert.
- Zäune und Mauern: ein `StripBody` mit `length` statt vieler Stücke, am Kartenrand ein Stück darüber hinaus. Fenster und Uhren leuchten nachts mit `WindowGlow`.
- Test-Tasten nie auf F5 bis F10, die gehören dem Editor.

## Code auf einen Blick

Jedes Skript beginnt mit einem Kommentar, der sagt, was es tut und wie man es abschaltet. Mehr zu jeder Klasse, Szene und Werte-Datei in `docs/archiv/code.md`.

**Globale Dienste** (`autoload/`): `EventBus` Meldungen · `InputSetup` Tasten · `GameState` Fortschritt, Missionen, Freischaltungen, Merker, Begleiter, Uhrzeit · `SaveManager` drei Plätze `user://saves/slot_1.json` bis `slot_3.json` · `SceneManager` Reisen und Überblendung · `AudioManager` leer bis A3.

**Was der LevelFrame mitbringt**, in dieser Reihenfolge: `LootSpawner`, `PlayerSpawner`, `CompanionSpawner`, `ProjectileSpawner`, `EnemySpawner`, `LevelNavigation`, `PlayerCamera`, `SharpView`, `RoomWatcher`, `PlayerTeleporter`, `DayNightClock`, `DayNightView`, `HintGuide`, `DebugKeys`, `Crosshair`, `DebugOverlay`, `InventoryWindow`, `Hud`, `MissionPanel`, `DialogWindow`, `MissionWindow`, `TimeMapWindow`, `TimeTravelWindow`, `StorageWindow`, `WorkbenchWindow`, `ShopWindow`, `AdminWindow`, `PauseMenu`. Die Testkammer hat dieselben Teile direkt, ohne `TimeTravelWindow`.

**Ordner**

| Ordner | Inhalt |
| --- | --- |
| `components/` | Bausteine zum Anhängen – Kampf: `health`, `hurtbox`, `hitbox`, `melee_attack`, `ranged_attack`, `rammer`, `knockback`, `stunnable`, `reflector`, `dash`, `stamina`, `supply`. Bild: `character_view` (Skins), `prop_view` (Dinge), `effect_cue`, `debris_cue`, `see_through`, `night_light`, `hit_flash`, `damage_numbers`, `life_bar`, `bounce_preview` an der Figur, `step_view` (kurze Bildfolge an einer Tür), `strip_view` (Zäune), `window_glow`, `placeholder_view` (Rückfall). Bedienen: `interactable` am Ding, `interactor` an der Figur, `talk_action`, `talk_cue`, `talk_bubble`, `talk_facing`, `turn_back`, `hint_giver` am Bären, `danger_sense` am Wolf, `companion_offer` am Tier im Level, `run_up`, `look_cue` und `speak_up` am NPC, `hideable` und `disguise` an der Figur, `catcher` an der Wache. Sachen: `inventory`, `equipment`, `upgrades`, `potion_belt`, `ammo_selector`, `collector`, `loot_dropper`, `loot_toast`, `leftover` und `flight_noise` am Geschoss, `glint` zum Aufblitzen. Denken und Gehen: `state_machine`, `perception`, `noise_ear`, `napper`, `navigator`, `level_navigation`, `wander`, `spot_mover`, `territory`, `patrol_mover`, `kick_away`, `send_back`. Merken und Zählen: `persistent`, `player_progress`, `mission_cue`, `state_cue`, `mission_condition`, `mission_gate`, `flag_cue`, `flag_mark`, `flag_gate`, `switch_cue`, `still_cue`, `unlock_gate`, `level_gate`, `day_phase_gate`. Testen: `debug_powers`, `admin_mode` |
| `entities/player/` | Spielfigur, Eingabe, Kamera, Spawner, Teleporter |
| `entities/enemies/` | Grundszene, Gegnertypen, `attacks/`, `states/`, Höhlenmensch, Steinwerferin, Wildschwein, Affe, Fledermaus (zurückgestellt), `wolf/`, `bee_swarm/`, `watch_guard/`, `castle_guard/`, `captain/`, `crab/`, `bronze_guard/`, `octopus/`, `cyclops/`, `sweeper/`, `watch_robot/`, `timekeeper/` |
| `entities/npcs/` | `npc`, `quest_giver`, `staged_npc`, `trader`, `gift_trader`, `shop_keeper` mit `capsule_trader/` in der Zeitkapsel, Schamane, Jäger, Sammlerin; `clan/` die Sippe; `village/` die Leute des Dorfs, `castle/` die der Burg, `town/` die der Hafenstadt, `city/` die der Industriestadt; `porter/` die Pförtner; `barrel_man/` der Philosoph; `hercules/` der Gegner im Wettwerfen; `ferryman/` der Fährmann; `tag_kid/` das Fangen; `gatekeeper/` Torwache der Burg, `king/`; `extras/` Ameisen, Wanderer, `puppet/`, `juggler/` |
| `entities/creatures/` | `thief/` der fliegende Dieb, auch vom Boden, `baby_dragon/`, `mother_dragon/`, `gull/`, `sheep/`, `golden_sheep/`, `mouse_family/` |
| `entities/companions/` | Begleiter, Bär, Wolf, Spawner; Liste in `data/companions/companions.tres` |
| `entities/` sonst | `projectile/`, `pickup/`, `effect/`, `debris/`, `dummy/` |
| `abilities/` | Schnelligkeit, Unsichtbarkeit, Stun |
| `items/`, `dialogs/`, `missions/`, `hints/`, `trades/`, `upgrades/`, `unlocks/`, `options/` | Baupläne der Werte-Dateien und ihre Abläufe: `DialogRunner`, `MissionTracker`, `HintGuide`, `GameOptions` |
| `world/` | Dinge der Welt: `ambush`, `ammo_basket`, `arena`, `beehive`, `bell`, `boulder`, `branch`, `bronze_shield`, `campfire`, `capsule`, `castle`, `cave_sign`, `chain`, `charge_post`, `chest`, `city`, `clock_dial`, `clock_tower`, `closing_time`, `companion_place`, `contest`, `conveyor`, `crane`, `cyclops_fight`, `damage_zone`, `day_night`, `deposit`, `destructible`, `door`, `factory`, `flower`, `gear_wheel`, `great_oak`, `harvestable`, `hide_spot`, `hoard`, `interior`, `level_exit`, `lever`, `lost_item`, `machine`, `mission_area`, `nature`, `paper_round`, `parcel`, `passage`, `pendulum`, `pit`, `press`, `pressure_plate`, `rescue`, `room`, `rope`, `sea_crossing`, `search_spot`, `sheep_pen`, `shockwave`, `sign_post`, `smog`, `steam_vent`, `storage_chest`, `temple`, `thorns`, `throw_ride`, `throw_target`, `time_anchor`, `time_capsule`, `time_console`, `time_lock`, `timekeeper_fight`, `town`, `town_clock`, `unlock_pickup`, `view`, `village`, `wagon`, `workbench` |
| `levels/` | `boot` Startszene, `prologue`, `stone_age`, `antiquity`, `middle_ages`, `industrial_age`, die Platzhalter-Epoche `future`, `time_capsule` Lobby, `test_chamber`, `test_field`, `level_frame` |
| `ui/` | `hud` mit Münzanzeige, Heiltrank, Wettspiel, Punktetafel und Anzeige für große Kämpfe, `inventory`, `dialog`, `missions`, `menus/`, `crosshair`, `debug`, `theme` |
| `data/` | alle Werte: `abilities`, `animals`, `companions`, `costumes`, `creatures`, `destructibles`, `dialogs`, `effects`, `enemies`, `hints`, `items`, `loot`, `missions`, `npcs`, `player`, `skins`, `story`, `tiles`, `trades`, `ui`, `unlocks`, `upgrades`, `world` |
| `tools/` | Python: `clean_pixel_art`, `fit_images`, `make_cozy_house`, `make_cozy_things`, `make_cozy_ground`, `make_nature_scenes`, `make_village`, `make_interior`, `make_town`, `refine_sprites` |
| `ai_art/` | Aufträge für die Bild-KI: `jobs.json`, `anhang/` mit dem Stil-Bild; `assets/art_new/` und `assets/assets_new/` die Bilder des Nutzers. Alle drei übergeht Godot |
| `docs/` | diese Datei, der Grafik-Katalog, `archiv/`, `pruefung/`; von Godot ignoriert, ebenso `CLAUDE.md`, `.claude/` und `.devcontainer/` |

**Meldungen im EventBus** (`autoload/event_bus.gd`, dort jede mit Erklärung)

- Bitten, die eine Stelle erfüllt: `projectile_requested`, `loot_requested`, `loot_granted`, `enemy_requested`, `dialog_requested`, `save_requested`, `mission_start_requested`, `mission_hand_in_requested`, `level_exit_requested`, `level_leave_requested`, `travel_requested`, `travel_window_requested`, `unlock_requested`, `notice_requested`, `teleport_requested`, `companion_join_requested`, `day_time_requested`, `day_phase_requested`, `flag_requested`, `hint_requested`, `hint_state_requested`, `storage_window_requested`, `storage_move_requested`, `workbench_window_requested`, `upgrade_requested`, `shop_window_requested`, `purchase_requested`, `companion_choice_requested`, `debug_power_requested`, `admin_mode_requested`, `mission_finish_requested`, `goal_requested`.
- Was geschehen ist: `player_died`, `switch_changed`, `menu_changed`, `dialog_started`, `dialog_line_shown`, `dialog_finished`, `game_saved`, `respawn_changed`, `level_run_changed`, `mission_event`, `mission_changed`, `mission_list_changed`, `room_changed`, `unlocks_changed`, `player_teleported`, `companion_joined`, `companion_choice_changed`, `day_time_changed`, `day_phase_changed`, `flag_changed`, `hint_given`, `hint_state_changed`, `challenge_changed`, `contest_changed`, `contest_called`, `boss_changed`, `camera_bounds_changed`, `camera_focus_changed`, `noise_made`, `debug_value_changed`, `setup_checked`, `admin_mode_changed`, `goal_given`.

**Aktionen** (`autoload/input_setup.gd`): `move_*`, `sprint`, `sneak`, `dash`, `attack_primary`, `attack_secondary`, `ammo_next`, `ammo_previous`, `ability_1` bis `_3`, `interact`, `disguise`, `inventory`, `mission_window`, `mission_toggle`, `pause`, `dialog_next`, `dialog_choice_1` bis `_3`, `use_potion`.

**Test-Tasten**, nur im Debug-Build: F1 Anzeige · F2 Raum neu · F3 Zoom (Testkammer) · F4 Spielstand löschen · Pos1 alles frei und Test-Gegenstände · Einfg Freiflug · Entf unverwundbar · N nächste Tageszeit · P Admin-Modus · O Admin-Fenster · T halten Zeitraffer · Bild auf Level abschließen · Bild ab Reise abbrechen · Ende beenden mit Speichern.

**Kollisions-Ebenen:** 1 `world`, 2 `player`, 3 `enemy`, 4 `player_hurtbox`, 5 `enemy_hurtbox`, 6 `interactable`, 7 `pickup`, 8 `water`, 9 `companion`. Masken: Figur 133, Gegner 135, Begleiter 129, Hindernisse der Wegfindung 133.

**Gruppen:** `players`, `companions`, `companion_places`, `enemies`, `storages`, `shops`, `workbenches`, `invisible`, `in_hiding`, `costume_child`, `costume_servant`, `stunnable`, `rooms`, `territories`, `flowers`, `extras`, `time_anchors`, `player_spawn`, `room_ambients`, `level_navigation`, `bounce_targets`, `octopuses`, `pits`, `pit_bridges`, `pit_dangers`, `town_clocks`, `admins`.

## Stolperfallen

- Neue Skripte bekommen beim Nutzer eine `.uid`-Datei, die ins Repo gehört.
- Der Stopp-Knopf des Editors beendet ohne Speichern; das X am Fenster oder Ende speichert.
- Freischaltungen gelten für den ganzen Spielstand. Wer Pos1 gedrückt hat, testet die Steinzeit nur mit einem leeren Platz richtig.
- Geerbte Szenen: Kinder der Grundszene nicht dort löschen, wo sie eine geerbte überschreibt.
- Ein schwebender Körper rutscht unter 15° nicht an einer Kante entlang; deshalb gehen Gegner genau bis zum Wegpunkt.
- Container setzen Lage und Drehung ihrer Kinder; was sich drehen soll, braucht ein eigenes `Control`.
- `get_tree().create_timer()` hält bei Pause nur an, wenn der zweite Wert `false` ist.
- Nach einem Tod ist der Knoten der Figur ein neuer – Prüfskripte holen ihn neu aus der Gruppe `players`. Lambdas in GDScript fangen Zahlen als Kopie; zum Zählen ein Array nehmen.
- Eine `Area2D` mit `monitorable` aus gilt für Godot als unbewegt und bemerkt keine festen Körper – deshalb flogen Geschosse bis L2a durch Wände.
- `player_teleported` lässt die Kamera jeden gelenkten Blick loslassen. Wer auf dasselbe Signal hin `camera_focus_changed` meldet, tut es mit `call_deferred`.
- Eine Variable zeigt noch auf einen Knoten, den es nicht mehr gibt: Ein Aufruf darauf kann Godot abstürzen lassen. Nachbarn vor jedem Zugriff mit `is_instance_valid()` prüfen.
- `is_queued_for_deletion()` gilt nur für den Knoten selbst, nicht für seine Kinder. Wer eine Liste von Nachbarn führt, streicht sie bei `tree_exited` – so der `StillCue`.
- Eine `TileMapLayer` mit `collision_enabled` aus zählt für die Wegfindung trotzdem; ohne Kollision muss die Kachel selbst sein.
- Namen, die Godot selbst benutzt, etwa `Side`, nicht für eigene Aufzählungen nehmen: Die Fehlermeldung verrät es nicht.
- `AnimatedSprite2D.play()` spielt eine Animation, die schon auf ihrem letzten Bild steht, nicht von vorn. Vorher `stop()`.
- Körbe, Schilder und andere feste Dinge halten Würfe auf. Wo man etwas treffen soll, steht nichts dazwischen.
- Zwei Knoten mit gleichem Namen unter demselben Elternknoten: Der Editor wirft beim Speichern Werte weg. `pruefen.sh speichern` findet es.
- Ein festes Teil am Rand eines Raums sperrt auch Durchgänge, die dort liegen – so das Tor zum Thronsaal. Neue Tore einmal zu Fuß durchgehen.
- Selten meldet Godot gelb „edge error(s)“ zur Navigation: harmlos, ein Baum ein paar Pixel verschoben behebt es.
- Prologe und Menüs haben keinen `SharpView`. Ein Bild dort ist genau 480 × 270 groß, wie das Titelbild, oder die Szene braucht einen.

## Offene Punkte

**Beim Nutzer**

- **Cozy-Stil:** Gefallen die Häuser und der ruhigere Boden im Dorf? Dann bekommt ihn auch die Steinzeit. Passt, was Claude abgeleitet hat: Hebel, offenes Fass, Burgküche, Stadiontor? Malt er das Stadion neu, ohne das alte als Vorlage? Wünscht er die Nacht blauer, ist das ein Wert in `data/world/day_night.tres`.
- **Samuraizeit,** gefragt am 28.12.2026: Platz nach dem Mittelalter; Katana geschenkt statt im Laden; Klingen blitzen dort vor dem Treffer kurz auf, sonst schlagen Gegner ohne Vorwarnung zu. Schweigt er, gilt alles drei.
- **Level 5,** erst wenn es dort weitergeht: Kommt der Zeitreisende aus dieser Stadt, und ist Nova seine Schwester? Dazu gehört ein neuer Prolog, der bis hundert zählt.
- Bilder und Töne: Was fehlt, steht nach Leveln in der Asset-Liste. Quelle und Lizenz seiner Bilder nennt der Nutzer noch, Claude trägt sie nach.
- Texte, bisher Platzhalter: der Prolog (`data/story/prologue.tres`), die Zeichen der Höhle, Begrüßung und Tipps des Bären. Alle anderen sind ein Vorschlag von Claude.
- Spielname: Das Plan-Dokument heißt „Chronos Drift – Game Design Document“, im Spiel steht TimeTraveller.
- **Eine Frage ist offen,** gestellt am 26.12.2026: Darf sich die Energie langsam von selbst aufladen? Im Konzept kommt sie nur durch Treffer. Falls nein, braucht das Zifferblatt eine Ladesäule in der Arena, denn im Kampf ist das Gitter zu.
- **Von Claude ergänzt, noch nicht bestätigt:** Liste je Level im Archiv, `regeln.md`, letzter Abschnitt.

**Später gemeinsam**

- Beute der Tiere, sobald es Waffen gibt.
- Die Fledermäuse griffen beim Nutzer nie an, in Claudes Läufen schon – zurückgestellt, Ursache offen. Szene und Werte liegen in `entities/enemies/` und `data/enemies/bat*.tres`.
- Aus dem Konzept offen: Strafe beim Tod, Lärm lockt Gegner an, höchstens drei greifen zugleich an, Türen mit Schloss, Gamepad und eigene Tastenbelegung.
- Mehrspieler: Der Bienenschwarm zielt nach der Richtung des letzten Treffers, nicht nach dem Werfer.

## Archiv

Unter `docs/archiv/` liegt alles, was bis zum 24.12.2026 in dieser Datei stand, unverändert und nach Themen geteilt. Die Dateien sind groß: erst mit `grep -n` suchen, dann den Abschnitt lesen.

| Datei | Inhalt | Pflege |
| --- | --- | --- |
| `regeln.md` | alle Regeln, Festlegungen und Hinweise in voller Länge, mit Datum und Worten des Nutzers | lebt weiter: neue Festlegungen als Zeile |
| `code.md` | jede Meldung, Klasse, Szene und Werte-Datei mit Schaltern | lebt weiter: neue Zeilen und Nachträge |
| `schritte.md` | je Schritt Auftrag, Gebautes, Entscheidungen, Prüfliste, seit M18; auch der Ablauf für Level 3 – Mittelalter | wächst: je Schritt ein Abschnitt unten |
| `verlauf.md` | alte Stände, Übergaben, „Außer der Reihe“, Prüfungen, Dateien je Lieferung | abgeschlossen |
