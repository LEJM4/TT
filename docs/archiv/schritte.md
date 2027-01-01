# TimeTraveller – Archiv: Schritte

Was in jedem Schritt vorgeschlagen, entschieden und gebaut wurde, mit Prüfliste – seit M18, in der Reihenfolge der Zeit.

Aus der großen Stand-Datei vom 24.12.2026 unverändert übernommen. Verweise wie „siehe „Prüfungen““ meinen Abschnitte, die jetzt in einer der vier Archiv-Dateien stehen; `grep -rn "Überschrift" docs/archiv` findet sie.

**Diese Datei wächst:** Je fertigem Schritt kommt unten ein Abschnitt dazu – Auftrag, Gebautes, Entscheidungen, Prüfungen, Dateien, Prüfliste –, höchstens rund 8.000 Zeichen.

**Abschnitte in dieser Datei**

- Plan für M18 – Räume & Levelwechsel
- Vorschlag für M19 – Freischaltungen
- Plan für M20 – Menüs
- Vorschlag für M20b – Karte & Missionsfenster
- Gate G2 – Alles zusammen
- Plan nach Gate G2
- M21 – Spielverlauf
- Vorschlag für A4 – Kacheln & Räume
- A4a – Ebenen, Y-Sort & Höhle
- L1a – Logik der Steinzeit
- Blickrichtung (05.12.2026)
- Beute ins Inventar & Einblendung (05.12.2026)
- A4b – Natur-Grafiken der Steinzeit (10.12.2026)
- Vorschlag L1b – Tag & Nacht und Tiere der Steinzeit (10.12.2026)
- T1 – Tag & Nacht (10.12.2026)
- Vorschlag T2 – Wolf & Werwolf (10.12.2026)
- T2 – Wolf & Werwolf (10.12.2026)
- T3 – Bienen (11.12.2026)
- Vorschlag T4 – Ameisen (11.12.2026)
- T4 – Ameisen (11.12.2026)
- Vorschlag L1c – Gegner, NPCs & Boss der Steinzeit (11.12.2026)
- C1 – Ansturm & Wildschwein (12.12.2026)
- C3 – Affe & Fledermäuse (12.12.2026)
- Nachbesserung C1 & C3 (12.12.2026)
- Zweite Nachbesserung C1 – Endpunkt & Rückstoß (12.12.2026)
- C4 – Sippe (18.12.2026)
- N – NPC-Arten & Wegfindung (18.12.2026)
- Geheime Nebenmissionen (19.12.2026)
- Level 3 – Mittelalter: Ablauf des Nutzers (22.12.2026)
- A4b Teil 2 – Natur im Original (23.12.2026)
- A4c – Steinzeit eingerichtet (24.12.2026)
- L1d – Tipps des Bären (24.12.2026)
- L3a – Mittelalter, Teil 1: Das Dorf (24.12.2026)
- L3b – Mittelalter, Teil 2: Die Burg (24.12.2026)
- L3c – Mittelalter, Teil 3: Küche, König und Schatzkammer (24.12.2026)
- Z – Zeitkapsel ausbauen (25.12.2026)
- L2 – Antike: Vorschlag (25.12.2026)
- L2a – Antike, Teil 1: Die Hafenstadt (25.12.2026)
- L2b – Antike, Teil 2: Stadion und Tempel (25.12.2026)
- L2c – Antike, Teil 3: Die Überfahrt und der Zyklop (25.12.2026)
- Z2 – Werkbank, Händler und Heiltrank (25.12.2026)
- L4 – Industriezeit: Vorschlag (26.12.2026)
- L4a – Industriezeit, Teil 1: Die Stadt (26.12.2026)
- L4b – Industriezeit, Teil 2: Die Fabrik (26.12.2026)
- L4c – Industriezeit, Teil 3: Uhrturm und Taktgeber (26.12.2026)
- Laptop – Container für Claude Code (27.12.2026)
- Wettwerfen – 30 Sekunden und Abzug (27.12.2026)
- Mittelweg der Grafik und Prompts (27.12.2026)
- Neue Bilder vom Nutzer (28.12.2026)
- L5 – Zukunft: Vorschlag (28.12.2026)
- Mehr zum Selbermachen: 57 neue Prompts (28.12.2026)
- Samuraizeit: Vorschlag (28.12.2026)
- Cozy-Stil: Häuser, Licht und neue Prompts (28.12.2026)
- Admin-Modus und Prüfliste für alles (27.12.2026)

## Plan für M18 – Räume & Levelwechsel

Der Plan vom 22.11.2026 ist am selben Tag umgesetzt. Was abweicht oder dazukam, steht unter „Außer der Reihe“; wie es gebaut ist, unter „Räume, Levelwechsel und Zeitkapsel im Einzelnen (M18)“. Der Vorschlag steht im Plan-Dokument unter Phase 4.

Aus dem Plan, für später:

- Ein Porträt für das Gespräch der Zeitkapsel; ein eigener Ton für die Zeitreise (A3).
- Gegner in Räumen ohne Spielfigur anhalten; Musik je Raum (A3).
- Die Karte auf M mit den Räumen eines Levels (M20b, noch offen); die Zeitkarte mit allen Epochen statt des Gesprächs an der Zeitsteuerung (Phase 6); Lagerkiste, Werkbank und Händler in der Zeitkapsel.
- Offen für Phase 5: Steht die Zeitkapsel auch in Level 1? Laut Konzept hat Level 1 noch keine; bis dahin gilt dort die Regel „Abbruch beginnt das Level von vorn“, als Ausgang ginge `world/level_exit/`.
- Seit M20 bietet auch das Pausenmenü „Reise abbrechen“ an, mit derselben Frage wie an der Zeitkapsel.
- Mehrspieler: Eine Reise gilt für alle; jede Kamera folgt dem Raum ihrer Figur. Über Abschluss und Abbruch entscheidet später der Gastgeber.

## Vorschlag für M19 – Freischaltungen

Vorgelegt am 22.11.2026 nach dem Abschluss von M18, im Plan-Dokument unter Phase 4. Der Nutzer hat ihn mit „weiter“ angenommen; gebaut am selben Tag – wie, steht unter „Freischaltungen im Einzelnen (M19)“ –, getestet und fertig. Grundlage: der Freischaltplan im Konzept – Level 1 Schwert und Zerstören, Level 2 Fernkampf, Level 3 Dash und Schleichen, Level 4 Stun, Level 5 Unsichtbarkeit und Schnelligkeit – und der Fahrplan: „Eine Fähigkeit bleibt gesperrt, bis ihr Auslöser erreicht ist“.

- Was gesperrt sein kann: die Mechaniken aus dem Freischaltplan – Fernkampf, Dash, Schleichen, Stun, Unsichtbarkeit und Schnelligkeit. Laufen, Sprinten, Nahkampf, Zerstören, E und Inventar sind immer frei. Welche es gibt und was zu Beginn gesperrt ist, steht in einer Werte-Datei, mit Name und Symbol je Freischaltung.
- Gemerkt an einer Stelle: im Spielstand über `GameState`, wie alles andere im Kapsel- und Levelstand – Tod und Beenden behalten eine Freischaltung, ein Abbruch verwirft, was im Level dazukam, der Abschluss übernimmt es in die Zeitkapsel. Freischaltungen gelten für alle Spieler gemeinsam, sonst käme im Mehrspieler einer an einer Stelle nicht weiter.
- An der Figur: Ein neuer Baustein sperrt, was noch nicht frei ist – die Taste bewirkt dann nichts. Das HUD zeigt nur Freigeschaltetes: Gesperrte Fähigkeiten und das Geschoss-Feld erscheinen erst mit der Freischaltung.
- Drei Auslöser: ein Fundstück in der Welt – laut Konzept liegen Fähigkeits-Upgrades in der Welt, nicht im Laden –, die Belohnung einer Mission und eine Zeile im Gespräch. Jeder meldet nur, entschieden wird an der einen Stelle. Oben in der Mitte erscheint dann etwa „Neu: Dash“ mit der Taste.
- In der Testkammer: Nach F4 ist alles gesperrt außer dem Grundlegenden. Fernkampf, Dash, Stun und Unsichtbarkeit liegen als Fundstücke im Ostraum; Schleichen bringt der Jäger im Gespräch bei; Schnelligkeit ist die Belohnung der Mission im Testfeld. Pos1 schaltet im Debug-Build alles frei, wie im Konzept unter „Werkzeuge in der Kammer“ vorgesehen.
- Nicht in M19: Erfahrung, Stufen und der Fähigkeitsbaum mit seinen drei Zweigen – der Baum braucht ein Menü, das kommt mit M20; danach als eigener Schritt, zusammen mit den Ausbaustufen „länger, stärker, billiger“ und kleinen Verbesserungen wie mehr Leben oder Ausdauer.
- Abschaltbar: Ohne den neuen Baustein an der Figur ist alles frei wie bisher; ohne `GameState` gilt die Werte-Datei.
- Umsetzung, so gebaut: Freischaltungen als eigener Abschnitt `unlocks` in jedem Stand, neben `completed`; `GameState` mit `is_unlocked()` und `unlock()`; Meldungen im EventBus für „bitte freischalten“ und „freigeschaltet“; ein Fundstück unter `world/`, ein Feld für Freischaltungen an der Belohnung einer Mission und an `DialogLine`; `DebugKeys` bekommt Pos1. Die Kennungen der Freischaltungen sind englisch, etwa `ranged`, `dash`, `sneak`, `stun`, `invisibility`, `haste`.

## Plan für M20 – Menüs

Vorgeschlagen am 22.11.2026 nach dem Abschluss von M19; am selben Tag hat der Nutzer die Menüs genau vorgegeben – seine Vorgabe gilt, sie steht hier unter M20a. M20a ist am 22.11.2026 im neuen Chat danach gebaut, vom Nutzer getestet und fertig; wie es gebaut ist, steht unter „Menüs im Einzelnen (M20)“, was dabei entschieden wurde, unter „Außer der Reihe“. Grundlage außerdem: der Fahrplan – fertig, wenn „vom Hauptmenü ins Spiel, pausieren, Optionen ändern und zurück – ohne Fehler“ – und der Wunsch zur Kamera.

**M20a – Hauptmenü, Spielstände, Pause, Optionen und Kamera** (Vorgabe des Nutzers vom 22.11.2026)

- Hauptmenü, der erste Bildschirm nach dem Start, mit drei Punkten: „Start“ öffnet die Spielstand-Auswahl, „Optionen“ das Einstellungsmenü, „Beenden“ schließt das Spiel sofort, ohne Rückfrage.
- Spielstand-Auswahl über „Start“: genau drei Plätze. Ein leerer Platz zeigt „Neues Spiel“ – ein Klick beginnt dort ein neues Spiel. Ein belegter Platz zeigt den Fortschritt, etwa die aktuelle Epoche – das Level des Laufs oder die Zeitkapsel – und die Spielzeit; ein Klick lädt ihn und setzt das Spiel fort. Löschen nur hier, nicht im laufenden Spiel, und nur per Mausklick auf ein Lösch-Symbol am Platz – damit nichts versehentlich per Tastatur gelöscht wird; danach fragt ein Fenster „Spielstand wirklich unwiderruflich löschen?“ mit „Ja“ und „Nein“.
- Pausenmenü mit Esc im laufenden Spiel; im Einzelspiel friert die Welt ganz ein. Punkte: „Weiter“ schließt das Menü; „Optionen“ öffnet dasselbe Einstellungsmenü wie im Hauptmenü; „Reise abbrechen“ nur in einem Level, nicht in der Zeitkapsel – mit genau derselben Nachfrage wie an der Zeitkapsel; „Hauptmenü“ speichert und kehrt zum Startbildschirm zurück; „Spiel beenden“ speichert und schließt das Spiel.
- Optionen: Lautstärke für alles, Musik und Geräusche – hörbar erst ab A3 – und Vollbild; gespeichert in einer eigenen Datei, dazu ob die Missionsliste eingeklappt ist. Die Tastenbelegung wird nur angezeigt; ändern kommt später.
- Kamera nach dem Wunsch des Nutzers: Sie folgt immer der Figur – ohne Halt an Raum- und Levelrändern, ohne Gleiten beim Raumwechsel; Vorausschau zur Maus und weiches Nachgleiten bleiben. Außerhalb des Levels ist dann der dunkle Hintergrund zu sehen. Die Raumkamera aus M18 bleibt als Einstellung.

**Hinweise für den Bau, von Claude**

- Startszene: `levels/boot/boot.tscn` zeigt das Hauptmenü (`ui/menus/main_menu/`), statt gleich ins Spiel zu gehen. „Start“ führt zur Spielstand-Auswahl (`ui/menus/save_slots/`); ein Klick auf einen Platz macht ihn zum aktiven und ruft wie bisher `SceneManager.start_game()` auf, bei einem leeren `new_game()`.
- `SaveManager`: Plätze 1 bis 3 – `slot_1.json` bis `slot_3.json`, der bisherige Spielstand ist Platz 1 –; dazu der aktive Platz, eine Übersicht je Platz – Level des Laufs oder Zeitkapsel, Spielzeit, letzte Speicherung – und Löschen eines Platzes. Die Spielzeit zählt `GameState` mit und schreibt sie in den Spielstand; sie läuft nur im Spiel, nicht in Menüs und nicht bei Pause. Ältere Spielstände haben noch keine.
- F4 bleibt die Test-Taste im Debug-Build: Sie setzt den aktiven Platz zurück. Im fertigen Spiel löscht nur das Menü, wie seit M16 festgelegt.
- Pause: `get_tree().paused` nur im Einzelspiel; Menüs laufen mit `process_mode` „Always“. Esc öffnet das Pausenmenü nur, wenn kein Gespräch und kein Inventar offen ist – dort schließt Esc wie bisher. Sonst hängt nichts an der Pause; im Mehrspieler öffnet Esc später nur das Menü.
- „Reise abbrechen“ im Pausenmenü: dieselbe Nachfrage wie an der Zeitkapsel (`data/dialogs/time_capsule_abort.tres`), danach `level_leave_requested` wie bisher.
- Optionen: `user://options.cfg`; eine Klasse mit statischen Funktionen lädt und wendet an – kein neuer Autoload, also keine Änderung an `project.godot`. Die Missionsanzeige liest von dort, ob ihre Liste eingeklappt ist.
- Kamera: ein Wert für die Art in `CameraStats` und `data/player/camera.tres` – frei, Level, Raum –, Standard frei; der `RoomWatcher` bleibt.
- Alle Menüs: eine eigene Szene je Menü unter `ui/menus/`, Holz-Thema aus M11, mit Maus und Tastatur bedienbar – außer dem Löschen –; Texte ohne ß, unteres Anführungszeichen, Gedankenstrich und drei Punkte; sie melden `menu_changed`, damit die Figur stehen bleibt.

**M20b – Karte und Missionsfenster** – aus Claudes Vorschlag, in der Vorgabe des Nutzers nicht genannt; als eigener Schritt am 23.11.2026 nach dem Test von M20a vorgeschlagen, am 25.11.2026 gebaut und fertig, siehe „Vorschlag für M20b – Karte & Missionsfenster“: Karte auf M mit den besuchten Räumen des Levels, der Figur und der Zeitkapsel; ein Missionsfenster mit allen Missionen und ihren Beschreibungen.

Nicht in M20: Tastenbelegung ändern, Textgröße, Gamepad, der Fähigkeitsbaum mit Erfahrung und Stufen – ein eigener Schritt danach –, Ton (A3).

Mehrspieler: Jeder Spieler hat seine Menüs; angehalten wird nur im Einzelspiel.

## Vorschlag für M20b – Karte & Missionsfenster

Vorgelegt am 23.11.2026 nach dem Test von M20a, im Plan-Dokument unter Phase 4. Der Nutzer hat ihn am 25.11.2026 mit „weiter“ angenommen; gebaut am selben Tag im selben Chat – wie, steht unter „Karte und Missionen im Einzelnen (M20b)“, was dabei entschieden wurde, unter „Außer der Reihe“ –, vom Nutzer getestet und fertig. Grundlage: das Konzept – im Spiel „Inventar, Karte, Fähigkeiten, Missionen“ – und Claudes Vorschlag zu M20; die Vorgabe des Nutzers für M20a nannte Karte und Missionsfenster nicht.

- Ein Fenster auf M mit zwei Seiten, „Karte“ und „Missionen“: oben zwei Reiter, umschalten mit der Maus, mit A und D oder mit Pfeil links und rechts; M oder Esc schließt. Wie beim Inventar läuft die Welt weiter, nur die eigene Figur bleibt stehen. Holz-Thema der Menüs.
- Karte: die Räume des Levels von oben, so verkleinert, dass das ganze Level ins Fenster passt – jeder Raum eine Fläche mit Rand und Namen, der Raum der Figur hell. Zu sehen sind nur Räume, die schon betreten wurden. Darauf jede Spielfigur als Punkt mit ihrer Blickrichtung und die Zeitkapsel als kleines Bild; oben der Name des Levels. Ein Level ohne Räume, etwa die Zeitkapsel innen, zeigt seine ganze Fläche als einen Raum.
- Erkundet: Welche Räume betreten wurden, legt `GameState` im Levelstand ab, wie offene Truhen – Tod und Beenden behalten es, ein Abbruch verwirft, was im Lauf dazukam, der Abschluss übernimmt es für die nächste Reise in dieses Level. Es gilt für alle Spieler gemeinsam. Zum Testen deckt Pos1 im Debug-Build auch alle Räume auf.
- Missionen: alle angenommenen Missionen des Levels, Pflicht zuerst, dann Neben – je Titel, Beschreibung aus der Missionen-Datei, Ziele mit Fortschritt wie „Äste 1/2“ und Stand: läuft, bereit zur Abgabe, erfüllt. Nicht angenommene bleiben verborgen; viele Missionen blättert man mit Mausrad und Pfeiltasten. J klappt weiter nur die Liste unter den Herzen ein.
- Umsetzung: ein neues Menü `ui/menus/map_window/` als `MenuScreen`, eingehängt im `LevelFrame` und in der Testkammer. Die Karte zeichnet aus den Räumen der Gruppe „rooms“, den Figuren der Gruppe „players“ und der Zeitkapsel. Ein kleiner Baustein meldet jeden Raumwechsel aus `room_changed` an `GameState`, der ihn ablegt; der `MissionTracker` gibt in seiner Liste zusätzlich die Beschreibung mit.
- Abschaltbar: ohne das Fenster tut M nichts; ohne den Baustein zeigt die Karte nur den Raum, in dem die Figur gerade ist; ohne `MissionTracker` steht auf der Seite „Missionen“ „Hier gibt es keine Missionen.“
- Mehrspieler: Jeder Spieler hat sein Fenster und sieht alle Figuren; was erkundet ist, entscheidet `GameState` an einer Stelle.
- Nicht in M20b: Wände und Türen auf der Karte – das kommt mit den Kacheln (A4) –, Karten finden oder kaufen wie in Hollow Knight, eigene Markierungen, Schnellreise, die Zeitkarte mit allen Epochen (Phase 6), der Fähigkeitsbaum mit Erfahrung und Stufen (eigener Schritt danach).
- Danach: Gate G2 – alle Mechaniken laufen in der Testkammer zusammen, auch nach Speichern und Laden –, dann der Fähigkeitsbaum oder A4 – Kacheln & Räume vor Level 1.

## Gate G2 – Alles zusammen

Vorgelegt am 25.11.2026 nach dem Test von M20b, im Plan-Dokument unter Phase 4; vom Nutzer am selben Tag bestätigt („Ja das passt“). Gebaut am 28.11.2026 im neuen Chat, Test am selben Tag bestanden („Ja ich habe es probiert und es passt alles“) – Gate G2 ist bestanden. Grundlage: der Fahrplan – Gate G2 nach Phase 4: „Alle Mechaniken laufen in der Testkammer zusammen und überstehen Speichern und Laden“ – und die Testkammer im Konzept mit ihren Abschnitten und Werkzeugen.

- Eine Prüfung mit Aufräumen, keine neuen Mechaniken. Fehler sind beim Rundgang keine aufgefallen.
- Repo, erledigt: M20a und M20b liegen vollständig in `bdb7353` und `d4f273f`. `project.godot` ist alt – Hauptszene und Pixel-Snap stellt der Nutzer in Punkt 1 der Prüfliste ein.
- Wünsche des Nutzers, erledigt: kein Funkeln an der Zeitkapsel; keine Animation beim Speichern am Zeitanker, eine neue entsteht später gemeinsam; „Gespeichert“ bleibt. Die Sterne im Bild stecken nur im JPG, das Spiel zeigt die PNG ohne Sterne.
- Rundgang ohne Fenster, erledigt: fünf Läufe mit Beenden und Laden dazwischen, 218 Prüfpunkte, alle bestanden – siehe „Prüfungen“.
- Aufräumen, erledigt: Die sechs Skripte – `character_view.gd`, `prop_view.gd`, `one_shot_effect.gd`, `projectile_view.gd` (Ganzzahl-Teilung), `energy_orb.gd` (verdeckter Name `ratio`), `enemy.gd` (zwei Signale, die nur die Zustände senden) – sind sauber; im Bild ändert sich nichts.
- Zwei Test-Tasten, erledigt: Einfg Freiflug, Entf Unverwundbarkeit, nur im Debug-Build – neuer Baustein `DebugPowers` an der Spielfigur, Meldung `debug_power_requested`.
- Nicht in G2: ein Fass zum Zerstören und eigene Übungsstationen für die Fähigkeiten aus dem Konzept – sie kommen mit den Kacheln (A4) oder Level 1 –, der Fähigkeitsbaum, Ton.
- Danach: M21 – Spielverlauf, A4 – Kacheln & Räume und Level 1 – Steinzeit; der Fähigkeitsbaum nach Level 1 und vor Level 2 – siehe „Plan nach Gate G2“.

**Prüfliste G2** – bestanden am 28.11.2026 („Ja ich habe es probiert und es passt alles“). Beenden und Laden an drei Stellen (6, 10, 14). Vorher nicht Pos1 drücken, sonst ist alles frei. Bestanden ist G2, wenn alles ohne Fehler klappt.

1. Godot schließen, `g2_alles_zusammen.zip` nach `E:\GitHub\TT` entpacken, Godot öffnen. Projekt → Projekteinstellungen, oben „Erweiterte Einstellungen“ an: unter Anwendung → Ausführen die Hauptszene `res://levels/boot/boot.tscn`, unter Rendering → 2D „Snap 2D Transforms to Pixel“ an. Im Repo fehlen beide – `project.godot` diesmal mit committen.
2. F5, „Start“, einen leeren Platz wählen – oder Platz 1 mit dem roten Kreuz löschen. Die Zeitkapsel landet mit Staub; an ihr funkelt nichts, auch später nicht.
3. Zeitanker links oben, E: Die Kugel wird blau, kurz steht „Gespeichert“ darüber – kein Funkeln. Strg und Leertaste bewirken noch nichts.
4. Die Ausrüstung unter dem Anker aufsammeln, Tab, per Doppelklick Breitschwert, Bogen, Rüstung und Anhänger anlegen – sechs Herzen. Die Puppe schlagen; den Baum fällen – zwei Äste –, Kiste und Topf zerschlagen; der Stein bleibt heil.
5. Schamane: Antwort 2 – 5 Pfeile. Jäger: „Neu freigeschaltet: Schleichen“. Sammlerin: annehmen, dann die Äste abgeben – 5 Kunai. Strg schleicht jetzt.
6. Beenden und Laden: Ende, F5, „Start“, derselbe Platz. Die Figur steht am Zeitanker; Inventar, Ausrüstung, Stumpf, zerbrochene Kisten, der Schamane ohne Sprechblase, die erfüllte Mission und Schleichen sind wie vorher.
7. Durch den Durchgang in der rechten Wand in den Ostraum: die vier Schriftrollen mit E – Fernkampf, Dash, Stun, Unsichtbarkeit; die kleine Truhe dort öffnen. M zeigt Halle und Ostraum.
8. Interaktionsecke unten rechts: Holztür mit E, dahinter der Goldschlüssel; der Hebel öffnet sein Gittertor; die Druckplatte öffnet ihres, 2 s nach dem Verlassen geht es zu. Die große Truhe mit dem Schlüssel öffnen – „Mission erfüllt“.
9. Leertaste dasht. Rechtsklick wirft, das Mausrad wechselt Pfeil, Kunai, Shuriken und Dynamit; Dynamit sprengt einen Stein. 3 betäubt das bewegliche Ziel, 2 macht die Figur durchscheinend, 1 bleibt gesperrt.
10. Beenden und Laden wie in 6: Freischaltungen, offene Tür, umgelegter Hebel, offene Truhen und der verbrauchte Schlüssel bleiben.
11. Der Höhlenmensch bemerkt dich – „!“ – und schlägt zu; besiegen: Pflicht 2/2, Debug-Zeile „Zeitkapsel: bereit“ – sie funkelt nicht. Die Steinwerferin wirft Steine; besiegen.
12. Im roten Schadensfeld stehen bleiben, bis die Figur stirbt: Sie erwacht am Zeitanker mit vollem Leben, die Gegner stehen wieder, die Missionen bleiben erfüllt.
13. E an der Tür der Zeitkapsel, „Einsteigen“: innen. Am Kristall „Testfeld“, die drei Töpfe zerschlagen – „Neu freigeschaltet: Schnelligkeit“ –, mit der Zeitkapsel zurück.
14. Beenden und Laden: in der Zeitkapsel Ende; der Platz zeigt „Zeitkapsel“; fortsetzen, 1 macht schnell. Am Kristall „Testkammer“; dort Esc, „Reise abbrechen“, „Abbrechen“: zurück in der Zeitkapsel. Esc, „Hauptmenü“.
15. Test-Tasten: Einfg – oben „Test-Taste“ und „Freiflug an“, die Figur läuft durch Wände, auch nach F2 noch; Einfg schaltet aus. Entf – im Schadensfeld kein Schaden; Entf schaltet aus. Zum Test in `entities/player/player.tscn` den Knoten `DebugPowers` löschen: Einfg und Entf bewirken nichts, sonst läuft alles; Strg+Z, speichern.

## Plan nach Gate G2

Abgestimmt am 25.11.2026 nach dem Test von M20b. Der Nutzer wollte nach dem Testen das Spiel vorbereiten – „Levelfreischaltung nur nach dem Abschließen des vorherigen Level“, wann Fähigkeiten freigeschaltet werden – und hat gefragt, ob Level für Level samt Grafik entsteht oder die Grafik ans Ende kommt. Claude hat diese Reihenfolge vorgeschlagen, der Nutzer hat sie bestätigt („Ja das passt“). Jeder Schritt beginnt wie bisher mit einem kurzen Vorschlag; der Plan bleibt eine Richtlinie.

1. **Gate G2 – Alles zusammen** – siehe oben; gebaut am 28.11.2026 mit den Wünschen des Nutzers zu Animationen und Aussehen, am selben Tag bestanden.
2. **M21 – Spielverlauf** – vorgeschlagen und mit den Änderungen des Nutzers gebaut am 28.11.2026, am selben Tag bestanden, siehe „M21 – Spielverlauf“. Die fünf Epochen aus dem Konzept bekommen eine feste Reihenfolge: Steinzeit, Antike, Mittelalter, Industriezeit, Zukunft. Eine Epoche lässt sich erst wählen, wenn die vorige abgeschlossen ist; Testkammer und Testfeld bleiben zum Testen erreichbar. Der Freischaltplan kommt in eine Datei: welche Fähigkeit in welcher Epoche, durch Fundstück, Mission oder NPC – die Technik dafür gibt es seit M19. Dazu der Spielstart: Laut Konzept beginnt Level 1 ohne Zeitkapsel; M21 legt fest, wo ein neues Spiel beginnt und wann es die Zeitkapsel gibt. Die fünf Level sind dabei noch Platzhalter, damit sich die Kette schon durchspielen lässt. Die Zeitsteuerung braucht dafür mehr als drei Ziele – Zeitkarte oder Seiten im Gespräch.
3. **A4 – Kacheln & Räume** – Kachel-Sets mit Kollision und Räume, die der Nutzer im Editor malt (E3); ohne das geht kein echtes Level. Vorgeschlagen am 28.11.2026, siehe „Vorschlag für A4 – Kacheln & Räume“; am selben Tag geändert: Der Nutzer gestaltet die Level selbst, zuerst eine Einführung im neuen Chat.
4. **Level 1 – Steinzeit, komplett** – Karte, Gegner, NPCs, Missionen, Boss und Grafik, vom Start bis zum Ende durchspielbar; das ist Gate G3. Level 1 dauert am längsten, weil es die Vorlage für alle weiteren Level wird. Seine Module plant Claude, wenn es so weit ist.
5. **Fähigkeitsbaum** – Erfahrung und Stufen mit den drei Zweigen Kampf, Schleichen und Energie aus dem Konzept. Er kommt nach Level 1 und vor Level 2, weil er bestimmt, wie schwer die folgenden Level sein dürfen.
6. **Level 2 bis 5, je komplett** – Laut Konzept öffnet jede neue Mechanik auch Wege in alten Leveln; mit jedem neuen Level kommen deshalb ein paar Stellen in den alten dazu. Zwischendurch wird die Zeitkapsel ausgebaut: Lagerkiste, Werkbank, Händler, Zeitkarte.
7. **Feinschliff, Ton, Veröffentlichung** – A3 – Ton, verfeinerte Effekte, die Abstimmung des Schwierigkeitsgrads über alle Level, fertige Builds.
8. **Online-Mehrspieler** – wie von Anfang an geplant als letzte Phase.

Grafik kommt gleich mit jedem Level, nicht erst am Ende: Das Paket ist schon da, und seit A1 bringt jedes Modul sein Bild mit. Ein Level hängt an seinen Kacheln – Wege, Wände, Kollision, Sicht –; erst grau und später mit Grafik neu zu bauen wäre doppelte Arbeit. Erst mit Grafik zeigt sich, ob ein Level lesbar ist und Spaß macht. Ans Ende gehört nur, was das ganze Spiel betrifft: Ton, verfeinerte Effekte und die Abstimmung über alle Level. Eigene Grafiken statt Paket-Grafiken lassen sich jederzeit tauschen, weil die Bilder in Werte-Dateien stehen.

## M21 – Spielverlauf

Vorgeschlagen am 28.11.2026 nach dem Test von G2; der Nutzer hat den Vorschlag am selben Tag geändert und den Bau freigegeben: „Steinzeit: Freischaltung Dash, nur ausweichen von Gefahren; 2. Epoche: Freischaltung Schwertkampf / Nahkampf; 3. Epoche: Freischaltung Shuriken / Kunai → Fernkampf; 4. Epoche: Lähmung / Stun; 5. Epoche: Unsichtbarkeit“, als Missionen der Steinzeit „Sammle Beeren von den __büschen“, „Besorge Wasser für das Kühlsystem“ und eine dritte, noch offen, „Den Rest wie du gesagt hast“ und zur Zeitkapsel in Level 1: „Sie ist bei der Landung beschädigt, und die Pflichtmissionen der Steinzeit machen sie wieder flott. Erst danach gibt es die Lobby.“ Gebaut am selben Tag, geliefert als `m21_spielverlauf.zip`; Test am selben Tag bestanden („Ja alles getestet und es passt“).

Gebaut:

- Epochen: `data/world/epochs.tres` mit Bauplan `EpochSettings` und je Epoche `EpochInfo` – Kennung, Name, Name nach „nach“, Level, Freischaltungen –, dazu `test_levels`. Steinzeit `stone_age` Dash, Antike `antiquity` Nahkampf, Mittelalter `middle_ages` Fernkampf und Schleichen, Industriezeit `industrial_age` Stun, Zukunft `future` Unsichtbarkeit und Schnelligkeit.
- `GameState`: `is_level_open()` – die erste Epoche immer, jede weitere nach der vorigen, Testlevel nur im Debug-Build, alles andere immer, ohne Datei alles –, `get_epochs()`; `complete_level()` schaltet als Sicherheitsnetz die Mechaniken der Epoche leise frei (`unlocks_changed` mit `"epoch"`). Format Version 2; Version 1 lädt weiter und bekommt `melee` dazu (`UNLOCKS_BY_VERSION`).
- Nahkampf sperrbar: `melee` „Nahkampf“ (Linksklick) in `data/unlocks/unlocks.tres`, `UnlockGate.can_melee()`, die Spielfigur schlägt nur damit. Die Liste steht jetzt in der Reihenfolge der Epochen.
- Spielstart: `travel.tres` mit `start_level` `stone_age` und `prologue_scene`; „Neues Spiel“ zeigt den Prolog (`levels/prologue/`, Text in `data/story/prologue.tres`, Platzhalter), der am Ende `SceneManager.start_game()` ruft. Inventar und Ausrüstung beginnen leer.
- `SceneManager`: reist nur in offene Level; neues Spiel über den Prolog; Debug-Zeile „Ort: Prolog“.
- Steinzeit (`levels/stone_age/`): Lichtung 480 × 288 im Grün des Teichs; beschädigte Zeitkapsel mit eigenen Texten (`time_capsule_damaged.tres`, `time_capsule_repaired.tres`), daneben das Kühlsystem, ein Schild, die Dash-Rolle; drei Beerenbüsche; ein roter Dornenstreifen über die ganze Höhe – 10 Schaden alle 0,5 s, mit Dash ohne Schaden –; dahinter der Teich. Missionen in `data/missions/stone_age.tres`: „Sammle Beeren von den Büschen“ – 5 Beeren – und „Besorge Wasser für das Kühlsystem“ – Ereignis `coolant_water`.
- Platzhalter-Level Antike, Mittelalter, Industriezeit, Zukunft: je ein Raum 384 × 256 in eigener Bodenfarbe mit Zeitkapsel, Schild „Hier entsteht …“, den Rollen ihrer Mechaniken und der Pflichtmission „Die drei Töpfe“; in der Antike liegt das Katana, im Mittelalter je 10 Shuriken und Kunai.
- Neue Bausteine der Welt: `world/harvestable/` – `Harvestable`, E erntet über einen `LootDropper`, `uses`, `cooldown`, merkt sich die Ernte; fertig `berry_bush.tscn` und `water_spring.tscn` –, `world/deposit/` – `Deposit`, E gibt einen Gegenstand ab, je Stück `received`, ohne ihn Wackeln und Symbol; fertig `cooling_system.tscn` mit `MissionCue` –, `world/sign_post/` – `SignPost`, E zeigt ein Gespräch.
- Zeitreise-Fenster (`ui/menus/time_travel/`) im `LevelFrame`: geht auf mit `travel_window_requested` vom Kristall; ohne Fenster führt der Kristall das Gespräch wie vor M21.
- Pos1 legt im Debug-Build zusätzlich die Test-Gegenstände aus `data/loot/debug_items.tres` vor die Figur: 30 Pfeile, 10 Kunai, 10 Shuriken, 5 Dynamit, Katana.

Beim Bau entschieden – Abweichungen vom Vorschlag:

- „Den Rest wie du gesagt hast“: Schleichen bleibt im Mittelalter, Schnelligkeit in der Zukunft.
- Ein neues Spiel beginnt ohne Katana – der Nahkampf kommt erst in der Antike – und ohne Geschosse.
- Die Platzhalter tragen die Rollen ihrer Mechaniken. Vorgeschlagen war, dort nur über den Abschluss freizuschalten; in der Antike ließen sich die Töpfe ohne Nahkampf aber nicht zerschlagen.
- Aus „__büschen“ wurde „Büschen“; das Wort davor setzt der Nutzer ein, wenn er will. Die dritte Mission der Steinzeit fehlt noch.
- Zahlen: 5 Beeren aus drei Büschen à 2, 1 Wasser; die Quelle gibt immer wieder Wasser, mit 0,6 s Pause.
- Grafik aus dem Paket: Beerenbusch voll und leer, Teich, Fass leer und gefüllt als Kühlsystem, Holzschild, Beeren und Wasser als Symbole – siehe Grafik-Katalog. Die Dornen sind vorerst ein rotes Feld.

Abschaltbar, wie vorgesehen: ohne `epochs.tres` ist jedes Level offen; ohne `TimeTravelWindow` im `LevelFrame` gilt am Kristall das Gespräch; ohne `prologue_scene` geht es gleich los; ohne `Harvestable`, `Deposit` oder `SignPost` fehlt nur das Ding.

**Prüfliste M21** – bestanden am 28.11.2026 („Ja alles getestet und es passt“). Beenden und Laden in Punkt 12. Vorher nicht Pos1 drücken, außer in Punkt 14.

1. Godot schließen, `m21_spielverlauf.zip` nach `E:\GitHub\TT` entpacken, Godot öffnen. Projekt → Projekteinstellungen, „Erweiterte Einstellungen“ an: Anwendung → Ausführen → Hauptszene `res://levels/boot/boot.tscn`, Rendering → 2D → „Snap 2D Transforms to Pixel“ an. Beim Hochladen `project.godot` mit auswählen – im Repo fehlt es seit M1 –, dazu die `.uid`-Dateien, die Godot zu den acht neuen Skripten anlegt.
2. F5, „Start“, einen leeren Platz – oder einen mit dem roten Kreuz löschen. Der Prolog: Text auf Schwarz, unten der Hinweis. E, Leertaste und Klick blättern; blendet eine Seite noch ein, steht sie mit dem ersten Druck ganz da. Esc überspringt den Rest.
3. Steinzeit: Die Zeitkapsel landet auf einer grünen Lichtung. Tab – das Inventar ist leer, nichts angelegt. Linksklick schlägt nicht, Leertaste dasht nicht. Links oben die Missionen „Sammle Beeren von den Büschen“ und „Besorge Wasser für das Kühlsystem“.
4. E an der Tür der Zeitkapsel: „Die Zeitkapsel ist bei der Landung beschädigt …“, dann „Noch einmal von vorn beginnen?“ – „Weitermachen“.
5. Das Schild rechts der Zeitkapsel: zwei Zeilen, Sprecher „Schild“. Die Schriftrolle unter der Zeitkapsel: „Neu freigeschaltet: Dash (Leertaste)“.
6. Die drei Büsche oben: E an jedem – je 2 Beeren springen heraus, danach ist der Busch ohne Beeren, und E wirkt dort nicht mehr. Bei 5 Beeren „Mission erfüllt“.
7. Das Fass neben der Zeitkapsel ist das Kühlsystem: E ohne Wasser – es wackelt, darüber steht kurz das Wasser-Symbol.
8. Der rote Streifen rechts sind Dornen: Hindurchlaufen kostet Leben, mit Leertaste darüber dashen nicht. Dahinter der Teich: E – 1 Wasser springt heraus, nach kurzer Pause noch eins. Zurück, E am Fass: Es ist jetzt blau gefüllt, „Mission erfüllt“, die Debug-Zeile sagt „Zeitkapsel: bereit“.
9. E an der Zeitkapsel: „Die Zeitkapsel ist wieder flott. Einsteigen?“ – „Einsteigen“: innen in der Zeitkapsel.
10. E am Kristall: das Fenster „Zeitreise“ – Steinzeit „abgeschlossen“, Antike „offen“ und gewählt, Mittelalter bis Zukunft grau „erst nach …“, darunter „Zum Testen“ mit Testkammer und Testfeld. Die Pfeiltasten springen über die grauen Zeilen, ein Klick darauf tut nichts; Esc und „Hierbleiben“ schließen, ohne das Pausenmenü.
11. Kristall, Enter auf der Antike: ein Platzhalter mit Schild, Rolle und Katana. Linksklick schlägt erst nach der Rolle – „Nahkampf (Linksklick)“. Die drei Töpfe zerschlagen, mit der Zeitkapsel zurück: Im Fenster ist das Mittelalter offen.
12. Beenden und Laden: in der Zeitkapsel Ende, F5, „Start“ – der Platz zeigt „Zeitkapsel“ –, derselbe Platz: Dash und Nahkampf bleiben frei.
13. Mittelalter, Industriezeit und Zukunft: hinreisen und Bild auf, ohne die Rollen. Danach sind Fernkampf, Schleichen, Stun, Unsichtbarkeit und Schnelligkeit frei, und im Fenster stehen alle fünf auf „abgeschlossen“.
14. Im Fenster die Testkammer: Pos1 schaltet alles frei und legt Pfeile, Kunai, Shuriken, Dynamit und ein Katana vor die Figur. Bild ab: zurück in die Zeitkapsel.
15. F4 in der Zeitkapsel: neues Spiel mit Prolog, Esc. In der Steinzeit einen Busch abernten, dann Bild ab: Die Steinzeit beginnt von vorn – der Busch ist wieder voll, die Beeren sind weg, keine Lobby.
16. Gibt es noch einen Spielstand von vor M21 auf einem anderen Platz: Er lädt und behält den Nahkampf.

Der Vorschlag vom 28.11.2026, wie er vorgelegt wurde:

> Vorgelegt am 28.11.2026 nach dem Test von G2, im Plan-Dokument unter „Phasen 5 bis 8“; gebaut wird nach „weiter“ oder mit den Änderungen des Nutzers. Grundlage: der Plan nach Gate G2 vom 25.11.2026, die Festlegung „Levelfreischaltung“ – Wunsch des Nutzers: eine Epoche erst nach der vorigen – und das Konzept: „Epochen & Freischaltplan“, „Level 1 (Steinzeit) ist der Einstieg: nur Schwert, noch keine Zeitkapsel“, die Zeitkarte als Ausbau-Idee.
>
> Ziel: Das Spiel lässt sich vom Hauptmenü bis zur Zukunft durchspielen – noch mit Platzhaltern statt echter Level.
>
> - Fünf Epochen in fester Reihenfolge: Steinzeit, Antike, Mittelalter, Industriezeit, Zukunft. Sie stehen in einer neuen Werte-Datei `data/world/epochs.tres` – je Epoche Kennung, Name, Level und die Mechaniken, die dort frei werden. Das ist der Freischaltplan aus dem Konzept: Steinzeit Schwert und Zerstören – schon immer frei –, Antike Fernkampf, Mittelalter Dash und Schleichen, Industriezeit Stun, Zukunft Unsichtbarkeit und Schnelligkeit.
> - Offen ist eine Epoche, sobald die vorige abgeschlossen ist. Das entscheidet `GameState` an einer Stelle, aus den abgeschlossenen Leveln; im Spielstand kommt nichts Neues dazu.
> - Mechaniken einer Epoche: Im echten Level gibt es sie als Fundstück, Mission oder NPC, so wie das Level sie braucht; spätestens mit dem Abschluss der Epoche sind sie frei – als Sicherheitsnetz, damit die nächste Epoche nie an einer fehlenden Mechanik hängt. In den Platzhaltern ist der Abschluss der einzige Weg.
> - Fünf Platzhalter-Level: je ein Raum in eigener Bodenfarbe mit der Zeitkapsel, einem Schild „Hier entsteht die Antike“ und einer Pflichtmission – drei Töpfe zerschlagen. So lässt sich die Kette schon durchspielen; die echten Level ersetzen die Platzhalter später, eins nach dem anderen, ab Level 1 nach A4.
> - Spielstart: „Neues Spiel“ beginnt in der Steinzeit statt in der Testkammer, mit dem Katana und ohne Geschosse – die gibt es ab der Antike. Davor ein kurzer Prolog: ein paar Zeilen Text auf Schwarz, weiter mit E, Leertaste oder Klick, Esc überspringt. Den Text schreibt der Nutzer; bis dahin steht ein Platzhalter in einer Werte-Datei.
> - Zeitkapsel in Level 1: Laut Konzept gibt es dort „noch keine Zeitkapsel“, seit M18 steht sie aber in jedem Level am Landepunkt. Vorschlag: Sie steht auch in der Steinzeit, ist bei der Landung beschädigt, und die Pflichtmissionen machen sie wieder flott – erst dann gibt es die Lobby. Bis dahin beginnt ein Abbruch Level 1 von vorn, wie seit M18 gebaut; nur die Texte der Zeitkapsel sagen dort „beschädigt“.
> - Zeitreise-Fenster statt Gespräch: Der Kristall in der Zeitkapsel öffnet ein Fenster im Holz-Thema mit allen Epochen – abgeschlossen, offen oder gesperrt, grau mit „erst nach der Antike“. Testkammer und Testfeld stehen darunter, nur im Debug-Build. Damit fällt die Grenze von drei Antworten weg; die Zeitkarte mit Bild bleibt für Phase 6.
> - Zum Testen: Bild auf schließt ein Level sofort ab, so öffnet sich die nächste Epoche; Pos1 schaltet wie bisher alle Mechaniken frei und füllt im Debug-Build zusätzlich das Inventar mit Geschossen.
> - Abschaltbar: ohne `epochs.tres` sind alle Level offen wie bisher und ein neues Spiel beginnt im Startlevel aus `travel.tres`; ohne das Fenster bleibt das Gespräch am Kristall; ohne Prolog geht es gleich los.
> - Mehrspieler: Offene Epochen gelten für alle Spieler; jeder hat sein Fenster, gereist wird gemeinsam wie bisher.
> - Nicht in M21: echte Level, Kacheln und Bosse (A4, Level 1), Story-Texte außer dem Platzhalter des Prologs, die Zeitkarte mit Bild, der Fähigkeitsbaum.
> - Offene Entscheidungen für den Nutzer: die beschädigte Zeitkapsel in Level 1, der Prolog, der Startinhalt ohne Geschosse, Testkammer und Testfeld nur im Debug-Build – so vorgeschlagen; jede lässt sich ändern.

## Vorschlag für A4 – Kacheln & Räume

**Geändert am 28.11.2026:** Der Nutzer gestaltet die Level selbst und zieht auch andere Grafiken in Betracht. Zuerst erklärt ihm ein neuer Chat, was er beachten muss – erste Nachricht unter „Übergabe nach M21“. Was davon Claude baut, klärt sich dort; der Vorschlag unten bleibt als Vorlage.

Vorgelegt am 28.11.2026 nach dem Test von M21, im Plan-Dokument unter „Phasen 5 bis 8“; gebaut wird nach „weiter“ oder mit den Änderungen des Nutzers. Grundlage: der Grafik-Plan – A4 bringt „Kachel-Sets aus dem Paket als fertige Dateien; die Testkammer malt Boden, Wände und Blöcke selbst; Kollision aus Kacheln für echte Level; Anleitung zum Malen im Editor“, fertig, wenn die Testkammer Kacheln statt Farbflächen zeigt und ein gemalter Probe-Raum begehbar ist –, die Festlegung E3 – der Nutzer malt im Godot-Editor, Claude liefert Kachel-Sets mit Kollision und eine Anleitung – und die offenen Punkte, die seit M9 auf A4 warten: Zeichnen nach Höhe, Übergänge, `TilesetFloor.png` mit 417 Pixeln Höhe, Mauern auf der Karte.

Ziel: Echte Level lassen sich im Godot-Editor malen – mit Kollision, sauberen Übergängen und richtiger Reihenfolge beim Zeichnen.

- Kachel-Sets als Werte-Dateien unter `data/tiles/` (Godots `TileSet`): eins für die Steinzeit – Gras und Erde aus `TilesetFloor.png`, Felsen und Klippen aus `TilesetRelief.png`, Wasser mit Ufer aus `TilesetWater.png`, Büsche, Bäume und Steine aus `TilesetNature.png` –, eins für Innenräume – Boden und Mauern für Testkammer und Zeitkapsel. Von `TilesetFloor.png` gelten nur die vollen 16er-Zeilen.
- Kollision je Kachel auf der Ebene „world“: Mauern, Klippen, Felsen und Wasser halten Figuren und Geschosse auf, Gras und Wege nicht.
- Übergänge als Terrains: Mit dem Terrain-Pinsel setzt Godot Ränder und Ecken selbst – Gras zu Erde, Ufer, Klippenkanten.
- Räume mit drei Ebenen (`TileMapLayer`): Boden, Wände, Deko darüber. Ist nichts gemalt, bleibt ein Raum wie bisher – Farbfläche und Kollisionsrechtecke.
- Zeichnen nach Höhe (Y-Sort): Figuren, Dinge und hohe Kacheln – Bäume, Felsen – werden nach ihrem Fuß gezeichnet; die Figur läuft hinter einer Baumkrone vorbei, vor dem Stamm.
- Testkammer und Zeitkapsel: Boden und Mauern aus Kacheln, gefüllt per Code wie in E3 festgelegt – dort wird nichts von Hand gemalt.
- Probe-Raum: die Lichtung der Steinzeit aus M21, gemalt mit dem Kachel-Set der Steinzeit; ihre Dinge bleiben, wo sie sind. Claude legt einen ersten Entwurf an, der Nutzer malt nach der Anleitung weiter.
- Anleitung zum Malen im Editor, Schritt für Schritt in der README: Ebene wählen, Kachel oder Terrain wählen, malen, Kollision mit der Debug-Ansicht prüfen.
- Karte (M20b): zeigt die gemalten Mauern, nicht nur die Umrisse der Räume.
- Abschaltbar: ohne Kachel-Ebenen ist ein Raum wie vor A4; ohne Y-Sort zeichnet Godot wieder in der Reihenfolge der Knoten.
- Mehrspieler: Kacheln sind Teil der Level-Szene und bei allen Spielern gleich; es entscheidet nichts Neues.
- Nicht in A4: Wegfindung der Gegner um Hindernisse – mit Level 1 –, animierte Kacheln wie Wasser in Bewegung, das ganze Level 1.
- Offene Entscheidung für den Nutzer: Wer malt die Lichtung zu Ende? Vorschlag: Claude legt den Entwurf an, der Nutzer malt nach – so lernt er das Malen an einem echten Raum.

## A4a – Ebenen, Y-Sort & Höhle

Fertig am 03.12.2026: mit der Prüfliste L1a getestet, mit deren Nachbesserung bestanden („Alles passt perfekt“).

Gebaut am 29.11.2026 nach der Einführung ins Level-Bauen. Vorgabe des Nutzers: „es gibt die normale Karte“ – „auf der Karte wird es eine Höhle geben -> wenn der Spieler diese betritt -> wechsel zur Höhle“ – „Ansonsten würde ich ein Y-Sort generell machen“; dazu seine Liste der Objekte und die drei Quests der Steinzeit, siehe „Außer der Reihe“ vom 29.11.2026; „Richte mir nur die Layer ein und alles was du denkst was wichtig ist, ICH erstelle dann den Rest -> also die Anordnung -> was wo hinkommt“. Die Grafiken nennt er als Nächstes. Geliefert als `a4_ebenen_hoehle.zip`; im Test.

Gebaut:

- Zeichnen nach Höhe: Im LevelFrame sortieren `LevelFrame`, `LootSpawner`, `PlayerSpawner` und `ProjectileSpawner` nach Höhe. In der Steinzeit haben Wurzel und Räume Y-Sort an, in der Testkammer Wurzel, `Rooms`, die drei Räume, `InteractionCorner`, `DestructibleField`, `StartItems` und die Spawner. Die übrigen Level zeichnen weiter in der Reihenfolge der Knoten, bis sie Y-Sort anschalten.
- Zeichenebenen: `Room` malt seinen Boden auf eigener Ebene -20 (`Room.FLOOR_Z_INDEX`), die Testkammer ihren Boden ebenso – mit `draw_floor` liegt die Farbe unter gemalten Kacheln. Flach auf -5: Druckplatte, Schadensfeld, Teich der Quelle, der Schadensstreifen der Testkammer, die Dornen der Steinzeit, die Platzhalter der Durchgänge.
- Steinzeit: die Ebenen `Ground`, `Details`, `Objects`, `Objects2`, `Overhead` mit dem neuen Kachel-Set `data/tiles/stone_age.tres` – 16 × 16, Physik-Ebene 0 auf `world`, Physik-Ebene 1 auf `water`, noch ohne Bilder. Die Lichtung bleibt mit allem, was M21 gebaut hat. Neuer Raum `Cave` „Höhle“ bei (0, 2048), 480 × 288, Gebiet „cave“, dunkler Boden und Platzhalter-Wände. Durchgänge: `Clearing/CaveEntrance` oben links bei (48, 24) – wer aus der Höhle kommt, steht bei (48, 48) –, `Cave/CaveExit` unten in der Mitte – Ankunft 32 Pixel darüber.
- Durchgang `world/passage/` (`Passage`): ein `Area2D`, das nach `player` sucht; darunter legt man eine `CollisionShape2D` als Feld. `target` zeigt auf den Durchgang der anderen Seite, `arrival_offset` ist der eigene Ankunftspunkt, `show_placeholder` blendet das dunkle Feld aus. Er meldet `teleport_requested`.
- `entities/player/player_teleporter.tscn` (`PlayerTeleporter`) im LevelFrame und in der Testkammer: blendet aus – Bildebene 115, Dauer aus `travel.tres` –, versetzt die Figur, blendet ein; meldet dabei `menu_changed`, danach `player_teleported`; fängt in der Überblendung Esc ab und nimmt dieselbe Figur 0,5 s lang nicht wieder an.
- EventBus: `teleport_requested`, `player_teleported`. Die Kamera springt mit. Die Karte zeigt nur das Gebiet der Figur (`Room.map_area`).
- Wasser: Kollisions-Ebene 8 `water`. Maske der Spielfigur 133 – `world`, `enemy`, `water` –, der Gegner 135, `blocking_mask` des `LootSpawner` 133. Geschosse und Blicke suchen weiter nur `world`.
- Wasserstelle `world/harvestable/water_source.tscn`: unsichtbar, E schöpft 1 Wasser, immer wieder mit 0,6 s Pause; ihr Ort liegt an Land, das Feld reicht 32 × 24 Pixel.
- Testkammer: oben rechts im Ostraum der Durchgang `CaveEntrance` in die Testhöhle `TestCave` „Testhöhle“ bei (960, 1024), 320 × 192, Gebiet „cave“, zurück über `CaveExit`.

Beim Bau entschieden:

- Die Höhle liegt in derselben Szene statt in einer eigenen: So bleiben Lauf, Missionen, Zeitanker und Spielstand ohne neuen Code beim Level; ein Wechsel der Szene hätte den Lauf der Steinzeit beendet.
- Ebenen für das ganze Level statt je Raum, mit `Objects2` für Überlappungen – so malt der Nutzer über Raumgrenzen hinweg.
- Wasser als eigene Ebene, damit Pfeile über Flüsse fliegen und Gegner hinübersehen.
- Der Boden der Räume liegt unter den Kacheln: `draw_floor` darf anbleiben, bis alles gemalt ist.
- Die Wasserstelle für „Wasser holen“ gleich mit, weil Fluss und See Kacheln sind; die übrigen Missionen kommen nach den Grafiken.

Abschaltbar: ohne Y-Sort zeichnet Godot wieder in der Reihenfolge der Knoten; ohne `PlayerTeleporter` führen Durchgänge nirgends hin; ohne `Passage` ist der Weg zu; ohne `map_area` zeigt die Karte alle Räume; ohne Kachel-Ebenen bleibt ein Raum, wie er war.

Mehrspieler: Jede Figur geht für sich durch einen Durchgang; die Überblendung ist nur auf dem eigenen Bild; über den Ort entscheidet später der Gastgeber.

Nicht in A4a: Bilder, Kollision und Sortierpunkte der Kacheln – mit den Grafiken des Nutzers –, die Missionen der Steinzeit, Mauern auf der Karte, Wegfindung der Gegner.

**Prüfliste A4a** – geliefert als `a4_ebenen_hoehle.zip`; nicht getrennt getestet, mit L1a bestanden am 03.12.2026. Beenden und Laden in Punkt 7. Vorher nicht Pos1 drücken, außer in der Testkammer.

1. Godot schließen, `a4_ebenen_hoehle.zip` nach `E:\GitHub\TT` entpacken – vorhandene Dateien ersetzen –, Godot öffnen. Projekt → Projekteinstellungen, „Erweiterte Einstellungen“ an: Allgemein → Ebenennamen → 2D-Physik: Ebene 8 „water“. Prüfen wie bei M21: Anwendung → Ausführen → Hauptszene `res://levels/boot/boot.tscn`, Rendering → 2D → „Snap 2D Transforms to Pixel“ an. Beim Hochladen `project.godot` mit auswählen – im Repo fehlt es seit M1 – und die `.uid`-Dateien von `passage.gd` und `player_teleporter.gd`.
2. F5, „Start“, ein leerer Platz, Esc überspringt den Prolog. Steinzeit wie bisher: grüne Lichtung, die Zeitkapsel landet. Oben links liegt ein dunkles Feld – der Eingang der Höhle.
3. Hinter der Zeitkapsel vorbeigehen: Steht die Figur dahinter, verdeckt die Kapsel sie; davor steht die Figur vorn. Durch die Dornen laufen: Die Figur liegt über dem roten Feld, nicht darunter.
4. In das dunkle Feld oben links laufen: Das Bild blendet aus und ein, die Figur steht in der Höhle – dunkler Boden, graue Wände, unten ein dunkles Feld. Während der Überblendung bewegt sie sich nicht, und Esc öffnet kein Pausenmenü.
5. M: Die Karte zeigt nur die Höhle, oben „Steinzeit - Höhle“, ohne Zeitkapsel. M schließen.
6. In das dunkle Feld unten laufen: zurück in der Lichtung, unter dem Eingang. M: nur die Lichtung, mit der Zeitkapsel.
7. Noch einmal in die Höhle, dort Ende. F5, „Start“, derselbe Platz: Es geht vor der Zeitkapsel weiter – die Höhle ist ein Ort im Level, kein Speicherpunkt.
8. Beide Missionen wie bisher erfüllen und einsteigen: innen in der Zeitkapsel – die Steinzeit läuft wie mit M21.
9. Im Zeitreise-Fenster die Testkammer, Pos1. Hinter die Krone des Baums unten links laufen: Die Figur verschwindet dahinter, davor steht sie vorn. Auf eine Druckplatte unten rechts stellen: Die Figur steht darauf.
10. Testkammer, Ostraum – rechts durch die Wand –: oben rechts ins dunkle Feld, die Testhöhle; unten durchs dunkle Feld zurück.
11. Bild ab, im Fenster das Testfeld: Boden, Wände, Töpfe und Zeitkapsel wie bisher.

Danach, so vorgeschlagen:

1. Grafiken: Der Nutzer nennt, was er hinzufügt und wo es liegt. Claude prüft Lizenz, Maße und Raster, trägt alles in den Grafik-Katalog ein, legt die Bilder als Quellen ins Kachel-Set der Steinzeit – mit Kollision auf `world` oder `water` und Sortierpunkten für hohe Dinge – und macht Skins für die Szenen-Dinge: Beerenbusch, Bienenstock, große Eiche, Zeichen an der Höhlenwand. Dann ordnet der Nutzer die Karte an.
2. Missionen der Steinzeit nach der Vorgabe vom 29.11.2026: Wasser holen am Fluss oder See – die Wasserstelle gibt es schon –; Proviant mit Beeren und Honig – neu der Honig und eine Honig-Quelle –; das Rätsel an der Höhlenwand – drei Zeichen, Dash gegen die große Eiche, eine kurze Sequenz, ein Tier, das zur Zeitkapsel begleitet. Jede neue Mechanik zuerst in der Testkammer. Offen für den Nutzer, fällig vor diesem Schritt: welches Tier, wie der Fluss überquert wird, ob das Rätsel Pflicht ist, was die Sequenz zeigt.

## L1a – Logik der Steinzeit

Fertig am 03.12.2026: nach dem Test des Nutzers nachgebessert, Test der Nachbesserung bestanden („Alles passt perfekt“). Was sich mit der Nachbesserung geändert hat, steht unten unter „Nachbesserung“; die Beschreibung davor ist der Stand vom 02.12.2026.

Gebaut am 02.12.2026, vorgezogen vor die Grafiken. Vorgabe des Nutzers: „Ich möchte deshalb dass du weiter mit der Logik erstmal machst (und die Karte und die anderen Grafiken mache ich später)“ – „es müssen Keine Teils als hintergrund und keine Bäume usw. da sein. Sondern nur das nötigste um die Missionen zu erfüllen“; dazu seine Skizze und sein Level-Plan, siehe „Außer der Reihe“ vom 02.12.2026. Geliefert als `l1a_steinzeit_logik.zip` zusammen mit A4a; im Test.

**Vorlage des Nutzers (02.12.2026)** – sein Level-Plan als PDF „1. Tutorial - Kreidezeit“ und eine Skizze der Karte, beides nur im Chat geteilt, hier aufgehoben:

- Figuren: Hauptcharakter; Begleiter (Bär) – „begleitet den Spieler durch die Zeit, gibt Tipps und Hinweise“; ein zweiter Begleiter, ohne Namen; Bienen; Wolf; Ameisen. Gegner: im Plan noch leer – „kurze Beschreibung / was für eine Art von Attacke“.
- Quests: 1. Wasser holen – am Fluss möglich, am See möglich; 2. Proviant / Essen besorgen – Beeren sammeln, Honig sammeln; 3. Löse das Rätsel an der Höhlenwand.
- Rätsel: Zeichen 1 – im Plan noch „Spieler muss den Fluss überqueren“, laut Nutzer gilt: Pilze und Eiche; Zeichen 2 – „den großen Baum 2 mal an dashen“, laut Nutzer gilt: zweimal E von vorn; Zeichen 3 – „großer Baum Tier und Spieler stehen sich gegenüber“. Dann: Höhle verlassen, zur großen Eiche, zweimal frontal mit ihr interagieren – Blätter fallen –, Sequenz, das Tier erscheint und begleitet den Spieler zur Kapsel.
- Ort und Objekte: Baum 1 bis 4, Baumstumpf, Baumstamm, Busch mit und ohne Beeren, Äste (5x), Vegetation – Pilze, Farne, Gräser klein und groß, Sträucher, Schilf –, Stein (groß), Steine (5x); noch fehlend: Tierknochen bzw. Schädel, Tierfell, Spuren auf dem Boden. Karten: die normale Karte und die Höhle. „Besonderheit im Level: nur Dash“, „nichts weiter“. Ablauf: im Plan noch leer.
- Skizze: eine quadratische Karte; oben links „Pilze + große Eiche“; ein Fluss schräg von oben Mitte nach rechts Mitte, „Fluss als Grenze“; dahinter oben rechts „Zone des Wolfes“; in der Mitte die Zeitkapsel; unten links „Höhle“; unten rechts ein großer runder „See“, der über den Rand reicht.


Gebaut:

- Karte als Platzhalter nach der Skizze: der Raum `Clearing` „Lichtung“ mit 960 × 960 Pixeln – 60 × 60 Kacheln –, Wände rundum; die Zeitkapsel in der Mitte bei (480, 480) mit Kühlsystem, Schild, Schriftrolle für den Dash und einem Dornenstreifen darunter zum Ausprobieren des Dash; oben links die große Eiche bei (176, 200) mit roten Pilzen; unten links ein Fels mit dem Eingang der Höhle bei (144, 828); unten rechts der See, ein Kreis mit 136 Pixeln Halbmesser um (800, 800); schräg oben rechts der Fluss von (480, 0) bis (960, 480), dahinter die leere Zone des Wolfes, mittendrin die Furt bei (712, 232). Fluss und See liegen unter `Clearing/Water` auf der Ebene `water`, die Furt ohne Kollision.
- Missionen in `data/missions/stone_age.tres`, alle Pflicht, alle mit dem Level: `coolant` „Besorge Wasser für das Kühlsystem“ – wie M21, das Wasser jetzt vom Fluss oder See –; `provisions` „Besorge Proviant“ – „Beeren“ 5 und „Honig“ 1 tragen, nichts wird abgegeben –; `cave_riddle` „Löse das Rätsel an der Höhlenwand“ – „Zeichen gedeutet“ 3 (`cave_sign_read`), „Rätsel gelöst“ 1 (`cave_riddle_solved`), „Zurück zur Zeitkapsel“ 1 (`companion_at_capsule`). Aus `berries` wurde `provisions`.
- Wasser: vier Wasserstellen aus A4a, zwei am Fluss, zwei am See. Der Teich aus M21 fällt weg; `water_spring.tscn` bleibt liegen.
- Proviant: vier Beerenbüsche, je 2 Beeren; der Bienenstock `world/harvestable/beehive.tscn` – seit T3 `world/beehive/beehive.tscn` – bei (344, 760) – E erntet einmal 1 Honig (`data/items/honey.tres`, Bild `Items/Food/Honey.png`, Beute `data/loot/beehive.tres`).
- Zeichen an der Höhlenwand `world/cave_sign/` (`CaveSign`, erbt `SignPost`): E zeigt einen Text mit dem Sprecher „Höhlenwand“; nach dem ersten Lesen meldet es `cave_sign_read`, gemerkt mit `Persistent`. In der Höhle `CaveSign1` bis `CaveSign3` an der Nordwand.
- Große Eiche `world/great_oak/` (`GreatOak`): Stamm auf `world`, Krone auf Zeichenebene 10, E nur aus dem Feld `FrontZone` vor dem Stamm. Vor den Zeichen zeigt E nur „Eine mächtige alte Eiche. …“; danach zählt sie: einmal Blätter, beim zweiten Mal viele Blätter, die Figur steht still, nach 1,2 s meldet sie `cave_riddle_solved` und bittet um den Bären – er erscheint hinter ihr (`AppearPoint`). Erwacht gemerkt mit `Persistent`.
- Begleiter `entities/companions/`: `Companion` folgt seiner Figur, holt auf, springt mit durch Durchgänge und neben sie, wenn er festhängt; beim ersten Erscheinen stellt er sich auf ihrer Höhe neben sie, beide sehen sich an, und das Dialogfenster zeigt seine Begrüßung – bis dahin steht die Figur still. Der Bär `bear.tscn` mit `data/companions/bear.tres` und der Begrüßung „Brumm! …“. `CompanionSpawner` im LevelFrame und in der Testkammer. Die Liste aller Begleiter: `data/companions/companions.tres` (`CompanionSettings`, `CompanionInfo`).
- `GameState`: neuer Eintrag `companions` im Stand; `has_companion`, `get_companions`, `join_companion`, `get_companion_info`; Hinweis „Neuer Begleiter“ mit dem Namen. Version des Formats bleibt 2 – alte Spielstände laden ohne Begleiter.
- EventBus: `companion_join_requested`, `companion_joined`.
- Bausteine für alle: `components/mission_condition/` (`MissionCondition`) – ein Ding fragt, ob ein Missionsziel erfüllt ist; `world/mission_area/` (`MissionArea`) – eine Fläche meldet ein Ereignis, wenn jemand sie betritt, auf Wunsch erst nach einer Bedingung. An der Zeitkapsel `CapsuleArrival`: Maske 9, Gruppe „companions“, Bedingung „Rätsel gelöst“.
- Testkammer: Eiche und Bienenstock im Ostraum, ein Zeichen in der Testhöhle, `CapsuleArrival` an der Zeitkapsel, Nebenmission „Das Rätsel der Eiche“ mit 1 Zeichen.
- Texte: das Schild der Steinzeit nennt die drei Missionen.

Beim Bau entschieden:

- „Bär ab jetzt überall“ als eigener Eintrag `companions` im Stand, nicht als Freischaltung: Begleiter sind keine Mechanik der Figur, und Pos1 schaltet sie nicht frei.
- Der Bär folgt der Figur mit der kleinsten Nummer; beim Anschließen der, die angeklopft hat.
- Er steht niemandem im Weg (Ebene 9) und springt neben die Figur, statt einen Weg zu suchen – Wegfindung gibt es im Projekt noch nicht.
- „Stehen sich gegenüber“: Der Bär stellt sich 26 Pixel neben die Figur, auf ihre Höhe, und blickt sie an; die Figur blickt im Gespräch zu ihm.
- Die Reihenfolge des Rätsels hält die Welt: Die Eiche lauscht erst nach den Zeichen, der Bär zählt an der Zeitkapsel erst nach „Rätsel gelöst“. Die Missionsliste zeigt nur „Zeichen gedeutet“, „Rätsel gelöst“ und „Zurück zur Zeitkapsel“.
- Der Bär hat noch kein Bild: Das Paket hat einen Bären (`Actor/Monster/Bear/`), aber mit anderer Reihenfolge der Blickrichtungen; das Bild kommt mit den Grafiken des Nutzers.
- Die Dornen aus M21 bleiben als Gefahr zum Ausprobieren des Dash – „Besonderheit im Level: nur Dash“.
- „Kreidezeit“ im Titel des Plans: Es bleibt die Steinzeit, bis der Nutzer etwas anderes sagt.

Abschaltbar: ohne `CompanionSpawner` erscheint kein Begleiter, `GameState` merkt ihn trotzdem; ohne Eiche oder Zeichen lässt sich das Rätsel nicht lösen; ohne `Condition` an der Eiche lauscht sie sofort, an `CapsuleArrival` zählt der Bär sofort; ohne `MissionArea` zählt „Zurück zur Zeitkapsel“ nie.

Mehrspieler: Ob sich ein Begleiter anschließt, entscheidet nur `GameState`; erzeugt wird er nur im `CompanionSpawner`. Die Eiche hält nur die Figur an, die angeklopft hat; ihr E zeigt sich, solange irgendeine Figur vor ihr steht.

Nicht in L1a: Bilder – Karte, Bär, Eiche, Bienenstock, Zeichen –, Wolf, Bienen, Ameisen, der zweite Begleiter, Tipps des Bären, Gegner und NPCs der Steinzeit, ein Boss.

**Prüfliste L1a** – geliefert als `l1a_steinzeit_logik.zip`, mit A4a; getestet am 03.12.2026, fünf Punkte nachgebessert. Beenden und Laden in Punkt 10. Vorher nicht Pos1 drücken, außer in der Testkammer.

1. Godot schließen. Hast du `levels/stone_age/stone_age.tscn` seit A4a selbst geändert, vorher Bescheid geben – das ZIP ersetzt sie. `l1a_steinzeit_logik.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen, Godot öffnen. Projekt → Projekteinstellungen, „Erweiterte Einstellungen“ an: Allgemein → Ebenennamen → 2D-Physik, Ebene 8 „water“, Ebene 9 „companion“. Prüfen: Anwendung → Ausführen → Hauptszene `res://levels/boot/boot.tscn`, Rendering → 2D → „Snap 2D Transforms to Pixel“ an.
2. F5, „Start“, ein leerer Platz, Esc überspringt den Prolog. Die Zeitkapsel landet mitten auf einer großen grünen Fläche. Links oben drei Missionen: Wasser, Proviant mit Beeren 0/5 und Honig 0/1, Rätsel mit drei Zielen.
3. Hinter der Zeitkapsel vorbei: Dahinter verdeckt sie die Figur, davor steht die Figur vorn. Die Schriftrolle darunter aufnehmen, über den roten Streifen dashen.
4. Nach rechts oben zum Fluss, E am Ufer: Wasser springt heraus, aufsammeln. E am Fass rechts der Zeitkapsel: „Mission erfüllt“. Unten rechts am See geht E genauso.
5. Am Fluss die helle Stelle mit Steinen: hindurch auf die andere Seite und zurück. Daneben hält das Wasser auf, auch mit Dash.
6. Drei Beerenbüsche abernten – zwei links oben, zwei links unten der Zeitkapsel –, dann der gelbe Bienenstock unten links: Honig. „Proviant“ erfüllt; am Bienenstock danach kein E.
7. Die Eiche oben links: Von der Seite kein E; von vorn ein Text, sonst nichts. Hinter die Krone gehen: Sie liegt über der Figur.
8. Unten links in das dunkle Feld unter dem Fels: Überblendung, die Höhle. M zeigt nur die Höhle. Die drei orangen Zeichen an der Wand mit E lesen: „Zeichen gedeutet“ zählt 1/3 bis 3/3, ein Zeichen zweimal zählt einmal.
9. Zurück zur Eiche, von vorn E: Blätter fallen. Noch einmal E: viele Blätter, die Figur steht still, der Bär – ein braunes Feld mit weißem Punkt – kommt hinter der Eiche hervor und stellt sich neben die Figur; „Neuer Begleiter: Bär“, „Brumm! …“, die Figur blickt zu ihm. E schließt.
10. Herumlaufen, sprinten, dashen: Der Bär folgt, durch die Höhle mit, und hält dich nicht auf. Zurück zur Zeitkapsel: „Rätsel“ erfüllt, die Zeitkapsel ist bereit. Ende, F5, „Start“, derselbe Platz: Figur und Bär an der Zeitkapsel; die Eiche hat kein E mehr.
11. Einsteigen: Der Bär ist auch in der Zeitkapsel; im Zeitreise-Fenster in die Antike – er ist dabei. Bild ab zurück.
12. Testkammer im Zeitreise-Fenster: Im Ostraum – rechts durch die Wand – Eiche und Bienenstock, oben rechts die Testhöhle mit einem Zeichen; die Nebenmission „Das Rätsel der Eiche“ läuft wie in der Steinzeit. Wer die Testkammer abschließt, hat den Bären danach im Spielstand. Testfeld: läuft wie bisher.

Danach, so vorgeschlagen:

1. Grafiken: Der Nutzer nennt, was er hinzufügt und wo es liegt. Claude prüft Lizenz, Maße und Raster, trägt alles in den Grafik-Katalog ein, legt die Bilder ins Kachel-Set der Steinzeit – mit Kollision auf `world` oder `water` und Sortierpunkten – und macht Skins für Bär, Eiche, Bienenstock und Zeichen. Dann ordnet der Nutzer die Karte an und löscht die Platzhalter `Clearing/Water`, `Clearing/CaveRock` und `Clearing/Mushrooms`.
2. Wolf, Bienen, Ameisen, der zweite Begleiter und die Tipps des Bären, sobald der Nutzer sie beschreibt – jede Mechanik zuerst in der Testkammer.

**Nachbesserung (03.12.2026)**

Ergebnis der Prüfliste L1a vom Nutzer, im neuen Chat: „Wasser soll überall geschöpft werden können (also egal an welcher stelle des Flusses oder sees)“; „Spieler hat zu Beginn keine Fähigkeiten (1,2,3 -> bekommt er erst später)“; „Spieler kann nicht schlagen (erst ab dem ersten Level)“ – „Spieler hat nur den Dash“; Eiche: „Spieler soll nur einmal "E" drücken müssen“ – „er kann erst mit der Eiche interagieren, nachdem er einmal in der Höhle war“ – „aktuell funktioniert es noch nicht“; „Minimap (komplett raus)“. Zu den übrigen Punkten – auch denen von A4a – nichts.

Ursachen, im echten Ablauf mit Tastendrücken nachgestellt:

- Wasser gab es nur an vier unsichtbaren Wasserstellen, je 32 × 24 Pixel.
- Fähigkeiten und Schlag: In einem neuen Spiel ist beides gesperrt, die Fähigkeiten-Leiste unsichtbar – so seit M19 und M21. Gesehen hat der Nutzer es in einem Spielstand mit Freischaltungen; die gelten für den ganzen Spielstand, nach dem Abschluss der Testkammer mit Pos1 also auch in der Steinzeit.
- Eiche: Sie lauschte erst nach allen drei gedeuteten Zeichen und brauchte zwei E; vorher zeigte E nur ihren Text. Im Ablauf ging das – vermutlich hat beim Nutzer ein Zeichen gefehlt oder ein E nicht gereicht.

Gebaut:

- Wasser am ganzen Ufer: neuer Baustein `world/harvestable/water_shore.gd` und `.tscn` (`WaterShore`, erbt `Harvestable`). Ein Knoten je Level; beim Start sucht er alles Wasser – jeden Körper auf Kollisions-Ebene 8 `water` und jede Kachel mit Kollision auf einer Physik-Ebene, die auf `water` liegt – und legt die Formen in sein `Interactable`. Der Suchkreis des `Interactor` der Figur reicht 16 Pixel weit, also ins Wasser: Wo die Figur am Ufer steht, zeigt sich E. E schöpft 1 Wasser, es springt dort heraus, wo die Figur steht, und landet an Land; immer wieder, mit 0,6 s Pause. In der Steinzeit `WaterShore` unter der Wurzel statt `RiverWaterA`, `RiverWaterB`, `LakeWaterA`, `LakeWaterB`; `water_source.tscn` ist gelöscht. In der Testkammer ein Teich `TestPond` (32 × 24 auf `water`, blau) im Ostraum bei (272, 80) und ein `WaterShore`.
- Eiche: `knocks_needed` 1; ohne `idle_dialog` zeigt sie kein E, bis ihre Bedingung erfüllt ist – in der Szene ist keins mehr gesetzt, `oak_idle.tres` und der Sprecher `speakers/oak.tres` sind gelöscht. Die Bedingung bleibt Ziel 0 der Mission `cave_riddle`; das ist jetzt „Höhle betreten“, Ereignis `cave_entered`, 1 – gemeldet von der `MissionArea` `Cave/CaveVisit`, 448 × 256 über der ganzen Höhle. In der Testkammer ebenso: „Testhöhle betreten“ mit `Rooms/TestCave/CaveVisit` 288 × 160. Die Zeichen zeigen weiter ihren Text und melden `cave_sign_read`; keine Mission zählt es mehr. Zeichen 2: „Ein Mensch steht vor dem Stamm der Eiche und klopft daran.“
- Karte entfernt: `ui/menus/map_window/` mit Karte und `MapView`, `world/room/room_explorer.*`, `data/ui/map.tres`, `assets/test_art/objects/time_capsule_icon.png`; in `GameState` `visit_room`, `visit_rooms`, `get_visited_rooms`, `is_room_visited` und der Eintrag `rooms` eines neuen Stands; im EventBus `room_visited`; an `Room` `map_area`; an Pos1 das Aufdecken der Räume; im Menü-Thema `MenuMapPanel`. M öffnet das neue Missionsfenster `ui/menus/mission_window/` (`MissionWindow`, Werte `data/ui/mission_window.tres`, `MissionWindowSettings`) – die Missionsseite der alten Karte als eigenes Fenster, mit dem Namen des Levels oben rechts. Die Aktion heißt `mission_window` statt `map`; die Tastenbelegung zeigt „Missionsliste“ (J) und „Missionsfenster“ (M).
- Texte: Mission der Steinzeit „In der Höhle sind Zeichen an die Wand gemalt. Sieh sie dir an und tu, was sie zeigen.“; Nebenmission der Testkammer „Probe für die Steinzeit: Geh in die Testhöhle, klopf dann einmal vorn an die Eiche im Ostraum und bring den Bären zur Zeitkapsel.“
- Nichts geändert an Freischaltungen, Fähigkeiten und Nahkampf: Sie waren richtig. Kommentar an Pos1 in `DebugKeys`: Seine Freischaltungen gelten für den ganzen Spielstand.

Beim Bau entschieden:

- „Minimap“ ist die Karte auf M aus M20b – eine andere Karte gab es nicht. „Komplett raus“: alles, was nur für sie da war, auch die erkundeten Räume im Spielstand. Die Missionsseite blieb als eigenes Fenster, weil sie keine Karte ist und Beschreibungen zeigt, die die Missionsliste nicht hat; will der Nutzer auch sie nicht, ist es ein Knoten im LevelFrame.
- „Einmal in der Höhle gewesen“ als Missionsziel statt als Merker im Spielstand: So zeigt die Missionsliste den Fortschritt, und Bausteine aus L1a reichen – `MissionArea` und `MissionCondition`, kein neuer Code. Ein alter Spielstand mit gedeuteten Zeichen zählt als „Höhle betreten“: Der `MissionTracker` kappt den Fortschritt auf 1.
- Vor der Höhle zeigt die Eiche gar kein E: „er kann erst mit der Eiche interagieren, nachdem er einmal in der Höhle war“.
- Ein `WaterShore` je Level statt Formen von Hand: Es findet gemaltes Wasser von selbst, auch wenn der Nutzer die Platzhalter löscht. Die Reichweite gibt der `Interactor`, deshalb braucht es keinen Rand ums Wasser. Liegt ein anderes Ding mit E näher, gewinnt das Ding.
- Testteich in der Testkammer, weil jede Mechanik dort zuerst entsteht.

Abschaltbar: ohne `WaterShore` kein Wasser; ohne `CaveVisit` zählt „Höhle betreten“ nie und die Eiche bleibt stumm; mit einem `idle_dialog` zeigt die Eiche vor der Höhle wieder ihren Text; ohne `MissionWindow` tut M nichts.

Mehrspieler: Ob geschöpft wird, entscheidet nur `harvest()`; das Wasser springt bei der Figur heraus, die E gedrückt hat. „Höhle betreten“ zählt für alle, sobald eine Figur die Höhle betritt.

**Prüfliste L1a – Nachbesserung** – geliefert als `l1a_nachbesserung.zip`; bestanden am 03.12.2026 („Alles passt perfekt“). Mit einem leeren Platz testen.

1. Godot schließen. Hast du `levels/stone_age/stone_age.tscn` oder `levels/test_chamber/test_chamber.tscn` seit dem Hochladen geändert, vorher Bescheid geben – das ZIP ersetzt sie. `l1a_nachbesserung.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen. Dann im Explorer löschen: den Ordner `ui\menus\map_window`; `data\ui\map.tres`; `world\room\room_explorer.gd`, `room_explorer.gd.uid`, `room_explorer.tscn`; `world\harvestable\water_source.tscn`; `data\dialogs\oak_idle.tres` und `data\dialogs\speakers\oak.tres`; `assets\test_art\objects\time_capsule_icon.png` und `time_capsule_icon.png.import`. Godot öffnen: unten in „Ausgabe“ keine roten Fehler. Prüfen wie bei L1a: Ebenennamen 8 „water“, 9 „companion“, Hauptszene `res://levels/boot/boot.tscn`, „Snap 2D Transforms to Pixel“ an.
2. F5, „Start“, ein leerer Platz – ist keiner frei, im Hauptmenü einen mit dem roten Kreuz löschen –, Esc überspringt den Prolog. Unten im HUD keine Fähigkeiten; 1, 2, 3 und Linksklick bewirken nichts; die Leertaste auch nicht.
3. Die Schriftrolle unter der Zeitkapsel mit E aufnehmen: „Dash“, die Leertaste dasht. Sonst kommt nichts dazu.
4. Am Fluss entlanglaufen – oben, unten, auch auf der anderen Seite –: Überall am Ufer zeigt sich E, E lässt Wasser neben dir herausspringen, aufsammeln. Am See ringsum ebenso. Ein paar Schritte weg vom Wasser kein E. Wasser ins Fass rechts der Zeitkapsel: „Mission erfüllt“.
5. Zur Eiche oben links, von vorn: kein E.
6. Unten links in die Höhle: In der Missionsliste „Höhle betreten 1/1“. Die Zeichen zeigen mit E weiter ihren Text – das mittlere „klopft daran“ –, nötig ist das nicht.
7. Zurück zur Eiche, von vorn: E zeigt sich. Einmal E: viele Blätter, die Figur steht kurz still, der Bär kommt hinter der Eiche hervor, „Neuer Begleiter: Bär“, „Brumm! …“. E schließt.
8. Mit dem Bären zur Zeitkapsel: „Rätsel“ erfüllt.
9. M: ein Fenster „Missionen“ mit dem Namen des Levels und allen Missionen, keine Karte, keine Reiter; W und S blättern, M oder Esc schließt. Esc, „Optionen“, „Tastenbelegung“: „Missionsliste“ J und „Missionsfenster“ M.
10. Ende, F5, „Start“, derselbe Platz: Figur und Bär bei der Zeitkapsel, die Eiche ohne E.
11. Zuletzt die Testkammer: im Editor `levels/test_chamber/test_chamber.tscn` öffnen und F6 – das beendet den Lauf in der Steinzeit, deshalb erst jetzt. Im Ostraum rechts der blaue Teich: E gibt Wasser. Die Eiche dort zeigt erst nach der Testhöhle E, dann genügt eins. M: die Missionen der Testkammer.

Danach, so vorgeschlagen: Passt alles, schließt Claude A4a und L1a ab – erledigt am 03.12.2026 mit `l1a_abschluss.zip`. Dann die Grafiken des Nutzers für die Steinzeit wie oben.

## Blickrichtung (05.12.2026)

Fertig am 05.12.2026: Test bestanden („ja blickrichtung passt“).

Gebaut am 05.12.2026 auf Wunsch des Nutzers, im selben Chat nach dem Abschluss von L1a: „wenn sich der Spieler bewegt -> durch wsad, dann soll der SPieler normal in die Laufrichtung gucken (sonst hat der CHarakter immer nur ein Mausrichtung geschaut“ – „wenn der SPieler allerdings die Maus bewegt, dann schaut er in mausrichtung“ – „also Mausrichtung geht vor bewegungsrichtung“.

- Die Figur blickt in Laufrichtung, auch wenn das Fadenkreuz woanders steht. Steht sie, bleibt ihr letzter Blick.
- Bewegt sich die Maus, blickt sie zur Maus – sofort und noch 1 s nach der letzten Bewegung, auch im Laufen. Das ist „die Maus geht vor“; die Sekunde verhindert, dass sie beim Zielen zwischen zwei Mausbewegungen hin- und herspringt.
- Zittern der Hand zählt nicht: Die Maus muss sich in etwa 0,25 s um 6 Pixel des Bildschirms bewegen.
- Hieb und Wurf gehen wie bisher zur Maus. Die Figur dreht sich dabei dorthin und bleibt 1 s so – auch beim Halten der Taste.
- Dash: in Laufrichtung, im Stehen in Blickrichtung – wie bisher. Im Gespräch blickt die Figur zum Gegenüber – wie bisher.
- Ist ein Fenster der Figur offen – Inventar, Gespräch –, zählt die Maus nicht; nach dem Schließen führt sie erst wieder, wenn sie sich bewegt.
- Technik: `IntentSource` hat ein neues Feld `aim_active` – „führt die Zielrichtung den Blick?“. `PlayerInput` setzt es nach Mausbewegung und bei Hieb und Wurf, mit den Werten aus `data/player/look.tres` (`LookStats`). Die Figur entscheidet selbst: mit `aim_active` die Zielrichtung, sonst die Laufrichtung, im Stehen der alte Blick. Eine andere Quelle – Gamepad, Netz – setzt `aim_active` auf ihre Weise; setzt sie es nie, blickt die Figur immer in Laufrichtung.
- Einstellen: `data/player/look.tres` doppelklicken – `mouse_hold_time` (Sekunden, Standard 1), `mouse_min_motion` (Pixel des Bildschirms, Standard 6), `mouse_motion_window` (Sekunden, Standard 0,25).

**Prüfliste Blickrichtung** – geliefert als `blickrichtung.zip`; bestanden am 05.12.2026 („ja blickrichtung passt“). Am besten in der Testkammer – dort schaltet Pos1 Hieb und Wurf frei.

1. Godot schließen, `blickrichtung.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen. Godot öffnen: unten in „Ausgabe“ keine roten Fehler.
2. Testkammer öffnen, F6. Die Hand von der Maus nehmen und mit W, A, S, D laufen: Die Figur blickt jeweils in Laufrichtung, auch wenn das Fadenkreuz woanders steht. Stehen bleiben: Sie behält die Richtung.
3. Beim Laufen die Maus bewegen: Die Figur blickt sofort zum Fadenkreuz und dreht mit. Die Maus ruhen lassen, weiterlaufen: Nach etwa einer Sekunde blickt sie wieder in Laufrichtung.
4. Im Stehen die Maus bewegen: Die Figur blickt zum Fadenkreuz und bleibt so, auch wenn die Maus dann ruht.
5. Die Hand ruhig auf die Maus legen und nur ganz leicht wackeln: Die Figur dreht sich nicht.
6. Pos1. Laufen, die Maus ruhig seitlich der Figur, Linksklick: Der Hieb geht zum Fadenkreuz, die Figur dreht sich dorthin; etwa eine Sekunde danach blickt sie wieder in Laufrichtung. Rechtsklick mit Geschossen im Inventar: der Wurf ebenso.
7. Mit dem Jäger sprechen: Die Figur blickt zu ihm. Danach im Stehen Leertaste: Der Dash geht in Blickrichtung.
8. Fühlt sich die Sekunde zu lang oder zu kurz an: `data/player/look.tres` doppelklicken und `mouse_hold_time` ändern, etwa 0,5 – nur die Zahl.

Danach, so vorgeschlagen: Passt alles, schließt Claude die Blickrichtung ab. Mit „ja“ zum Vorschlag unten baut Claude „Beute ins Inventar & Einblendung“ – beides erledigt am 05.12.2026.

## Beute ins Inventar & Einblendung (05.12.2026)

Fertig am 05.12.2026: Test bestanden („ja alles passt“).

Vorgelegt am 05.12.2026 auf die Frage des Nutzers: Beute aus Truhen direkt ins Inventar, „weil der Spieler möchte ja sowieso die Items aufsammeln“, und über der Figur kurz „[Wassericon] Wasser 1x“. Am selben Tag angenommen: „der Vorschlag passt auch“. Gebaut wie vorgeschlagen; was gilt:

- Direkt ins Inventar kommt, was man mit E holt: Truhen, Beerenbüsche, Bienenstock, Wasser am Ufer und Belohnungen von NPCs – bisher sprangen sie vor die Figur auf den Boden, so seit M15 festgelegt. Es bekommt die Figur, die E gedrückt hat. Passt etwas nicht mehr hinein, fällt nur der Rest wie bisher heraus.
- Am Boden bleibt, was beim Kämpfen und Zerschlagen herausfällt: Gegner, Töpfe, Kisten, Bäume, Steine. Aufgesammelt wird wie bisher beim Drüberlaufen; das bleibt später im Mehrspieler fair – wer hinläuft, bekommt es.
- Einblendung über der Figur bei allem, was ins Inventar kommt, auch beim Drüberlaufen: Symbol, Name und Menge, etwa „[Symbol] Wasser 1x“. Gleiches kurz hintereinander zählt hoch – „Beere 3x“ statt dreier Zeilen –, Verschiedenes stapelt sich nach oben, nach etwa 1,5 s blendet es aus. Passt nichts mehr hinein, steht dort rot „Inventar voll“.
- Technik: Gewürfelt und verteilt wird weiter an einer Stelle – `LootDropper` und `LootSpawner` –, ins Inventar legt es wie beim Aufsammeln der `Collector`; dessen Meldung `collected` treibt die Einblendung, ein eigenes Modul, abschaltbar. Zeiten, Abstände und Farben in einer Werte-Datei. Missionen zählen wie bisher.
- Geprüft zuerst in der Testkammer – Truhe, Teich, Bienenstock –; es gilt in allen Leveln.

**Wie es gebaut ist**

- Neue Meldung `loot_granted(item, amount, origin, receiver)`: Beute für eine bestimmte Figur. Der `LootSpawner` gibt sie sofort dem `Collector` der Figur (`receive()`); nur was nicht passt, legt er wie bei `loot_requested` hin. Ohne `Collector` fällt alles hin, ohne `LootSpawner` fällt nichts – wie bisher.
- `LootDropper` mit `give_to_actor`: Die Figur kommt als erster Wert des Signals – `opened(actor)` der Truhe, `harvested(actor)` beim Ernten. An in `world/chest/chest.tscn` – also kleine und große Truhe –, `world/harvestable/harvestable.tscn` – Beerenbusch und die alte Quelle –, `beehive.tscn` und `water_shore.tscn`. Aus, also wie bisher am Boden: Gegner, Töpfe, Kisten, Bäume, Steine.
- Belohnungen: `Npc._give()` gibt der Figur im Gespräch, `MissionTracker._give_reward()` der Figur, die abgibt – ohne Abgabe der mit der kleinsten Nummer. Pos1 legt die Test-Gegenstände weiter vor die Figur.
- `Collector.receive()` meldet wie beim Aufsammeln `collected` und, wenn etwas nicht passt, `rejected`.
- `LootToast` (`components/loot_toast/`) hängt an der Spielfigur und hört nur auf ihren `Collector`. Er zeichnet in der Welt mit Maßstab 0,5 – bei Zoom 2 so groß wie das HUD –, die unterste Zeile 27 Pixel über der Mitte der Figur, über der Taste E. Schrift `loot_toast_font.tres`: die Pixel-Schrift des Pakets mit 3 Pixeln mehr Wortabstand, wie Dialog, Menüs und Missionsliste je mit eigener Datei.
- Werte in `data/ui/loot_toast.tres`: Text „{name} {count}x“ und „Inventar voll“, Farben, Schriftgröße 9, 1,6 s je Zeile mit 0,1 s Ein- und 0,4 s Ausblenden, höchstens 4 Zeilen, Zeilenhöhe 17, Symbol 16.
- Gleiches zählt hoch, solange seine Zeile steht – egal woher es kommt.
- Missionen zählen wie bisher über das Inventar; „Proviant“ erfüllt sich mit Büschen und Bienenstock direkt.

**Prüfliste Beute ins Inventar & Einblendung** – geliefert als `beute_einblendung.zip`; bestanden am 05.12.2026 („ja alles passt“). In der Testkammer; F4 beginnt dort einen neuen Lauf.

1. Godot schließen, `beute_einblendung.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen. Godot öffnen: unten in „Ausgabe“ keine roten Fehler.
2. Testkammer öffnen, F6, dann F4. Die kleine Truhe in der Halle mit E öffnen: Sie geht auf und funkelt, es springt nichts heraus. Über der Figur steht kurz „Pfeil 10x“ mit dem Pfeil davor, vielleicht darüber „Shuriken 5x“. Tab: Die Pfeile sind im Inventar.
3. Im Ostraum am blauen Teich zweimal E: Das Wasser ist sofort im Inventar, am Boden liegt nichts. Die Zeile zählt hoch auf „Wasser 2x“ und ist nach gut einer Sekunde weg.
4. Den Bienenstock im Ostraum mit E: „Honig 1x“. Kommt kurz danach etwas anderes, erscheint es unten, die ältere Zeile rückt nach oben.
5. Mit dem Schamanen sprechen, 2 – „Hast du etwas für mich?“: Die 5 Pfeile kommen direkt ins Inventar, über der Figur steht „Pfeil 5x“ – oder mehr, wenn die Zeile der Truhe noch steht.
6. Pos1, dann einen Topf oder eine Kiste zerschlagen: Die Beute springt wie bisher heraus. Drüberlaufen: Auch dann steht über der Figur, was dazukam. Die Test-Gegenstände von Pos1 liegen ebenfalls am Boden – einsammeln: je Sorte eine Zeile, höchstens vier.
7. Steinzeit mit einem leeren Platz: Beerenbüsche und Bienenstock mit E – direkt ins Inventar; „Proviant“ erfüllt sich wie bisher.
8. Abschaltbar: in `entities/player/player.tscn` den Knoten `LootToast` löschen, F6: Beute kommt weiter ins Inventar, nur ohne Zeile über dem Kopf. Danach mit Strg+Z zurückholen und speichern.

„Inventar voll“ ist automatisch geprüft – von Hand müsste man erst alle 20 Plätze füllen.

Danach, so vorgeschlagen: Passt alles, schließt Claude „Beute ins Inventar & Einblendung“ ab. Dann die Grafiken der Steinzeit – abgeschlossen am 05.12.2026 mit `beute_abschluss.zip`; weiter im neuen Chat, siehe „Übergabe nach der Beute (05.12.2026)“.

## A4b – Natur-Grafiken der Steinzeit (10.12.2026)

Teil 1 – Bilder bereinigen: gebaut am 10.12.2026, geliefert als `natur_bereinigt.zip`; gilt mit dem Hochladen als bestanden – die Bilder mit `c248b30`, die `.import`-Dateien mit `8426689`.

**Die Grafiken des Nutzers** – 26 PNG unter `assets/nature/` in `trees/`, `medium/` und `small/`, hochgeladen mit `98a3204`. Quelle und Lizenz nennt er noch. Je Bild Maße, Raster und Inhalt im Grafik-Katalog unter „Eigene Grafik – Natur der Steinzeit“.

- Leer, also ganz durchsichtig: `small/flower_purple_single.png`, `flower_red_single.png`, `flower_yellow_single.png` und `flowers.png` – der Nutzer exportiert sie neu.
- Die 22 übrigen sehen aus wie Pixelgrafik, sind es aber nicht im Maßstab 1:1: Ein „Pixel“ ist mehrere Bildpunkte groß – bei der Eiche, 1024 × 1024, etwa 10,8, also rund 95 × 95 Pixel –, die Kanten sind weich, und es gab bis zu 34.457 Farbtöne. Die großen Bilder stammen aus Bildern mit 100 Pixeln Kantenlänge, gebracht auf 1024, 768, 384 oder 256 Bildpunkte; die kleinen haben eigene, teils unregelmäßige Raster. Die Größen der Dateien passen deshalb nicht zu einem gemeinsamen Maßstab.

**Vorschlag vom 10.12.2026** – Spiel-Sprites in Spielgröße für die jetzige Figur: 1 Pixel = 1 Spielpixel, wenige Farben, dunkler Rand wie bei den Figuren; Eiche 96 × 74, Baum 42 × 46, Baum schmal 21 × 46, Baum klein 28 × 32, Büsche 24 × 22 bis 26 × 21, Farn 24 × 21, Stein groß 26 × 24, Stumpf 22 × 17, Busch klein 16 × 11, Gras 12 × 9 und 16 × 16, Pilze 9 × 11 bis 14 × 14, Blume 8 × 11, kleine Steine 12 × 14 bis 16 × 14. Die 20 Sprites ohne Eiche und Beerenbusch als Kacheln „Natur“ in `data/tiles/stone_age.tres`, gemalt auf `Objects` – Bäume halten nur am Stamm auf, Stumpf, Büsche und Steine ganz, Gras, Farn, Pilze, Blume und kleiner Busch nicht; sortiert am Fuß. Skins: die große Eiche – Krone wackelt weiter, am Stamm einsortiert statt immer oben – und der Beerenbusch, voll `bush_berries_red.png`, abgeerntet `bush.png`. Dazu eine Naturecke im Ostraum der Testkammer und eine Anleitung zum Malen. Zwei Vorschau-Bilder, nachgestellt außerhalb von Godot, gab es im Chat. Beim Bau zu klären: wie Godot große Kacheln versetzt – `texture_origin` –, und ob Kollisionsformen mitwandern.

**Antwort des Nutzers:** erst alle Bilder bearbeiten, weniger Farben, die Größe aber lassen – vielleicht nimmt er später eine andere Spielfigur, die zu den Bildern passt. Die Größe im Spiel und damit Kacheln, Skins und Naturecke warten auf diese Entscheidung.

**Gebaut – Teil 1:**

- Die 22 Bilder bereinigt, gleiche Maße und Form: Wo sich ein Raster sauber finden lässt – Bäume, `bush.png`, `bush_2.png`, `bush_3.png`, `bush_berries_red.png`, `bush_small.png`, `stone_big.png`, `tree_stump.png`, `mushroom_group.png` –, hat jede Rasterzelle genau eine Farbe, den Median ihrer Bildpunkte; bei den anderen bleibt jeder Bildpunkt für sich, bei `stone_1.png` bekommen einzelne Ausreißer die Farbe ihrer Nachbarn. Eigene Palette je Bild: in `trees/` höchstens 32 Farben, in `medium/` 24, in `small/` 16, fast gleiche Töne zusammengelegt – jetzt 5 bis 32 Farben statt 269 bis 34.457. Durchsichtig ist ein Bildpunkt ganz oder gar nicht. Die Dateien sind 2- bis 30-mal kleiner, die Eiche 19 statt 581 KB.
- Die vier leeren Bilder sind nicht dabei; die Originale liegen im Git-Verlauf, Commit `98a3204`.
- Werkzeug `tools/clean_pixel_art.py`: bereinigt alle PNG eines Ordners in einen anderen oder mit `--ersetzen` an Ort und Stelle; Werte und Aufruf stehen im Kopf der Datei. Es braucht Python mit numpy und Pillow und läuft bei Claude; `tools/` sieht Godot nicht (`.gdignore`).

**Beim Bau entschieden:**

- Eine Palette je Bild statt einer gemeinsamen: Mit 48 gemeinsamen Farben verschoben sich Töne sichtbar – das kühle Grau der Steine wurde braun.
- Raster nur, wo das Einrasten Farben und Umriss kaum ändert: im Mittel höchstens 3,2 in OKLab mal 100, höchstens 0,4 % der Bildpunkte wechseln die Durchsichtigkeit. Farn und `stone_1.png` haben unregelmäßige Raster und bleiben je Bildpunkt.
- Gemessen je Bild: mittlere Farbabweichung 0,6 bis 2,2 in OKLab mal 100 – kaum zu sehen; 95 % der Bildpunkte weichen höchstens 6,7 ab.

**Für später – Größe im Spiel:** In dieser Größe passen die Bilder nicht 1:1 ins Spiel: Die Spielfläche ist 480 × 270, mit Zoom 2 zeigt sie 240 × 135 Pixel der Welt; die Eiche wäre 1024 breit. Steht die Spielfigur fest, rechnet Claude jedes Bild auf den gewählten Maßstab um – mit `clean_pixel_art.py` als Vorstufe – und baut den Rest von A4b nach dem Vorschlag oben, mit den neuen Größen.

**Entscheid vom 22.12.2026** – wörtlich: „Ich möchte es so machen wir lassen bide Bilder so skaliert wie gerade eben und passen nur die Spielfigur an -> das ganze machen wir in einem neuen Chat“. Zuvor hatte Claude am 19.12.2026 vorgeschlagen, die Spielfigur festzulegen – NinjaGreen bleibt – und die Bilder auf ihren Maßstab umzurechnen: die Eiche etwa 96 × 74, die Bäume 42 × 46. Damit gilt: Die Bilder behalten ihre Größe, angepasst wird die Spielfigur – so, wie es der Nutzer am 10.12.2026 schon erwogen hatte.

- Claude versteht „so skaliert“ als das eigene Pixelraster der Bilder, 1 Bildpixel = 1 Spielpixel: So sehen sie aus wie jetzt – die Eiche etwa 96 × 74, die anderen wie im Vorschlag vom 10.12.2026. In Dateigröße ginge es nicht: Die Dateien sind hochgerechnet, die Eiche ist 1024 Pixel breit, mehr als viermal die sichtbare Welt von 240 × 135; die Spielfigur ist sichtbar höchstens 15 × 16 Pixel groß, gemessen am 22.12.2026 an `Idle.png` und `Walk.png`.
- Zu klären zu Beginn des neuen Chats: ob es so gemeint ist; wie die Spielfigur angepasst wird – Größe, Aussehen, eine andere Figur des Pakets oder eine eigene –; was das für den Rest heißt: Sippe, Gegner, Tiere und Begleiter sind Figuren des Pakets im Maßstab von NinjaGreen, die Kacheln haben 16 Pixel, dazu Körper und Trefferzonen, die Größenklassen der Wegfindung und der Zoom. Ein Vergleichsbild hilft: die Spielfigur in zwei, drei Größen neben Eiche, Baum, Busch und Pilz.
- Danach baut Claude, zuerst in der Testkammer: die Spielfigur, dann den Rest von A4b nach dem Vorschlag oben – Kacheln „Natur“, Skins für Eiche und Beerenbusch, Naturecke. Erst dann ordnet der Nutzer die Steinzeit an.

**Berichtigung (22.12.2026)** – Im ersten Punkt oben steht zweierlei, das nicht zusammenpasst: „1 Bildpixel = 1 Spielpixel“ und „die anderen wie im Vorschlag vom 10.12.2026“. Nachgemessen haben die Bilder in ihrem eigenen Raster diese Größe:

- Eiche 94 × 72, Laubbaum 79 × 86, schmaler Baum 38 × 88, krummer Baum 75 × 86
- Büsche 66 × 61 und 66 × 56, `bush_2` 28 × 22, kleiner Busch 34 × 22, Stumpf 68 × 51, großer Stein 78 × 72, Farn etwa 81 × 69
- Pilze 28 × 27, Fliegenpilze etwa 33 × 31, einer allein etwa 17 × 20, hohes Gras etwa 42 × 42, Gras etwa 17 × 13, Blume etwa 10 × 16, kleine Steine etwa 22 × 19 bis 31 × 21

Nur die Eiche liegt bei den 96 × 74 aus dem Vorschlag vom 10.12.2026; die anderen waren dort etwa auf die Hälfte bis ein Drittel verkleinert. Mit 1 Bildpixel = 1 Spielpixel füllte ein Laubbaum bei Zoom 2 ein Drittel der Bildbreite.

**Vorschlag zur Spielfigur – feines Raster (22.12.2026)** – am 23.12.2026 geändert: Für die Bilder der Natur gilt er nicht mehr, für die Figuren ist er so gebaut, siehe „A4b Teil 2 – Natur im Original (23.12.2026)“. Dem Nutzer vorgelegt mit `spielfigur_vergleich.png` und `spielfigur_eiche.png`:

- Raster: 1 Bildpixel = 1 Pixel der Spielfläche 480 × 270, bei Zoom 2 also ein halber Weltpixel. Kein Bild des Nutzers wird verkleinert. In der Welt misst der Laubbaum damit rund 40 × 43 Pixel, der Beerenbusch 33 × 31, die Pilze 14 × 14 – nah an den Größen vom 10.12.2026, nur doppelt so fein.
- Spielfigur: NinjaGreen bleibt, weil im Paket nur er Bilder für Rolle und Treffer hat. Er wird doppelt so fein, rund 32 statt 16 Bildpixel hoch, mit dünner Kontur und Licht von links oben wie die Bilder des Nutzers. Auf dem Bildschirm bleibt er so groß wie heute.
- Andere Figuren: Sippe, Gegner und Tiere bekommen dasselbe Verfahren, sonst fiele die Spielfigur aus der Reihe.
- Große Eiche: als einziges Bild verdoppelt, auf 188 × 144. In ihrem Raster wäre sie mit 72 Pixeln niedriger als der Laubbaum mit 86.
- Unverändert: Körper, Trefferzonen, Tempo, Abstände, Wegfindung, Zoom und sichtbarer Ausschnitt.
- Gegen 48 Bildpixel spricht: Die Figur stünde anderthalbmal so groß im Bild; Körper, Durchgänge und Abstände müssten mitwachsen, und die Bäume wirkten klein.
- Verfahren: jedes Bild mit Scale2x verdoppeln, ohne neue Farben; die innere Hälfte der Kontur bekommt einen dunklen Ton der Nachbarfarbe; jede größere Farbfläche einen hellen und einen dunklen Ton; Weiß bleibt flach. Als Skript in `tools/`; das Paket bleibt unverändert, die neuen Blätter kommen in einen eigenen Ordner.
- Im Code: `CharacterSkin` und `PropSkin` bekommen einen Wert „Bildpixel je Weltpixel“ – 1 wie bisher, 2 fein –, `CharacterView` und `PropView` zeichnen danach mit halbem Maßstab. Die Natur kommt auf Kachel-Ebenen mit Kacheln 32 × 32 und Maßstab 0,5. Alte Skins gelten unverändert weiter.
- Die Regel „nie über `scale` verkleinern“ bleibt im Kern: Bei Zoom 2 und halbem Maßstab trifft jeder Bildpixel genau einen Pixel der Spielfläche. Mit F3 auf Zoom 1 oder 3 stimmt das nicht; das betrifft nur die Testkammer.
- Eigene Figur später: Bilder 64 × 64, die Figur rund 32 hoch, Spalten unten, oben, links, rechts, Zeilen die Bilder der Animation; getauscht über eine Skin-Datei.
- Schritte: erstens die Spielfigur und alle Figuren, die schon im Spiel sind; zweitens der Rest von A4b, dabei Zeitkapsel – das Original des Nutzers hat mehr Einzelheiten –, Lagerfeuer, Truhen und Effekte nachziehen; dann ordnet der Nutzer die Steinzeit an.
- Abschaltbar: den alten Skin wählen. Mehrspieler: nichts Neues, nur Bilder.

Teil 1 – die bereinigten Bilder – ist seit A4b Teil 2 eingebaut. Mehrspieler: nichts Neues.

**Prüfliste A4b – Bilder bereinigen** – geliefert als `natur_bereinigt.zip`; gilt mit dem Hochladen als bestanden (`c248b30`, die `.import`-Dateien mit `8426689`).

1. Godot schließen, `natur_bereinigt.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen.
2. GitHub Desktop: Bei den 22 geänderten Bildern links eins anklicken – vorher und nachher nebeneinander: gleiche Größe, gleiche Form, klare Pixelflächen statt weicher Kanten, die Farben wie vorher.
3. Godot öffnen: unten in „Ausgabe“ keine roten Fehler. Im Dateisystem unter `assets/nature/` ein Bild anklicken – die Vorschau im Inspektor zeigt es.
4. Passt es: hochladen – die 22 Bilder, `tools/clean_pixel_art.py`, Stand-Datei und Grafik-Katalog, dazu die `.import`-Dateien, die Godot für `assets/nature/` anlegt, und `project.godot`.

Danach, so vorgeschlagen: Quelle und Lizenz nennen, die vier leeren Blumen-Bilder neu exportieren. Weiter mit neuen Grafiken oder mit der Logik von Wolf, Bienen, Ameisen, dem zweiten Begleiter oder den Tipps des Bären; sobald die Spielfigur feststeht, der Rest von A4b.

## Vorschlag L1b – Tag & Nacht und Tiere der Steinzeit (10.12.2026)

Vorgelegt am 10.12.2026 auf den Wunsch des Nutzers, ausgearbeitet im Plan-Dokument: Tab „Konzept“, Abschnitt „Tag & Nacht“ mit einem Bild, wer wann aktiv ist, und „Tiere der Steinzeit“ unter „NPCs & Gegner“; im Tab „Plan & Status“ unter Phase 5. Gebaut wird nach „weiter“ oder mit den Änderungen des Nutzers. Am selben Tag entschieden; T1 ist fertig, siehe „T1 – Tag & Nacht (10.12.2026)“; für T2 liegt ein Vorschlag vor, siehe „Vorschlag T2 – Wolf & Werwolf (10.12.2026)“.

**Vorgabe des Nutzers (10.12.2026)**, wörtlich: „Ich würde gerne noch ein Tag / Nacht Cycle integrieren (da müssen wir viele Sachen beachten) -> hilf mir da bei der Ausarbeitung“. Seine NPCs der Steinzeit: Bienen (friedliche NPC) – „haben auf der Karte ihren Bienenstock“, „fliegen aus dem Bienenstock und fliegen zu Blumen“, „Sammeln bei den Blumen Nektar und fliegen zurück“; Funktion: „wenn man später zurück in das Level geht und den Bienenstock kaputt macht → dann erhält man eine Bienenwabe + Honig“, „Bienen werden aggressiv und greifen den Spieler an“. Wolf – „bei Nacht verwandelt er sich in einen Werwolf und greift den Spieler an“, „bei Tag → ganz normaler friedlicher Wolf“. Ameisen – „kleine NPC um SPiel zu beleben“.

**Tag & Nacht – Vorschlag**

- Ein Tag dauert 12 Minuten: 30 s Morgen, 7 min Tag, 30 s Abend, 4 min Nacht; die Werte in einer eigenen Datei, etwa `data/world/day_night.tres`.
- Jede Reise in ein Level beginnt am Morgen; in der Zeitkapsel steht die Zeit still. Die Pause hält die Uhr an, Inventar und Gespräche nicht.
- Die Uhrzeit gehört zum Levelstand, wie die Dinge mit `Persistent`: Rasten am Zeitanker merkt sie, Laden und Tod setzen dort fort; alte Spielstände beginnen am Morgen. Wer nachts rastet, lässt die Nacht vorbeiziehen – es wird Morgen.
- Aussehen: Die Welt wird getönt – Tag neutral, Abend orange, Nacht dunkelblau gedimmt, Morgen rosa. Lichter mit `PointLight2D` – Zeitkapsel, später Feuer und Fackeln, ein schwacher Schein um die Figur. Jeder Raum sagt, ob er draußen liegt: Die Höhle hat eine feste Dunkelheit, die Zeitkapsel innen ist hell. Sonne oder Mond neben den Herzen – `Ui/Skill Icon/Meteo/Sun.png` und `Moon.png`, 24 × 24, im Paket –; Hinweise „Die Nacht bricht herein“ und „Ein neuer Tag beginnt“.
- Reagieren: ein Baustein für alles, was sich nach der Tageszeit richtet; eine Meldung im EventBus, wenn die Tageszeit wechselt. Gegner sehen nachts 60 % so weit, der Werwolf so weit wie am Tag.
- Zu beachten: eine Uhr an einer Stelle – im LevelFrame, im Mehrspieler die des Gastgebers –; nichts rechnet selbst mit der Pause; der Wechsel in die Höhle geschieht unter der Überblendung; Anzeigen in der Welt – Taste E, Einblendung, Schadenszahlen, Sprechblasen, Lebensleisten – bleiben hell; keine Pflichtmission hängt an Tag oder Nacht; wenige Lichter im Bild; eine Test-Taste springt zur nächsten Tageszeit, die Debug-Anzeige zeigt die Uhr; abschaltbar – ohne Uhr ist immer Tag, ein Level kann Tag und Nacht ausschalten.
- Vorab am 10.12.2026 in Godot 4.7.2 mit `gl_compatibility` und Bild probiert: `CanvasModulate` tönt die Welt; ein `CanvasItemMaterial` mit `light_mode` „Unshaded“ und ein `CanvasLayer` mit `follow_viewport_enabled` bleiben ungetönt; `PointLight2D` hellt auf.

**Tiere – Vorschlag**

- Bienen: friedlich. Am Tag fliegen drei bis fünf vom vorhandenen Bienenstock zu Blumen im Umkreis von etwa acht Kacheln, sammeln ein paar Sekunden Nektar und fliegen zurück; abends heim, nachts im Stock. Sie fliegen über allem, ohne Kollision, mit Schatten. Blumen als eigene Szene, die der Nutzer in die Nähe des Stocks legt. Honig mit E bleibt friedlich – die Mission „Proviant“ braucht ihn.
- Bienenstock zerstören: erst mit Nahkampf, also bei einer späteren Reise ab der Antike – seit dem 11.12.2026 mit jeder Waffe, siehe „Nachbesserung Fernkampf (11.12.2026)“ unter T3. Beute: Bienenwabe – ein neuer Gegenstand – und Honig. Ein wütender Schwarm verfolgt die Figur etwa 15 s, je Stich ein Viertel Herz; Weglaufen und Dash helfen, dann verfliegt er. Der Stock bleibt zerstört, ohne Bienen. Der Schwarm ist ein Gegner und wird zentral erzeugt.
- Wolf: lebt in seinem Revier hinter dem Fluss, der Zone des Wolfes – eine Fläche, die der Nutzer zeichnet. Am Tag friedlich, hält Abstand. Abends Heulen und sichtbare Verwandlung, etwa 1,5 s. Nachts Werwolf: sieht, verfolgt, schlägt – ein Herz je Treffer –, nur im Revier; der Fluss ist die Grenze, die Furt der gefährliche Übergang. Morgens wieder Wolf, auch mitten in der Jagd. In der Steinzeit nicht zu besiegen, nur auszuweichen; den Bären greift er nicht an. Baut auf dem Gegner-Baukasten aus M13 und M14 auf.
- Ameisen: Ein Ameisenhaufen schickt sechs bis zwölf Ameisen über eine Ameisenstraße zu einem Ziel und zurück. Flach am Boden, ohne Kollision, nicht angreifbar; läuft die Figur hindurch, stieben sie auseinander. Am Tag unterwegs, nachts im Bau. Nur fürs Auge, rein lokal.
- Bilder vom Nutzer: Wolf und Werwolf – Stehen, Laufen, Angriff in vier Richtungen, Verwandlung –; Biene mit zwei Bildern; Bienenstock heil und zerstört; Bienenwabe als Symbol; Blumen – die vier leeren neu –; Ameise und Ameisenhaufen. Bis dahin Platzhalter.

**Bauen in vier Schritten**, jeder zuerst in der Testkammer: T1 Tag & Nacht – Uhr, Tönung, drinnen und draußen, Lichter, HUD, Hinweise, Spielstand, Rasten, Test-Taste, Baustein –; T2 Wolf & Werwolf; T3 Bienen mit Zerstören und Schwarm; T4 Ameisen.

**Offen für den Nutzer** – entschieden am 10.12.2026, wörtlich unter „T1 – Tag & Nacht (10.12.2026)“; anders als vorgeschlagen: Rasten überspringt die Nacht nicht, und die Bienenwabe ist vorerst nur ein Gegenstand. Claudes Vorschlag war, in Klammern: Länge eines Tages (12 Minuten); wo die Zeit läuft (nur im Level, jede Reise ab Morgen, in der Zeitkapsel steht sie still); wie dunkel die Nacht wird (bläulich gedimmt, gut lesbar); Rasten in der Nacht (es wird Morgen); Gegner sehen nachts weniger (ja, 60 %); Bienenwabe (vorerst nur im Inventar, später für Händler oder Werkbank); besiegter Werwolf (der Fluch ist gebrochen, der Wolf bleibt friedlich und könnte der zweite Begleiter werden).

## T1 – Tag & Nacht (10.12.2026)

Fertig am 10.12.2026: Test bestanden („sehr schön das passt alles“), nach der Nachbesserung mit `tag_nacht_taste.zip`; hochgeladen mit `8426689`.

Der erste Schritt von L1b. Gebaut am 10.12.2026 im selben Chat nach den Entscheidungen des Nutzers, geliefert als `tag_nacht.zip`. Grundlage: der Vorschlag oben und das Repo `c248b30`.

**Entscheidungen des Nutzers (10.12.2026)**, wörtlich:

1. „Wie lang soll ein Tag sein? (12 Minuten) -> dein Vorschlag passt“
2. „Läuft die Zeit nur im Level, beginnt jede Reise morgens, und steht die Zeit in der Zeitkapsel still? (ja)“
3. „Soll die Nacht bläulich gedimmt sein statt richtig dunkel? (ja)“
4. „Wird es Morgen, wenn man nachts am Zeitanker rastet? (nein -> die NAcht lässt sich nicht überspringen)“
5. „Sehen Gegner nachts weniger weit? (ja, 60 %)“
6. „Wofür ist die Bienenwabe? (vorerst nur ein Gegenstand im Inventar) -> später vielleicht der besondere Gegenstand des Levels“
7. „Was passiert, wenn der Werwolf später besiegt wird? (Idee: Der Fluch ist gebrochen, und der Wolf wird dein zweiter Begleiter.) -> ja sehr gute Idee -> man kann dann den Begleiter auswählen vor jedem Level und der Wolf wäre ein Begleiter“

Punkt 6 gehört zu T3, Punkt 7 zu T2 und später; die Wahl des Begleiters vor jedem Level ist ein neuer Wunsch, eingetragen im Plan-Dokument bei der Zeitkapsel.

**Was T1 bringt**

- Uhr: Ein Tag dauert 12 Minuten – 30 s Morgen, 7 min Tag, 30 s Abend, 4 min Nacht. Sie läuft nur im Level mit laufender Reise; jede Reise beginnt 10 s nach Beginn des Morgens; in der Zeitkapsel steht sie still. Die Uhrzeit gehört zum Levelstand: Rasten, Tod, Laden und Beenden setzen zur selben Uhrzeit fort; Rasten überspringt die Nacht nicht. Das Pausenmenü hält die Uhr an, Inventar und Gespräche nicht.
- Aussehen: Die Welt wird getönt – am Abend orange, in der Nacht bläulich gedimmt, am Morgen rosa; Anzeigen in der Welt bleiben hell. Die Höhlen der Steinzeit und der Testkammer liegen drinnen: feste Dunkelheit, egal wie spät.
- Lichter: ein schwacher Schein um die Figur, die Zeitkapsel leuchtet hellblau am Bullauge, das Lagerfeuer brennt und flackert. Sie gehen am Abend an und am Morgen aus; drinnen leuchten sie immer.
- HUD: Sonne am Morgen und am Tag, Mond am Abend und in der Nacht, unten rechts. Hinweise oben in der Mitte unter „Tageszeit“: „Die Nacht bricht herein“ zu Beginn des Abends, „Ein neuer Tag beginnt“ zu Beginn des Morgens.
- Gegner sehen nachts 60 % so weit – beim Bemerken und beim Verfolgen, gleitend mit der Dämmerung –; sie hören wie am Tag. Der Sichtkegel in der Testkammer zeigt es.
- Der Baustein für alles, was sich nach der Tageszeit richtet: `DayPhaseGate` – zuerst an den Flammen des Lagerfeuers, später an Bienen, Wolf und Werwolf.
- Test-Taste N, nur im Debug-Build: springt zum Beginn der nächsten Tageszeit. Debug-Zeile „Zeit“, etwa „Abend · noch 0:25“, in der Zeitkapsel „steht still“.

**Beim Bau entschieden oder ergänzt**

- Sonne und Mond unten rechts statt neben den Herzen: Dort verdeckte der Hinweis oben in der Mitte das Symbol – gerade beim Wechsel, wenn „Die Nacht bricht herein“ erscheint. Unten rechts ist frei, gegenüber den Fähigkeiten.
- Farben nach Bildvergleich: Nacht (0,42 / 0,5 / 0,8) – aus sechs Kandidaten auf dem grünen Boden der Steinzeit, dunkel genug für Nacht und gut lesbar –, Abend (1 / 0,76 / 0,58), Morgen (1 / 0,84 / 0,86). Höhle (0,66 / 0,62 / 0,74) – heller als zuerst probiert, damit die Figur lesbar bleibt.
- Lagerfeuer als Testobjekt für Licht und Baustein: Steinring mit Holz aus `tileset_camp.png`, drei Flammen aus `FX/Particle/Fire.png`, die hell bleiben; brennt am Abend, in der Nacht und am Morgen; fest wie eine Truhe. In der Testkammer rechts neben der Zeitkapsel; in die Steinzeit kommt es, wenn der Nutzer es dort hinlegt.
- Schein um die Figur warmweiß, Stärke 0,7, Radius etwa 3½ Kacheln; die Zeitkapsel hellblau, Stärke 0,6, sinkt bei der Landung mit; das Lagerfeuer orange, Stärke 0,75, Radius 5 Kacheln, flackert.
- Die Reise beginnt 10 s nach Beginn des Morgens – kurz nach Sonnenaufgang, ohne den Hinweis „Ein neuer Tag beginnt“.
- Die Sicht der Gegner sinkt gleitend mit der Dunkelheit, am Abend von 100 auf 60 %, am Morgen zurück.
- N als Test-Taste. Zuerst war es F9, weil der Editor F5 bis F8 nimmt; nach dem ersten Test auf N verlegt: Im eingebetteten Spiel hält F9 das ganze Spiel an – die Pause der Spielleiste –, F10 rückt es dann ein Bild weiter. Kein eigener Hinweis „Test-Taste“: Die Farbe zeigt den Sprung, Abend und Morgen bringen ihren Hinweis.
- Die Meldung `day_time_requested`: Wer erscheint, fragt nach der Uhrzeit, damit nichts ein Bild lang falsch aussieht – etwa das Feuer am Tag.
- Die Bausteine `NightLight` und `DayPhaseGate` liegen unter `components/`, Uhr, Tönung und Räume drinnen unter `world/day_night/`.
- Hell bleiben dazu „Gespeichert“ am Zeitanker, die Hinweise an Truhe und Ablage und die Emotes „!“ und „?“.

**Ändern ohne Code**: Dauer, Farben, Hinweise und Levels ohne Tageszeiten in `data/world/day_night.tres`; die Farbe der Höhle am Knoten `Cave/RoomAmbient` der Steinzeit; Farbe, Reichweite und Stärke der Lichter an ihren `NightLight`-Knoten; die Sicht in der Nacht als `night_sight_factor` in `data/enemies/*_perception.tres`. Ein Raum wird drinnen mit `world/day_night/room_ambient.tscn` als Kind.

**Prüfliste T1** – geliefert als `tag_nacht.zip`, nachgebessert mit `tag_nacht_taste.zip`: Test-Taste N statt F9; bestanden am 10.12.2026 („sehr schön das passt alles“). Vorher Godot schließen, beide ZIPs nacheinander nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen, Godot öffnen. Hängt das Spiel nach F9, lässt ein zweites F9 es weiterlaufen.

1. Testkammer starten: Es ist früher Morgen – die Welt kurz rosa, nach etwa 20 Sekunden wie bisher; unten rechts die Sonne; in der Debug-Anzeige „Zeit: Morgen · noch 0:20“.
2. N drücken bis zum Abend: oben in der Mitte „Die Nacht bricht herein“, unten rechts der Mond; in 30 Sekunden wird die Welt orange und dann bläulich dunkel. Noch einmal N: sofort Nacht. Das Spiel läuft dabei weiter.
3. Nachts bleiben hell: Taste E, Sprechblasen, Lebensleisten, Schadenszahlen, die Beute-Einblendung, „!“ und „?“ über Gegnern, „Gespeichert“ am Zeitanker; HUD, Missionsliste und Fenster sind unverändert. Ist alles gut zu erkennen?
4. Lichter nachts: Die Zeitkapsel leuchtet hellblau, um die Figur ein schwacher Schein, das Lagerfeuer rechts neben der Zeitkapsel brennt und flackert. N bis „Ein neuer Tag beginnt“ und noch einmal: Am Tag ist das Feuer aus, nur Holz im Steinring, kein Licht.
5. Gegner: Nachts ist der Sichtkegel des Höhlenmenschen deutlich kürzer – er bemerkt die Figur erst auf etwa 3½ Kacheln; am Tag wie bisher.
6. Höhle: in die Testhöhle gehen – dort ist es dunkel und gleich, ob Tag oder Nacht, mit dem Schein um die Figur; draußen gilt wieder die Tageszeit. Dasselbe in der Höhle der Steinzeit.
7. Nachts am Zeitanker rasten: Es bleibt Nacht. Dann Ende drücken, das Spiel neu starten und den Platz laden: Es geht zur selben Uhrzeit weiter. Nachts sterben, etwa im Schadensfeld: Nach dem Neuladen ist es weiter Nacht.
8. Esc: Solange das Pausenmenü offen ist, steht die Uhr – die Zeile „Zeit“ ändert sich nicht. Mit Tab oder im Gespräch läuft sie weiter.
9. Zeitkapsel: Bild auf – in der Zeitkapsel innen keine Tönung, keine Sonne, „Zeit: steht still“. Dann in die Steinzeit reisen: Sie beginnt am Morgen. Bild ab und wieder hin: wieder Morgen. Die Nacht der Steinzeit mit N ansehen – gut lesbar, nicht zu dunkel?

Ergebnis: bestanden am 10.12.2026 – „sehr schön das passt alles“. Hochgeladen mit `8426689`: alles aus beiden ZIPs, die `.uid`-Dateien der sieben neuen Skripte, dazu die `.import`-Dateien unter `assets/nature/`; `project.godot` fehlt weiter.

## Vorschlag T2 – Wolf & Werwolf (10.12.2026)

Der zweite Schritt von L1b. Vorgelegt am 10.12.2026 mit dem Abschluss von T1, im Plan-Dokument im Tab „Plan & Status“ unter Phase 5. Gebaut wird im neuen Chat nach „weiter“ oder mit den Änderungen des Nutzers. Grundlage: „Tiere – Vorschlag“ unter L1b, die Entscheidungen unter T1, im Tab „Konzept“ der Abschnitt „Tiere der Steinzeit“ und das Repo `8426689`.

**Was T2 bringt**

- Ein Tier, zwei Gestalten, gesteuert von der Uhr aus T1: am Morgen und am Tag der Wolf, am Abend und in der Nacht der Werwolf. Zu Beginn des Abends heult er und verwandelt sich sichtbar, etwa 1,5 s, mit einer Rauchwolke aus `FX/Smoke/SmokeCircular` – wie der Staub bei der Landung der Zeitkapsel –; zu Beginn des Morgens wird er wieder zum Wolf, auch mitten in der Jagd. Den Ton des Heulens bringt A3.
- Revier: ein neuer Baustein `Territory`, eine Fläche, die der Nutzer im Editor als Vieleck zieht. Der Wolf bleibt darin, der Werwolf jagt nur darin: Verlässt die Figur das Revier, gibt er auf und kehrt um. In der Steinzeit das Gebiet rechts oben jenseits des Flusses, die Zone des Wolfes aus der Skizze des Nutzers; der Fluss ist die Grenze, die Furt der Übergang. Claude zieht den Umriss vor, der Nutzer kann ihn verschieben.
- Wolf am Tag: friedlich, streift langsam im Revier umher; kommt ihm die Figur näher als etwa 3 Kacheln, weicht er aus. Er greift nie an und ist nicht zu treffen.
- Werwolf in der Nacht: ein Nahkämpfer aus dem Baukasten von M13 und M14 – sieht, verfolgt, schlägt zu, ein Herz je Treffer. Er sieht nachts so weit wie am Tag, `night_sight_factor` 1. Den Bären greift er nicht an: `Perception` sucht nur in der Gruppe `players`.
- Besiegen: In der Steinzeit hat die Figur nur den Dash – ausweichen und fliehen. Bei einer späteren Reise mit Nahkampf oder Fernkampf lässt er sich besiegen: „Der Fluch ist gebrochen“, im Spielstand für das ganze Spiel gemerkt; der Wolf bleibt danach auch nachts friedlich. Als Begleiter wählbar wird er mit der Wahl des Begleiters vor jedem Level, einem eigenen Schritt mit dem Ausbau der Zeitkapsel.
- Platzhalter-Bilder aus dem Paket, bis der Nutzer eigene bringt: als Wolf `Actor/Animal/DogBlack/SpriteSheet.png` – graugrün, nur von der Seite, zwei Bilder –, als Werwolf `Actor/Monster/Beast2/Beast2.png` – graugrünes Ungeheuer, vier Richtungen mit je vier Bildern. Am 10.12.2026 vergrößert angesehen, siehe Grafik-Katalog unter „Prüfstand am Bild“. Ob `CharacterView` die Seitenansicht des Wolfs spiegeln kann, klärt der Bau.
- Zuerst in der Testkammer: ein kleines Revier mit Wolf – mit N alle Tageszeiten, mit Pos1 das Besiegen. Danach der Wolf in der Steinzeit.
- Werte in Werte-Dateien: Tempo, Abstand, Leben, Schaden, Dauer der Verwandlung. Abschaltbar: den Knoten des Wolfs löschen; ohne Uhr ist immer Tag, also nur der friedliche Wolf; ohne Revier jagt der Werwolf nicht. Mehrspieler: eine Uhr für alle, über Schaden entscheidet `Health`, er jagt jede Spielfigur im Revier.

**Zu entscheiden** – Claudes Vorschlag in Klammern:

1. Platzhalter grauer Hund und `Beast2`, bis eigene Bilder kommen? (ja)
2. Das Revier in der Steinzeit jenseits des Flusses, den Umriss zieht Claude vor? (ja)
3. „Fluch gebrochen“ schon mit T2, die Wahl des Begleiters erst mit dem Ausbau der Zeitkapsel? (ja)

Antwort des Nutzers im neuen Chat am 10.12.2026: „weiter“ – gebaut, siehe „T2 – Wolf & Werwolf (10.12.2026)“.

## T2 – Wolf & Werwolf (10.12.2026)

Fertig am 11.12.2026: Test bestanden („Ja alles passt soweit“); noch nicht hochgeladen. Begonnen am 10.12.2026 im neuen Chat nach „weiter“ zum Vorschlag oben, geliefert am 11.12.2026 als `wolf_werwolf.zip`. Grundlage: das Repo `8ae4256`. Der zweite Schritt von L1b.

**Antwort des Nutzers (10.12.2026)**, wörtlich: „Zum Vorschlag T2 – Wolf & Werwolf: weiter“. Damit gelten die drei Vorschläge: Platzhalter grauer Hund und `Beast2`, bis eigene Bilder kommen; das Revier in der Steinzeit jenseits des Flusses, den Umriss zieht Claude vor; „Fluch gebrochen“ schon mit T2, die Wahl des Begleiters erst mit dem Ausbau der Zeitkapsel.

**Was T2 bringt**

- Wolf `entities/enemies/wolf/wolf.tscn`: ein Tier, zwei Gestalten. Am Morgen und am Tag der Wolf, am Abend und in der Nacht der Werwolf. Zu Beginn des Abends verwandelt er sich in 1,5 s: Er steht still, sein Bild wechselt immer schneller zwischen Wolf und Werwolf, in der zweiten Hälfte zittert er, am Ende eine Staubwolke aus `FX/Smoke/SmokeCircular`. Zu Beginn des Morgens zurück, auch mitten in der Jagd. Ist es beim Erscheinen schon Abend oder Nacht – nach Laden, Tod oder F2 –, ist er gleich der Werwolf.
- Revier: neuer Baustein `Territory` (`components/territory/`), ein Vieleck, das man im 2D-Editor zieht. Wolf und Werwolf bleiben darin.
- Wolf am Tag: streift langsam im Revier umher; kommt ihm die Figur näher als 3 Kacheln, weicht er aus – weg von ihr, im Revier und um Wände herum –, ab 4 Kacheln streift er wieder. Er greift nie an, ist nicht zu treffen und nicht zu betäuben.
- Werwolf in der Nacht: ein Nahkämpfer aus dem Baukasten – streift im Revier, sieht nachts so weit wie am Tag (6 Kacheln im Kegel von 120°, hört 3 Kacheln), „!“, verfolgt mit 75 Pixeln je Sekunde – die Figur geht 80 –, beißt: ein Herz je Biss, höchstens einmal je Sekunde. Er jagt nur im Revier: Verlässt die Figur es, sucht er kurz an der Grenze – „?“ – und kehrt um. 60 Leben; jede Verwandlung füllt sie auf. Den Bären greift er nicht an.
- Besiegen: Fällt sein Leben auf 0, stirbt er nicht – der Fluch bricht: Rauch, oben in der Mitte „Werwolf“ und „Der Fluch ist gebrochen“, er wird wieder zum Wolf und bleibt es, auch nachts und nach dem Laden. Gemerkt im Spielstand als Merker `werewolf_curse_broken`; ein Abbruch der Reise verwirft ihn wie alles im Levelstand. In der Steinzeit hat die Figur nur den Dash – ausweichen und fliehen.
- Steinzeit: das Revier `Clearing/WolfTerritory` oben rechts jenseits des Flusses, samt der ganzen Furt – dort ist der Übergang gefährlich –; der Wolf startet bei (808, 152). Im Spiel ist das Revier unsichtbar, im Editor eine orange Fläche.
- Testkammer: die Wolfswiese `Rooms/WolfMeadow` unter der Halle, durch eine neue Lücke in der unteren Wand bei x 400 bis 448, 30 × 15 Kacheln mit grünem Boden; rechts das Revier, im Spiel eingeblendet – F1 blendet es aus –, links frei. Der Wolf der Testkammer hat einen eigenen Merker, `test_werewolf_curse_broken`, damit Tests die Steinzeit nicht ändern.
- Platzhalter-Bilder: Wolf `Actor/Animal/DogBlack/SpriteSheet.png` – zwei Bilder à 18 × 17, nur von der Seite, nach links gespiegelt –, Werwolf `Actor/Monster/Beast2/Beast2.png` in vier Richtungen.
- Für alle Gegner: Mit `territory` bemerkt und verfolgt ein Gegner nur Figuren im Revier; das Skript `roam_state.gd` lässt ihn darin streifen statt patrouillieren.

**Beim Bau entschieden oder ergänzt**

- Verwandlung: Das Bild wechselt neunmal zwischen beiden Gestalten, immer schneller, dazu Zittern, am Ende die Staubwolke – lesbarer als eine einzelne Wolke. Währenddessen ist er nicht zu treffen und greift nicht an. Das Heulen bringt A3.
- `CharacterView` spiegelt Skins, die eine Figur nur von der Seite zeigen: neues Feld `side_view` im Skin; nach links ist das gespiegelte Bild von rechts, nach oben und unten bleibt die letzte Seite. Dazu `set_skin()` – der Skin wechselt zur Laufzeit, gebaute Bilder werden gemerkt; ein im Editor ausgeblendeter `CharacterView` bleibt dabei aus.
- `DayPhaseGate` kann nur Bescheid sagen: neues Feld `hide_when_away`; mit ihm und `stop_when_away` aus bleibt der Wolf sichtbar und hört nur `active_changed`. Das Lagerfeuer bleibt, wie es war.
- Merker in `GameState` (Stand `flags`, `has_flag`, `set_flag`) statt eines eigenen Eintrags für den Fluch – für alles, was einmal geschieht und im ganzen Spiel gilt. Bitte über `flag_requested`, Meldung `flag_changed`. Die Version des Spielstands bleibt 2; ältere Spielstände haben keine Merker.
- Treffer am Wolf und während der Verwandlung machen nichts: Seine Trefferzone ist aus, und der Faktor auf Schaden ist 0 – auch für einen Treffer, der im selben Augenblick noch ankommt.
- Ahnungslos zählen Treffer am Werwolf doppelt, wie bei jedem Gegner: Mit dem Grundschwert sind es 20, dann 10 je Hieb – fünf Hiebe bis zum gebrochenen Fluch.
- Testkammer: eine eigene Wiese statt einer Ecke der Halle – dort wären Höhlenmensch und Steinwerferin dazugekommen; auf der Wiese steht das Revier mit seiner Grenze für sich.
- Beute: Die Liste `data/loot/werewolf.tres` ist leer und hängt am Signal `curse_broken` – eine Belohnung lässt sich dort ohne Code eintragen. Für Missionen meldet er das Ereignis `werewolf_cured`.
- In der Debug-Anzeige steht eine Zeile „Wolf“ mit dem Zustand, etwa „Friedlich“, „Ausweichen“, „Verwandlung“, „Streifen“, „Verfolgen“. In der Testkammer liegt sie unter dem Bildrand – siehe „Offene Punkte“.

**Ändern ohne Code**: Wolf am Tag, Verwandlung und Hinweis in `data/enemies/wolf.tres`; der Werwolf in `werewolf.tres` (Tempo, Zeiten), `werewolf_health.tres`, `werewolf_perception.tres`, `werewolf_bite.tres` und `werewolf_attack.tres`; die Bilder in `data/skins/wolf.tres` und `werewolf.tres`; die Staubwolke in `data/effects/wolf_transform.tres`; das Revier an den Ecken von `WolfTerritory`; der Merker am Wolf bei `curse_flag`.

Abschaltbar: den Wolf löschen; ohne `NightGate` oder ohne Uhr bleibt er immer der friedliche Wolf; ohne Revier streift er um seinen Startpunkt, und der Werwolf jagt nicht. Mehrspieler: eine Uhr für alle, er jagt jede Spielfigur im Revier, über Schaden entscheidet `Health`, über den Fluch `GameState`.

**Prüfliste T2** – geliefert als `wolf_werwolf.zip`; bestanden am 11.12.2026. Vorher Godot schließen, das ZIP nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen, Godot öffnen – es legt die `.uid`-Dateien der sechs neuen Skripte an. Die Testkammer startet man mit F6 in ihrer Szene; Pos1 schaltet dort Nahkampf und Dash frei.

1. Testkammer: Unten in der Halle hat die Wand eine Lücke – darunter liegt die grüne Wolfswiese. Rechts darauf eine orange Fläche mit Rand: das Revier; darin der Wolf, ein grauer Hund. Mit N bis zum Tag.
2. Wolf am Tag: langsam zu ihm gehen. Ab etwa 3 Kacheln weicht er aus, weg von der Figur, und bleibt dabei im Revier, auch in den Ecken. Steht man still, streift er wieder umher.
3. Pos1, den Wolf in eine Ecke des Reviers treiben und schlagen: kein Schaden, keine Zahl, kein Aufblitzen.
4. Verwandlung: an den Rand des Reviers stellen, N bis zum Abend. Oben in der Mitte „Die Nacht bricht herein“; der Wolf steht still, sein Bild wechselt immer schneller zum Werwolf, er zittert, eine Staubwolke – nach etwa 1,5 s ist er der Werwolf.
5. Werwolf: ins Revier gehen. Er bemerkt die Figur („!“), verfolgt sie – etwas langsamer, als sie geht – und beißt: ein Herz je Biss. Weglaufen, Sprinten mit Umschalt und der Dash helfen.
6. Grenze: aus dem Revier nach links laufen. Er folgt bis an die Grenze, sucht kurz („?“) und kehrt um; draußen ist man sicher.
7. Morgen mitten in der Jagd: im Revier jagen lassen, dann N bis „Ein neuer Tag beginnt“ – er verwandelt sich zurück und ist wieder friedlich.
8. Besiegen: N bis zur Nacht, den Werwolf mit dem Schwert schlagen – Lebensleiste und Zahlen. Bei 0: Rauch, oben „Werwolf“ und „Der Fluch ist gebrochen“, er wird zum Wolf. N bis zur nächsten Nacht: Er bleibt der Wolf. F2: weiter der Wolf.
9. Bild ab und wieder in die Testkammer – ohne abgeschlossenes Level beginnt sie gleich von vorn, sonst über die Zeitsteuerung: Der Fluch gilt nicht mehr, nachts ist wieder der Werwolf da.
10. Steinzeit: F5, „Start“, ein leerer Platz, Esc überspringt den Prolog. Von der Zeitkapsel nach rechts oben zur Furt mit den Steinen. Am Tag der Wolf jenseits des Flusses; mit N bis zur Nacht: In der Furt kommt der Werwolf, zurück am nahen Ufer ist man sicher. Ohne Waffen bleibt nur ausweichen. Die Debug-Anzeige zeigt die Zeile „Wolf“.
11. Esc während einer Verwandlung: Solange das Pausenmenü offen ist, steht sie.

Ergebnis: bestanden am 11.12.2026 – „Ja alles passt soweit“. Weitere Änderungen am Verhalten möchte der Nutzer erst, wenn sich das Level konkretisiert. Hochzuladen: alles aus `wolf_werwolf.zip`, die `.uid`-Dateien der sechs neuen Skripte, `project.godot`.

## T3 – Bienen (11.12.2026)

Fertig am 11.12.2026: Test bestanden bis auf Punkt 4, den der Nutzer geändert haben wollte; die Nachbesserung `bienen_fernkampf.zip` bestanden – „Alles passt perfekt -> spätere änderungen werden wir dann amchen wenn das erste Level finalisiert wird -> also z.b. ANpassung schaden, geschwindigkeit + Verhalten“; noch nicht hochgeladen. Gebaut und geliefert am 11.12.2026 als `bienen.zip`. Grundlage: Claudes Arbeitskopie mit T2 – das Repo stand bei `8ae4256`, noch ohne T2. Der dritte Schritt von L1b, ohne eigenen Vorschlag: Der Vorschlag unter L1b – „Tiere – Vorschlag“ – ist entschieden, die Bienenwabe laut Entscheidung 6 unter T1 vorerst nur ein Gegenstand.

**Auftrag des Nutzers (11.12.2026)**, wörtlich: „Ja alles passt soweit, weitere änderungen wie nochmal die Überarbeitung des Verhaltens würde ich gerne dann weiter machen, wenn sich das Level konkretisiert... mach bitte jetzt mit T3 weiter“.

**Was T3 bringt**

- Bienenstock `world/beehive/beehive.tscn` – neu; ersetzt `world/harvestable/beehive.tscn`, das der Nutzer löscht. E gibt wie bisher einmal Honig, die Bienen bleiben dabei friedlich – die Mission „Proviant“ braucht ihn.
- Bienen: Jeder Stock würfelt drei bis fünf. Am Morgen und am Tag fliegen sie nach und nach zu einer Blume im Umkreis von 8 Kacheln, sammeln dort 2 bis 4 s Nektar, fliegen zurück und rasten 1,5 bis 5 s im Stock. Zu Beginn des Abends fliegen alle heim, nachts bleiben sie im Stock. Ohne Blumen schwirren sie in 2,5 Kacheln um den Stock. Sie fliegen über allem, ohne Kollision, schlingern ein wenig, ihr Schatten bleibt am Boden. Rein fürs Auge; jeder Rechner lässt sie selbst fliegen.
- Blumen: `world/flower/flower.tscn` (rot) und `flower_white.tscn` (weiß), flach am Boden, ohne Kollision, Gruppe `flowers`.
- Zerstören mit jeder Waffe – so seit der Nachbesserung, in `bienen.zip` noch nur mit Nahkampf: 30 Leben, drei Schwerthiebe oder zwei Steine. Zerstört: Splitter, der Platzhalter wird dunkelbraun, Bienenwabe und Honig fallen heraus, die Bienen sind weg, E wirkt nicht mehr, Ereignis `beehive_destroyed` für Missionen. Der Rest des Stocks hält weiter auf.
- Schwarm `entities/enemies/bee_swarm/bee_swarm.tscn`: quillt 0,5 s aus dem Stock und fliegt dann zur Figur, von der der letzte Treffer kam. Ist sie weiter weg als 8 Kacheln, fliegt er sie mit 110 Pixeln je Sekunde an; ist sie ihm einmal so nah, jagt er mit 90 – die Figur geht 80 und sprintet 130. Er fliegt über alles hinweg und sticht: ein Viertel Herz, höchstens einmal je Sekunde. Nach 15 s verfliegt er; früher, wenn die Figur nach dem Erreichen 1 s lang weiter als 8 Kacheln weg ist, wenn sie unsichtbar ist und wenn sie stirbt. Treffen lässt er sich nicht. In der Debug-Anzeige steht die Zeile „Schwarm“, solange es ihn gibt.
- Bienenwabe: neuer Gegenstand `data/items/honeycomb.tres`, Art Material, Stapel 99, vorerst nur im Inventar.
- Gegner zentral: neue Meldung `enemy_requested(scene, origin, setup)` und der `EnemySpawner` (`entities/enemies/enemy_spawner.tscn`) im `LevelFrame` und in der Testkammer – die eine Stelle, an der gerufene Gegner erscheinen.
- Spielstand: Geerntet und zerstört merkt sich der Stock im Levelstand – nach Tod, F2 und Laden bleibt er zerstört, ohne Bienen und ohne Schwarm; ein Abbruch der Reise stellt ihn wieder her. Name und Pfad `Beehive` in den Leveln sind geblieben, alte Spielstände passen.
- Testkammer: um den Stock im Ostraum die Blumen `FlowerA` bis `FlowerD`. Steinzeit: um den Stock bei (344, 760) die Blumen `FlowerA` bis `FlowerE`.

**Beim Bau entschieden oder ergänzt**

- Platzhalter: Die Bienen malt der Code – drei mal zwei Pixel, gelber Leib, dunkler Streifen, Flügel in zwei Bildern; in `data/animals/bees.tres` lässt sich ein Bild eintragen, mit zwei Bildern nebeneinander. Blumen aus `Backgrounds/Tilesets/TilesetFloorDetail.png`, Zellen (5, 2) rot und (2, 0) weiß; die Bienenwabe hat das Symbol `Items/Resource/GemYellow.png`. Der Stock bleibt das gelbe Quadrat, zerstört dunkelbraun.
- Der Schwarm ist schneller, als die Figur geht, aber langsamer, als sie sprintet, und wendet träge. Geprüft: Mit einem vollen Sprint oder Sprint und Dash entkommt man ohne Stich; wer nur geht, entkommt nicht. Wer stehen bleibt, bekommt in 15 s etwa 15 Stiche – fast 4 Herzen.
- Die Beute fällt heraus wie bei allem Zerstörbaren und wird beim Darüberlaufen aufgesammelt, während der Schwarm jagt; liegt sie auf der Figur, ist sie sofort im Inventar. Der Honig mit E am heilen Stock kommt weiter direkt ins Inventar.
- Splitter: die der Kiste (`debris_crate.tres`), bis es ein Bild gibt.
- Ein eigener Ordner `world/beehive/` statt `harvestable/`: Der Stock ist jetzt Ernte, Ziel und Bienenvolk. Sein Skript `Beehive` erbt `Harvestable`.
- Der `EnemySpawner` sortiert mit Y-Sort – für spätere Gegner am Boden; der Schwarm liegt ohnehin über allem.

**Ändern ohne Code**: Bienen in `data/animals/bees.tres` – Zahl, Umkreis, Tempo, Schlingern, Flughöhe, Nektar, Pausen, Farben oder ein Bild; der Schwarm in `data/enemies/bee_swarm.tres` – Verzögerung, Tempo, Wendigkeit, Dauer, Aufgeben, Stich, Zahl der Bienen; das Leben des Stocks in `data/destructibles/beehive_health.tres`; die Beute in `data/loot/beehive_destroyed.tres`; die Tageszeiten der Bienen am Knoten `BeeColony/DayGate` im Stock; Blumen hinlegen, verschieben, löschen.

Abschaltbar: `BeeColony` im Stock löschen – keine Bienen; `swarm_scene` am Stock leeren – kein Schwarm; den `EnemySpawner` löschen – in diesem Level keine gerufenen Gegner; `Health` oder `Hurtbox` am Stock löschen – nicht zu zerstören; Blumen löschen – die Bienen schwirren um den Stock. Mehrspieler: Ob der Stock zerstört ist, entscheidet `_break()` am Stock; den Schwarm baut der `EnemySpawner`, Ziel und Ende entscheidet der Schwarm – später beim Gastgeber; Schaden über `Health`, Beute über den `LootSpawner`; die Bienen sind rein lokal.

**Prüfliste T3** – geliefert als `bienen.zip`; am 11.12.2026 bestanden bis auf Punkt 4, siehe Nachbesserung. Vorher Godot schließen, das ZIP nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen, die alte Datei `world/harvestable/beehive.tscn` löschen, Godot öffnen – es legt die `.uid`-Dateien der sieben neuen Skripte an. Die Testkammer startet man mit F6 in ihrer Szene.

1. Testkammer, Ostraum: um den gelben Stock vier Blumen, rot und weiß. Mit N bis zum Tag: Drei bis fünf winzige gelbe Bienen mit schlagenden Flügeln und Schatten fliegen zu den Blumen, schweben dort ein paar Sekunden und fliegen zurück.
2. N bis zum Abend: Alle Bienen fliegen heim, nachts ist keine draußen. N bis zum Morgen: Nach und nach fliegen sie wieder aus.
3. E am Stock: Honig kommt ins Inventar, die Bienen bleiben friedlich. Ein zweites E gibt nichts.
4. Pos1, dann mit der rechten Maustaste Steine auf den Stock werfen: Sie prallen mit Funken ab, der Stock bleibt heil. – Geändert mit der Nachbesserung: Steine zerstören ihn jetzt.
5. Den Stock mit dem Schwert schlagen: Nach drei Hieben ist er zerstört – Splitter, er wird dunkel, Bienenwabe und Honig fallen heraus, die Bienen sind weg, E wirkt nicht mehr.
6. Schwarm: Ein gelber Schwarm quillt aus dem Stock und verfolgt die Figur; je Stich ein Viertel Herz, höchstens einer je Sekunde. Die Debug-Anzeige zeigt die Zeile „Schwarm“ – in der Testkammer womöglich unter dem Bildrand.
7. Fliehen: mit Umschalt sprinten, dazu der Dash mit der Leertaste – der Schwarm bleibt zurück und verfliegt. Nur gehen reicht nicht. Bleibt man stehen, verfliegt er nach etwa 15 s.
8. Bienenwabe und Honig aufheben – darüberlaufen; im Inventar (Tab) steht die Bienenwabe, als Symbol ein gelber Edelstein.
9. F2: Der Stock bleibt zerstört, ohne Bienen. Bild ab und wieder in die Testkammer: Er ist heil, mit Bienen.
10. Steinzeit: F5, „Start“, ein leerer Platz, Esc überspringt den Prolog. Von der Zeitkapsel nach links unten zum Stock mit fünf Blumen: Am Tag fliegen die Bienen; E gibt den Honig für „Proviant“. Ohne Nahkampf lässt er sich nicht zerstören.
11. Esc, während der Schwarm jagt: Solange das Pausenmenü offen ist, steht er still.

Ergebnis: bestanden am 11.12.2026 bis auf Punkt 4 – „Der REst der PRüfliste passt“. Punkt 4 hat der Nutzer geändert haben wollen, siehe Nachbesserung.

**Nachbesserung Fernkampf (11.12.2026)** – geliefert als `bienen_fernkampf.zip`; bestanden am 11.12.2026. Wunsch des Nutzers, wörtlich: „genau dann würde ich den Plan ändern bzw. Präzisieren. Weil wenn der Spieler zurückreist und er hat z.b. schon Fernkampf freigeschalten -> dann könnte er ja auch den Bienenstock mit Fernkampf zerstören. Der REst der PRüfliste passt“.

- Die Trefferzone des Stocks nimmt jetzt alle Arten von Treffern an – Hiebe, Geschosse, Explosionen. Zwei Steine zerstören ihn, Pfeile drei, Dynamit zwei.
- Der Stock merkt sich die Richtung des letzten Treffers und gibt sie dem Schwarm mit: `enemy_requested` hat dafür eine dritte Angabe `setup`, der `EnemySpawner` reicht sie an `apply_setup()` des Gegners. Der Schwarm fliegt zur Figur in der Gegenrichtung, ohne Richtung zur nächsten.
- Erreicht hat der Schwarm die Figur, sobald sie ihm einmal näher als 8 Kacheln ist – schon beim Ausquellen. Vorher fliegt er sie mit `approach_speed` 110 an, schneller, als sie geht, und gibt wegen Abstand nicht auf; danach jagt er mit 90 wie bisher. Wer mit dem Schwert oder aus der Nähe zerstört, merkt also keinen Unterschied; wer aus der Ferne wirft, entkommt ihm nicht im Gehen.
- In der Debug-Zeile „Schwarm“ steht im Anflug „fliegt an“, danach „verfolgt“.

**Prüfliste Nachbesserung Fernkampf** – Vorher Godot schließen, `bienen_fernkampf.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen, Godot öffnen.

1. Testkammer, Pos1, aus etwa 5 Kacheln mit der rechten Maustaste Steine auf den Stock werfen: Schadenszahlen, nach zwei Treffern ist er zerstört – Bienenwabe und Honig fallen heraus, der Schwarm kommt zu dir.
2. Bild ab und wieder in die Testkammer. Unten links im Ostraum stehen – gut 10 Kacheln vom Stock – und von dort werfen, danach nur gehen: Der Schwarm holt dich ein; in der Debug-Zeile, wenn sie zu sehen ist, erst „fliegt an“, dann „verfolgt“.
3. Bild ab, wieder in die Testkammer, den Stock mit dem Schwert zerstören und sofort sprinten: Der Schwarm bleibt zurück und verfliegt – wie bisher.

Ergebnis: bestanden am 11.12.2026 – „Alles passt perfekt -> spätere änderungen werden wir dann amchen wenn das erste Level finalisiert wird -> also z.b. ANpassung schaden, geschwindigkeit + Verhalten“. Schaden, Tempo und Verhalten der Tiere stimmt der Nutzer ab, wenn Level 1 fertig gestaltet wird.

## Vorschlag T4 – Ameisen (11.12.2026)

Der vierte und letzte Schritt von L1b. Vorgelegt am 11.12.2026 mit dem Abschluss von T3, im Plan-Dokument im Tab „Plan & Status“ unter Phase 5. Gebaut wird nach „weiter“ oder mit den Änderungen des Nutzers. Grundlage: „Tiere – Vorschlag“ unter L1b, entschieden am 10.12.2026 – ein Ameisenhaufen schickt sechs bis zwölf Ameisen über eine Ameisenstraße zu einem Ziel und zurück, flach am Boden, ohne Kollision, nicht angreifbar, sie stieben auseinander, wenn die Figur hindurchläuft, am Tag unterwegs, nachts im Bau, nur fürs Auge –, die Vorgabe des Nutzers „kleine NPC um SPiel zu beleben“ und das Repo mit T3.

**Was T4 bringt**

- Ameisenhaufen: neue Szene `world/ant_hill/ant_hill.tscn`, ein kleiner Hügel ohne Kollision – die Figur geht darüber.
- Ameisenstraße: Der Haufen hat ein Kind `Trail`, eine Linie, die der Nutzer im 2D-Editor Punkt für Punkt zieht – wie das Revier des Wolfs. Die Ameisen laufen sie bis zum Ende, kehren um und laufen zurück; auf dem Rückweg tragen sie einen hellen Krümel. Ohne Linie laufen sie zu einem Punkt in der Nähe.
- Ameisen: sechs bis zwölf je Haufen, hintereinander mit kleinen Abständen, leicht schlängelnd, flach am Boden unter allen Figuren, ohne Kollision, nicht angreifbar.
- Aufscheuchen: Läuft eine Figur durch die Straße, stieben die Ameisen in ihrer Nähe auseinander und finden nach ein, zwei Sekunden zurück.
- Tageszeit: am Morgen und am Tag unterwegs, am Abend laufen alle heim, nachts im Bau – wie die Bienen über einen `DayPhaseGate`.
- Nur fürs Auge: entscheidet nichts, jeder Rechner lässt seine Ameisen selbst laufen; die Werte in `data/animals/ants.tres`.
- Zuerst in der Testkammer – ein Haufen mit kurzer Straße links auf der Wolfswiese –, dann in der Steinzeit.

**Zu entscheiden** – Claudes Vorschlag in Klammern:

1. Platzhalter, bis die eigenen Bilder kommen: Die Ameisen malt der Code – zwei Pixel, dunkelbraun, der Krümel hell –, der Haufen ist ein brauner Hügel als Platzhalter? (ja)
2. Steinzeit: ein Haufen nahe der großen Eiche, die Straße zu den Beerenbüschen – die Linie zieht Claude vor, der Nutzer verschiebt sie? (ja)

Antwort des Nutzers am 11.12.2026 im neuen Chat: „weiter“ – beide Vorschläge gelten. Gebaut ist T4, siehe „T4 – Ameisen (11.12.2026)“; dort steht auch, was beim Bau anders kam als hier: Die Linie ist der Haufen selbst, kein Kind `Trail`.

## T4 – Ameisen (11.12.2026)

Gebaut und geliefert am 11.12.2026 als `ameisen.zip`, getestet am selben Tag – „Ja passt“ – mit dem Wunsch, die Ameisen zu Statisten zu machen; nachgebessert und geliefert als `ameisen_statisten.zip`, es ersetzt `ameisen.zip` ganz. Test bestanden am 11.12.2026 („alles passt“) – T4 ist fertig, abgeschlossen mit `t4_abschluss.zip`, und damit L1b. Grundlage: `d568d4a` mit T3. Der vierte und letzte Schritt von L1b, nach dem Vorschlag darüber.

**Auftrag des Nutzers (11.12.2026)**, wörtlich: „Neuer Chat für TimeTraveller, weiter nach T3 – Bienen. Lies zuerst die Stand-Datei und das Repo. Ist hochgeladen. Zum Vorschlag T4 – Ameisen: weiter“.

**Was T4 bringt** – Stand nach der Nachbesserung „Statisten“

- Statisten: eine neue Art von NPC, die die Welt nur belebt. Grundlage ist die Klasse `ExtraNpc` in `entities/npcs/extras/`, Gruppe `extras`: Statisten gehen ihre Wege, lassen sich nicht ansprechen, nicht angreifen und vom Spieler nicht beeinflussen, haben keine Kollision und entscheiden nichts; jeder Rechner lässt sie selbst laufen. Ein Kind `DayGate` bestimmt, wann sie aktiv sind.
- Ameisenhaufen `entities/npcs/extras/ant_hill/ant_hill.tscn`: ein kleiner brauner Hügel flach am Boden (Ebene -5), ohne Kollision – die Figur geht darüber. Er ist selbst die Ameisenstraße: ein `Line2D`, dessen Punkte der Nutzer im 2D-Editor zieht.
- Ameisen (`AntColony`, ein `ExtraNpc`): Jeder Haufen würfelt sechs bis zwölf. Sie verlassen den Bau nacheinander im Abstand von 0,4 bis 0,8 s und laufen als Kolonne mit 12 Pixeln je Sekunde bis zum Ende der Linie, bleiben dort 0,6 bis 1,2 s stehen, kehren um und rasten 0,5 bis 1,5 s im Bau. Hin und zurück liegen sie je ein Pixel neben der Linie und schlängeln sich ein wenig. Ohne Linie laufen sie zu einem Punkt 2,5 Kacheln entfernt.
- Unbeeinflusst: Figuren und Begleiter laufen über sie hinweg, die Ameisen gehen einfach weiter.
- Tageszeit: Am Morgen und am Tag unterwegs, am Abend laufen alle heim, nachts im Bau – über `AntColony/DayGate` wie bei den Bienen. Beginnt der Haufen am Tag – Start, Laden, Tod –, laufen die Ameisen schon: Er rechnet 40 s im Voraus.
- Nur fürs Auge: flach unter allen Figuren (Ebene -4), ohne Kollision, nicht angreifbar; merkt sich nichts im Spielstand.
- Testkammer: links auf der Wolfswiese `Rooms/WolfMeadow/AntHill` bei (56, 64) mit einer Straße von 144 Pixeln nach rechts unten; die Linie ist eingeblendet (`debug_draw`), F1 blendet sie aus. Steinzeit: `Clearing/AntHill` bei (228, 232) rechts unterhalb der großen Eiche; die Straße von 183 Pixeln endet zwischen den Beerenbüschen A und B bei (384, 322).

**Beim Bau entschieden oder ergänzt**

- Die Linie ist der Haufen selbst, kein Kind `Trail`: Kinder einer eingesetzten Szene zeigt der Editor erst mit „Editierbare Kinder“. So wählt man den Haufen und zieht die Punkte – wie beim Revier. Im Spiel bleibt die Linie da, aber durchsichtig, damit Hügel und Ameisen sichtbar bleiben.
- Die Ameisen kommen am Eingang heraus – `entrance` am Kind `AntColony`, (0, -6), das Loch im Hügel – und laufen von dort zum ersten Punkt der Linie; liegt er näher als 2 Pixel, wird er übersprungen. Am Eingang und am Ende laufen sie auf 6 Pixeln zur Linie zusammen.
- Kolonne: Kurze Abstände beim Aufbruch und kurze Rast halten die Ameisen zusammen; sie laufen als Zug hin und zurück, dazwischen ist die Straße eine Weile leer.
- Platzhalter: Die Ameise malt der Code – zwei dunkelbraune Pixel in Laufrichtung, in acht Richtungen. In `data/animals/ants.tres` lässt sich ein Bild eintragen, mit Blick nach rechts, Bilder nebeneinander; es wird in Schritten von 90 Grad in die Laufrichtung gedreht – mit einem Ersatzbild geprüft. Der Hügel besteht aus sechs Flächen im Kind `Mound`, 14 × 8 Pixel mit Schatten, Licht und Loch – er ist auch im Editor zu sehen.
- Im Paket gibt es keine Ameise und keinen Ameisenhaufen, siehe Grafik-Katalog.

**Nachbesserung „Statisten“ (11.12.2026)**

Ergebnis der Prüfliste T4, wörtlich: „Ja passt -> die ameisen sollen zur klasse der NPC gehören, welche als Statisten dienen -> Die Ameisen sollen nicht vom Spieler beeinflusst werden, sie gehen einfach nur Ihre strecke hin und her -> später fügen wir noch hinzu das Sie z.b. kleine Objekte transportieren könnten (z.b. Blätter) das aber als Bonus. Also nur Statisten“.

- Neu: die Klasse `ExtraNpc` (`entities/npcs/extras/extra_npc.gd`) für alle Statisten – Gruppe `extras`, die Tageszeit über ein Kind `DayGate`; `AntColony` erbt sie.
- Die Ameisen liegen jetzt unter `entities/npcs/extras/ant_hill/` statt `world/ant_hill/`; die Werte bleiben in `data/animals/ants.tres`.
- Entfallen: das Aufscheuchen – Figuren und Begleiter laufen über die Ameisen hinweg – und der Krümel auf dem Rückweg. Am Ende der Straße bleiben sie nur kurz stehen (`end_pause_min`, `end_pause_max`, vorher `pickup_time_min`, `pickup_time_max`). Ohne das Aufscheuchen laufen sie wie die Bienen im Takt der Bilder (`_process`).
- Später als Bonus: Die Ameisen tragen kleine Dinge, etwa Blätter.

**Ändern ohne Code**: alle Werte in `data/animals/ants.tres` – Zahl, Tempo, Abstände, Pausen, Spur und Schlängeln, Farbe oder ein Bild; die Linie und den Ort jedes Haufens im Editor; den Eingang am Kind `AntColony`; die Tageszeiten am Knoten `AntColony/DayGate`; die Linie im Spiel zeigen mit `debug_draw`.

Abschaltbar: den Haufen löschen – keine Ameisen; nur `AntColony` löschen – ein Hügel ohne Ameisen; `DayGate` löschen – sie laufen auch nachts; die Punkte der Linie löschen – sie laufen zu einem Punkt in der Nähe. Mehrspieler: Statisten sind rein lokal, jeder Rechner lässt sie selbst laufen.

**Prüfliste T4** – geliefert als `ameisen.zip`; am 11.12.2026 bestanden („Ja passt“), dazu der Wunsch „Statisten“, siehe Nachbesserung. Punkt 2 und 3 gelten seitdem nicht mehr: Die Ameisen stieben nicht mehr auf, sie gehen einfach weiter; der Krümel aus Punkt 1 ist entfallen. Vorher Godot schließen, das ZIP nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen, die alte Datei `world/harvestable/beehive.tscn` löschen, Godot öffnen – es legt die `.uid`-Dateien der drei neuen Skripte an. Die Testkammer startet man mit F6 in ihrer Szene.

1. Testkammer, durch die Lücke in der unteren Wand auf die Wolfswiese: Links liegt ein brauner Hügel, von ihm führt eine orange Linie nach rechts unten. Am Tag laufen darauf winzige dunkle Ameisen hintereinander hin und zurück, auf dem Rückweg mit hellem Krümel vorn.
2. Von der Lücke gerade nach unten laufen, quer über die Straße: Die Ameisen in der Nähe stieben auseinander, bleiben kurz stehen und laufen nach ein, zwei Sekunden zurück zur Linie.
3. Auf der Straße stehen bleiben: Die Ameisen laufen unter der Figur hindurch, ohne aufzustieben.
4. N bis zum Abend: Alle laufen heim, nachts ist keine draußen. N bis zum Morgen: Nach und nach kommen sie wieder heraus.
5. F1: Die Linie verschwindet mit der Debug-Anzeige, die Ameisen laufen weiter; noch einmal F1 zeigt sie wieder.
6. Esc, während Ameisen laufen: Solange das Pausenmenü offen ist, stehen sie still.
7. Im Editor: in `levels/test_chamber/test_chamber.tscn` unter `Rooms/WolfMeadow` den Knoten `AntHill` wählen – der Hügel ist zu sehen – und oben in der Leiste mit den Werkzeugen für Punkte einen Punkt verschieben. Mit F6 starten: Die Ameisen laufen die neue Linie. Danach zurückstellen – Strg+Z, dann Strg+S –, damit die Testkammer wie geliefert bleibt.
8. Steinzeit: F5, „Start“, ein leerer Platz, Esc überspringt den Prolog. Zur großen Eiche oben links: Rechts unterhalb liegt der Hügel, die Ameisen laufen am Tag zu den Beerenbüschen und zurück; die Linie ist dort unsichtbar. Hindurchlaufen scheucht sie auf.

Ergebnis: bestanden am 11.12.2026, mit der Nachbesserung „Statisten“.

**Prüfliste Statisten** – geliefert als `ameisen_statisten.zip`; es ersetzt `ameisen.zip` ganz. Vorher Godot schließen und im Projekt den Ordner `world/ant_hill/` löschen, samt den `.uid`-Dateien darin – sonst gibt es die Klassen doppelt. Dann das ZIP nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen, Godot öffnen – es legt die `.uid`-Dateien der vier Skripte an.

1. Godot öffnet ohne Fehler; `world/ant_hill/` gibt es nicht mehr, dafür `entities/npcs/extras/` mit `extra_npc.gd` und dem Ordner `ant_hill/`.
2. Testkammer, Wolfswiese: Die Ameisen laufen wie bisher hin und zurück, jetzt ohne hellen Krümel.
3. Von der Lücke gerade nach unten über die Straße laufen, dann auf ihr stehen bleiben: Die Ameisen gehen einfach weiter, keine weicht aus.
4. Steinzeit an der Eiche: wie bisher; Hindurchlaufen stört sie nicht.

Ergebnis: bestanden am 11.12.2026, wörtlich: „alles passt“.

## Vorschlag L1c – Gegner, NPCs & Boss der Steinzeit (11.12.2026)

Vorgelegt am 11.12.2026 im neuen Chat auf den Wunsch des Nutzers, ausgearbeitet im Plan-Dokument: im Tab „Konzept“ unter „NPCs & Gegner“ der Abschnitt „Gegner, NPCs & Boss der Steinzeit“ mit einer Karte der Steinzeit, im Tab „Plan & Status“ unter Phase 5. Am 12.12.2026 entschieden, mit einer Änderung: Der Werwolf lässt sich in der Steinzeit nicht besiegen – C2 entfällt.

**Wunsch des Nutzers (11.12.2026)**, wörtlich: „[Wie weit die Steinzeit angeordnet ist, welche Gegner, NPCs und welchen Boss du dir vorstellst] Nach mir: da steinzeit erstmal nur das 1. Level ist und damit eine Einführung in das SPiel , gibt es nur einen "optionalen Boss" (den Werwolf), aber man muss ihn nicht besiegen um das Level abzuschließen“. Die Steinzeit war noch nicht angeordnet.

**Der Vorschlag**

- Leitidee: Die Gefahr kommt aus der Wildnis, die Menschen der Sippe sind Freunde. Jeder Gegner lehrt eine Art auszuweichen, alles mit dem Dash; besiegen lassen sich die Tiere in der Steinzeit nicht.
- Ansturm als gemeinsamer Kniff: Der Gegner duckt sich kurz als Vorwarnung, dann stürmt er geradeaus; ein Dash zur Seite, und er läuft ins Leere; prallt er gegen Fels, Baum oder Wand, ist er benommen.
- Wildschwein auf der Wiese bei den Beerenbüschen, der erste Gegner nach dem Dash – ein halbes Herz, nachts schläft es. Affe an einem Baum auf dem Weg zum See: wirft Früchte, ein Viertel Herz, Deckung hilft, nachts schläft er. Zwei Fledermäuse an der Höhlendecke bei den Zeichen: Sturzflug, ein Viertel Herz.
- Werwolf als optionaler Boss: dazu ein Ansprung; prallt er gegen einen von vier Prallsteinen im Revier, ist er benommen und verliert ein Drittel seines Lebens; nach drei Aufprallen ist der Fluch gebrochen; eine Boss-Leiste mit seinem Namen – entfallen, siehe die Antwort zu Frage 1.
- Sippe – drei vorhandene NPCs mit neuen Gesprächen: Der Jäger an der Furt warnt vor der Nacht und gibt die Nebenmission „Der Fluch des Wolfes“; die Sammlerin am Lagerfeuer gibt die Nebenmission „Feuerholz“ – fünf Äste vom Boden gegen einen Fellumhang –; der Schamane am Lagerfeuer erzählt vom Reisenden und deutet auf die Höhle. Das Lagerfeuer aus T1 kommt in die Steinzeit. Belohnung für den gebrochenen Fluch: der Wolfszahn, ein Anhänger mit einem Herz mehr; der Wolf wird später der zweite Begleiter.
- Die Pflichtmissionen bleiben: Wasser, Proviant, Rätsel. Die beiden neuen sind Nebenmissionen.
- Platzhalter-Bilder aus dem Paket, am 11.12.2026 vergrößert angesehen: `Actor/Animal/WildBoar/SpriteSheet.png`, `Actor/Animal/Monkey/SpriteSheetBrown.png`, `Actor/Monster/BlueBat/SpriteSheet.png` – siehe Grafik-Katalog.
- Bauen in vier Schritten, jeder zuerst in der Testkammer: C1 Ansturm & Wildschwein; C2 Werwolf als Boss – entfallen –; C3 Affe & Fledermäuse; C4 Sippe mit Lagerfeuer, Nebenmissionen und Belohnungen.

**Zu entscheiden** – Claudes Vorschlag in Klammern, dazu die Antwort des Nutzers vom 12.12.2026:

1. Der Werwolf lässt sich schon in der Steinzeit besiegen – mit dem Dash gegen die Prallsteine gelockt? (ja) – Antwort: „wolf ist nicht besiegbar (erst später)“. Er bleibt, wie er mit T2 gebaut ist; C2 entfällt, mit ihm Prallsteine und Boss-Leiste.
2. In der Steinzeit nur Tiere als Gegner; Höhlenmensch und Steinwerferin aus M13 und M14 bleiben in der Testkammer? (ja) – Antwort: „ja“.
3. Belohnungen: Fellumhang für „Feuerholz“, Wolfszahn mit einem Herz mehr für den gebrochenen Fluch? (ja) – Antwort: „ja“. Die Nebenmission „Der Fluch des Wolfes“ lässt sich damit erst bei einer späteren Reise mit Waffen erfüllen.

Dazu „Weiter“ – gebaut ist C1, siehe „C1 – Ansturm & Wildschwein (12.12.2026)“; auf den Wunsch des Nutzers, schon vor dem Test weiterzumachen, am selben Tag C3, siehe „C3 – Affe & Fledermäuse (12.12.2026)“. Beide sind am 12.12.2026 fertig, die Fledermäuse zurückgestellt; offen ist C4 – Sippe.

## C1 – Ansturm & Wildschwein (12.12.2026)

Gebaut am 12.12.2026 nach „Weiter“ zum entschiedenen Vorschlag L1c, geliefert als `wildschwein.zip`; Grundlage: `8ce631b` ohne `world/ant_hill/` und `world/harvestable/beehive.tscn`. Der erste Schritt von L1c. Am selben Tag getestet und zweimal nachgebessert, fertig am 12.12.2026: Was hier steht, ist der erste Bau; den Ablauf des Wildschweins seit den Tests beschreiben „Nachbesserung C1 & C3 (12.12.2026)“, „Zweite Nachbesserung C1 – Endpunkt & Rückstoß (12.12.2026)“ und „Festlegungen“.

**Was C1 bringt**

- Ansturm: das Angriffs-Modul `EnemyChargeAttack` (`entities/enemies/attacks/enemy_charge_attack.gd`) für den Baukasten aus M14, die Werte in einer `ChargeStats` (`charge_stats.gd`). Der Gegner duckt sich – er steht, blickt zur Figur und zittert, hinter ihm Staub –, dann stürmt er geradeaus los, dorthin, wo die Figur beim Losstürmen stand. Seine Trefferzone `ChargeHitbox` ist nur dabei scharf. Trifft er die Figur, hält er an. Prallt er frontal gegen Fels, Baum oder Wand, ist er benommen – über seinen `Stunnable`, wie bei Stun, mit dem weißen Ring und einer Staubwolke. Am Rand seines Reviers und am Ende seiner Strecke bleibt er stehen. Danach verschnauft er und kann nach einer Pause wieder losstürmen.
- Gegnertyp Stürmer: `entities/enemies/charge_enemy.tscn` erbt `enemy.tscn` – die Trefferzone `ChargeHitbox` (22 × 20, Maske `player_hurtbox`), das Modul `Attacks/Charge`, Staub `WindupDust` und `CrashDust`.
- Schlafen: `SleepyEnemy` (`entities/enemies/sleepy_enemy.gd`) erbt `Enemy` – ein Gegner, der zu bestimmten Tageszeiten schläft. Wann, sagt sein Kind `SleepGate`, ein `DayPhaseGate`, das nur Bescheid sagt; `phases` sind die Schlafenszeiten. Ist Schlafenszeit und streift er, legt er sich hin: Zustand `Sleep` (`entities/enemies/states/sleep_state.gd`) – er steht, bemerkt niemanden, über ihm „zZ“ (`data/effects/emote_sleep.tres`, `Ui/Emote/emote28.png`). Jagt er gerade, schläft er erst, wenn er wieder streift. Am Morgen wacht er auf. Ein Treffer weckt ihn – ahnungslos doppelter Schaden –, danach legt er sich wieder hin.
- Wildschwein `entities/enemies/wild_boar/wild_boar.tscn`: erbt den Stürmer, Skript `SleepyEnemy`; `Patrol` mit `roam_state.gd` – Streifen im Revier –; schläft am Abend und in der Nacht. Platzhalter-Bild `Actor/Animal/WildBoar/SpriteSheet.png`, rotbraun, nur von der Seite, nach links gespiegelt. Die Werte stehen unter „Festlegungen“.
- Testkammer: links auf der Wolfswiese das Revier `Rooms/WolfMeadow/BoarTerritory` – gelb, im Spiel eingeblendet, F1 blendet es aus –, zwei Felsen `BoarRockA` und `BoarRockB` als graue Platzhalter, das Wildschwein bei (104, 152) der Wiese, sein Sichtkegel eingeblendet. Der Ameisenhaufen liegt im selben Stück; die Ameisen stört das nicht.
- Steinzeit: das Revier `Clearing/BoarTerritory` auf der Wiese links der Zeitkapsel, von (180, 350) bis (400, 530) – zwischen den Beerenbüschen, der Landepunkt liegt außerhalb –, zwei Felsen `BoarRockA` (250, 400) und `BoarRockB` (350, 470), das Wildschwein bei (290, 440). Im Spiel ist das Revier unsichtbar, im Editor eine gelbe Fläche.

**Beim Bau entschieden oder ergänzt**

- Benommen über `Stunnable`: Das Wildschwein zeigt denselben weißen Ring wie bei Stun, in der Debug-Anzeige „Betäubt“; danach verfolgt es weiter. Ohne `Stunnable` prallt ein Stürmer ab, ohne benommen zu sein.
- Ein Aufprall zählt nur frontal; streift der Gegner eine Wand, gleitet er daran entlang. Eine Figur oder ein Gegner im Weg ist kein Aufprall: Er drückt noch 0,12 s dagegen – so lange braucht die Physik, um die Überlappung der Trefferzone zu melden –, dann hält er an.
- Die Trefferzone ist größer als der Körper – 22 × 20 statt 12 × 12 –, damit sie die Figur erwischt, bevor sich die Körper berühren. Ausweichen braucht deshalb gut eine Kachel zur Seite: mit dem Dash leicht, zu Fuß knapp.
- Das Wildschwein stürmt nur mit freier Sicht los. Steht ein Fels zwischen ihm und der Figur, geht es näher heran. Freie Sicht heißt: Die Linie von seiner Mitte zur Figur ist frei; sein Körper ist breiter – streift er beim Ansturm die Ecke eines Felsens, prallt er dagegen. Zum Aufprall lockt man es: sich vor einen Fels stellen und beim Losstürmen zur Seite dashen.
- Wird der Stürmer mitten im Ansturm betäubt oder besiegt, bricht der Ansturm ab – das Modul merkt, wenn kein Zustand es mehr steuert. Mit der Pause hält es an, ohne abzubrechen.
- Die Beute-Liste `data/loot/wild_boar.tres` ist leer – ohne Liste meldet der `LootDropper` eine Warnung. Fleisch als Beute später, wenn es Waffen gibt, ohne Code einzutragen.
- Schlafen als eigenes Skript für alle Gegner, nicht nur fürs Wildschwein: Der Affe aus C3 bekommt es ebenso.

**Ändern ohne Code**: das Wildschwein in `data/enemies/wild_boar.tres` (Tempo, Zeiten), `wild_boar_health.tres` (Leben), `wild_boar_perception.tres` (Sehen und Hören), `wild_boar_attack.tres` (freie Sicht, Verschnaufen) und `wild_boar_charge.tres` (Abstand, Strecke, Vorwarnung, Zittern, Tempo, Pause, Schaden, Benommenheit); das Bild in `data/skins/wild_boar.tres`; der Staub in `data/effects/charge_windup.tres` und `charge_crash.tres`; „zZ“ in `emote_sleep.tres`; die Schlafenszeiten am Knoten `SleepGate`; das Revier an den Ecken von `BoarTerritory`. Die Felsen lassen sich verschieben oder durch eigene Grafik mit Kollision ersetzen – jedes Hindernis auf `world` taugt zum Aufprall, auch Wände und Kacheln.

Abschaltbar: das Wildschwein löschen; `SleepGate` löschen – es schläft nie; ohne Revier streift es um seinen Startpunkt und bemerkt Figuren überall; `Attacks/Charge` mit `enabled` aus – es verfolgt nur. Mehrspieler: Über Schaden entscheidet `Health`, über Ansturm, Aufprall und Schlaf das Wildschwein beim Gastgeber; es stürmt auf jede Spielfigur in seinem Revier los; die Uhr ist die des Gastgebers.

**Prüfliste C1** – ersetzt durch die „Prüfliste Nachbesserung C1 & C3“: Der Ablauf des Wildschweins ist seit dem Test vom 12.12.2026 neu. Wie sie geschrieben war – geliefert als `wildschwein.zip`, seit C3 auch in `affe_fledermaeuse.zip`. Vorher Godot schließen und im Explorer die beiden Reste aus T4 löschen: den Ordner `world/ant_hill/` samt Inhalt und die Datei `world/harvestable/beehive.tscn`. Dann das ZIP nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen, Godot öffnen – es legt die `.uid`-Dateien der vier neuen Skripte an. Die Testkammer startet man mit F6 in ihrer Szene; dort schaltet Pos1 den Dash frei.

1. Godot öffnet ohne rote Fehler unter „Ausgabe“; `world/ant_hill/` gibt es nicht mehr.
2. Testkammer, Pos1, durch die Lücke unten in der Halle auf die Wolfswiese: links eine gelb umrandete Fläche mit zwei grauen Felsen – das Revier des Wildschweins –, darin ein rotbraunes Wildschwein von der Seite. Mit N bis zum Tag.
3. Ins Revier gehen, bis es dich sieht: „!“, es kommt näher. Dann duckt es sich – es zittert, hinter ihm Staub – und stürmt geradeaus los. Stehen bleiben: Es trifft – ein halbes Herz – und hält an.
4. Ausweichen: beim Losstürmen mit der Leertaste zur Seite dashen. Es läuft ins Leere, bleibt stehen, verschnauft kurz und stürmt wieder los.
5. Aufprall: dich vor einen Fels stellen, das Wildschwein auf der anderen Seite, und beim Losstürmen zur Seite dashen. Es prallt gegen den Fels – Staub, ein weißer Ring –, ist gut 2 Sekunden benommen und verfolgt dich danach weiter. Gegen eine Wand geht es genauso.
6. Rand: Steht die Figur am Rand des Reviers, hält es beim Ansturm dort an. Aus dem Revier gehen: Es sucht kurz und streift wieder.
7. Hinter einem Fels: Steht ein Fels zwischen euch, stürmt es nicht los, sondern kommt näher.
8. N bis zum Abend: Es legt sich hin, über ihm „zZ“. Vor ihm herumlaufen: Es bleibt liegen. N bis zum Morgen: Es wacht auf, „zZ“ verschwindet, es streift wieder.
9. Steinzeit: F5, „Start“, ein leerer Platz, Esc überspringt den Prolog. Von der Zeitkapsel nach links auf die Wiese zwischen den Beerenbüschen: dort das Wildschwein mit zwei grauen Felsen; am Landepunkt bemerkt es dich nicht. Es verhält sich wie in der Testkammer, nur ohne eingeblendetes Revier. Die Beerenbüsche liegen am Rand seines Reviers.
10. Esc während der Vorwarnung oder des Ansturms: Solange das Pausenmenü offen ist, steht alles still; danach geht es weiter.

## C3 – Affe & Fledermäuse (12.12.2026)

Gebaut am 12.12.2026 auf den Wunsch des Nutzers, schon weiterzumachen, bevor er C1 prüft: „Ich überprüfe das später bitte mach schonmal  mit dem nächstem Modul weiter“. Grundlage: Claudes Arbeitskopie – `8ce631b` ohne die beiden Reste aus T4, mit C1. Geliefert als `affe_fledermaeuse.zip`, das auch alles aus `wildschwein.zip` enthält. Der zweite Schritt von L1c. Am selben Tag getestet – der Affe passt –; die Fledermäuse griffen auch nach der Nachbesserung beim Nutzer nicht an und sind seit der zweiten Nachbesserung von C1 zurückgestellt. Fertig am 12.12.2026 mit dem Affen.

**Was C3 bringt**

- Affe `entities/enemies/monkey/monkey.tscn`: ein Fernkämpfer aus dem Baukasten – erbt `ranged_enemy.tscn` –, mit dem Skript `SleepyEnemy` wie das Wildschwein. Er sitzt vor seinem Baum und geht nie weg: In `data/enemies/monkey.tres` sind alle Tempi 0. Sieht er die Figur – rundum bis 6 Kacheln, nur mit freier Sicht –, zeigt er „!“ und wirft nach 0,4 s eine Frucht, danach alle 2,2 s. Die Frucht fliegt mit 100 Pixeln je Sekunde geradeaus, höchstens 7 Kacheln, dreht sich im Flug und kostet ein Viertel Herz; Felsen, Bäume und Wände halten sie auf. Am Abend und in der Nacht schläft er – „zZ“ –, ein Treffer weckt ihn. 20 Leben. Platzhalter-Bild `Actor/Animal/Monkey/SpriteSheetBrown.png`, nur von der Seite, beim Wurf das zweite Bild; die Frucht ist `Items/Food/Seed1.png`.
- Gegnertyp Flieger `entities/enemies/flyer_enemy.tscn` – erbt `enemy.tscn`: keine Kollisions-Ebene, die Maske nur `world` – niemand stößt an ihn, er selbst nur an Wände –, über allen Figuren gezeichnet (`z_index` 1), die Lebensleiste höher. Sein Angriff ist der Sturzflug: der Ansturm aus C1 (`EnemyChargeAttack`) als `Attacks/Dive` mit der Trefferzone `DiveHitbox`. Statt zu verfolgen lauert er: Der Zustand `Chase` hat das neue Skript `entities/enemies/states/hover_state.gd` – ist der Sturzflug bereit und die Figur in Reichweite, stößt er herab; sonst fliegt er zu seinem Platz zurück und wartet dort. Verliert er die Figur, geht es mit „Zurück“ an den Platz. `Patrol` heißt bei ihm „Hängen“.
- Fledermaus `entities/enemies/bat/bat.tscn` – erbt den Flieger: hängt an ihrem Platz und bemerkt die Figur rundum auf 2,5 Kacheln, auch nachts. Nach „!“ zittert sie 0,4 s und stößt mit 150 Pixeln je Sekunde dorthin, wo die Figur stand, höchstens 4 Kacheln; ein Viertel Herz. An einer Wand hält sie an, ohne benommen zu sein; durch Figuren fliegt sie hindurch. Danach fliegt sie zurück und stößt frühestens 2 s nach dem Ende wieder herab. 10 Leben. Platzhalter-Bild `Actor/Monster/BlueBat/SpriteSheet.png` in vier Richtungen mit Flügelschlag, 12 Pixel über ihrem Schatten.
- Testkammer: Der Affe sitzt im neuen Raum `Rooms/MonkeyGrove` „Affenhain“ – vom Ostraum unten rechts durch den Durchgang `GroveEntrance`, zurück über `GroveExit` –, vor dem Baum `MonkeyTree`, links und rechts die Felsen `GroveRockA` und `GroveRockB`; sein Sichtkreis ist eingeblendet. Die Fledermäuse `BatA` und `BatB` hängen in der Testhöhle neben dem Zeichen, ihre Kreise eingeblendet; F1 blendet sie aus.
- Steinzeit: der Baum `Clearing/MonkeyTree` bei (648, 552) auf dem Weg von der Zeitkapsel zum See, der Affe davor bei (648, 564), die Felsen `MonkeyRockA` (600, 600) am Weg und `MonkeyRockB` (704, 580) rechts von ihm; am Landepunkt bemerkt er niemanden. Die Fledermäuse `Cave/BatA` und `Cave/BatB` hängen zwischen den drei Zeichen der Höhle, bei (180, 44) und (300, 44): Wer zum linken oder rechten Zeichen geht, kommt unter einer durch, das mittlere erreicht man zwischen ihnen.

**Beim Bau entschieden oder ergänzt**

- Der Affe sitzt vor dem Stamm, nicht in der Krone: So kommen Frucht und Bild von derselben Stelle, und der Stamm deckt die Figur, die hinter dem Baum steht. Der Baum ist ein Platzhalter – ein Stamm mit Kollision auf `world` und eine Krone –, kein eigenes Modul.
- Der Affe bleibt über seine Werte an Ort und Stelle, ohne neuen Code: Tempo 0 beim Patrouillieren, Verfolgen, Zurückweichen und Suchen. In der Debug-Anzeige steht deshalb auch „Verfolgen“, wenn er nur hinschaut.
- Gegner bemerken nur, wer sie auf dem eigenen Bild hat (seit M13). Bei Zoom 2 reicht das senkrecht gut 3 Kacheln weit, waagerecht 6,5: Den Affen bemerkt man von der Seite auf 6 Kacheln, von oben oder unten erst auf gut 3. Die Felsen als Deckung liegen deshalb links und rechts von ihm.
- Fledermäuse stoßen nur an Wände, nicht an Figuren: Sie fliegen durch die Figur hindurch, die Trefferzone trifft dabei, und der Sturzflug endet. Wer unter einer Fledermaus durchgeht, stößt nicht an sie.
- Die Fledermaus schlägt beim Hängen langsam mit den Flügeln – das Paket hat kein Bild einer hängenden Fledermaus.
- Lauern statt Verfolgen als eigener Zustand für alle Flieger; Sturzflug und Ansturm sind derselbe Code mit anderen Werten.
- Für den Affen ein eigener Raum in der Testkammer, weil Halle, Ostraum und Wolfswiese schon voll sind; sein Wurf hätte dort andere Tests gestört.
- Leere Beute-Listen für Affe und Fledermaus – ohne Liste meldet der `LootDropper` eine Warnung.
- Weil der Nutzer C1 noch nicht geprüft hat, enthält das ZIP auch alles aus C1; `wildschwein.zip` braucht es nicht mehr.

**Ändern ohne Code**: der Affe in `data/enemies/monkey.tres` (Zeiten; die Tempi bleiben 0), `monkey_health.tres` (Leben), `monkey_perception.tres` (Sehen rundum, Hören), `monkey_attack.tres` (Reichweite, freie Sicht, Verschnaufen) und `monkey_throw.tres` (Schaden, Tempo, Strecke, Pause, Bild der Frucht); sein Bild in `data/skins/monkey.tres`; die Schlafenszeiten am Knoten `SleepGate`. Die Fledermaus in `data/enemies/bat.tres` (Tempo zurück an den Platz, Zeiten), `bat_health.tres`, `bat_perception.tres` (rundum 2,5 Kacheln, nachts wie am Tag), `bat_attack.tres` (freie Sicht, Verschnaufen) und `bat_dive.tres` (Abstand, Strecke, Zittern, Tempo, Pause, Schaden); ihr Bild in `data/skins/bat.tres`. Baum und Felsen lassen sich verschieben oder durch eigene Grafik mit Kollision auf `world` ersetzen.

Abschaltbar: Affe oder Fledermaus löschen; beim Affen `SleepGate` löschen – er schläft nie; `Attacks/Ranged` beim Affen oder `Attacks/Dive` bei der Fledermaus mit `enabled` aus – sie greifen nicht an. Mehrspieler: Über Schaden entscheidet `Health`, die Frucht bestellt der Affe beim `ProjectileSpawner`; Würfe, Sturzflug und Schlaf entscheidet der Gegner beim Gastgeber; beide nehmen die nächste Spielfigur ins Visier.

**Prüfliste C3** – geliefert als `affe_fledermaeuse.zip`, zusammen mit C1. Der Affe hat bestanden – Test vom 12.12.2026, „Affe Funktioniert“ –; für die Fledermäuse, Punkte 7 bis 9 und die Höhle in Punkt 10, galt die „Prüfliste Nachbesserung C1 & C3“; seit der zweiten Nachbesserung von C1 sind sie zurückgestellt. Vorher wie bei C1 Godot schließen und die beiden Reste aus T4 löschen. Dann das ZIP nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen, Godot öffnen – es legt die `.uid`-Dateien der neuen Skripte an, vier aus C1 und eine aus C3. Die Testkammer startet man mit F6 in ihrer Szene; dort schaltet Pos1 den Dash frei, N springt zur nächsten Tageszeit.

1. Godot öffnet ohne rote Fehler unter „Ausgabe“.
2. Testkammer, Pos1, mit N bis zum Tag, in den Ostraum: unten rechts ein neuer dunkler Durchgang. Hindurch in den Affenhain: oben ein Baum mit Krone, davor ein rotbrauner Affe, links und rechts ein grauer Fels; um den Affen ein Kreis.
3. Ein paar Schritte nach links oben, bis er dich sieht: „!“, dann wirft er eine orange Frucht, die sich im Flug dreht. Stehen bleiben: ein Viertel Herz. Etwa alle 2 Sekunden die nächste.
4. Ausweichen: sobald er wirft, zur Seite gehen oder dashen – die Frucht fliegt vorbei. Er bleibt immer an seinem Baum.
5. Deckung: dich links hinter den linken Fels stellen, so dass der Fels zwischen dir und dem Affen liegt: Er wirft nicht. Ebenso oberhalb des Baums, hinter dem Stamm.
6. N bis zum Abend: Er schläft, über ihm „zZ“, und wirft nicht mehr. N bis zum Morgen: Er wacht auf; im ersten Dämmer sieht er noch nicht weit.
7. Testhöhle – im Ostraum oben rechts: oben neben dem Zeichen zwei blaue Fledermäuse mit Schatten am Boden, je mit einem Kreis. Am Eingang unten bemerken sie dich nicht.
8. Unter eine Fledermaus gehen: „!“, sie zittert kurz und stößt herab. Stehen bleiben: ein Viertel Herz; sie fliegt zurück und stößt nach gut 2 Sekunden wieder herab, solange du dort bleibst.
9. Ausweichen: beim Herabstoßen zur Seite dashen – sie fliegt vorbei und kehrt um. Weggehen: Sie fliegt an ihren Platz und hängt wieder.
10. Steinzeit: F5, „Start“, ein leerer Platz, Esc überspringt den Prolog. Von der Zeitkapsel nach rechts unten Richtung See: ein Baum mit dem Affen und zwei Felsen; er wirft, wenn du nah vorbeigehst, nicht am Landepunkt. In der Höhle hängen zwei Fledermäuse zwischen den Zeichen; wer zum linken oder rechten Zeichen geht, kommt unter einer durch.
11. Esc während eines Wurfs oder Sturzflugs: Solange das Pausenmenü offen ist, steht alles still; danach geht es weiter.

## Nachbesserung C1 & C3 (12.12.2026)

Gebaut am 12.12.2026 nach dem Test des Nutzers im selben Chat – sein Text steht wörtlich unter „Außer der Reihe“ –, geliefert als `c1_c3_nachbesserung.zip`; es gilt zusammen mit `affe_fledermaeuse.zip`. Grundlage: Claudes Arbeitskopie mit C1 und C3. Getestet am selben Tag: Das Wildschwein darf weiter stürmen, die Fledermäuse griffen weiter nicht an – siehe „Zweite Nachbesserung C1 – Endpunkt & Rückstoß (12.12.2026)“.

**Ergebnis des Tests**: Der Affe passt. Das Wildschwein stürmte nur einmal, der Schaden war sehr gering, und die Figur wurde nicht getroffen. Die Fledermäuse bemerkten die Figur, das „!“ passte, aber sie griffen nicht an und bewegten sich nicht. Dazu beschrieb der Nutzer, wie das Wildschwein sich verhalten soll – grasen, wachsam mit „?“, bei zu großer Nähe „!“, Ausrichtung, kurzer Anlauf, schneller Angriff mit leichter Korrektur, solange die Figur im Sichtfeld ist, sonst ins Leere und zurück zum Grasen –, mit einem Bild des Sichtfelds: knapp 30°.

**Ursachen** – gesucht, bevor etwas geändert wurde, siehe „Prüfungen“:

- Fledermaus: Sie bemerkt die Figur auf 2,5 Kacheln, ihr Sturzflug reicht 3. Nach den 0,3 s des „!“ war eine Figur, die am Rand vorbeiging oder zurückwich, außer Reichweite – und der Zustand „Lauern“ wartete dann an ihrem Platz, bis die Figur wieder nah genug kam. Von außen: „!“, dann nichts.
- Wildschwein: Der erste Bau stürmte geradeaus dorthin, wo die Figur beim Losstürmen stand, mit 190, ein halbes Herz. Wer sich bewegte, wurde kaum getroffen; dazwischen verfolgte es die Figur. Dass es nur einmal stürmte, ließ sich ohne Fenster nicht nachstellen – mit stehender Figur stürmte es alle 2,6 s.
- Die Meldung „Invalid polygon data“ beim Zeichnen: Der Sichtkreis von Affe und Fledermaus ist ein Kegel von 360°, und der berührt sich selbst.

**Was die Nachbesserung bringt**

- Ansturm `EnemyChargeAttack`, erweitert: Nach der Vorwarnung – er dreht sich zur Figur und zittert – läuft er `runup_tiles` weit mit `runup_speed` an und stürmt dann mit `speed`. Bei Anlauf und Ansturm lenkt er nach, solange die Figur in seinem Sichtfeld ist – `steer_angle`, ganzer Winkel –, höchstens `steer_rate` Grad je Sekunde. Verlässt sie das Sichtfeld, lenkt er nicht mehr (Signal `target_lost`), läuft `overshoot_tiles` geradeaus und hält an. Die Trefferzone dreht sich mit seiner Richtung. Mit `steer_angle` 0 lenkt er nie – so der Sturzflug der Fledermaus, unverändert.
- Gegnertyp Stürmer `charge_enemy.tscn`: verfolgt nicht mehr. `Brain/Alert` hat das neue Skript `entities/enemies/states/wary_state.gd` – „Wachsam“: stehen, zur Figur blicken, „?“ darüber, solange er wachsam ist (Sprechblase `WaryEmote` mit `emote_search.tres` auf die Signale `noticed` und `calmed`). Trifft sein Angriff die Figur von hier aus – beim Wildschwein näher als 3 Kacheln, freie Sicht –, und ist er bereit: „!“ (`alerted`) und `Attack`. Verliert er sie länger als `lose_time`: `Patrol`. `Brain/Chase` hat das neue Skript `entities/enemies/states/settle_state.gd` – „Beruhigen“: Nach dem Angriff und nach einer Betäubung geht es im nächsten Schritt nach `Patrol`. Die Trefferzone `ChargeHitbox` ist 20 × 12, 4 Pixel nach vorn versetzt.
- Wildschwein: `Patrol` heißt jetzt „Grasen“; die Werte in `wild_boar_charge.tres` stehen unter „Festlegungen“. `alert_time`, `chase_speed` und `retreat_speed` in `wild_boar.tres` nutzt es nicht mehr.
- Flieger `hover_state.gd`: Ist der Sturzflug bereit, die Figur aber außer Reichweite, fliegt er mit `chase_speed` auf sie zu – „Anfliegen“; sonst zurück an seinen Platz – „Zurückfliegen“, dort „Lauern“. Die Fledermaus braucht dafür keine neuen Werte.
- `Perception`: Mit `debug_draw` und `sight_angle` ab 360 zeichnet sie einen Kreis ohne Mittelpunkt; ohne Sichtweite keinen Kegel.

**Beim Bau entschieden oder ergänzt**

- Nach einem Treffer geht das Wildschwein wie nach einem Fehlversuch zurück ins Grasen; steht die Figur noch vor ihm, bemerkt es sie sofort neu – „?“, dann „!“. So kommt der nächste Ansturm von selbst, solange man nah bleibt.
- Das „?“ bleibt stehen, solange es wachsam ist, und verschwindet beim „!“ – die beiden Zustände des Nutzers sind so auseinanderzuhalten.
- Lenkrate 30° je Sekunde: Mit 45° traf es auf knapp 3 Kacheln noch, wer beim Anlauf zur Seite ging, mit 60° auch, wer schon beim „!“ auswich – es dreht sich in der Vorwarnung mit und lenkt danach nach. Mit 30° gilt eine klare Regel: beim „!“ oder beim Anlauf zur Seite gehen, dann rennt es ins Leere; schräg weggehen, zu spät reagieren oder stehen bleiben, dann trifft es.
- Die Trefferzone ist kleiner als beim ersten Bau – 20 × 12 statt 22 × 20 – und dreht sich mit dem Ansturm: So entscheidet das Sichtfeld über Treffer oder Leere, nicht die Breite der Zone. Nach vorn versetzt, damit sie die Figur auch schräg erwischt, bevor sich die Körper berühren.
- Ins Leere läuft es 2 Kacheln weit – so sieht man, dass es vorbeigerannt ist. Steht ein Fels dicht hinter der Figur, prallt es dabei noch dagegen.
- Die Fledermaus fliegt an, statt zu verfolgen: Nach jedem Sturzflug fliegt sie zurück an ihren Platz, wie mit C3 vorgeschlagen, und greift nur in dessen Nähe an. Wer weggeht, hat Ruhe – wichtig in der Steinzeit, wo die Figur keine Waffe hat.
- `settle_state.gd` heißt nicht `calm_state.gd`, weil der Wolf aus T2 schon einen Zustand dieses Namens hat.

**Ändern ohne Code**: der Ansturm des Wildschweins in `data/enemies/wild_boar_charge.tres` – „zu nah“ (`reach_tiles`), Strecke (`run_tiles`), Vorwarnung und Zittern, Anlauf (`runup_tiles`, `runup_speed`), Tempo (`speed`), Pause (`cooldown`), Sichtfeld beim Ansturm (`steer_angle`), Nachlenken (`steer_rate`), Weiterlaufen ins Leere (`overshoot_tiles`, seit der zweiten Nachbesserung entfallen), Schaden, Benommenheit; wie lange es wachsam bleibt, ohne die Figur zu sehen, in `wild_boar.tres` (`lose_time`); wie weit es bemerkt, in `wild_boar_perception.tres`. Das Anfliegen der Fledermaus mit `chase_speed` in `data/enemies/bat.tres`.

Abschaltbar: `WaryEmote` löschen – kein „?“; `Attacks/Charge` mit `enabled` aus – das Wildschwein ist nur wachsam; `steer_angle` 0 – es lenkt nicht und stürmt geradeaus wie der erste Bau, bis die Strecke um ist. Mehrspieler: wie bei C1 und C3 – wachsam, Ansturm und Lenken entscheidet der Gegner beim Gastgeber, er nimmt die nächste Spielfigur.

**Prüfliste Nachbesserung C1 & C3** – ersetzt durch die „Prüfliste Endpunkt & Rückstoß“: Nach dem Test vom 12.12.2026 stürmt das Wildschwein bis zum Endpunkt, und die Fledermäuse sind zurückgestellt. Wie sie geschrieben war – `c1_c3_nachbesserung.zip` nach `E:\GitHub\TT` entpacken, über den Stand mit `affe_fledermaeuse.zip`, vorhandene Dateien ersetzen. Sind `world/ant_hill/` und `world/harvestable/beehive.tscn` noch da, vorher mit geschlossenem Godot löschen. Godot öffnen – es legt die `.uid`-Dateien der zwei neuen Skripte an. Testkammer mit F6 in ihrer Szene, Pos1 schaltet den Dash frei, N springt zur nächsten Tageszeit.

1. Godot öffnet ohne rote Fehler unter „Ausgabe“; auch in der Testhöhle und im Affenhain kommt keine Meldung „Invalid polygon data“ mehr.
2. Mit N bis zum Tag, auf die Wolfswiese: Das Wildschwein grast – geht ein Stück, bleibt stehen, geht weiter; in der Debug-Anzeige „Grasen“.
3. Ins Revier gehen, bis es dich bemerkt: Es bleibt stehen, schaut zu dir, über ihm „?“ – solange du gut 3 Kacheln Abstand hältst, bleibt es so, „Wachsam“.
4. Näher heran: „!“ statt „?“, es dreht sich zu dir und zittert kurz, trabt ein kleines Stück an und stürmt dann schnell los. Stehen bleiben: Es trifft – ein ganzes Herz – und hält an. Kurz danach wieder „?“, dann „!“ und der nächste Ansturm, solange du nah bleibst.
5. Nachlenken: beim Anlaufen schräg weggehen – es lenkt leicht nach und trifft trotzdem.
6. Ins Leere: beim „!“ oder sobald es anläuft, zur Seite gehen: Es rennt an dir vorbei, noch ein Stück weiter, hält an und grast weiter. Bemerkt es dich danach, wieder „?“. Mit Sprint oder Dash geht es leichter; wer zu spät oder gar nicht reagiert, wird getroffen.
7. Zu nah: Stehst du schon dicht davor, erwischt es dich zu Fuß meist – mit dem Dash kommst du weg.
8. Fels: dich dicht vor einen Fels stellen, das Wildschwein auf der anderen Seite, und beim Anlauf zur Seite dashen: Es prallt gegen den Fels – Staub, weißer Ring –, ist gut 2 Sekunden benommen und grast danach.
9. Weggehen, aus seinem Revier: Nach gut einer Sekunde verschwindet das „?“, es grast weiter.
10. N bis zum Abend: Es legt sich hin, „zZ“, wie bisher.
11. Testhöhle, im Ostraum oben rechts: unter eine Fledermaus gehen – „!“, sie zittert kurz, stößt herab, ein Viertel Herz, und fliegt zurück an ihren Platz.
12. Nach dem „!“ ein, zwei Schritte zurück: Sie fliegt dir hinterher – „Anfliegen“ – und stößt herab, sobald sie nah genug ist; danach zurück an ihren Platz, nach gut 2 Sekunden kommt sie wieder.
13. Weit weg oder aus der Höhle: Sie fliegt an ihren Platz und hängt wieder – „Hängen“.
14. Steinzeit – F5, „Start“, ein leerer Platz, Esc überspringt den Prolog –: das Wildschwein auf der Wiese links der Zeitkapsel und die Fledermäuse in der Höhle verhalten sich wie in der Testkammer.
15. Esc beim Anlauf oder Sturzflug: Solange das Pausenmenü offen ist, steht alles still; danach geht es weiter.

## Zweite Nachbesserung C1 – Endpunkt & Rückstoß (12.12.2026)

Gebaut am 12.12.2026 nach dem zweiten Test des Nutzers im selben Chat – sein Text steht wörtlich unter „Außer der Reihe“ –, geliefert als `c1_endpunkt_rueckstoss.zip`; es gilt zusammen mit `affe_fledermaeuse.zip` und enthält alles aus `c1_c3_nachbesserung.zip`. Grundlage: Claudes Arbeitskopie mit C1, C3 und der ersten Nachbesserung. Test bestanden am selben Tag: „Und es funktioniert alles.“ Damit sind C1 und C3 fertig.

**Wunsch des Nutzers**: Das Wildschwein darf weiter stürmen; das Ende des Angriffs liegt in fester Entfernung. Weicht die Figur aus, rennt es bis zu diesem errechneten Punkt; weicht sie nicht aus, wird sie zurückgestoßen, und der Angriff ist vollendet. Die Fledermäuse funktionieren weiter nicht – sie kommen raus, darum geht es später.

**Was sie bringt**

- Ansturm `EnemyChargeAttack`: Beim Losstürmen errechnet er den Endpunkt – `run_tiles` voraus, gezählt ab dem Losstürmen, der Anlauf eingeschlossen. Lenkt er nach, wandert der Endpunkt mit: Er bleibt so weit voraus, wie Strecke übrig ist. Verliert er die Figur aus dem Sichtfeld, rennt er geradeaus bis zum Endpunkt; im letzten Schritt bremst er, damit er genau dort hält. Das Weiterlaufen ins Leere (`overshoot_tiles`) ist entfallen. Trifft er, ist der Ansturm vorbei – wie bisher, jetzt mit Rückstoß. Am Rand des Reviers, an Hindernissen und an einer Figur, die er nicht treffen kann, hält er weiter vorher an. `get_end_point()` liefert den Endpunkt.
- Rückstoß: `ChargeStats` hat `knockback_tiles` und `knockback_time`; der Ansturm gibt beides seiner Trefferzone. Die `Hitbox` kann Rückstoß mitgeben – `knockback` in Pixeln, `knockback_time`, `push_direction`, ohne die vom Angreifer zum Ziel –; die `Hurtbox` meldet ihn mit `knocked_back`, wenn der Treffer Schaden gemacht hat. Der neue Baustein `Knockback` (`components/knockback/`) an der Spielfigur schiebt sie dann – genau die Strecke in der Dauer, wie beim Dash –; an Wänden rutscht sie entlang. Solange gilt der Zustand „Rückstoß“: kein Lenken, kein Dash, kein Schlag, kein Schuss. Besiegt der Treffer die Figur, gibt es keinen Rückstoß.
- Wildschwein: 8 Kacheln Strecke, 2 Kacheln Rückstoß in 0,2 s, in Richtung des Ansturms – die Werte unter „Festlegungen“.
- Fledermäuse: aus der Testhöhle der Testkammer und aus der Höhle der Steinzeit entfernt; die Szenen der Level verlieren nur diese Knoten. `entities/enemies/flyer_enemy.tscn`, `bat/bat.tscn`, `states/hover_state.gd`, die Werte `data/enemies/bat*.tres`, `data/skins/bat.tres` und `data/loot/bat.tres` bleiben – zurückgestellt.

**Beim Bau entschieden oder ergänzt**

- 8 Kacheln Strecke: Bisher stürmte es höchstens 6 Kacheln nach dem Anlauf und lief ins Leere nur 2 Kacheln weiter. 8 Kacheln sind die halbe Bildbreite – man sieht es vorbeirennen, und es bleibt meist in seinem Revier.
- Der Endpunkt wandert beim Nachlenken mit – sonst lenkte es zur Figur und müsste am Ende zu einem alten Punkt einschwenken. „Errechnet“ heißt: fest 8 Kacheln ab dem Losstürmen, in der Richtung, die es zuletzt hat.
- Rückstoß in Richtung des Ansturms, nicht vom Wildschwein zur Figur – so fliegt sie dorthin, wohin es rennt, auch bei einem Treffer an der Schulter.
- 2 Kacheln in 0,2 s, so schnell wie ein Dash. Danach steht die Figur knapp 3 Kacheln vor ihm – bleibt sie stehen, stürmt es nach gut 2 s wieder.
- Kein Rückstoß ohne Schaden: Ist die Figur gerade unverwundbar – nach einem Treffer 0,6 s, beim Dash 0,25 s –, bleibt das Wildschwein an ihrem Körper stehen, und der Ansturm endet.
- Der Rückstoß ist ein Baustein, nicht Teil der Figur – so kann ihn später jede Figur bekommen, etwa ein Begleiter. Gegner werden weiter nicht zurückgestoßen.
- Die Fledermäuse nur aus den Leveln genommen, nicht gelöscht: Der Gegnertyp Flieger bleibt für später – „darum kümmern wir uns später“.

**Ändern ohne Code**: in `data/enemies/wild_boar_charge.tres` die Strecke bis zum Endpunkt (`run_tiles`, ab dem Losstürmen, mit Anlauf), den Rückstoß (`knockback_tiles`, 0 heißt keiner) und seine Dauer (`knockback_time`); die übrigen Werte wie bei der ersten Nachbesserung. Eine Fledermaus kommt zurück ins Level, indem man `entities/enemies/bat/bat.tscn` in die Szene zieht.

Abschaltbar: `Knockback` an der Spielfigur löschen – Treffer stoßen sie nicht mehr zurück, alles andere bleibt; `knockback_tiles` 0 – das Wildschwein stößt nicht zurück. Mehrspieler: Ob ein Treffer zurückstößt, entscheidet die `Hurtbox` des Ziels mit dem Schaden – an derselben Stelle; Ansturm und Endpunkt entscheidet der Gegner beim Gastgeber.

**Prüfliste Endpunkt & Rückstoß** – bestanden am 12.12.2026 („Und es funktioniert alles“). `c1_endpunkt_rueckstoss.zip` nach `E:\GitHub\TT` entpacken, über den Stand mit `affe_fledermaeuse.zip`, vorhandene Dateien ersetzen – `c1_c3_nachbesserung.zip` steckt mit drin. Sind `world/ant_hill/` und `world/harvestable/beehive.tscn` noch da, vorher mit geschlossenem Godot löschen. Godot öffnen – es legt die `.uid`-Datei von `knockback.gd` an. Testkammer mit F6 in ihrer Szene, Pos1 schaltet den Dash frei, N springt zur nächsten Tageszeit.

1. Godot öffnet ohne rote Fehler unter „Ausgabe“.
2. Mit N bis zum Tag, auf die Wolfswiese, ins Revier, bis das Wildschwein „?“ zeigt – wie bisher.
3. Näher heran und stehen bleiben: „!“, Anlauf, Ansturm – es trifft, ein Herz weg, und du fliegst gut 2 Kacheln in seine Laufrichtung, in der Debug-Anzeige kurz „Rückstoß“. Das Wildschwein hält sofort an; kurz danach „?“ und „!“ – bleibst du stehen, kommt der nächste Ansturm mit dem nächsten Rückstoß.
4. Beim „!“ oder beim Anlauf zur Seite gehen oder dashen: Es rennt an dir vorbei, deutlich weiter als bisher – 8 Kacheln ab dem Losstürmen –, hält am Endpunkt an und grast weiter.
5. Beim Anlauf schräg weggehen: Es lenkt leicht nach; erwischt es dich, fliegst du schräg in seine Laufrichtung.
6. Mit dem Rücken dicht vor einem Fels stehen bleiben: Treffer – der Rückstoß endet am Fels, du rutschst nicht hindurch.
7. Gleich nach dem Treffer W, A, S, D, Leertaste und die Maustasten drücken: Erst nach dem Rückstoß läufst, dashst, schlägst oder wirfst du wieder.
8. Fels: dich dicht vor einen Fels stellen, das Wildschwein auf der anderen Seite, beim Anlauf zur Seite dashen: Es prallt gegen den Fels und ist gut 2 Sekunden benommen – wie bisher.
9. Nah am Rand seines Reviers ausweichen: Es hält am Rand an, auch vor dem Endpunkt.
10. Esc beim Anlauf oder gleich nach dem Treffer: Solange das Pausenmenü offen ist, steht alles still; danach geht es weiter.
11. Testhöhle im Ostraum oben rechts: keine Fledermäuse mehr.
12. Steinzeit – F5, „Start“, ein leerer Platz, Esc überspringt den Prolog –: Das Wildschwein auf der Wiese links der Zeitkapsel verhält sich wie in der Testkammer; in der Höhle keine Fledermäuse mehr.

## C4 – Sippe (18.12.2026)

Gebaut am 18.12.2026 im neuen Chat auf „weiter“ zum entschiedenen Vorschlag L1c, geliefert als `sippe.zip`; Grundlage: `94ef95a`. Der letzte Schritt von L1c. Test bestanden am 19.12.2026 im selben Chat: „Ja Sippe passt alles“ – damit ist L1c fertig. Seit dem 19.12.2026 ist „Der Fluch des Wolfes“ geheim: Die Punkte 8 und 12 der Prüfliste C4 sehen dann anders aus – kein „Neue Mission“, nichts auf M –, siehe „Geheime Nebenmissionen (19.12.2026)“.

**Was C4 bringt**

- Sippe: drei neue NPC-Szenen in `entities/npcs/clan/`, jede erbt `npc.tscn` und trägt einen Skin aus M15 oder M17. `clan_gatherer.tscn` – die Sammlerin, `Cavegirl2` – und `clan_hunter.tscn` – der Jäger, `CaveLion` – haben das Skript `quest_giver.gd`, `mission_id` `firewood` und `wolf_curse` und je vier Gespräche – Angebot, Erinnerung, Abgabe, Dank. `clan_shaman.tscn` – der Schamane, `Shaman` – erzählt: Begrüßung, dann „Was willst du wissen?“ mit „Erzähl von den Liedern.“, „Wohin soll ich gehen?“ und „Ich muss weiter.“; die Zeile über die Höhle macht ihn erledigt, danach spricht er `shaman_repeat.tres` aus M15.
- Gespräche: `data/dialogs/clan_hunter_offer.tres`, `clan_hunter_waiting.tres`, `clan_hunter_ready.tres`, `clan_hunter_done.tres`, `clan_gatherer_offer.tres`, `clan_gatherer_waiting.tres`, `clan_gatherer_ready.tres`, `clan_gatherer_done.tres`, `clan_shaman_story.tres`; Sprecher wie bisher „Jäger“, „Sammlerin“, „Schamane“.
- Nebenmissionen in `data/missions/stone_age.tres` und, als Probe, in `test_chamber.tres`: `firewood` „Feuerholz“ – Ziel „Äste“ 5, die die Sammlerin bei der Abgabe nimmt, Belohnung `data/loot/mission_firewood.tres` mit dem Fellumhang – und `wolf_curse` „Der Fluch des Wolfes“ – Ziel „Besiege den Werwolf“, Ereignis „werewolf_cured“, Belohnung `mission_wolf_curse.tres` mit dem Wolfszahn. Beide werden abgegeben, beide beginnen im Gespräch.
- Gegenstände: `data/items/fur_cloak.tres` – Fellumhang, Rüstung, `armor` 5 – und `wolf_tooth.tres` – Wolfszahn, Anhänger, `max_health_bonus` 20; die Symbole `assets/test_art/items/fur_cloak.png` und `wolf_tooth.png`, je 16 × 16, von Claude gezeichnet.
- Äste: `world/branch/branch.tscn` – erbt `entities/pickup/pickup.tscn` mit dem Ast; Drüberlaufen sammelt ihn ein, der Spielstand merkt sich, was aufgesammelt ist.
- Merker für Missionen: der Baustein `FlagCue` (`components/flag_cue/`). Er meldet sein Ereignis, sobald `GameState` den Merker setzt (`flag_changed`), dazu, wenn im Level eine Mission beginnt, während der Merker schon gesetzt ist, und einmal nach dem Betreten. Welche Mission zählt, entscheidet der `MissionTracker`; mehrfache Meldungen schaden nicht.
- Steinzeit: `Clearing/Camp` bei (544, 720), unterhalb der Dornen – das Lagerfeuer aus T1, links die Sammlerin `Gatherer` bei (−26, −4), rechts der Schamane `Shaman` bei (26, −4), beide zum Feuer gewandt –; der Jäger `Clearing/Hunter` bei (664, 288), gut 3 Kacheln unterhalb der Furt, außerhalb des Reviers, mit Blick zur Furt; `Clearing/CurseCue` mit `werewolf_curse_broken` und „werewolf_cured“ gleich nach dem Wolf; die fünf Äste `Clearing/Branches/BranchA` bis `BranchE` bei (120, 330) links unterhalb der Eiche, (420, 170) oben zwischen Ameisenstraße und Fluss, (900, 600) rechts oberhalb des Sees, (560, 856) unterhalb des Lagers und (366, 912) unten unter dem Bienenstock – wie auf der Karte im Plan-Dokument.
- Testkammer: auf der Wolfswiese unten in der Mitte, zwischen den beiden Revieren, der Durchgang `CampEntrance` bei (266, 216) in den neuen Raum `Rooms/ClanCamp` „Lager der Sippe“, 320 × 192 bei (256, 1024), zurück über `CampExit`. Darin `Camp` mit Lagerfeuer, `ClanGatherer` und `ClanShaman`, rechts unten `ClanHunter`, `CurseCue` mit dem Merker der Testkammer `test_werewolf_curse_broken` und fünf Äste unter `Branches`. Die Debug-Zeilen der drei sind ausgeblendet, wie die der NPCs in der Halle.
- LevelFrame: In der Debug-Anzeige sind die Zeilen `Gatherer`, `Shaman` und `Hunter` ausgeblendet – mit ihnen ragte die Anzeige der Steinzeit unten aus dem Bild.

**Beim Bau entschieden oder ergänzt**

- Die Sippe sind neue Szenen, nicht die NPCs aus M15 und M17 mit anderen Gesprächen: Schamane, Jäger und Sammlerin der Halle bleiben für ihre Tests, wie sie sind – Pfeile, Schleichen, zwei Äste gegen Kunai.
- Die Äste sammelt man durch Drüberlaufen ein wie Beute am Boden, nicht mit E: Es sind fünf über die ganze Lichtung, das Suchen ist die Aufgabe.
- „Der Fluch des Wolfes“ bleibt einfach offen: Nebenmissionen hängen nicht am Abschluss des Levels, und der Stand der Missionen geht mit dem Abschluss in die Zeitkapsel; nichts Neues dafür nötig. Der Jäger sagt beim Annehmen, dass es ohne Waffe nicht geht und die Figur auf ihrer Reise vielleicht eine findet; die Beschreibung im Missionsfenster sagt es ebenso.
- Der `FlagCue` ist dazugekommen, weil sonst eine Lücke bliebe: Wer bei einer späteren Reise den Werwolf besiegt, ohne den Jäger gefragt zu haben, könnte die Mission danach nie mehr erfüllen – der Wolf bleibt friedlich. Mit dem Baustein ist sie beim Annehmen gleich bereit.
- Fellumhang 5 – ein Viertel Herz –, damit der Unterschied auf den Herzen zu sehen ist; Wolfszahn 20 – ein Herz –, wie der Rubin-Anhänger.
- Der Jäger steht näher an der Furt als auf der Karte – (664, 288) statt (630, 300) –, damit „an der Furt“ auch im Bild stimmt; er blickt nach oben zur Furt, also sieht man seinen Rücken, bis man ihn anspricht.
- Für die Testkammer ein eigener Raum, weil Halle, Wolfswiese und Affenhain voll sind; der Durchgang liegt in dem Streifen zwischen den Revieren, so dass weder Wildschwein noch Werwolf die Figur dort bemerken.
- Die Symbole sind gezeichnet: Das Paket hat keinen Umhang ohne farbigen Grund und keinen Zahn; das Fell in `tileset_camp.png` ist 32 × 32 und verkleinert nur ein Fleck. Gezeichnet in den Farben des Pakets, mit dunklem Rand wie dessen Gegenstände.
- Alle Texte ohne ß – „blossen“, „grossen“ –, ohne Gedankenstrich und unteres Anführungszeichen; jede Zeile passt in drei Zeilen des Fensters.

**Ändern ohne Code**: die Gespräche in `data/dialogs/clan_*.tres`; Titel, Beschreibung, Zahl der Äste (`count`) und Belohnung in `data/missions/stone_age.tres`; die Belohnungen in `data/loot/mission_firewood.tres` und `mission_wolf_curse.tres`; Rüstung des Fellumhangs (`armor`) und Leben des Wolfszahns (`max_health_bonus`) in `data/items/`; die Symbole in `assets/test_art/items/`. Orte: `Camp` als Ganzes verschieben, Jäger und Äste einzeln, Blickrichtung der NPCs mit `start_facing`. Mehr oder weniger Äste: `branch.tscn` instanzieren oder löschen und `count` anpassen.

Abschaltbar: Sammlerin oder Jäger löschen – ihre Mission lässt sich nicht annehmen; den Schamanen löschen; die Äste löschen – „Feuerholz“ lässt sich nicht erfüllen; `CurseCue` löschen – der gebrochene Fluch zählt nur, wenn die Mission in dem Augenblick schon läuft; `Camp` löschen – Lager, Sammlerin und Schamane sind weg. Mehrspieler: Über Missionen entscheidet der `MissionTracker`, über Merker `GameState`; Äste sammelt, wer drüberläuft; abgeben kann, wer alle fünf trägt; die Belohnung bekommt, wer abgibt.

**Prüfliste C4** – geliefert als `sippe.zip`. Godot schließen, das ZIP nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen, Godot öffnen – es legt die `.uid`-Datei von `flag_cue.gd` und die `.import`-Dateien der zwei neuen Bilder an. Die Testkammer startet man mit F6 in ihrer Szene; dort schaltet Pos1 alles frei, N springt zur nächsten Tageszeit. Die Steinzeit mit einem leeren Platz: F5, „Start“, Esc überspringt den Prolog.

1. Godot öffnet ohne rote Fehler unter „Ausgabe“.
2. Testkammer, mit N bis zum Tag, durch die Lücke unten in der Halle auf die Wolfswiese: unten in der Mitte, zwischen dem gelben Revier und dem des Wolfs, ein dunkler Durchgang. Hindurch: das Lager der Sippe – oben das Lagerfeuer, links die Sammlerin, rechts der Schamane, rechts unten der Jäger, alle mit Sprechblase; fünf Äste am Boden.
3. Sammlerin, E: Sie bittet um fünf Äste – „Mach ich.“ mit 1. Oben „Neue Mission – Feuerholz“. Noch einmal E: Sie erinnert daran, ihre Sprechblase ist weg.
4. Über die fünf Äste laufen: Jeder kommt ins Inventar, über dem Kopf „Ast 1x“ und so weiter. Auf M steht „Feuerholz“ mit „Äste 5/5“; die Sammlerin zeigt wieder die Sprechblase.
5. Sammlerin, E: „Noch nicht.“ mit 2 – nichts geschieht. Noch einmal, „Hier, bitte.“ mit 1: Die Äste sind weg, „Fellumhang 1x“, oben „Mission erfüllt“. Danach dankt sie nur noch.
6. Tab, den Fellumhang mit Doppelklick anlegen: unten „5 Schaden weniger je Treffer“. Im Schadensfeld der Halle kostet jeder Treffer weniger als ohne Umhang.
7. Schamane, E: Er begrüßt dich als Reisenden und fragt, was du wissen willst. „Erzähl von den Liedern.“ – zwei Zeilen, dann wieder die Frage; „Wohin soll ich gehen?“ – die Höhle der Ahnen im Westen; „Ich muss weiter.“ Seine Sprechblase ist weg; beim nächsten E nur noch „Die Geister sind mit dir, Reisender.“
8. Jäger, E: Er warnt vor der Furt und dem Werwolf, erzählt vom Fluch und fragt: „Ich versuche es.“ mit 1 – „Neue Mission – Der Fluch des Wolfes“; er sagt, dass es ohne Waffe nicht geht. Noch einmal E: zwei Zeilen Erinnerung.
9. Pos1, eine Waffe anlegen, zurück auf die Wolfswiese, mit N bis zur Nacht und den Werwolf besiegen: „Der Fluch ist gebrochen“, der Fluch des Wolfes ist bereit. Im Lager hat der Jäger wieder eine Sprechblase; E – „Du hast es geschafft!“, „Wolfszahn 1x“. Angelegt: ein Herz mehr.
10. Steinzeit mit einem leeren Platz: von der Zeitkapsel nach unten, an den Dornen vorbei, das Lager – Feuer, Sammlerin links, Schamane rechts, beide mit Sprechblase. Rechts oben, unterhalb der Furt, der Jäger; er schaut zur Furt. Die fünf Äste: links unterhalb der Eiche, oben zwischen Ameisenstraße und Fluss, rechts oberhalb des Sees, unterhalb des Lagers, unten unter dem Bienenstock.
11. Steinzeit: Sammlerin, Äste, Abgabe und Schamane wie in der Testkammer. Mit dem Fellumhang kosten die Dornen ein Viertel statt ein halbes Herz. Nachts brennt das Lagerfeuer.
12. „Der Fluch des Wolfes“ beim Jäger annehmen. Auf M: „Neben – läuft“. Dann F2: Aufgesammelte Äste bleiben weg, erledigte Gespräche bleiben erledigt.
13. Mit Bild auf die Steinzeit abschließen, in der Zeitkapsel das Zeitreise-Fenster, zurück in die Steinzeit: „Der Fluch des Wolfes“ läuft weiter, der Jäger erinnert daran – besiegen lässt sich der Werwolf hier noch nicht.

## N – NPC-Arten & Wegfindung (18.12.2026)

Eingeschoben am 18.12.2026 auf Wunsch des Nutzers, statt des vorgezogenen Fähigkeitsbaums: die NPC-Logik ansehen und verbessern, mit drei Arten – friedliche Statisten, die in der Welt gehen und stehen, interaktive NPCs, Gegner. Sein Problem: Hinter einem Stein kam ein Gegner nicht an ihn heran, weil er geradewegs auf ihn zuläuft. Vorschlag N steht im Plan-Dokument unter Phase 5; die Punkte 1 bis 3 wie vorgeschlagen, zu Punkt 4: Interaktive NPCs, die gehen, kommen später für alle Epochen mit Menschen. Fertig am 19.12.2026 mit N1 und N2.

- N1 – Wegfindung: eine Fläche je Level, der Baustein `Navigator` für alles, was läuft; Bär, Höhlenmensch, Steinwerferin, Werwolf; die einfachen Tiere ohne. Gebaut, getestet und nachgebessert, bestanden am 19.12.2026, siehe unten.
- N2 – Statisten, die gehen und stehen: ein Statist „Wanderer“ mit Wegpunkten oder Streifgebiet, Pausen, nachts an seinem Schlafplatz, ohne Kollision – er wartet, wenn die Figur im Weg steht; zwei aus der Sippe in der Steinzeit, zwei im Lager der Testkammer. Den Gang baut N2 so, dass ihn später interaktive NPCs übernehmen. Gebaut und bestanden am 19.12.2026, siehe unten.

### N1 – Wegfindung (18.12.2026)

Gebaut am 18.12.2026 im selben Chat wie C4, geliefert als `n1_wegfindung.zip` zusammen mit C4; Grundlage: `94ef95a`. Getestet am selben Tag: Alles funktioniert bis auf den Abstand – große Figuren stießen an Gegenstände, Gegner streiften Ecken –; nachgebessert, siehe „N1 – Nachbesserung: Größenklassen (18.12.2026)“. Test der Nachbesserung bestanden am 19.12.2026 („alles passt“), hochgeladen mit `3b31c47`.

**Was N1 bringt**

- Fläche: der Baustein `LevelNavigation` (`components/level_navigation/`, ein `NavigationRegion2D`) rechnet beim Start jedes Levels die begehbare Fläche – je Raum (`Room`) ein Rechteck, ohne alle festen Körper und gemalten Kacheln mit Kollision auf den Ebenen aus `data/world/navigation.tres`: „world“, „enemy“ und „water“. Gerechnet wird nach dem ersten Physik-Schritt, wenn der Spielstand angewandt ist – offene Türen, zerbrochene Kisten. Sie hört auf das Signal `state_changed` jedes festen Körpers im Level – Türen, Zerstörbares – und rechnet nach 0,15 s neu. Rechnen dauert in der Steinzeit 2 bis 3 ms, in der Testkammer etwa 5 ms – mit dem Wald von A4c etwa 130 ms, deshalb im laufenden Spiel im Hintergrund, siehe „A4c“. Die Fläche gilt im nächsten Physik-Schritt.
- Weg: der Baustein `Navigator` (`components/navigator/`, ein `NavigationAgent2D`) – `next_point(Ziel)` liefert den nächsten Punkt des Weges; einen neuen Weg sucht er, wenn das Ziel 8 Pixel gewandert ist oder sich die Fläche ändert; ohne Fläche oder mit `enabled` aus liefert er das Ziel selbst.
- Gegner: `Enemy.move_to()` fragt den `Navigator`, wenn es ihn gibt – so gehen alle Zustände Wege: Verfolgen, Suchen, Zurück, Patrouille, Streifen, das Ausweichen des Wolfs. Kind `Navigator` in `caveman.tscn`, `stone_thrower.tscn` und `wolf/wolf.tscn`.
- Begleiter: `Companion` folgt und begrüßt auf dem Weg; nach einem Sprung vergisst der Navigator den alten Weg; springen muss er nur noch, wenn die Figur sehr weit weg ist oder er doch hängt. Kind `Navigator` in `companion.tscn`, also bei jedem Begleiter.
- `LevelNavigation` im LevelFrame nach dem `EnemySpawner`; die Testkammer hat sie direkt.
- Testkammer: im Affenhain unten rechts der Durchgang `ParcoursEntrance` bei (280, 216) in den neuen Raum `Rooms/Parcours` „Parcours“, 480 × 304 bei (1408, 608), zurück über `ParcoursExit` bei (432, 24); die Figur kommt oben rechts an. Zwei Bahnen, getrennt durch eine Wand: oben `ParcoursCavemanA` bei (80, 80) mit Wegfindung, unten `ParcoursCavemanB` bei (80, 224), Navigator `enabled` aus; beide patrouillieren 2 Kacheln nach rechts. Vor jedem ein Felsbogen – `ArchA` bei (168, 80), `ArchB` bei (168, 224): eine senkrechte Wand 16 × 64 mit zwei Schenkeln 24 × 16 nach links, offen zum Höhlenmenschen –, auf der Ebene „enemy“ wie die Steine der Halle: Gegner sehen darüber hinweg. Das Schild `ParcoursSign` erklärt es in drei Zeilen (`data/dialogs/sign_parcours.tres`). Die Zeilen der beiden in der Debug-Anzeige sind ausgeblendet.

**Beim Bau entschieden**

- Abstand der Wege 7 Pixel, einer mehr als die halbe Breite eines Gegners: Mit 6 blieb ein Gegner an der Ecke des Felsbogens hängen; mit 8 wären Durchgänge von 16 Pixeln zu, etwa die Türen der Testkammer. Einen Wegpunkt hat er ab 2 Pixeln erreicht, damit er Ecken ganz umrundet – nachgebessert, siehe unten: Auch ab 2 Pixeln schnitt er Ecken noch.
- Die Fläche gilt im nächsten Physik-Schritt, nicht erst, wenn Godot sie im Hintergrund fertig hat – ohne Fenster kamen die ersten Wege sonst leer zurück.
- Bäume, Töpfe, Kisten und Übungspuppen liegen auf „enemy“ und sind Hindernisse. Der Bär stößt nicht an sie, geht aber auch um sie herum.
- Die Felsbögen des Parcours liegen auf „enemy“, damit die Höhlenmenschen darüber hinwegsehen und verfolgen – wie bei den Steinen der Halle, wo der Nutzer das Problem hatte.
- Aus M13: Gegner bemerken nur, wer auf dem Bild der Figur ist, und hören nur Figuren, die sich bewegen. Wer still hinter einem Felsen steht, wird nur gesehen.

**Ändern ohne Code**

- `data/world/navigation.tres`: `agent_radius` 7 – seit der Nachbesserung `agent_radii`, siehe unten –, `obstacle_layers` „world“, „enemy“, „water“, `rebuild_delay` 0,15 s, `point_distance` 2, `repath_distance` 8.
- Wegfindung für einen Gegner: `components/navigator/navigator.tscn` als Kind „Navigator“ in seine Szene; für einen einzelnen im Level `enabled` am Navigator aus.

**Abschaltbar und Mehrspieler**

- `LevelNavigation` löschen: Alle gehen geradewegs wie vor N1, der Bär springt, wenn er hängt. Einen `Navigator` löschen oder `enabled` aus: Nur diese Figur geht geradewegs.
- Jeder Rechner rechnet seine Fläche selbst; ein Gegner geht seinen Weg dort, wo er gesteuert wird; nichts hängt an der Pause.

**Prüfliste N1** – geliefert als `n1_wegfindung.zip`, es enthält auch C4. Godot schließen, das ZIP nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen, Godot öffnen – es legt die `.uid`-Dateien der neuen Skripte an. Die Testkammer startet man mit F6 in ihrer Szene; Pos1 schaltet alles frei.

1. Godot öffnet ohne rote Fehler unter „Ausgabe“.
2. Testkammer: im Ostraum durch den Durchgang unten rechts in den Affenhain, dort unten rechts – rechts neben dem Rückweg – ein zweiter Durchgang: der Parcours. Oben rechts das Schild, links zwei Bahnen mit je einem Höhlenmenschen und einem dunklen Felsbogen, der zu ihm hin offen ist.
3. Schild, E: drei Zeilen über den Parcours.
4. Obere Bahn: rechts dicht hinter den Felsbogen stellen und stehen bleiben. Sobald der Höhlenmensch nach rechts schaut, zeigt er „!“, geht oben oder unten um den Bogen herum und greift an.
5. Untere Bahn, ohne Wegfindung: genauso hinstellen. Er läuft geradewegs in den Bogen und bleibt darin stecken.
6. Im Godot-Menü „Debuggen → Sichtbare Navigation“ anhaken und die Testkammer neu starten: Die begehbare Fläche ist eingefärbt, um Felsen, Wände und Wasser frei; der Weg des oberen Höhlenmenschen ist eine Linie. Danach wieder abhaken.
7. Halle: Lass dich vom Höhlenmenschen verfolgen und lauf rechts hinter den hohen Pfeiler neben ihm. Er kommt um den Pfeiler herum, statt daran zu schieben.
8. Halle, mit dem Bären: hinter einen Block laufen – er folgt außen herum und springt nicht.
9. Holztür in der Ecke öffnen und schließen: keine Fehler; mit „Sichtbare Navigation“ ist der Durchgang offen eingefärbt, geschlossen nicht.
10. Steinzeit mit einem leeren Platz: alles wie bisher, keine Fehler. Mit dem Bären: Er folgt um Felsen und Bäume herum.
11. Steinzeit, nachts im Revier hinter dem Fluss: Der Werwolf verfolgt dich wie bisher, ohne an Bäumen oder Felsen hängen zu bleiben.

### N1 – Nachbesserung: Größenklassen (18.12.2026)

Test von N1 am 18.12.2026 im selben Chat, mit zwei Bildern – der Bär als braunes Rechteck an einem grauen Felsen der Lichtung, ein Höhlenmensch an der Ecke des Felsbogens –, wörtlich: „Bei manchen Sachen kollidiert die Figur mit einem Gegenstand aufgrund der Größe ihres Sprites (vielleicht müsseln wir noch ein kleines Offset mit bei der Berechnung mit reinnehmen“ und „alles andere FUnktioniert“. Nachgebessert im selben Chat, geliefert als `n1_groessenklassen.zip`; es gilt nur zusammen mit `n1_wegfindung.zip`. Test bestanden am 19.12.2026 („alles passt“), hochgeladen mit `3b31c47`.

**Ursache** – gemessen, siehe „Prüfungen“

- Bär: Sein Körper ist 20 × 14 Pixel, reicht also 10 Pixel zur Seite; die Wege hielten 7 Pixel Abstand. An Felsen auf „world“ stieß er an und hing, bis er nach 1,5 s sprang – die Lage auf dem Bild. In den Felsbogen auf „enemy“, den er nicht spürt, ragte er 2,7 Pixel hinein.
- Gegner: Körper 12 × 12, also 1 Pixel Luft. Sie wechselten 2 Pixel vor einer Ecke zum nächsten Wegpunkt, schnitten sie und streiften die Kante. Liefen sie dabei fast senkrecht an, rutschten sie nicht ab und hingen bis zu 3 s.

**Was sich ändert**

- Größenklassen: `LevelNavigation` rechnet je Abstand aus `agent_radii` eine eigene Fläche – 7 Pixel ist sie selbst, 12 Pixel ihr Kind `Radius12` auf einer eigenen Karte. Die Hindernisse liest sie dafür einmal ein. `map_for(Abstand)` gibt die Karte der kleinsten Klasse, die reicht, sonst die der größten.
- Der `Navigator` misst den Körper seiner Figur – die Kollisionsformen neben ihm – und braucht halben Körper plus `margin`, 1 Pixel: Höhlenmensch, Steinwerferin und Wolf/Werwolf 7, also Klasse 7; der Bär 11, also Klasse 12. Ist eine Figur größer als die größte Klasse, warnt er einmal. Wird `LevelNavigation` gelöscht, geht er auf die Karte des Levels zurück, die Figur geradewegs.
- Genau gehen: neuer Wert `exact` am Navigator, an als Standard – ein Wegpunkt gilt erst ab 0,5 Pixeln als erreicht (`exact_point_distance`), und `Enemy.move_to()` geht genau bis auf ihn, nicht darüber hinaus. Gegner bleiben so 1 Pixel vor jeder Kante. Der Begleiter hat Schwung: In `companion.tscn` ist `exact` aus, sein Wegpunkt gilt weiter ab 2 Pixeln.
- `data/world/navigation.tres`: `agent_radii` 7 und 12 statt `agent_radius`, neu `margin` 1 und `exact_point_distance` 0,5.

**Beim Bau entschieden**

- Klasse 12 statt 11 für den Bär: 2 Pixel Luft zur Seite, 5 nach oben und unten. Sein Schwung trägt ihn an Ecken nach außen, nicht hinein.
- Maßgeblich ist der Körper, nicht das ganze Bild: Ein 16 Pixel breites Bild ist so breit wie eine Kachel; mehr Abstand für Gegner schlösse Durchgänge von einer Kachel. Ihr Bild berührt eine Kante höchstens noch, der Körper bleibt 1 Pixel davor.
- Die Fläche der größeren Klasse ist ein Kind von `LevelNavigation`, damit „Sichtbare Navigation“ beide zeigt; ihre Karte gibt sie erst beim Löschen frei, wenn die Navigatoren schon zurück sind.
- Der Bär hat weiter Schwung: Rennt er in einem engen Gang um eine Ecke, kann er die Außenwand streifen – gemessen im Parcours einmal, 0,1 s –; er rutscht daran entlang.

**Ändern ohne Code**

- `data/world/navigation.tres`: `agent_radii` – eine Klasse mehr: einen Wert anhängen, etwa für einen großen Endgegner –, `margin`, `exact_point_distance`. Vorsicht: `margin` über 1 schiebt normale Figuren in die Klasse 12; Durchgänge von einer Kachel sind dann für sie zu.
- `exact` am Navigator einer Figur.

**Prüfliste N1 – Nachbesserung** – geliefert als `n1_groessenklassen.zip`, gilt zusammen mit `n1_wegfindung.zip`. Godot schließen, das ZIP nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen, Godot öffnen.

1. Godot öffnet ohne rote Fehler unter „Ausgabe“.
2. Steinzeit, Lichtung, mit dem Bären: Stell dich so, dass ein grauer Felsen zwischen dir und ihm liegt – wie auf deinem Bild –, und geh ein Stück weiter. Er geht mit sichtbarem Abstand um den Felsen, bleibt nicht hängen und springt nicht. Ebenso an den anderen Felsen und Bäumen.
3. Testkammer, Parcours, obere Bahn: Stell dich wie in Punkt 4 der Prüfliste N1 hinter den Bogen, einmal auch weiter oben oder unten. Der Höhlenmensch geht um die Schenkel herum, ohne an einer Ecke zu stocken oder sie zu streifen.
4. Parcours mit dem Bären: Er folgt dir um den Bogen und ragt nicht mehr hinein.
5. „Debuggen → Sichtbare Navigation“ anhaken, neu starten: Jetzt liegen zwei Flächen übereinander – die kleinere innen ist die des Bären, mit mehr Abstand zu allem. Danach wieder abhaken.
6. Halle, Holztür, Lager der Testkammer und die Steinzeit nachts mit dem Werwolf: alles wie bisher.

### N2 – Statisten, die gehen und stehen (19.12.2026)

Gebaut am 19.12.2026 im selben Chat wie C4 und N1, nach dem Test der geheimen Nebenmissionen und der Nachbesserung von N1 – „alles passt“ –, nach dem Vorschlag N. Geliefert als `n2_statisten.zip`; Grundlage `3b31c47`. Test bestanden am 19.12.2026 („alle SAchen funktionieren so wie vorgesehen“); damit ist N – NPC-Arten & Wegfindung fertig. Noch nicht hochgeladen.

**Was N2 bringt**

- Baustein `Wander` (`components/wander/`): lässt seine Figur von selbst gehen – von Wegpunkt zu Wegpunkt oder zu zufälligen Punkten in einem Revier oder Umkreis. An jedem Punkt bleibt sie 2 bis 5 s stehen und schaut alle 1,3 s in eine andere Richtung. Den Weg um Hindernisse fragt er den `Navigator` aus N1; ein Ziel in Wasser oder Felsen rückt er auf den nächsten Punkt, den man erreicht – dafür hat der Navigator jetzt `closest_point()`.
- Wegpunkte: ein Knoten mit `Marker2D` als Kindern, in ihrer Reihenfolge; hin und zurück (`back_and_forth`) oder im Kreis. Der Nutzer setzt und verschiebt sie im Editor wie jeden Knoten. Der Statist beginnt beim nächstgelegenen.
- Im Weg: Steht eine Spielfigur oder ein Begleiter vor ihm – bis 18 Pixel voraus, bis 10 neben dem Weg –, wartet er und schaut sie an; ist der Weg nach 1,5 s noch zu, kehrt er zum vorigen Wegpunkt um. Auf dem Weg zum Schlafplatz wartet er, bis frei ist. Kollision hat er keine: Läuft die Figur durch ihn hindurch, geht er weiter.
- Tageszeit: Am Morgen und am Tag ist er unterwegs; am Abend geht er zu seinem Schlafplatz und bleibt dort bis zum Morgen, den Blick zum Lagerfeuer. Beginnt das Level abends oder nachts, steht er gleich dort.
- Statist `Wanderer` (`entities/npcs/extras/wanderer/`): ein `ExtraNpc` mit `CharacterView`, `Navigator`, `DayGate` und `Wander`. Eingestellt wird am Statisten: Skin, Wegpunkte, hin und zurück, Revier oder Umkreis, Schlafplatz und wohin er dort blickt.
- Steinzeit: unter `Clearing/ClanWalkers` zwei aus der Sippe – `WalkerRiver` (`Caveman`, kahl mit oranger Haut) zwischen Lager und Fluss, `WalkerBerries` (`CaveLion2`, mit orangem Löwenfell) zwischen Lager und Beerenbüschen; am Lagerfeuer ihre Schlafplätze `Camp/SleepSpotA` und `SleepSpotB`.
- Testkammer: im Lager der Sippe unter `Rooms/ClanCamp/Walkers` – `WalkerA` geht zwischen zwei Wegpunkten quer durchs Lager hin und her, `WalkerB` streift im Umkreis von 40 Pixeln; Schlafplätze ebenso am Feuer.
- Neuer Skin `data/skins/cave_lion2.tres` mit `CaveLion2`; `caveman.tres`, bisher nur Probe-Skin, trägt jetzt ein Statist.

**Beim Bau entschieden**

- Das Gehen ist ein eigener Baustein, nicht Teil des Statisten: So bekommen ihn später interaktive NPCs, die gehen – mit `enabled` aus bleiben sie stehen, etwa im Gespräch.
- Schon abends ans Feuer, wie die Ameisen am Abend heimgehen; der Vorschlag sagte nachts. Ändern: `phases` am `DayGate` des Statisten.
- Warten 1,5 s, dann umkehren – sonst stünde er, solange die Figur stehen bleibt. Zum Schlafplatz will er trotzdem: Dort wartet er, bis frei ist.
- Gegner und andere Statisten halten ihn nicht auf; die NPCs der Sippe sind feste Körper, um die er herumgeht.
- Zwei Skins, die sonst niemand trägt – `Caveman` und `CaveLion2` –, damit man die Statisten nicht mit Sammlerin, Jäger und Schamane verwechselt, mit denen man spricht.
- Tempo 24 Pixel je Sekunde, ein gemütlicher Gang – knapp ein Drittel der Spielfigur.

**Ändern ohne Code**

- `data/npcs/wander.tres`: Tempo, kürzeste und längste Pause, Umschauen, Abstand neuer Punkte im Umkreis, wann jemand im Weg steht, Wartezeit.
- Am Statisten im Level: `skin`, `route`, `back_and_forth`, `area`, `roam_radius`, `sleep_spot`, `sleep_look_at`; Wegpunkte verschieben, hinzufügen oder löschen.
- Ein neuer Statist: `entities/npcs/extras/wanderer/wanderer.tscn` ins Level ziehen, in einen Raum; daneben einen `Node2D` mit `Marker2D` als Wegpunkten und ihn als `route` wählen.

**Abschaltbar und Mehrspieler**

- Einen Statisten oder `ClanWalkers` und `Walkers` löschen: Die Welt läuft ohne sie. Ohne `Navigator` geht er geradewegs, ohne `DayGate` auch nachts, ohne `Wander` steht er still – das meldet eine Warnung.
- Jeder Rechner lässt seine Statisten selbst gehen, mit eigenem Zufall; der Spielstand merkt sich nichts. Sie halten mit der Pause an wie die Ameisen; nichts hängt an ihr.

**Prüfliste N2** – geliefert als `n2_statisten.zip`. Godot schließen, das ZIP nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen, Godot öffnen – es legt die `.uid`-Dateien der drei neuen Skripte an. Die Testkammer startet man mit F6 in ihrer Szene; N springt zur nächsten Tageszeit, auch in der Steinzeit.

1. Godot öffnet ohne rote Fehler unter „Ausgabe“.
2. Testkammer: durch die Lücke unten in der Halle auf die Wolfswiese, durch den Durchgang ins Lager der Sippe. Zwei neue Höhlenmenschen ohne Sprechblase: Der kahle geht quer durchs Lager hin und her, der mit dem orangen Löwenfell streift links unten umher. Beide bleiben immer wieder stehen und schauen sich um.
3. Bei beiden zeigt sich kein E; die Figur läuft durch sie hindurch.
4. Stell dich dem kahlen mitten in den Weg: Er bleibt vor dir stehen und schaut dich an; nach gut einer Sekunde dreht er um.
5. N bis zum Abend: Beide gehen zum Lagerfeuer und bleiben dort stehen, den Blick zum Feuer. N bis zum Morgen: Sie gehen wieder los.
6. Steinzeit mit einem leeren Platz: Vom Lager gehen zwei aus der Sippe los – der kahle nach rechts oben zum Fluss, der mit dem Löwenfell nach links oben zu den Beerenbüschen –, bleiben dort eine Weile und kommen zurück. Sie gehen um Felsen und Bäume herum, nie durchs Wasser.
7. Steinzeit, N bis zum Abend: Beide stehen bald am Lagerfeuer. N bis zum Morgen: Sie gehen wieder los.

## Geheime Nebenmissionen (19.12.2026)

Eingeschoben am 19.12.2026 auf Wunsch des Nutzers, im selben Chat wie C4 und N1, nach dem Test von C4 – „Ja Sippe passt alles“ –, wörtlich: „mach es bitte so das bei "besonderen" Nebenmissionen (diese nicht angezeigt werden nur durch GEspräche man etwas erfährt ) bei manchen wird die Nebenmission angezeigt (das mit dem Wolf soll mehr wie ein kleines  Easteregg sein“. Gebaut am selben Tag, geliefert als `geheime_missionen.zip` – es enthält auch alles aus `n1_groessenklassen.zip`. Test bestanden am 19.12.2026 („alles passt“), hochgeladen mit `3b31c47`.

**Was sich ändert**

- `MissionData` hat den neuen Wert `hidden`, geheim; `is_hidden()` gilt nur für Nebenmissionen. Eine Pflichtmission mit `hidden` meldet `check()` als Fehler – sie bleibt sichtbar, sonst wüsste niemand, warum der Weg zu ist.
- Der `MissionTracker` meldet in jeder Zeile der Liste für die Anzeige `hidden`. Die Debug-Zeile zählt geheime Missionen extra, etwa „Pflicht 0/2 · Neben 0/3 · Geheim 1/1 · Weg zu“.
- Liste unter den Herzen (`MissionPanel`): geheime Missionen nie, kein „Neue Mission“, wenn eine beginnt. Ist sie erfüllt, steht oben „Geheimnis gelüftet“ mit ihrem Titel – der Text ist `secret_done_text` in `data/ui/missions.tres`; leer heißt kein Hinweis.
- Fenster auf M (`MissionWindow`): eine geheime Mission erst, wenn sie erfüllt ist, als Art „Geheim“ – „Geheim – erfüllt“, blass bei den erfüllten.
- „Der Fluch des Wolfes“ ist geheim, in der Steinzeit und in der Testkammer. Seine Beschreibung erzählt jetzt, was geschah – man liest sie erst, wenn er erfüllt ist. Die Beschreibung des Jägers im Editor nennt die Mission geheim.
- Sonst bleibt alles: Der Jäger hat seine Sprechblase und erzählt vom Fluch; „Ich versuche es.“ nimmt die Mission an, still; der Wolfszahn kommt wie bisher, mit „Wolfszahn 1x“ über dem Kopf. Spielstand, Bedingungen, `FlagCue` und Auftraggeber merken keinen Unterschied – geheim ist nur die Anzeige.

**Beim Bau entschieden**

- Erfüllt wird das Geheimnis gelüftet: kurz „Geheimnis gelüftet“, danach steht die Mission auf M bei den erfüllten – als kleine Belohnung fürs Entdecken. Wer es ganz still will, leert `secret_done_text`; auf M steht sie dann trotzdem.
- Die Sprechblase des Jägers bleibt: Sie zeigt nur, dass er etwas zu erzählen hat.

**Ändern ohne Code**

- Eine Mission geheim machen: in ihrer Missionen-Datei bei der Mission `hidden` anhaken – nur bei Nebenmissionen.
- Den Hinweis ändern oder abschalten: `secret_done_text` in `data/ui/missions.tres`.

**Abschaltbar und Mehrspieler**

- `hidden` aus: Die Mission ist wieder eine gewöhnliche Nebenmission. Ohne `MissionPanel` oder `MissionWindow` fehlt nur die Anzeige, wie bisher.
- Geheim ist nur die Anzeige; was erfüllt ist, entscheidet weiter allein der `MissionTracker`.

**Prüfliste Geheime Nebenmissionen** – geliefert als `geheime_missionen.zip`, gilt zusammen mit `n1_wegfindung.zip`; `n1_groessenklassen.zip` ist darin enthalten. Godot schließen, das ZIP nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen, Godot öffnen. Die Testkammer startet man mit F6 in ihrer Szene; dort schaltet Pos1 alles frei, N springt zur nächsten Tageszeit.

1. Godot öffnet ohne rote Fehler unter „Ausgabe“.
2. Testkammer: durch die Lücke unten in der Halle auf die Wolfswiese, durch den Durchgang ins Lager der Sippe. Jäger, E, „Ich versuche es.“ mit 1: kein „Neue Mission“; weder die Liste unter den Herzen noch das Fenster auf M zeigen den Fluch.
3. Sammlerin, „Mach ich.“: „Neue Mission – Feuerholz“ wie bisher, in der Liste und auf M.
4. Pos1, eine Waffe anlegen, auf der Wolfswiese mit N bis zur Nacht, den Werwolf besiegen: „Der Fluch ist gebrochen“ – sonst nichts, auch nicht in der Liste oder auf M.
5. Zurück zum Jäger, E: „Wolfszahn 1x“ über dem Kopf, oben „Geheimnis gelüftet – Der Fluch des Wolfes“. Auf M steht er jetzt unten, blass: „Geheim – erfüllt“.
6. Steinzeit mit einem leeren Platz: Jäger an der Furt, „Ich versuche es.“: kein Hinweis, nicht in der Liste, nicht auf M. „Feuerholz“ der Sammlerin wie bisher.

## Level 3 – Mittelalter: Ablauf des Nutzers (22.12.2026)

Festgehalten am 22.12.2026; der Teil außerhalb der Burg ist seit dem 24.12.2026 gebaut, siehe „L3a – Mittelalter, Teil 1: Das Dorf“, und Schritt 1 und 2 in der Burg, siehe „L3b – Mittelalter, Teil 2: Die Burg“, und Schritt 3 bis 5, siehe „L3c – Mittelalter, Teil 3: Küche, König und Schatzkammer“. Quelle ist das PDF `Ablauf.pdf` des Nutzers mit der Überschrift „Mittelalter“, geschickt am 22.12.2026. Rechtschreibung geglättet, Inhalt unverändert; was Claude dazu angemerkt hat, steht unter „Offen“ und „Was der Ablauf voraussetzt“.

**Fähigkeit:** Nahkampf

**Orte**

- Dorf, außerhalb der Burg: Schmiede, Wirtshaus, Bauer mit Stall und Feld, Wassermühle
- Burg: Bühne, auf der der Dorfnarr auftritt; Hütte – dort ist der Dorfnarr, traurig, er sucht seine Mütze –; Wirtshaus – hier werden die Speisen für den König zubereitet, und hier muss sich der Spieler als Diener verkleiden, um dem König eine Speise zu bringen

**Besonderheit im Level:** Der Spieler kann bestimmte NPCs imitieren – ein Kind, um Fangen zu spielen, und einen Diener oder eine Wache, um an den Schlüssel des Königs zu kommen.

**Figuren**

- Babydrache, das Baby vom großen Drachen: bestiehlt den Spieler oder hindert ihn an seinen Quests – stiehlt zum Beispiel Münzen, wenn er welche gesammelt hat – und verrät ihn, wenn er sich versteckt. Szene in der Burg: Der Spieler versteckt sich etwa in einem Holzfass, der Babydrache setzt sich darauf, die Wachen werden aufmerksam und schauen hinein, es kommt zum Kampf in einem geschlossenen Raum
- Dorfmagd, außerhalb der Burg: aufgebracht, weil sie kein Geld hat
- Dorfnarr: in einer kleinen Hütte neben der Bühne, traurig, sucht seine Mütze
- Kind mit der Mütze des Dorfnarren: schnell, spielt mit anderen Kindern Fangen
- König: dick, hat Hunger

**Quests**

1. Dorfmagd finden: Fisch kaufen, Getreide beim Bauern ernten
2. Mit dem Dorfnarren neben der Bühne sprechen, seine Mütze finden
3. In die Schatzkammer des Königs einbrechen

**Ablauf außerhalb der Burg**

1. Der Spieler spricht mit der Dorfmagd und hilft ihr, Fisch auf dem Markt einzukaufen und Getreide beim Bauern zu ernten. Als Belohnung bekommt er: im PDF frei gelassen.
2. Die Dorfmagd erzählt, dass der Dorfnarr in der Burg eine Vorführung hat. Sie geht auch hin und fragt, ob der Spieler mitkommt; im Dialog gibt es nur „Ja“.
3. Der Spieler versteckt sich im Wagen der Dorfmagd, damit ihn die Wachen der Burg nicht hinauswerfen.

**Ablauf in der Burg**

1. Quest: mit dem Dorfnarren sprechen, im Haus neben der Bühne. Er sucht seine Mütze.
2. Der Spieler sieht die Mütze auf dem Kopf eines Kindes, das sehr schnell durch die Gegend rennt, und verfolgt es. Um sie zu bekommen, wird er selbst zum Kind, spielt Fangen mit und muss gewinnen. Er gibt die Mütze zurück.
3. Der Spieler muss den Schlüssel des Königs stehlen, dafür muss er einen Diener – der Satz bricht im PDF ab, gemeint ist wohl: imitieren. Er geht ins Wirtshaus in der Burg; der Koch braucht Hilfe bei einer Speise. Zwei Möglichkeiten: Er hat die Zutat schon von der Magd, etwa Fisch oder ein Gewürz, und kann das fertige Gericht bringen; oder der Koch sucht die Zutat, und der Spieler muss sie im Wirtshaus oder in der Küche finden. Der Babydrache will die Zutat stehlen.
4. Mit der Zutat wird der Spieler zum Diener, bringt dem König das Gericht und stiehlt den Schlüssel.
5. Einbruch in die Schatzkammer.

**Offen – vor dem Bau mit dem Nutzer zu klären**

- Nahkampf: Laut Freischaltplan vom 28.11.2026 bringt ihn die Antike, das Mittelalter dagegen Fernkampf und Schleichen. Das ist vor der Antike zu klären, weil sie davon abhängt. – Geklärt am 24.12.2026: getauscht.
- Belohnung der Dorfmagd. Idee von Claude: das Gewürz für den Koch. In die Burg kommt jeder über die Magd, also hätte jeder die Zutat, und die Suche in der Küche käme nie vor – außer der Babydrache stiehlt sie. So ergäben sich beide Wege von selbst.
- Was in der Schatzkammer liegt und wie das Level endet; ob der große Drache vorkommt. – Geklärt am 24.12.2026: die Mutter des Babydrachen in Ketten, man befreit sie.

**Was der Ablauf voraussetzt**

- Noch nicht da: Verkleiden – den Skin im Spiel wechseln kann `CharacterView.set_skin()` seit T2, aber Wachen und NPCs reagieren nicht darauf –; Verstecken in Fass und Wagen; Münzen und Kaufen; das Fangen-Spiel mit einem Kind, das davonläuft; ein Gegner, der stiehlt; ein Raum, der sich für einen Kampf schließt.
- Schon da: Gespräche mit bis zu drei Antworten, Missionen mit bis zu drei Zielen, Ernten mit E, Sehen, Suchen und Verfolgen der Gegner für die Wachen, Türen, die an einem Kanal hängen, der Goldschlüssel, Statisten, die gehen, und Durchgänge in Innenräume.
- Grafik im Paket, am 22.12.2026 an den Porträts angesehen: `Woman` – blond, verärgerter Blick – als Dorfmagd, `Knight` und `KnightGold` als Wachen, `Boy`, `Child`, `EggBoy` und `EggGirl` als Kinder, `Actor/Monster/Dragon` oder `DragonYellow` als Babydrache, `Actor/Boss/DragonGreen` oder `DragonBlue` als großer Drache, `Backgrounds/Animated/WaterMill` als Wassermühle. Ein König und ein Dorfnarr mit Mütze fehlen im Paket.

## A4b Teil 2 – Natur im Original (23.12.2026)

Gebaut am 23.12.2026, geliefert als `natur_im_spiel.zip`; fertig am 24.12.2026, Test bestanden („okay passt alles“).

**Entscheid vom 23.12.2026** – wörtlich: „DAs mit der Verkleinerung passt nicht ganz so, weil der Laubbaum "normal" und allgemein die Bäume viel zu kein aussehen.... ich würde eher sagen es wäre besser die Original Sachen zu lassen und dann nur den SPieler hochzuskalieren“

- Der Fehler im Vorschlag „feines Raster“: Er brachte jedes Bild auf sein eigenes Pixelraster. Damit ging das Verhältnis verloren, das die Dateien untereinander haben – der Laubbaum maß nur noch 40 × 43 Pixel der Welt, die Eiche musste verdoppelt werden, damit sie größer ist.
- Die Dateien haben schon das richtige Verhältnis: Eiche 1014 breit, Laubbaum 808, Busch 169, Pilze 56, Blume 20 Bildpunkte.

**Größe – ein Maßstab für alle:**

- 10 Bildpunkte der Datei sind 1 Pixel der Welt. Auf dem Bildschirm ist das genau das, was der Nutzer beschreibt: die Originale, wie sie sind, daneben die Spielfigur, zehnfach hochskaliert auf 160 Bildpunkte.
- Gerechnet wird trotzdem wie bisher in Pixeln der Welt, die Figur ist dort 16 hoch: Tempo, Körper, Trefferzonen, Reichweiten, Räume, Wegfindung und Zoom ändern sich nicht. Hätte Claude stattdessen die Figur selbst zehnmal so groß gemacht, hätte jede Zahl im Spiel mitwachsen müssen – mit demselben Bild am Ende.
- In der Welt messen die Bilder damit: Eiche 101 × 78, Laubbaum 81 × 88, schmaler Baum 29 × 68, krummer Baum 29 × 33, Büsche 17 × 16, 14 × 11 und 17 × 14, Beerenbusch 17 × 16, Farn 25 × 21, großer Stein 20 × 19, Stumpf 17 × 13, Stein 10 × 9, kleiner Busch 9 × 6, hohes Gras 11 × 11, Pilze 6 × 5, Fliegenpilze 7 × 6, Fliegenpilz 3 × 4, Gras 3 × 3, Blume 2 × 3, Kiesel etwa 6 × 4.
- Warum 160: In Godot verglichen mit 128 und 208. Bei 128 füllt ein Baum fast das ganze Bild, bei 208 wirken die Bäume wieder klein. Bei 160 ist zudem ein Pixel der Figur im Paket (10) fast so groß wie ein Pixel der Bäume (10,24).
- **Größe ändern:** Sollen die Bäume größer oder kleiner werden, gilt das für alle zusammen: `IMAGE_PIXELS` in `tools/make_nature_scenes.py` ändern – kleinere Zahl, größere Natur –, das Skript mit `--neu` aufrufen, dann `pixel_density` und `offset` in `data/skins/berry_bush.tres` und Bild, Fläche und `height` in `world/great_oak/great_oak.tscn` nachziehen.

**Volle Auflösung:**

- Die Bildfläche von 480 × 270 hat für die Originale zu wenig Punkte: Ein Busch bekäme dort 34 × 31. Deshalb zeichnen die Level jetzt gleich in der Größe des Fensters. Das macht der Knoten `SharpView` im LevelFrame und in der Testkammer; er stellt `Window.content_scale_mode` auf „canvas_items“ und beim Verlassen zurück. Menüs vor dem Spiel und Prolog bleiben, wie sie sind.
- Als Knoten statt als Projekteinstellung, weil `project.godot` im Repo alt ist und ein vergessener Klick alles grob aussehen ließe.
- Pixel-Snap ist im Level aus, die Kamera rundet auf die Bildpunkte des Bildschirms. Damit ist ein Zittern weg, das es schon vorher gab: Figur und Kamera rundeten verschieden, die Figur sprang beim Laufen um 3 Bildpunkte hin und her.
- Mit genau diesem Raster flimmern die Originale beim Laufen nicht, obwohl sie kleiner als ihre Datei gezeichnet werden: Kamera und Dinge liegen immer gleich zueinander.

**Gebaut:**

- 21 Szenen in `world/nature/`, je Bild eine: Bäume mit festem Stamm und durchsichtiger Krone, Büsche, Stumpf und große Steine fest am Fuß, Gras, Farn, Blume, Pilze, Kiesel und kleiner Busch ohne Kollision. Der Ort jeder Szene ist die Mitte ihres Fußes. Sie sehen im Editor aus wie im Spiel. Kein Skript, nur Bild und Formen; geschrieben von `tools/make_nature_scenes.py`, das jedes Bild vermisst.
- Baustein `SeeThrough` (`components/see_through/`): eine Fläche über der Krone; steht eine Spielfigur, ein Gegner oder ein Begleiter darin, wird der Baum in 0,2 s blass. Werte in `data/world/see_through.tres`.
- Figuren doppelt so fein: alle 15 Skins in `data/skins/`, die feinen Blätter in `assets/ninja_adventure_fine/` unter denselben Pfaden wie im Paket. `CharacterSkin` hat dafür `pixel_density` – Bildpunkte je Pixel der Welt, 1 wie bisher, 2 fein. Verfahren wie im Vorschlag, als `tools/refine_sprites.py`.
- Geschosse ebenso: Pfeil, Kunai, Shuriken, Dynamit, Stein, Frucht. Gedreht sahen ihre groben Pixel in voller Auflösung wie eine Perlenkette aus. `ProjectileSkin` hat `pixel_density`; das Symbol fürs Inventar bleibt.
- Die große Eiche des Rätsels zeigt `oak_big.png`. Beim Erwachen neigt sie sich um ihren Fuß, die Wurzeln bleiben stehen – vorher rutschte die Krone. Steht jemand hinter ihr, wird auch sie durchsichtig; der Bär erscheint wie bisher links neben dem Stamm und ist unter der Krone gleich zu sehen. `height` sagt, wie hoch sie ist.
- Der Beerenbusch zeigt `bush_berries_red.png`, abgeerntet `bush.png`. `PropSkin` kann dafür je Zustand eine eigene Datei nennen (`on_texture`) und hat `pixel_density`. Ort und Kollision sind geblieben.
- Naturecke in der Testkammer: `levels/test_chamber/nature_meadow.tscn`, 480 × 320 bei (256, 1536), mit allen Bildern, zwei Beerenbüschen, zwei Statisten zum Vergleich und einem Schild. Eingang `NatureEntrance` oben links in der Halle zwischen Baum und Busch, zurück über `NatureExit`.

**Beim Bau entschieden:**

- Szenen statt Kacheln, anders als am 10.12.2026 vorgeschlagen: Man setzt sie frei statt auf ein Raster, sieht sie im Editor richtig, und nur Szenen können durchsichtig werden.
- Der ganze Baum wird blass, nicht nur die Krone – Krone und Stamm sind ein Bild.
- Keine Szene für `bush_berries_red.png` als Deko: Wer einen Busch mit Beeren sieht, soll sie ernten können. Dafür gibt es `world/harvestable/berry_bush.tscn`.
- `stone_age.tscn` ist nicht geändert: Der Nutzer ordnet sie als Nächstes an. Eiche und Beerenbüsche zeigen dort schon die Originale; Affenbaum, Felsen und die Pilze unter der Eiche sind noch Platzhalter.
- Zeitkapsel, Lagerfeuer, Truhen, Blumen, Beute und Effekte bleiben vorerst grob. Sie kommen im nächsten Schritt.

**So kommt Natur ins Level** – für den Nutzer:

1. Level-Szene öffnen, etwa `levels/stone_age/stone_age.tscn`. Unter `Clearing` einmal einen `Node2D` namens `Nature` anlegen und im Inspektor unter „Ordering“ „Y Sort Enabled“ anhaken – sonst steht alles darin auf einmal vor oder hinter der Figur.
2. `Nature` im Szenenbaum anklicken. Im Dateisystem den Ordner `world/nature/` öffnen und eine Szene mit gedrückter Umschalttaste in die 2D-Ansicht ziehen: So landet sie unter `Nature`.
3. Mehr davon: anklicken, Strg+D, verschieben.
4. Beerenbüsche aus `world/harvestable/berry_bush.tscn` direkt unter `Clearing` legen, nicht unter `Nature` – und danach nicht mehr umhängen, sonst vergisst der Spielstand, was geerntet ist.
5. Nie die Bilder aus `assets/nature/` ins Level ziehen: Sie wären zehnmal zu groß.
6. Zwischen zwei Stämmen oder Steinen mindestens 16 Pixel Platz lassen, für den Bären 24 – sonst führt für Gegner und Begleiter kein Weg hindurch.

**Abschalten:** `SharpView` im LevelFrame löschen – alles wird grob, sonst läuft alles; `SeeThrough` an einem Baum löschen – er bleibt voll; feine Figuren: im Skin wieder das Blatt aus dem Paket wählen, `pixel_density` 1 und Bildgröße und Lagen halbieren; Naturecke: `NatureMeadow` und `NatureEntrance` löschen.

**Mehrspieler:** nur Bilder, nichts davon entscheidet etwas. `SeeThrough` fragt keinen bestimmten Spieler, sondern jeden Körper auf den Ebenen `player`, `enemy` und `companion`; auf jedem Bildschirm werden dieselben Bäume blass.

**Prüfliste A4b Teil 2** – geliefert als `natur_im_spiel.zip`

1. Godot schließen, `natur_im_spiel.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen. Godot öffnen und warten, bis es die neuen Bilder eingelesen hat – unten in „Ausgabe“ keine roten Fehler.
2. `levels/test_chamber/test_chamber.tscn` öffnen, F6. Nach links oben in die Ecke der Halle, zwischen Baum und Busch auf das dunkle Feld: Die Naturecke erscheint.
3. Größe: Passen Bäume, Büsche, Steine und Pilze neben der Figur? Das ist die wichtigste Frage.
4. Hinter einen Baum gehen: Er wird durchsichtig, danach wieder voll. Vor dem Stamm bleibt er voll.
5. Gegen Stamm, Busch, Stumpf und großen Stein laufen: Die Figur hält an. Durch Gras, Farn, Pilze und Blumen läuft sie hindurch.
6. Laufen in alle Richtungen: Die Figur steht ruhig in der Mitte, nichts flimmert.
7. E am Beerenbusch: Die Beeren verschwinden. N drücken: Es wird Abend und Nacht, auch die Bäume werden dunkel.
8. Zurück in die Halle: Hieb, Dash, Geschosse – vorher Pos1 –, Tab, M und Esc sehen aus wie gewohnt.
9. F5, Steinzeit: Eiche und Beerenbüsche sind die Originale. In die Höhle, zurück, E vor der Eiche: Sie schwankt, Blätter fallen, der Bär kommt.
10. Am schärfsten ist das Bild im eigenen Fenster oder im Vollbild; im eingebetteten Spielfenster ist es oft kleiner.

**Für später:** Zeitkapsel – das Original des Nutzers hat mehr Einzelheiten –, Lagerfeuer, Truhen, Blumen, Beute, Schwertstreich und Splitter nachziehen – erledigt mit A4c –; mehr Bilder, etwa ein zweiter Laubbaum, damit der Wald nicht aus lauter gleichen Bäumen besteht.

## A4c – Steinzeit eingerichtet (24.12.2026)

Gebaut am 24.12.2026, geliefert als `steinzeit_eingerichtet.zip`; im Test. Baut auf `natur_im_spiel.zip` auf.

**Auftrag** – wörtlich: „okay passt alles, mach bitte weiter (aktuell kann ich leider nicht das Level bauen… also falls du trotzdem ein paar Sachen schon einfügen möchtest dann kannst du das machen) Mach weiter im Plan“. Damit war A4b Teil 2 bestanden. Im Plan standen als Nächstes die Anordnung der Steinzeit, der Tausch der Platzhalter und danach Zeitkapsel, Lagerfeuer, Truhen und Effekte in fein – alles drei steckt in A4c.

**Die Steinzeit** – `levels/stone_age/stone_age.tscn`, Anordnung weiter nach der Skizze des Nutzers:

- Alles Neue liegt unter `Clearing/Nature`, nach Gegend in 17 Gruppen, die sich einzeln löschen oder verschieben lassen: der Waldrand `NorthEdge`, `WestEdge`, `SouthEdge`, `EastEdge`; `NorthWoods` zwischen Eiche und Fluss; `OakGrove`; `BoarMeadow`; `BerryWoods`; `CaveHill`; `CampSurroundings`; `MonkeyGrove`; `LakeWoods` zwischen Fluss und See; `WolfWoods` hinter dem Fluss; `RiverShore`, `LakeShore` mit Schilf und Kieseln; `HoneyMeadow`; `LandingSite`. Zusammen 170 feste Dinge – 101 Bäume, 44 Büsche, 15 große Steine, 10 Stümpfe – und 344 zum Durchlaufen.
- `Backdrop`: 97 Bäume außerhalb der Lichtung und dunkler Waldboden ringsum (`Walls/Forest`). Die Kamera folgt der Figur auch am Rand und zeigte dort bisher Schwarz.
- Getauschte Platzhalter: der Affenbaum, die vier Felsen von Wildschwein und Affe, die Pilze um die Eiche – acht rote im Bogen vor dem Stamm –, der Fels der Höhle, die Trittsteine der Furt und der rote Dornenstreifen. Orte und Namen der Knoten sind geblieben, die Felsen sind auf jeder Seite 1 Pixel kleiner als vorher.
- Höhle: Eingang `world/nature/cave_mouth.tscn` aus 20 großen Steinen mit einem dunklen Loch; innen 51 Felsen an den Wänden und als Pfeiler, Kiesel und Pilze unter `Cave/Rocks`, eine Felswand hinter den Zeichen und dunkler Fels ringsum.
- Wasser bleibt ein Platzhalter, hat aber einen erdigen Rand (`Water/Shore`) und tieferes Wasser in der Mitte (`Water/Deep`). Das Raster auf dem Boden ist in Lichtung und Höhle aus (`show_grid` am Raum).
- Regeln beim Setzen, mit einem Prüfskript durchgesetzt: Lücken zwischen festen Dingen sind zu oder mindestens 26 Pixel breit; nichts Festes auf den Wegen der Statisten, der Ameisen, zwischen Zeitkapsel, Eiche, Furt, See, Lager und Höhle und im Revier des Wildschweins; keine Baumkrone über Beeren, Ästen, Blumen, Stock, Schild, Lager, Höhle oder Tieren.

**Fein nachgezogen** – alles in der Welt hat jetzt doppelt so viele Bildpunkte:

- Zeitkapsel: das Original des Nutzers in voller Auflösung, 179 × 173 Pixel statt 66 × 64, so groß wie vorher. Kabel, Nieten, Lampen und Luke sind zu erkennen. Auf dem Startbildschirm bleibt die kleine Fassung, weil er in 480 × 270 zeichnet.
- `tools/refine_sprites.py` kann jetzt auch Dinge (`PropSkin`), Effekte (`EffectData`), Splitter (`DebrisData`), Gegenstände (`ItemData`) und einzelne Bilder aus der Tabelle `PICTURES`. Umgestellt sind 15 Dinge, 20 Effekte und Splitter, 18 Gegenstände, Lagerfeuer, Flammen, Blumen und die Schriftrolle.
- `EffectData`, `DebrisData` und `PropSkin` haben `pixel_density`. `ItemData` hat `world_image` und `world_pixel_density`: ein eigenes Bild für den Boden, ohne das Symbol im Inventar zu ändern. Beute und Schriftrolle wippen jetzt weich statt in ganzen Pixeln.
- Die Eiche lässt echte Blätter fallen statt grüner Quadrate.
- Oberfläche bleibt grob: Herzen, Tasten, Symbole, Emotes, Sprechblasen.

**Zwischenbilder**, bis der Nutzer eigene bringt:

- Bär: der aus dem Paket, braun umgefärbt, 21 Pixel groß – die Figur misst 16 –, mit Schatten und Porträt im Dialog. Skin `data/skins/bear.tres`, Kind `CharacterView` in `bear.tscn`.
- Höhlenzeichen: drei Malereien nach der Beschreibung des Nutzers – Eiche mit Pilzen, Mensch klopft an den Stamm, Mensch und Bär stehen sich gegenüber. `CaveSign` hat dafür `painting` und `painting_density`; E zeigt weiter den Text.
- Bienenstock: eine Kugel mit Wabenmuster aus dem Paket, zerstört dunkel getönt.
- Dornen: `world/thorns/thorns.tscn`, ein eigener Baustein mit denselben Werten wie der rote Streifen – zu Fuß ein halbes Herz alle 0,6 s, mit dem Dash nichts.
- Flecken in `world/nature/`: `gras_patch`, `gras_patch_2`, `flower_patch`, `reed_patch` – mehrere kleine Bilder in einer Szene, damit eine Wiese mit wenigen Knoten auskommt.

**Wegfindung angepasst** – der Wald brachte zwei Dinge ans Licht:

- Mit 170 Hindernissen dauert das Rechnen der Wegfläche auf Claudes Rechner 130 statt 4 Millisekunden. Beim Start des Levels fällt das nicht auf, beim Ernten eines Buschs hätte es geruckelt. `LevelNavigation` rechnet deshalb im laufenden Spiel in einem Hintergrund-Faden, eine Größenklasse nach der anderen, und gar nicht, wenn sich an den festen Dingen nichts geändert hat.
- Godot meldete manchmal gelb „Navigation region synchronization had 1 edge error(s)“. Ursache: Stehen Hindernisse schräg zueinander, bleibt beim Rechnen ein Dreieck ohne Breite übrig. `LevelNavigation` räumt solche Splitter und doppelte Teilflächen weg. Bei 3.000 Flächen aus zufälligen, sehr engen Anordnungen blieb danach in 8 etwas übrig, vorher in 12; die Meldung schadet nichts, Abhilfe ist, einen Baum ein paar Pixel zu verschieben.

**Beim Bau entschieden:**

- Einzelne Szenen im Level statt eines Kachel-Teppichs oder einer eigenen Natur-Szene: So kann der Nutzer jeden Baum direkt im Level anklicken und verschieben und sieht dabei Fluss, Lager und Wege.
- Die Landschaft lenkt: Zwischen den Baumgruppen bleiben breite Schneisen von der Zeitkapsel zur Eiche, zur Furt, zum See, zum Lager und zur Höhle. Die Äste liegen in Lücken im Wald, zu sehen, aber nicht vom Landeplatz aus.
- Rote Pilze stehen nur um die Eiche; überall sonst sind sie braun. Das erste Zeichen meint so eindeutig diesen Baum.
- Boden und Wasser hat Claude nicht gemalt: Dafür fehlen Bilder, und die Kachel-Ebenen gehören dem Nutzer.
- Der Bär ist größer als die Figur und so breit wie sein Körper; an Wegen und Durchgängen ändert sich nichts.

**So stellt der Nutzer etwas um:**

1. `levels/stone_age/stone_age.tscn` öffnen. In der 2D-Ansicht einen Baum anklicken – der Szenenbaum springt zu ihm – und verschieben.
2. Entf löscht, Strg+D verdoppelt. Neue Dinge aus `world/nature/` in die passende Gruppe unter `Clearing/Nature` ziehen.
3. Zwischen festen Dingen gar keine oder mindestens 26 Pixel Lücke lassen.
4. Eigene Bilder: Bär im Skin `data/skins/bear.tres`; Zeichen anklicken und im Inspektor `painting` wählen, `painting_density` 10 bei Bildern im Maßstab der Natur; Bienenstock am Knoten `Image`, der Höhleneingang als eigene Szene statt `CaveRock`.
5. Nicht umbenennen oder umhängen: Beerenbüsche, Bienenstock, Eiche, Äste, Schriftrolle und Zeichen – der Spielstand kennt sie am Pfad.

**Abschalten:** jede Gruppe unter `Nature` löschen, auch `Nature` ganz; `Walls/Forest`, `Water/Shore`, `Water/Deep`, `Cave/Rocks`, `Cave/Walls/Rock` und `RockFace` sind nur fürs Auge; `CaveRock` löschen – der Durchgang bleibt; `Painting` an einem Zeichen, `Image` am Bienenstock oder `CharacterView` am Bären löschen – der Platzhalter kommt zurück. Feine Dinge: im Skin wieder das Blatt aus dem Paket wählen, `pixel_density` 1, Maße halbieren.

**Mehrspieler:** nichts Neues, das entscheidet. Die Wegfläche rechnet jeder Rechner selbst wie bisher; Dornen sind eine Trefferzone für jede Spielfigur.

**Prüfliste A4c** – geliefert als `steinzeit_eingerichtet.zip`, zusammen mit `natur_im_spiel.zip`

1. Godot schließen, `steinzeit_eingerichtet.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen – es ersetzt auch `stone_age.tscn`. Godot öffnen und warten, bis die neuen Bilder eingelesen sind; unten in „Ausgabe“ keine roten Fehler.
2. F5, „Start“, ein leerer Platz, Esc überspringt den Prolog; das Level beginnt am Morgen. Die Zeitkapsel zeigt alle Einzelheiten deines Originals.
3. Einmal rundherum: Eiche, Fluss und Furt, See, Lager, Höhle, Waldrand. Bleibst du irgendwo hängen, wo eine Lücke ist? Steht etwas, wo es stört?
4. Läuft es flüssig? F1 zeigt die Bilder je Sekunde.
5. Schriftrolle aufnehmen, dann die Dornen darunter: zu Fuß ein halbes Herz, mit dem Dash keins.
6. Beeren, Honig, Wasser und Kühlsystem wie bisher.
7. Höhle: Der Eingang ist jetzt ein Felsentor. Innen drei Malereien an der Wand oben, E zeigt dazu den Text.
8. Eiche, von vorn E: Blätter fallen, der Bär kommt – jetzt mit Bild. Er folgt durch den Wald bis zur Zeitkapsel; einsteigen.
9. Wildschwein, Affe, Wolf und Statisten verhalten sich wie vorher. N bis zur Nacht: Feuer, Bullauge, Werwolf.
10. Testkammer mit F6, Pos1: Truhen, Töpfe, Kisten, Hieb, Dynamit und Beute sind feiner, aber gleich groß und am selben Platz.

**Für später:** Boden und Wasser als Kacheln, wenn der Nutzer Bilder dafür hat; ein zweiter Laubbaum; Knochen, Fell und Spuren aus seinem Level-Plan.

## L1d – Tipps des Bären (24.12.2026)

**Auftrag:** „Ich kann das ganze gerade nicht prüfen aber ich mache es später… ich stimme dem Vorschlag zur Stand-Datei zu und du kannst es machen / Fahre dann anschließend fort“. Zuerst wurde die Stand-Datei geteilt, dann ging es weiter. Gewählt hat Claude die Tipps des Bären: Sie stehen im Level-Plan des Nutzers – der Bär „begleitet den Spieler durch die Zeit, gibt Tipps und Hinweise“ – und waren das Letzte, was in Level 1 fehlte. So reicht für A4c, L1d und Gate G3 ein einziger Durchgang.

**Was man sieht**

- Kommt die Figur 12 Sekunden nicht voran, erscheint über dem Bären eine Sprechblase. E neben ihm: Er schnuppert in die Richtung des Ziels, blickt dorthin, und das Dialogfenster sagt, was dort ist – „Der Bär schnuppert nach links. Dort hängen noch Beeren an einem Busch.“
- Ohne Sprechblase geht E auch, wenn die Figur ihn ansieht, höchstens 30 Pixel weit. Wer noch einmal fragt, bekommt den nächsten Tipp, nach dem letzten wieder den ersten.
- Alles andere mit E geht vor: Steht der Bär neben einem Busch, gilt E dem Busch.
- Nachts knurrt er in Richtung des Werwolfs. In der Höhle sagt er, wo es hinausgeht. In der Zeitkapsel zeigt er zum Kristall.
- Seine Begrüßung hat eine zweite Zeile: „Er hat eine feine Nase: Weisst du nicht weiter, sieh ihn an und drück E.“

**Gebaut**

- `hints/` – `HintGuide` im LevelFrame und in der Testkammer weiß, welcher Tipp gerade gilt; Baupläne `HintData`, `HintList`, `HintSettings`.
- `components/hint_giver/` – Baustein `HintGiver` am Bären: Taste E, Gespräch, Sprechblase, Blick. Ein zweiter Begleiter bekommt ihn genauso.
- `data/hints/hints.tres` – Zeiten und Namen der Richtungen; `data/hints/levels/` – je Level eine Liste: `stone_age` 16 Tipps, `test_chamber` 10, `time_capsule` 1, `default` 2 für Level ohne eigene. `data/companions/bear_hints.tres` – Abstand und Blick.
- Vier Meldungen im `EventBus`: `hint_requested`, `hint_given`, `hint_state_changed`, `hint_state_requested`.
- Kleine Erweiterungen: `Interactable.focus_priority` (höher geht vor, sonst wie bisher das nächste Ding), `Companion.look_direction`, `WaterShore.closest_point()`.
- Texte: Begrüßung des Bären, das Schild am Landeplatz („Notlandung in der Steinzeit!“ statt „Hier entsteht die Steinzeit.“).
- `docs/pruefung/` – Claudes Prüfskripte, damit ein neuer Chat sie nicht neu schreiben muss. Godot lädt sie nicht mit, das Spiel braucht sie nicht.

**So ändert man einen Tipp**

1. `data/hints/levels/stone_age.tres` im Dateisystem von Godot doppelt anklicken, im Inspektor `Hints` aufklappen. Die Reihenfolge ist die Wichtigkeit.
2. `Text`: höchstens drei Zeilen, `{richtung}` wird ersetzt. Ohne ß.
3. `Target Scene`: die Szene des Ziels, etwa `berry_bush.tscn` – der Tipp zeigt zum nächsten Ding dieser Szene. Verschieben im Level ändert ihn von selbst.
4. Unter „Wann“: Mission, Ziel, Gegenstand, Tageszeit oder Merker. `Announce` aus: nur auf Nachfrage.

**Beim Bau entschieden:**

- Die Richtung steht nie fest im Text, sie wird beim Fragen ausgerechnet. So stimmt jeder Tipp auch, wenn der Nutzer die Karte umstellt.
- Der Bär drängt sich nicht auf: kein Fenster von allein, nur eine Sprechblase; erinnert wird frühestens nach 150 Sekunden ohne Fortschritt.
- „Nach links oben“ statt „nach Nordwesten“ – es gibt keine Karte.
- „Der Fluch des Wolfes“ bleibt geheim: Der Bär warnt vor dem Werwolf, verrät die Mission aber nicht.
- Im ersten Durchgang kommt der Bär erst an der Eiche. Seine Tipps zu Höhle und Eiche hört man deshalb erst bei einer späteren Reise.
- Die Texte sind ein Vorschlag von Claude.

**Prüfungen** mit Godot für Linux, nicht beim Nutzer:

- 648 Dateien laden mit Warnungen als Fehler, 0 Fehler; alle elf Level-Szenen laufen.
- Steinzeit in jedem Stand der Missionen: Der wichtigste Tipp stimmt, seine Richtung zeigt zum Ding, das dort steht, auch wenn der nächste Busch leer ist. Das Ufer wurde mit Strahlen gegengeprüft.
- Alle 30 Texte passen auch mit der längsten Richtung in drei Zeilen.
- Einzeln entfernt: `HintGuide`, `HintGiver` und jedes seiner Kinder, die Liste des Levels – keine Meldung, kein Absturz.
- Level 1 mit echten Tasten durchgespielt, acht von acht Läufen mit einem Bogen um das Wildschwein: eingestiegen, der Bär kam jedes Mal zu Fuß mit. Tipps gehen auch nach Tod, Neuladen und in der Zeitkapsel. Läuft die Figur stur gegen das Wildschwein, stirbt sie nach fünf Stößen in acht Sekunden.
- Gemessen für G3: Wildschwein aus 2,5 Kacheln trifft nach 0,7 s mit 20; Affe trifft in 6 s dreimal mit 5; Werwolf aus 4 Kacheln beißt nach 1,1 s mit 20; Dornen kosten zu Fuß 10 alle 0,6 s.

**Abschalten:** `HintGuide` im LevelFrame oder `HintGiver` in `bear.tscn` löschen – der Bär folgt wie bisher und hat kein E.

**Mehrspieler:** Tipps entscheiden nichts. Jeder Rechner rechnet sie für seine Figur; was gehört wurde, merkt sich der `HintGuide` je Figur bis zum nächsten Laden.

**Prüfliste – Level 1 am Stück (A4c, L1d und Gate G3)**, geliefert als `steinzeit_komplett.zip`

1. Godot schließen, `steinzeit_komplett.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen. Es enthält auch die beiden Lieferungen davor und ersetzt `stone_age.tscn` – eigene Änderungen daran vorher sichern. Godot öffnen, warten, bis die Bilder eingelesen sind; in „Ausgabe“ nichts Rotes.
2. F5, „Start“, ein leerer Platz. Vom Prolog bis zum Einsteigen durchspielen, ohne Test-Tasten.
3. Unterwegs: Bleibst du irgendwo hängen? Läuft es flüssig (F1 zeigt die Bilder je Sekunde)? Fehlt oder stört etwas?
4. Tiere: Sind Wildschwein, Affe und Dornen zu stark, zu schwach, zu schnell? Eine Richtung genügt, etwa „Wildschwein langsamer“.
5. Eiche, der Bär kommt und sagt zwei Sätze. Ansehen und E: Stimmt die Richtung? Zwölf Sekunden warten: Sprechblase.
6. Neben einem vollen Busch gilt E dem Busch.
7. N drücken, bis es Nacht ist: Der Bär warnt vor dem Werwolf.
8. Tod: Lass dich einmal besiegen – du erwachst an der Kapsel, der Bär ist wieder da.
9. Wenn alles passt: alles hochladen, auch die `.uid`- und `.import`-Dateien und `project.godot`.

## L3a – Mittelalter, Teil 1: Das Dorf (24.12.2026)

**Auftrag:** „Okay lass uns den Fähigkeiten baum erstmal bei dem Bonus hinmachen… woran Du arbeiten könntest wäre das Level mit dem Mittelalter (es sei denn es gibt noch was anderes wichtiges was du vorschlägst)“. Der Fähigkeitsbaum steht damit in der Bonus-Liste des Plans. Etwas Wichtigeres gab es von Claudes Seite nicht: Level 1 wartet auf den Test des Nutzers, für Level 2 – Antike – fehlt noch ein Ablauf. Vorlage ist sein Ablauf vom 22.12.2026, siehe „Level 3 – Mittelalter: Ablauf des Nutzers“. Gebaut ist der Teil „außerhalb der Burg“, vom Landen bis in den Burghof; der Burghof selbst ist Platzhalter.

**So läuft es**

1. Landung links im Dorf. Die erste Pflichtmission läuft gleich, „Finde die Dorfmagd“ – im Ablauf „Dorfmagd finden“. Sie schimpft am Brunnen: Geldbeutel leer, der Koch der Burg wartet auf Fisch und Getreide.
2. „Hilf der Dorfmagd“, Pflicht: ein Fisch vom Markt, acht Bündel Getreide. Der Fisch kostet fünf Münzen.
3. Der Schmied schenkt ein Schwert und damit den **Nahkampf**; angelegt wird es wie immer mit Tab. Hinter seinem Haus stehen fünf Fässer mit je drei Münzen.
4. Der **Babydrache** riecht Münzen: Er zögert mit „!“, fliegt an, nimmt zwei und trägt sie in sein Nest hinter dem Bach. Ein Hieb, und er lässt alles fallen und schmollt. Im Nest kann man sich alles wieder holen.
5. Getreide schneidet man mit dem Schwert auf dem Acker des Bauern. Nebenmission „Die Sense des Bauern“: Sie liegt im Drachennest, dafür gibt es vier Münzen.
6. Die Magd bekommt alles und gibt das **Gewürz** für den Koch. Sie erzählt vom Dorfnarren, die Antwort ist nur „Ja“, dann geht sie zu ihrem Wagen vor der Burg.
7. „In die Burg“, Pflicht: mit E unter die Säcke. Der Wagen fährt los, am Tor fragt die Wache, das Tor geht auf, und die Figur steht im Burghof.
8. Im Burghof: die Schriftrolle fürs **Schleichen**, ein Fass zum Verstecken, die Magd erklärt die Baustelle. Durch das Tor geht es zurück, die Zeitkapsel ist bereit.

**Gebaut**

- **Level** `levels/middle_ages/middle_ages.tscn`: Raum „Dorf“, 1120 × 864, und „Burghof“, 480 × 288, weit rechts daneben. Im Dorf Markt mit Brunnen, Schmiede, Wirtshaus, Bauernhof mit Weide, Acker und Stall, Wassermühle am Bach, Steg, Drachenwald, Burgmauer mit Tor. Neun Leute zum Ansprechen, zwei Dorfbewohner und drei Kinder, die umherlaufen, dazu Hühner, Schwein, Kuh, Esel und Katze. Boden aus echten Kacheln.
- **Münzen und Handel:** `trades/`, `data/trades/fish.tres`, `entities/npcs/trader.gd`; Münzanzeige neben der Ausdauer, `ui/hud/coin_counter.tscn`, unsichtbar ohne Münzen.
- **Verstecken:** `components/hideable/` an der Figur, `world/hide_spot/` am Ding. Heraus mit E, Dash oder beim Loslaufen. Gegner, Wolf, Bienen und Drache bemerken Versteckte nicht.
- **Wagen:** `world/wagon/`. **Babydrache:** `entities/creatures/`, ein Dieb für jede Beute. **Nest:** `world/hoard/`, merkt sich seinen Inhalt.
- **SpotMover:** ein NPC geht nach einer Mission an einen anderen Platz.
- **Dinge fürs Dorf:** `world/village/`, 40 Szenen, 36 davon aus `tools/make_village.py`; `world/castle/` Mauer, Turm, Tor, Banner; `barrel.tscn` und `wheat.tscn` unter `world/destructible/`.
- **Tipps des Bären** fürs Dorf: 12 in `data/hints/levels/middle_ages.tres`.
- **Testkammer:** „Dorfhof“, `village_yard.tscn`, Eingang oben in der Halle: Fässer, Händler, Getreide, Versteck, Drache mit Nest, Wagen mit Tor.

**Beim Bau entschieden**

- **Nahkampf und Fernkampf getauscht.** Im Ablauf steht „Fähigkeit: Nahkampf“, im Freischaltplan vom 28.11.2026 stand er bei der Antike. Es gilt das neuere Wort: Antike bringt den Fernkampf, Mittelalter Nahkampf und Schleichen. Zurück ginge es mit je einer Zeile in `data/world/epochs.tres` und den Schriftrollen der Level.
- **Belohnung der Magd: das Gewürz.** Im PDF stand dort nichts; der Koch in der Burg braucht es später.
- Das Schwert kommt vom Schmied, weil es im Dorf sonst keine Waffe gäbe. Die Münzen liegen in Fässern, weil Zerstören schon da ist.
- Der Drache tut nicht weh und stiehlt höchstens zwei Münzen auf einmal. Was er nimmt, geht nie verloren.
- Königliches gibt es im Paket nicht: Mauer, Türme, Tor, Banner, Brunnen, Steg, Getreide und die Flügel des Drachen hat Claude gezeichnet. Zwischenbilder.
- **Fund nebenbei:** Der Editor verwirft beim Speichern still jede Änderung an einem inneren Teil einer eingesetzten Szene, wenn `[editable path=…]` fehlt. In der Testkammer wären so elf Werte verloren gegangen. Behoben; `pruefen.sh speichern` prüft es seitdem für jede Szene.

**So ändert man etwas**

- Boden: Ebene `Ground` wählen, unten Reiter „TileMap“, „Terrains“, „Weg“ oder „Pflaster“ und malen; die Ränder setzt Godot.
- Häuser, Zäune, Leute, Bäume: einzeln verschieben oder löschen, neue aus `world/village/` hineinziehen. Fahrweg des Wagens: die Marker unter `Village/WagonRoute`.
- Drache: `data/creatures/baby_dragon.tres`. Preis: `data/trades/fish.tres` und die Zahl im Gespräch `fish_offer.tres`. Texte: `data/dialogs/`.

**Prüfungen** mit Godot für Linux, nicht beim Nutzer

- 805 Dateien laden mit Warnungen als Fehler, 0 Fehler; alle zwölf Szenen starten; 247 Szenen verlieren beim Speichern nichts. Alles auch auf einer frischen Kopie des Repos mit dem ZIP, dazu ein zweites Mal mit dem Zwischenspeicher, den Godot vom alten Stand noch hat.
- Das Dorf mit echten Tasten durchgespielt, in rund zwei Minuten ohne Hängenbleiben: `play_village.gd`. Einzeln geprüft in `village.gd`: 136 Gesprächszeilen in höchstens drei Zeilen, alle Tipps in ihrer Reihenfolge, Handel, Diebstahl und Rückgabe, Nest, Versteck, Nacht, Neuladen.
- Einzeln entfernt, 43 Teile: kein Absturz. Der Bär fährt mit und kommt überall durch.
- Steinzeit, Tipps, Tiere und Reisen laufen wie vorher.

**Mehrspieler:** Verstecke haben Plätze, der Wagen fährt mit allen, die drin sitzen, Handel und Diebstahl entscheidet je eine Stelle. Kein Teil geht von genau einer Figur aus.

**Prüfliste – Das Dorf**, geliefert als `mittelalter_dorf.zip`

1. Godot schließen, `mittelalter_dorf.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen. Es enthält auch `steinzeit_komplett.zip` – ein ZIP genügt für beide Tests. Godot öffnen, warten, bis die Bilder eingelesen sind; in „Ausgabe“ nichts Rotes.
2. Testkammer, F6: oben in der Halle ist der Eingang zum Dorfhof. Die Schriftrolle dort gibt den Nahkampf; dann Fässer, Händler, Versteck, Drache, Wagen.
3. `levels/middle_ages/middle_ages.tscn` öffnen, F6. Einmal durchspielen, ohne Test-Tasten: Magd, Schmied, Fässer, Fisch, Getreide, zurück zur Magd, Wagen, Burghof.
4. Drache: Nervt er zu oft oder zu selten? Holst du ihn ein? Kommen die Münzen zurück?
5. Bleibst du irgendwo hängen, auch hinter Häusern? Läuft es flüssig, F1 zeigt die Bilder je Sekunde?
6. Mit N in die Nacht: Die Laternen leuchten, der Drache schläft im Nest.
7. Wirken Häuser, Wege und Burg richtig groß neben der Figur?
8. Antike kurz, F6: Dort liegt jetzt die Rolle für den Fernkampf.

## L3b – Mittelalter, Teil 2: Die Burg (24.12.2026)

**Auftrag:** Claude hatte zwei Dinge vorgeschlagen: den Tausch der Fähigkeiten – Antike Fernkampf, Mittelalter Nahkampf und Schleichen – und ein Ende für das Level: „In der Schatzkammer liegt die Mutter des Babydrachen in Ketten, und du befreist sie.“ Antwort des Nutzers: „Ja das ist eine gute Idee“. Beides gilt damit als entschieden, und Claude baut L3b wie angekündigt: „Dorfnarr, Verkleiden, Fangen, Wachen und die Fass-Szene“. Vorlage ist der Ablauf vom 22.12.2026, siehe „Level 3 – Mittelalter: Ablauf des Nutzers“, dort „Ablauf in der Burg“, Schritt 1 und 2.

**So läuft es**

1. Der Wagen hält im Burghof. Die Magd wundert sich, wie still es ist: Der Narr müsste längst auf der Bühne stehen. „In die Burg“ hat ein zweites Ziel, „Dorfnarr neben der Bühne“ – so ist die Liste nie leer. Ab hier ist der Zeitanker am Tor der Rückkehrpunkt.
2. Drei **Wachen** gehen ihre Runden. Wen sie sehen, den packen sie und setzen ihn unten am Tor ab, ohne Schaden. Schleichen, Fässer und der Weg an der Mauer helfen. Unten am Tor ist man sicher.
3. Der **Dorfnarr** sitzt traurig in seiner Hütte neben der Bühne: Ein Kind hat ihm die Mütze stibitzt. „Die Mütze des Narren“, Pflicht. Der Bär passt nicht hinein und wartet draußen.
4. Das **Kind mit der Mütze** spielt am Brunnen und neckt: „Mit Grossen spielen wir nicht. Nur Kinder dürfen Fangen spielen!“ Dann rennt es davon.
5. An der Leine neben dem Haus der Dienstleute hängen **Kinderkleider**. Mit E nehmen, mit **V** anziehen. Als Kind lassen einen auch die Wachen in Ruhe.
6. **Fangen:** dreimal berühren in 45 Sekunden. Das Kind ist schneller, als die Figur läuft, und langsamer, als sie sprintet; nach gut drei Sekunden ist es kurz außer Puste. Verloren: gleich noch einmal. Gewonnen: die Mütze.
7. Der Narr bekommt die Mütze zurück, gibt fünf Münzen und ein Geheimnis: Nachts weint etwas tief unten in der Schatzkammer. Den Weg dorthin zeigt der Burgplan in der Wachstube. Dann tritt er auf, und **alle Wachen schauen zu** – auch die vor der Wachstube.
8. „Der Plan der Burg“, Pflicht. In der **Wachstube** liest man den Plan, da kommen Schritte. Sieben Sekunden, um ins leere Fass zu kommen. Zwei Wachen schauen sich um, wollen wieder gehen – da setzt sich der **Babydrache** auf das Fass und kichert. Das Fass zerbricht, und es kommt zum Kampf gegen zwei Wachen bei geschlossener Tür. Wer sich nicht versteckt, kämpft gleich.
9. Danach gehört der Burgplan der Figur, die Tür ist offen, und die Zeitkapsel ist bereit. Weiter geht es mit L3c.

**Gebaut**

- **Räume, jeder eine eigene Szene** unter `levels/middle_ages/`: `castle_yard.tscn` „Burghof“ 832 × 608, `jester_hut.tscn` „Hütte des Narren“ 256 × 160, `guardroom.tscn` „Wachstube“ 288 × 176. Im Level selbst stehen nur die Durchgänge dazwischen.
- **Verkleiden:** `items/costume_data.gd`, `components/disguise/` an der Figur, `data/costumes/`, Taste V. Hieb, Geschoss, Fähigkeit oder ein Treffer lassen es auffliegen; im Versteck zieht sich niemand um.
- **Wachen:** `entities/enemies/watch_guard/` auf Wegpunkten, `components/catcher/` packt und bringt weg, `castle_guard/` kämpft. Wer auf welche Verkleidung hereinfällt, steht am `Perception` unter `fooled_by`.
- **Fangen:** `entities/npcs/tag_kid/`, dazu die Anzeige `ui/hud/challenge_panel.tscn` oben rechts und die Meldung `challenge_changed`.
- **Hinterhalt:** `world/ambush/`, mit Figuren zum Dirigieren, `entities/npcs/extras/puppet/`.
- **MissionGate:** Dinge und Leute sind nur da, wenn eine Mission so weit ist – der Narr auf der Bühne, die Wachen davor.
- **Innenräume:** TileSet `data/tiles/interior.tres` mit sechs Böden und vier Wänden, 17 Möbel unter `world/interior/` aus `tools/make_interior.py`.
- **Burghof:** Bühne mit Vorhang, Wachhaus, Hütte des Narren, Springbrunnen, Mauern von oben, Leine, alles unter `world/castle/`.
- **Tipps des Bären:** fünf neue – Narr, Mütze zurück, Kinderkleider, Fangen, Wachstube.
- **Testkammer:** „Übungshof“, `castle_practice.tscn`, Eingang rechts unten im Dorfhof: Leine, Kind, eine Wache, Fässer, und rechts die Wachstube.

**Beim Bau entschieden**

- **Der Burgplan und die Wachstube** stehen nicht im Ablauf. Die Fass-Szene brauchte einen Grund und einen geschlossenen Raum; der Plan führt zugleich zur Schatzkammer in L3c.
- **Der Auftritt des Narren lenkt die Wachen ab.** So hat die Bühne eine Aufgabe, und der Hof ist nach der Mission frei.
- Die Wachen im Hof tun nicht weh und lassen sich nicht besiegen. Kämpfen muss man nur in der Wachstube.
- Küche und Thronsaal sind noch zu, davor stehen ein Schild und zwei Wachen.
- Bühne, Wachhaus, Brunnen, Mauern von oben, Narrenmütze, Kinderkleider auf der Leine und Burgplan hat Claude gezeichnet. Zwischenbilder. Der Narr ist `FighterRed`, das Kind `Boy`, die Verkleidung `Child` aus dem Paket.
- **Funde nebenbei:** Die Prüfskripte zielten seit L3a in Wahrheit immer nach oben links, weil Godot ohne Bildschirm den Ort der Maus woanders liest; behoben in `check_base.gd`. Der Prüf-Spieler im Dorf lief nur bis zum Fass und verfehlte manchmal die Münzen, die zur Seite springen; er geht jetzt mit `gather()` hin. Verließ man ein Level, während die Wegfläche rechnete, meldete Godot „Parameter map is null“; behoben in `level_navigation.gd`.

**So ändert man etwas**

- Runden der Wachen: im Burghof die Marker unter `Watch/RoutePlaza`, `RouteStage`, `RouteGuardhouse` verschieben; wo sie aufpassen, sagt `Watch/Beat`. Sicht und Tempo: `data/enemies/watch_guard*.tres`.
- Fangen: `data/npcs/tag_kid.tres` – Zeit, wie oft, Tempo, Puste. Spielfeld: `Kids/Playground`.
- Hinterhalt: Zeiten in `data/world/guard_ambush.tres`, Plätze in der Wachstube unter `Ambush/Spots`. Stärke der Wachen: `data/enemies/castle_guard*.tres`.
- Räume: Boden und Wände mit dem TileSet `interior.tres` malen; was fest ist, steht im Knoten `Walls`. Möbel aus `world/interior/` hineinziehen.
- Eine neue Verkleidung: Datei in `data/costumes/` mit Skin, Symbol und `costume_id`.

**Prüfungen** mit Godot für Linux, nicht beim Nutzer

- 923 Dateien laden mit Warnungen als Fehler, 0 Fehler; alle 16 Szenen unter `levels/` starten; 291 Szenen verlieren beim Speichern nichts.
- Die Burg mit echten Tasten durchgespielt, einmal mit Fass und einmal ohne, je gut zwei Minuten: `play_castle.gd`. Im Einzelnen geprüft in `castle.gd`: Verkleiden mit jedem Auffliegen, Wachen, alle Ausgänge beim Fangen, wartender Bär, Tipps, Tod im Kampf, Neuladen. 188 Gesprächszeilen passen in drei Zeilen.
- Fangen mit drei Spielweisen: gewonnen nach 12 bis 23 Sekunden. Kampf gegen beide Wachen: gewonnen mit 70 von 100 Leben, wenn man jeden Hieb trifft.
- Einzeln entfernt, 41 Teile: kein Absturz, und der Hinterhalt geht immer zu Ende.
- Alle Wachen gehen ihre Runden drei Minuten lang ohne Hängenbleiben; Figur und Bär kommen überall hin.
- Dorf, Steinzeit, Tipps, Tiere, Reisen und die Testkammer laufen wie vorher. Die Wegfläche rechnet beim Start gut doppelt so lange wie im Dorf allein, hier rund eine halbe Sekunde.

**Mehrspieler:** Fangen spielt das Kind mit genau der Figur, die es angesprochen hat; der Stand geht mit deren Nummer ans HUD. Wer gepackt wird, wer gewinnt und wie der Hinterhalt ausgeht, entscheidet je eine Stelle.

**Prüfliste – Die Burg**, geliefert als `mittelalter_burg.zip`

1. Godot schließen, `mittelalter_burg.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen. Es enthält alles bisher Gelieferte – ein ZIP genügt für alle Tests. Godot öffnen, warten, bis die Bilder eingelesen sind; in „Ausgabe“ nichts Rotes.
2. Testkammer, F6: oben in der Halle in den Dorfhof, dort rechts unten in den Übungshof. Kleider von der Leine, V, Fangen, dann der Wache in den Weg laufen – mit und ohne Kleider. Rechts die Wachstube.
3. `levels/middle_ages/middle_ages.tscn` öffnen, F6. Dorf spielen, im Wagen in die Burg, dann Narr, Kleider, Fangen, Bühne, Wachstube.
4. Wachen: Ist klar, wann sie dich sehen? Zu streng, zu leicht?
5. Fangen: Macht es Spaß? Reichen 45 Sekunden?
6. Fass-Szene: Kommt der Witz mit dem Drachen an? Ist der Kampf zu schwer oder zu leicht?
7. Einmal nicht verstecken, einmal im Kampf sterben: Danach stehst du am Tor der Burg und kannst es noch einmal versuchen.
8. Bleibst du irgendwo hängen? Wartet der Bär vor Hütte und Wachstube und ist danach wieder da?
9. Mit N in die Nacht: Fackeln am Wachhaus, Laternen, Licht in den Räumen.

## L3c – Mittelalter, Teil 3: Küche, König und Schatzkammer (24.12.2026)

**Auftrag:** „weiter (ich prüfe später)“. Der nächste Schritt laut Plan war L3c, der letzte Teil des Mittelalters. Vorlage ist der Ablauf vom 22.12.2026, siehe „Level 3 – Mittelalter: Ablauf des Nutzers“, dort „Ablauf in der Burg“, Schritt 3 bis 5, und das bestätigte Ende: „In der Schatzkammer liegt die Mutter des Babydrachen in Ketten, und du befreist sie.“ – „Ja das ist eine gute Idee“.

**So läuft es**

1. Ist der Burgplan gefunden, beginnt von selbst „Ein Gericht für den König“, Pflicht. Vor der Küche steht bis dahin ein Diener, danach schaut auch er dem Narren zu – darum hat der **Koch** keine Hilfe.
2. In der **Küche** sitzt der Babydrache am Fenster und will das Gewürz. Beide Wege aus dem Ablauf gehen: Wer das Gewürz der Magd noch hat und schnell ist, gibt es gleich ab. Wer trödelt, dem stibitzt es der Drache; ein Hieb, und er lässt es fallen. Entwischt er, schickt der Koch einen suchen: Regal, Schrank, Kessel, Fischfass – im Mehl steckt noch etwas, und zwar immer wieder, solange man keins hat. Es gibt keine Sackgasse.
3. Dafür gibt es die **Königssuppe** und den **Dienerfrack**. V zieht die Verkleidungen der Reihe nach an.
4. „Der Schlüssel des Königs“, Pflicht. Die linke Wache am Tor lässt nur einen Diener mit der Suppe hinein. Der **dicke König** isst, wird satt und schläft ein. Sein Hauptmann geht ans Fenster, um dem Narren zuzuschauen – die Kellertreppe ist frei.
5. Der **Schlüssel** liegt neben dem Thron, und der König schläft leicht: Ochs am Berg. Er regt sich („?“), dann schaut er kurz („!“). Wer sich in dem Moment auf dem Podest bewegt oder keinen Frack trägt, steht wieder an der Tür. Schleichen macht keinen Lärm, Laufen weckt ihn schneller. Hat man den Schlüssel, schläft er tief.
6. „Das Weinen in der Tiefe“, Pflicht. Im **Weinkeller** gehen zwei Wachen mit Laternen ihre Runde und fallen auf keine Verkleidung herein. Hinter der ersten her, in den Schatten der Fässer, oder ins leere Fass. Vor der dicken Tür ist man sicher, dort steht ein Zeitanker.
7. In der **Schatzkammer** liegt die Drachenmutter in Ketten. Sie erzählt von ihrem Kind, da fliegt der Kleine herein: „Mama!“ Dann stürmt der **Hauptmann** herein und rennt wie ein Stier. Die drei Kettenpfeiler zerbrechen, wenn man ihn dagegen laufen lässt – oder nach je zehn Hieben.
8. Sind alle drei zerbrochen, ist sie **frei**. Sie brüllt, der Hauptmann flieht, und man bekommt die Drachenschuppe. Auf Wunsch fliegt sie einen ins Dorf bis neben die Zeitkapsel. Dort sitzen Mutter und Kind von da an, und niemand stiehlt mehr Münzen. Die Zeitkapsel ist bereit: Level 3 ist damit einmal ganz spielbar.

**Gebaut**

- **Räume, jeder eine eigene Szene** unter `levels/middle_ages/`: `kitchen.tscn` „Burgküche“ 320 × 192, `throne_room.tscn` „Thronsaal“ 384 × 224, `cellar.tscn` „Weinkeller“ 480 × 224, `vault.tscn` „Schatzkammer“ 384 × 320. Im Level stehen nur die Durchgänge und die Rettung.
- **Missionen hintereinander:** `MissionData.starts_after`. Auch ein Spielstand, in dem der Burgplan schon gefunden ist, geht beim Laden gleich weiter.
- **Suchen:** `world/search_spot/`. **Torwache:** `entities/npcs/gatekeeper/`. **NPC, der später etwas anderes sagt:** `entities/npcs/changing_npc.gd`.
- **König:** `entities/npcs/king/`, dazu der Baustein `components/napper/` – ein leichter Schläfer, der sich auch für andere eignet.
- **Drachenmutter:** `entities/creatures/mother_dragon/`, aus Teilen des Pakets zusammengesetzt; sie atmet, richtet sich auf, brüllt und fliegt.
- **Hauptmann:** `entities/enemies/captain/` mit Schwert und Ansturm; der Baustein `components/rammer/` macht kaputt, wogegen er prallt.
- **Rettung:** `world/rescue/`, dazu `world/chain/` für die Ketten und `components/switch_cue/`, das aus einer Abgabestelle ein Türschloss macht.
- **Kamera:** Sie blickt in kurzen Szenen auf Wunsch woandershin (`camera_focus_changed`) – sonst hätte man die Mutter beim ersten Satz nicht im Bild.
- **Tipps des Bären:** fünf neue – Küche, Gewürz, Thronsaal, schlafender König, Keller.
- **Testkammer:** „Übungssaal“, `treasury_practice.tscn`, Eingang über die Treppe oben rechts im Übungshof: Suchen, Drache, Torwache, König, Schloss; hinter der dicken Tür die Schatzkammer mit dem Hauptmann.

**Beim Bau entschieden**

- **Der Hauptmann als Gegner** steht nicht im Ablauf. Der Einbruch brauchte einen Höhepunkt, und mit dem Ansturm befreit er die Drachin selbst.
- **Der König verletzt niemanden**, die Kellerwachen auch nicht. Gekämpft wird nur in der Schatzkammer. Wer dort stirbt, steht vor der Tür; zerbrochene Pfeiler bleiben zerbrochen, und die Vorgeschichte entfällt.
- **Der Schlüssel steht links vom Thron,** und der König merkt nur etwas auf dem Podest. Rechts hätte die Missionsliste sein Gesicht verdeckt, und weiter unten im Saal sieht man ihn gar nicht.
- **Der Drache in der Küche zögert 1,8 Sekunden.** Wer gleich zum Koch geht, gibt das Gewürz ab; wer sich länger als gut eine Sekunde umsieht, wird bestohlen. Mit 0,9 Sekunden wie im ersten Entwurf gewann selbst ein sprintender Prüf-Spieler nicht jedes Mal.
- **Die Zielliste verrät nichts:** Dort steht „Gefangene befreit“, nicht, wer gefangen ist.
- **Das Breitschwert** liegt in einer Truhe der Schatzkammer, 10 Münzen in der anderen. Vom Goldhaufen nimmt man nichts.
- **Drachenschuppe:** Anhänger, zwei Herzen mehr und 1 Rüstung – besser als der Rubin.
- König, Kochmütze, Thron, Tafel, Herd, Kessel, Weinfässer, dicke Tür, Pfeiler, Gold, Podest, Säulen, Treppen, Schlüssel, Schuppe und Frack hat Claude gezeichnet. Zwischenbilder. Koch ist `FighterWhite`, Diener `Noble`, Hauptmann `KnightGold`, die Mutter `DragonGreen` aus dem Paket mit neuen Augen und offenem Maul.
- **Funde nebenbei:** Trafen sich zwei Wachen in einem engen Durchgang, blieben sie für immer stehen; jetzt gehen Wachen aneinander vorbei. Schob jemand eine Figur vom Weg, konnte sie an einer Ecke hängen bleiben; der `Navigator` sucht nach 0,6 s neu. Das Lagerfeuer zeigte je Bild anderthalb Flammen, weil die Bilder 8 statt 12 Pixel breit sind; behoben, auch in `refine_sprites.py`.
- **Das Laden:** Mit den vier neuen Räumen rechnete die Wegfläche beim Start fast eine Sekunde. Jetzt rechnet `LevelNavigation` je Raum statt alles auf einmal: 0,3 s, und wenn unterwegs etwas zerbricht, gilt der neue Weg nach 0,3 statt 1 s. Die Fläche ist an über 130.000 verglichenen Punkten in vier Leveln dieselbe wie vorher.

**So ändert man etwas**

- König: wie lange er schläft und schaut, `data/npcs/king_nap.tres`; wie lange er isst, `data/npcs/king.tres`. Wo er etwas merkt: `WatchArea` im Thronsaal, so groß wie das Podest.
- Drache in der Küche: `data/creatures/kitchen_dragon.tres`. Was wo versteckt ist: die Knoten unter `SearchSpots`.
- Kellerwachen: Marker unter `Watch/RouteWest` und `RouteEast`, Revier `Watch/Beat`; Sicht und Tempo wie im Hof, `data/enemies/watch_guard*.tres`.
- Hauptmann: Leben, Tempo und Ansturm in `data/enemies/captain*.tres`. Ein Pfeiler hält 120 Leben aus, `data/destructibles/chain_post.tres`.
- Rettung: Zeiten in `data/world/dragon_rescue.tres`, Plätze am Knoten `Rescue` unter `Spots`, dort auch, wohin die Kamera blickt.
- Eine Mission, die von selbst nach einer anderen beginnt: `starts_after` mit deren Kennung.

**Prüfungen** mit Godot für Linux, nicht beim Nutzer

- 1048 Dateien laden mit Warnungen als Fehler, 0 Fehler; alle 21 Szenen unter `levels/` starten; 332 Szenen verlieren beim Speichern nichts.
- Von der Küche bis zur Zeitkapsel mit echten Tasten durchgespielt: `play_treasury.gd`, gut dreieinhalb Minuten, einmal mit Diebstahl und Suche, einmal schneller als der Drache, dazu der Kampf nur mit dem Schwert und mit einem Tod mittendrin. Im Einzelnen geprüft in `treasury.gd`: Suchstellen, Torwache, alle Fälle beim König, Kellerwachen, Pfeiler, Tipps, alter Spielstand. 245 Gesprächszeilen passen in drei Zeilen.
- Hauptmann: Wer ausweicht, braucht 9 bis 13 Sekunden für alle drei Pfeiler und behält 80 von 100 Leben; wer nur zuschlägt, rund 30 Sekunden. Keller: rund 25 Sekunden an beiden Wachen vorbei.
- Beide Kellerwachen gehen fünf Minuten ihre Runde und stehen nie länger als eine Sekunde am Fleck.
- Einzeln entfernt, rund 70 Teile: kein Absturz. Der Übungssaal der Testkammer ist einmal ganz durchgespielt.
- Dorf, Burg, Steinzeit, Tipps, Tiere und Reisen laufen wie vorher. Das ZIP läuft in einer frischen Kopie des Repos und in einem alten Projekt mit Zwischenspeicher.

**Danach:** Vorschlag Z – Zeitkapsel ausbauen, im Plan-Dokument gleich unter L3c: Raum mit eigener Grafik, Lagerkiste, Zeitkarte am Kristall, Begleiter wählen; Werkbank und Händler später.

**Mehrspieler:** Der König, die Torwache, die Suchstellen und die Rettung entscheiden je an einer Stelle. Der König sieht jede Figur für sich; die Kamera lenkt nur bei der Figur, um die es geht.

**Prüfliste – Küche, König, Schatzkammer**, geliefert als `mittelalter_komplett.zip`

1. Godot schließen, `mittelalter_komplett.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen. Es enthält alles bisher Gelieferte – ein ZIP genügt für alle Tests. Godot öffnen, warten, bis die Bilder eingelesen sind; in „Ausgabe“ nichts Rotes.
2. Testkammer, F6: Halle, Dorfhof, Übungshof, dort oben rechts die Treppe in den Übungssaal. Alles einmal ausprobieren, zum Schluss durch die dicke Tür.
3. `levels/middle_ages/middle_ages.tscn`, F6: nach dem Burgplan in die Küche. Einmal schnell zum Koch, einmal vom Drachen bestehlen lassen und suchen.
4. Frack mit V anziehen, zur linken Wache am großen Tor, dem König servieren.
5. Schlüssel holen: Ist klar, wann der König gleich schaut? Zu streng, zu leicht?
6. Keller: Findest du einen Weg an den zwei Wachen vorbei? Ist es hell genug?
7. Schatzkammer: Ist klar, dass der Hauptmann die Pfeiler zerbrechen soll? Ist er zu schwer oder zu leicht? Einmal sterben – geht es vor der Tür weiter?
8. Heimfliegen, bei Mutter und Kind vorbeischauen, dann in die Zeitkapsel steigen.
9. Bleibst du irgendwo hängen? Ruckelt etwas, vor allem beim Laden des Levels?

## Z – Zeitkapsel ausbauen (25.12.2026)

**Auftrag:** „Weiter mach dann bitte am Ende noch folgendes : Bitte mach eine Datei mit einer Asset Liste, sortiert, sodass ich die mal erstellen / heraussuchen kann“. Der nächste Schritt laut Plan war der Vorschlag Z vom 24.12.2026: ein Raum mit eigener Grafik, die Lagerkiste, die Zeitkarte am Kristall, Begleiter wählen. Die Asset-Liste ist eine eigene Tabelle, siehe „Asset-Liste“ am Ende dieses Abschnitts.

**So läuft es**

1. Nach dem ersten abgeschlossenen Level kommt man in der **Zeitkapsel** an, jetzt ein richtiger Raum: Metallboden, Rückwand mit einem großen **Fenster in den Zeitstrudel**, zwei Sessel davor, Regal, Wassertank, Lampen. Draußen zieht der Zeitraum vorbei.
2. **Lagerkiste** links oben: E öffnet sie. Links steht, was man dabeihat, rechts, was in der Kiste liegt. Doppelklick, E oder Enter legt einen ganzen Stapel um, Rechtsklick nur ein Stück, „Alles ablegen“ räumt das Inventar leer. Bei Ausrüstung steht darunter, was gerade angelegt ist – so lässt sich vergleichen. Der Inhalt gehört zum Spielstand, eine abgebrochene Reise ändert ihn nicht.
3. **Zeitkarte** am Kristall: alle fünf Epochen am Zeitstrom, mit Haken, wenn sie geschafft sind. Unten steht zur gewählten Epoche Pflicht, Neben und ob dort noch etwas verborgen ist – was, verrät die Karte nicht. Von hier geht es auch zurück in alte Level.
4. **Begleiter:** Der Bär hat ein Kissen, der Wolf einen Korb. E daran tauscht: Wer mitkommt, steht auf und folgt, der andere geht schlafen („zZ“). Der Knopf „Begleiter“ auf der Zeitkarte tut dasselbe. Man kann auch allein reisen.
5. **Der Wolf** kommt dazu, wenn man seinen Fluch bricht – mit dem Schwert aus dem Mittelalter bei einer zweiten Reise in die Steinzeit. Danach läuft er nicht mehr weg, über ihm steht die Sprechblase, und E lädt ihn ein. Bis zum Ende dieser Reise folgen beide, danach nimmt man einen mit.
6. **Der Bär kennt den Weg, der Wolf die Gefahr:** Kommt ein wacher Gegner näher, den man noch nicht im Bild hat, blickt der Wolf hin, und die Sprechblase erscheint. Fragt man ihn mit E, sagt er, wo jemand lauert, wo jemand schläft oder dass alles ruhig ist.

**Gebaut**

- **Raum:** `levels/time_capsule/time_capsule.tscn`, 320 × 208 Pixel, vorher ein leeres Rechteck. Boden, Wand und Hülle sind ein Bild, alles andere steht einzeln unter `Things` und lässt sich verschieben. Die Dinge liegen in `world/capsule/`.
- **Lagerkiste:** `world/storage_chest/` mit dem Baustein `Inventory` der Figur, 36 Plätze; Fenster `ui/menus/storage_window/`. Der Inhalt liegt in `GameState` unter `storages`.
- **Zeitkarte:** `ui/menus/time_map/`, Texte in `data/ui/time_map.tres`, Zeichen der Epochen in `data/world/epochs.tres`. `MissionProgress` liest den Fortschritt aus Missionen-Datei und Spielstand.
- **Begleiter:** `world/companion_place/` für Kissen und Korb; `GameState` merkt sich die Wahl je Spielfigur (`choose_companion`, `get_party`); der `CompanionSpawner` schickt jeden an seinen Platz; `Companion` kann ruhen.
- **Wolf:** Begleiter `entities/companions/wolf.tscn`; `components/companion_offer/` lässt ein Tier im Level um Aufnahme bitten; `components/danger_sense/` wittert Gegner. Neu an jedem Gegner: Gruppe `enemies` und `is_threat()`.
- **Testkammer:** „Kapselraum“, `capsule_practice.tscn`, Eingang oben in der Halle ganz rechts: eigene Kiste, Zeitkarte, beide Plätze und zwei zahme Tiere, die sich gleich anschließen.
- **Prüfskripte:** `capsule.gd`, `play_return.gd`, `senses.gd`.

**Beim Bau entschieden**

- **Eine Figur nimmt einen Begleiter mit.** Bei einem neuen Spielstand und bei jedem alten ist es der Bär, bis man anders wählt. Im Mehrspieler nimmt später jede Figur ihren eigenen; denselben können zwei nicht haben.
- **Was der Wolf kann,** stand nirgends. Ohne eigenen Nutzen wäre die Wahl nur Aussehen, und wer den Wolf nimmt, verzichtet auf die Tipps des Bären. Darum wittert er Gegner. In der Burg, wo überall Wachen sind, bleiben zwischen zwei Sprechblasen mindestens 8 Sekunden Ruhe; fragt man ihn und hört „Alles ist ruhig“, warnt er sofort wieder.
- **Der befreite Wolf wartet auf eine Einladung,** statt sich von selbst anzuschließen: So passiert es nicht mitten in der Nacht nebenbei, und wer weggeht oder stirbt, findet ihn später noch in seinem Revier.
- **Werkbank und Händler** haben ihren Platz schon: eine Werkbank unter einem Tuch und eine geschlossene Luke in der Wand. E zeigt je einen Satz. Beides kommt später, am besten mit der Antike.
- **Das alte Zeitreise-Fenster bleibt** als Rückfall im `LevelFrame` hinter der Zeitkarte. Löscht man die Karte, geht es wieder auf.
- **Die Karte sagt bei offenen Epochen nur „Hier ist noch alles offen.“** Fortschritt zählt erst mit dem Abschluss, weil eine abgebrochene Reise nichts behält.
- Alle Bilder der Zeitkapsel und der Zeitkarte hat Claude gezeichnet, in Farbe und Strich nach dem Bild der Kapsel vom Nutzer. Der Wolf ist wie bisher `DogBlack` aus dem Paket.

**So ändert man etwas**

- Den ganzen Raum: eigenes Bild mit 736 × 512 Bildpunkten an die Stelle von `assets/test_art/capsule/room.png`; Möbel verschieben unter `Inside/Things`.
- Plätze der Kiste: `data/world/storage_chest.tres`. Eine zweite Kiste mit eigenem Inhalt: `storage_id` ändern.
- Texte der Zeitkarte: `data/ui/time_map.tres`. Zeichen einer Epoche: `icon` in `data/world/epochs.tres`.
- Was der Wolf wittert: `data/companions/wolf_sense.tres` – wie weit, wie oft, was er sagt.
- Ein dritter Begleiter: Szene, die `companion.tscn` erbt, Eintrag in `data/companions/companions.tres`, ein `CompanionPlace` in der Zeitkapsel.
- Helligkeit: `RoomAmbient` im Raum, Lampen unter `Things`.

**Prüfungen** mit Godot für Linux, nicht beim Nutzer

- 1095 Dateien laden mit Warnungen als Fehler, 0 Fehler; alle 22 Szenen unter `levels/` starten; 353 Szenen verlieren beim Speichern nichts.
- Zeitkapsel mit echten Tasten bedient, `capsule.gd`: acht Orte zu Fuß, die Ecken sind dicht. Kiste mit E, Enter, Tab, Doppelklick, Rechtsklick und „Alles ablegen“; mit vollem Inventar geht nichts verloren; der Inhalt überlebt Speichern, Laden und eine abgebrochene Reise. Zeitkarte mit allen Epochen, gesperrte tun nichts. Begleiter tauschen, schlafen lassen, nach dem Laden noch richtig.
- Rückkehr in die Steinzeit durchgespielt, `play_return.gd`: Auftrag des Jägers, Kampf gegen den Werwolf mit dem Schwert – drei bis acht Sekunden, ein bis zwei Bisse –, Einladung, Wolfszahn, heim, mit dem Wolf ins Mittelalter. Dreißigmal hintereinander ohne Fehler, auch wenn man den Wolf erst am nächsten Morgen trifft.
- Wittern in der Steinzeit, `senses.gd`: meldet das Wildschwein, bevor es im Bild ist, nennt die Richtung, erkennt, dass es nachts schläft.
- Einzeln entfernt, rund 50 Teile von Raum, Fenstern, Wolf und Einladung: kein Absturz, die Figur bleibt nirgends stehen.
- Im Dauerlauf fielen drei Dinge auf. Nach einer Frage schwieg der Wolf acht Sekunden, auch wenn gleich danach Gefahr kam; und lief der gemeldete Gegner in dem Moment aus der Reichweite, sagte er auf E „Alles ist ruhig“. Beides ist behoben. Außerdem wollte das Prüfskript manchmal durch den Wolf hindurchgehen und schob ihn vor sich her – das war nur im Skript falsch.
- Dorf, Burg, Schatzkammer, Steinzeit, Tipps, Tiere und Reisen laufen wie vorher.

**Mehrspieler:** Über den Inhalt der Kiste entscheidet nur die Kiste, über die Begleiter nur `GameState`. Jeder hat eigene Fenster, die Kiste gehört allen.

**Asset-Liste:** eine Tabelle mit allen Bildern und Tönen, die noch fehlen oder nur Zwischenbilder sind, sortiert nach Bereich und Wichtigkeit, mit Größe, Aufteilung, Zieldatei und Suchwörtern. Sie liegt als Tabelle unter https://claude.ai/artifact/JoLH2veyFRVAKy2oKQw5US, 199 Einträge mit Nummern; „Status“ und „Quelle und Lizenz“ füllt der Nutzer aus, gelesen wird sie über den Claude-Docs-Zugang. Dazu gehört `asset_bilder.pdf` mit denselben Nummern: So sieht es jetzt aus.

**Prüfliste – Zeitkapsel**, geliefert als `zeitkapsel_komplett.zip`

1. Godot schließen, `zeitkapsel_komplett.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen. Es enthält alles bisher Gelieferte, auch das Mittelalter. Godot öffnen, warten, bis die Bilder eingelesen sind; in „Ausgabe“ nichts Rotes.
2. Testkammer, F6: oben in der Halle ganz rechts durch den dunklen Durchgang in den Kapselraum. Beide zahmen Tiere ansprechen, dann mit E an Kissen und Korb wechseln.
3. F5, leerer Platz, Steinzeit bis zum Ende spielen – oder mit Bild auf abschließen, dann fehlt aber der Bär. In der Zeitkapsel umsehen: Stimmt das Größenverhältnis? Zu dunkel, zu blau?
4. Lagerkiste: ein paar Dinge ablegen, wieder holen, Spiel beenden, neu starten – liegt alles noch da?
5. Kristall: Zeitkarte ansehen, mit Pfeilen und Maus. Zurück in die Steinzeit reisen.
6. Dort mit Pos1 alles freischalten, das Katana aufheben und anlegen, mit N zur Nacht springen und über die Furt zum Werwolf. Danach den Wolf ansprechen: „Komm mit mir!“
7. Zurück in der Zeitkapsel den Wolf mitnehmen und ins Mittelalter reisen – die Antike vorher mit Bild auf überspringen: Warnt er vor den Wachen, bevor man sie sieht? Zu oft, zu selten?

## L2 – Antike: Vorschlag (25.12.2026)

**Auftrag:** Claude hatte geschrieben: „Schreibst du nur „weiter“, lege ich einen Vorschlag für die Antike ins Plan-Dokument und baue erst nach deinem Ja.“ Dazu die Frage, ob der Wolf vor Gegnern warnen soll. Antwort des Nutzers: „Ja alles passt. Bitte mach weiter“. Damit sind Wolf, Begleiterwahl, Lagerkiste und die Plätze für später bestätigt; getestet hat er noch nicht. **Angenommen am selben Tag: „Alles passt“; gebaut wird er in vier Schritten, siehe „L2a“.** Er steht mit Karte und vier Bildern im Plan-Dokument, Tab „Level 2 – Antike“; hier das Wichtigste.

**Handlung**

Auf einer Insel vor einer griechischen Hafenstadt sitzt ein Zyklop und bewirft jedes Schiff mit Felsbrocken. Getroffen hat er noch keins: Er ist kurzsichtig und hält Schiffe für Seeungeheuer. Solange er wirft, kommt auch die Zeitkapsel nicht weg. Eine Erfinderin baut ihm eine Brille mit einem Glas, der Spieler setzt sie ihm auf.

1. Landung am Strand, ein Brocken saust vorbei. Die Erfinderin sucht ihre Zahnräder: sechs aufheben, an Krabben vorbei, noch ohne Waffe. Die kleinen darf man behalten, sie sind so scharf wie Shuriken – Fernkampf frei, Übung an drei Scheiben im Hof der Werkstatt.
2. Für die Brille fehlen ein Bronzereif und ein Kristall. Beides geht in beliebiger Reihenfolge:
   - **Stadion:** Werfen gegen Herkules, 60 s, bewegliche Scheiben; in der zweiten Hälfte schummelt er. Preis: der Reif und die Kunai.
   - **Tempel der Eule:** drei Räume – über Bronzeschilde um die Ecke werfen, einen Bronzewächter mit Lärm ablenken, beides zusammen. Der Kristall ist ein Auge der steinernen Eule.
3. **Hafen:** Ein Kunai schneidet das Seil des Krans durch, das Boot fällt ins Wasser. Überfahrt mit dem Händler, Brocken schlagen ein, Tintenfische spucken.
4. **Zyklopeninsel:** Kampf in drei Runden. Er wirft nach Gehör, nach jedem Wurf reißt er das Auge auf – nur dann wirken Treffer –, eine Glocke lenkt ihn ab. Dreimal mit E die Brille, beim dritten Mal sitzt sie. „Das sind ja Schiffe!“ Er wirft einen auf Wunsch zurück in die Stadt, die Zeitkapsel ist bereit.

**Drei Regeln im ganzen Level:** Bronze wirft Shuriken zurück, bis zu dreimal. Lärm lenkt ab. Kunai schneiden Seile durch. Geworfenes bleibt liegen, Körbe füllen auf – so steht man nie ohne da.

**Figuren, Bilder im Paket:** Erfinderin `SorcererOrange`, Herkules `LionBoy`, Philosoph im Fass `Master`, Händler `Sultan2`, Priesterin `Princess`, Hirte `Village6`, Zyklop `Actor/Boss/DemonCyclop`, Krabben `Actor/Monster/Cyclope`, Tintenfische `RedOctopus`, Bronzewächter `GladiatorBlue` und `RedGladiator`; Häuser, Palmen, Stände und Brunnen aus `TilesetDesert.png`, Wasser und Stege aus `TilesetWater.png`, Boote und Kran aus `Backgrounds/Vehicles/`. Für die Skizzen gezeichnet: Tempel, Glocke, Bronzeschild, Scheibe, Schaf, Fass, Brille, steinerne Eule; die Möwe ist der umgefärbte Papagei.

**Werte zum Anfangen:** Krabbe 12 Leben, 10 Schaden; Tintenfisch 12 und 5; Bronzewächter 30 und 20, vorn prallt alles am Schild ab; Zyklop 20 Schaden, drei Runden.

**Nebenmissionen:** Schäfchen zählen – fünf Schafe mit Lärm in den Pferch treiben, dafür Münzen und Wolle; der Mann im Fass – drei Rätsel, dafür eine Laterne als Anhänger. Geheim: das Goldene Vlies, zu scheren erst mit einer Schere vom Schmied im Mittelalter. Für später: die Höhle unter dem Tempel mit dem dreiköpfigen Hund, vorbei nur mit Schleichen, darin ein Herz mehr.

**Danach in der Zeitkapsel:** Der Händler zieht ein und öffnet seine Luke – Shuriken, Kunai, Heiltränke, je Epoche ein besonderes Stück. Die Erfinderin schenkt ihr Werkzeug, die Werkbank wird frei: Waffen, Rüstung und Anhänger je zweimal verbessern, Geschosse schärfen, gegen Münzen, Bronze und Wolle. Heiltrank auf Q: zwei Herzen, höchstens drei dabei.

**Bauschritte:** L2a – Die Hafenstadt; L2b – Stadion und Tempel; L2c – Überfahrt und Zyklop; Z2 – Werkbank, Händler und Heiltrank. Neu zu bauen, zuerst in der Testkammer: Geworfenes aufheben, Körbe, Scheiben und Glocken als Schalter, Abprallen, Seile, Lärm, Gegner mit Schild, Wettkampf gegen einen NPC, Bootsfahrt – das Boot steht, das Meer zieht vorbei –, Zyklop, Schafe.

## L2a – Antike, Teil 1: Die Hafenstadt (25.12.2026)

**Auftrag:** „Alles passt“ – die Antwort des Nutzers auf „Soll ich die Antike so bauen und mit der Hafenstadt anfangen?“. Damit ist der Vorschlag vom selben Tag angenommen, siehe „L2 – Antike: Vorschlag“. Gebaut ist der erste der vier Schritte: Karte, Leute, Zahnräder, Fernkampf, Philosoph, Schafe, Möwe – von der Landung bis zum Verdacht der Erfinderin.

**So läuft es**

1. **Landung** am Strand. Ein Felsbrocken saust über die Zeitkapsel ins Meer, die Erfinderin kommt angelaufen: „Kopf runter!“ Ein Brocken hat ihr Dach getroffen, ihre Zahnräder liegen im Sand.
2. **Zahnräder im Sand:** sechs Stück, sie blitzen auf. Drei einäugige Krabben zwicken, aber nur in ihrem Stück Strand; rund um die Zeitkapsel und auf dem Weg zur Straße ist man sicher. Man hat noch keine Waffe – außer, man kommt mit einem Schwert zurück.
3. **Ins Schwarze:** Die kleinen Zahnräder darf man behalten, sie sind so scharf wie Wurfsterne. Damit ist der **Fernkampf** frei. Im Hof der Werkstatt stehen drei Scheiben: eine nah, eine fern, eine fährt auf einer Schiene. Was man wirft, bleibt liegen und lässt sich aufheben; der Korb daneben füllt auf zehn auf.
4. **Vierzig Mal daneben:** Die Erfinderin hat mitgezählt. Die Kamera blickt zur Insel, der Zyklop wirft auf ein Schiff und trifft das Meer. „Ich glaube, der ist gar nicht böse. Der sieht einfach schlecht!“ Für die Brille fehlen ein Bronzereif und ein Kristall – das kommt mit L2b.
5. **Schäfchen zählen**, freiwillig: Der Hirte oben links hat fünf Schafe verloren. Sie laufen vor Lärm davon. Man stellt sich so hin, dass das Schaf zwischen einem selbst und dem Pferch steht, und wirft dicht daneben. Durch das offene Gatter gehen sie von selbst. Dafür 8 Münzen und 3 Wolle.
6. **Der Mann im Fass**, freiwillig: Am Markt wohnt der Philosoph in einem Fass. Kommt man näher, schaut er heraus. Drei Rätsel mit je drei Antworten; für das letzte muss man die Säulen am Tempel zählen. Falsch geraten heißt: noch einmal von vorn. Dafür die Laterne, ein Anhänger – das eigene Licht reicht nachts um 60 Prozent weiter.
7. **Geheim:** Die Möwe trägt weg, was am Boden glitzert. Ihr Nest liegt neben dem Leuchtturm.
8. Dazu Händler, Fischer, Olivenverkäuferin, Priesterin, Herkules und ein Nachbar vor der zugenagelten Höhle. Sie erzählen, was hier noch kommt.

**Gebaut**

- **Level:** `levels/antiquity/antiquity.tscn`, ein Raum „Hafenstadt“ mit 1280 × 928 Pixeln, vorher der Platzhalter mit drei Töpfen. Bodenebenen `Sea`, `Ground`, `Paving`, `Cliffs`, `TempleFloor`, `Piers`, `Details` mit `data/tiles/antiquity.tres`; alles andere steht in Gruppen unter `Town`.
- **Werfen:** `components/leftover/` legt Geworfenes hin, im Wasser versinkt es; `components/flight_noise/` macht Lärm im Flug und beim Aufschlag, gemeldet als `EventBus.noise_made`; `world/ammo_basket/`, `world/throw_target/`.
- **Tiere:** Schaf `entities/creatures/sheep/` mit Pferch `world/sheep_pen/`; Möwe `entities/creatures/gull/`, eine Unterart des Diebs, die vom Boden stiehlt; Krabbe `entities/enemies/crab/`.
- **Zyklop aus der Ferne:** `world/boulder/` – der Brocken fliegt im Bogen mit Schatten, spritzt im Wasser oder zerbricht an Land. Er verletzt hier niemanden.
- **Leute:** `StagedNpc` führt durch mehrere Missionen mit einer Liste von Stufen; `RunUp` lässt jemanden angelaufen kommen; `LookCue` lenkt den Blick bei einer Gesprächszeile; `BarrelMan`. Szenen unter `entities/npcs/town/`.
- **Stadt:** 42 Bausteine aus Kacheln des Pakets mit `tools/make_town.py`, dazu Tempel, Treppe, Stadion, Werkstatt, Eule, Kran, Feuerschale, Höhlen und Leuchtturm von Hand – alles in `world/town/`.
- **Missionen** `data/missions/antiquity.tres`: Pflicht `find_inventor`, `gears`, `targets`, `suspicion`; Neben `sheep`, `barrel_man`; geheim `gull_nest`. 17 Tipps des Bären in `data/hints/levels/antiquity.tres`.
- **Testkammer:** „Hafenhof“, `harbor_practice.tscn`, Eingang oben in der Halle links neben dem Kapselraum: Korb, drei Scheiben, Teich, drei Schafe mit Pferch, Krabbe, Möwe mit Nest, ein Brockenwerfer.
- **Prüfskripte:** `play_harbor.gd` spielt alles durch, `harbor.gd` prüft die Teile einzeln.

**Ein alter Fehler, dabei gefunden:** Geschosse flogen seit M6 durch jede Wand. Ihr Fühler für Wände war als „nicht überwachbar“ eingestellt; Godot behandelt so eine Fläche als unbewegt und prüft sie nicht gegen feste Körper. Nachgewiesen auch im Stand vor L2a. Jetzt endet jeder Wurf an Wand, Fels und Haus – auch die Steine der Steinwerferin und die Früchte des Affen.

**Beim Bau entschieden**

- **Schafe treiben nach Gehör, nicht nach Zielpunkt.** Das Schaf hört den Wurf vorbeisurren und läuft von der Stelle weg, an der es am lautesten war. Man muss also nicht genau neben das Schaf treffen. Im Prüflauf brauchte es im Schnitt 4 Würfe je Schaf.
- **Zwischenlösung fürs Ende:** Die vier Pflichtmissionen machen die Zeitkapsel bereit, damit das Mittelalter erreichbar bleibt. Die Erfinderin sagt dazu, mittags halte der Zyklop seinen Mittagsschlaf. Mit L2b und L2c rückt das Ende nach hinten, und der Satz fällt weg.
- **Krabben zwicken schwächer als vorgeschlagen:** 5 statt 10 Schaden, drei statt vier Tiere. Mit den Werten aus dem Vorschlag starb der Prüf-Spieler am ersten Zahnrad in der Ecke – ohne Waffe kann man sich nicht wehren.
- **Die Möwe nimmt nur, was liegt,** nie etwas aus dem Inventar, und erst nach ein paar Sekunden. Im Nest liegt alles noch da. Nachts schläft sie.
- **Wasser unter Stegen:** Die Kachel gibt es in zwei Fassungen, die zweite ohne Kollision. Eine abgeschaltete Ebene hätte nicht gereicht: Die Wegfindung liest die Kacheln trotzdem und hielt die Stege für Meer.
- **Shuriken, Kunai und Pfeile** bleiben liegen, Steine und Früchte der Gegner nicht. Das steht je Geschoss in `leaves_behind`.
- Alle Texte und Namen sind ein Vorschlag von Claude. Von Claude gezeichnet: Tempel, Treppe, Stadion, Fass, Eule, Feuerschale, Scheibe, Korb, Schaf, Möwe, Zahnrad, Wolle, Laterne. Aus Teilen des Pakets umgebaut: Werkstatt, Kran mit Boot, Gatter, Nest und die Bronzewächter. Der Brocken ist aus dem Paket.

**So ändert man etwas**

- Boden malen: Ebene wählen, unten „TileMap“, Reiter „Terrains“, Meer, Gras, Pflaster, Steg oder Platten wählen und malen. Das Ufer setzt Godot selbst. Unter einen neuen Steg gehört in `Sea` die Kachel ohne Kollision.
- Dinge verschieben: unter `Town` anklicken und ziehen, Strg+D verdoppelt. Zwischen festen Dingen mindestens 26 Pixel, damit der Bär hindurchkommt.
- Wo Krabben, Schafe und Möwe bleiben: die Flächen `CrabTerritoryWest`, `CrabTerritoryEast`, `Meadow`, `GullTerritory` – Ecken ziehen.
- Schafe: `data/creatures/sheep.tres`. Krabben: `data/enemies/crab*.tres`. Möwe: `data/creatures/gull.tres`. Brocken: Pausen am `Cyclops`, Flug in `data/world/boulder.tres`.
- Ein Rätsel ändern: `data/dialogs/philosopher_riddles.tres`; die richtige Antwort führt zur nächsten Frage, die falschen zu `wrong`.

**Prüfungen** mit Godot für Linux, nicht beim Nutzer

- 1270 Dateien laden mit Warnungen als Fehler, 0 Fehler; alle 23 Szenen unter `levels/` starten; 433 Szenen verlieren beim Speichern nichts. Der Ladelauf meldet jetzt auch Skripte mit Fehlern – vorher übersah er eins.
- Die ganze Hafenstadt mit echten Tasten durchgespielt, `play_harbor.gd`: Pflicht in 37 s, mit allem Freiwilligen in etwa vier Minuten; ein Mensch braucht deutlich länger. Dazu 48 weitere Läufe nur mit den Schafen, 240 Schafe: 0 bis 11 Würfe, im Schnitt 4.
- **In diesen Wiederholungen fiel ein Fehler auf:** Rutschte ein Schaf an einem Haus entlang von der Weide, lief es danach, wohin es wollte, bis zum Tempel. Jetzt bleibt es am Rand stehen, und ein verlorenes Schaf findet auf dem Wegenetz zurück. `harbor.gd` macht dafür zwei Minuten lang Lärm von allen Seiten.
- `harbor.gd`: jede Gesprächszeile höchstens drei Zeilen, 17 Tipps in zwölf Ständen, ins Wasser und auf den Steg werfen, vom Steg nicht hinunterfallen, der Mann im Fass schaut erst heraus, wenn jemand davorsteht, nach dem Neuladen ist alles noch da. Im Hafenhof: Korb, Werfen und Aufheben, Wände, Scheiben, Krabbe, Schafe, Möwe, Brocken, Laterne.
- Mit dem Bären durch die ganze Stadt, 24 Orte: Er kommt überall mit, außer auf den schmalen Steg am Kran; dort wartet er.
- 296-mal je ein Teil weggelassen und eine Weile gespielt – jeder Knoten der Stadt und jedes Teil der neuen Figuren und Dinge –: kein Absturz.
- Rechenzeit wie im Mittelalter oder darunter: ein Bild etwa 1 ms ohne Zeichnen, die Wegfläche beim Laden 0,14 s.
- Steinzeit, Dorf, Burg, Schatzkammer, Zeitkapsel, Tipps, Tiere und Reisen laufen wie vorher. Drei Prüfskripte waren launisch, auch schon vor L2a: Die Figur stellte sich manchmal hinter einen Felsen, gegen den das Wildschwein dann rannte, lief ihm in den Weg oder stand am Abend so vor ihm, dass es wach blieb und zurückschaute. Alle drei weichen jetzt aus.

**Asset-Liste:** 25 neue Einträge für die Antike, Nr. 200 bis 224, jetzt 224 im Ganzen; die vier Platzhalter Nr. 149 bis 152 beschreiben nun, was für L2b noch fehlt und was aus dem Paket schon passt. `asset_bilder.pdf` zeigt sie mit denselben Nummern.

**Mehrspieler:** Die Erfinderin läuft zum nächsten Spieler; ein Korb füllt jeden einzeln; Schafe, Scheiben und Zahnräder zählen für alle. Wo ein Schaf hinrennt, muss später ein Rechner für alle entscheiden.

**Prüfliste – Hafenstadt**, geliefert als `hafenstadt_komplett.zip`

1. Godot schließen, `hafenstadt_komplett.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen. Es enthält alles bisher Gelieferte. Godot öffnen, warten, bis die Bilder eingelesen sind; in „Ausgabe“ nichts Rotes.
2. Testkammer, F6: Pos1 schaltet alles frei. Oben in der Halle, links neben dem Kapselraum, durch den dunklen Durchgang in den Hafenhof. Mit E am Korb auffüllen, auf die Scheiben werfen, Geworfenes wieder aufheben. Gegen eine Wand werfen: Es muss dort liegen bleiben.
3. F5, leerer Platz: die Steinzeit spielen oder mit Bild auf abschließen, in der Zeitkapsel am Kristall die Antike wählen.
4. Landung: Fliegt der Brocken vorbei, kommt die Erfinderin angelaufen? Dann sechs Zahnräder suchen – sind die Krabben zu leicht, zu schwer?
5. Zahnräder abgeben, im Hof die drei Scheiben treffen. Trifft man gut? Danach die Erfinderin ansprechen: Blickt die Kamera zum Zyklopen?
6. Hirte oben links: Ist das Schafetreiben ohne Erklärung zu verstehen? Wie viele Würfe braucht ein Schaf?
7. Philosoph im Fass am Markt: drei Rätsel. Danach mit Tab die Laterne anlegen und mit N zur Nacht springen: Sieht man weiter?
8. Einen Wurfstern liegen lassen und der Möwe zusehen; ihr Nest suchen.
9. Umsehen: Stimmen Größen und Abstände? Kommt der Bär überall mit? Gefallen die Texte?
10. Zur Zeitkapsel zurück und einsteigen: Danach ist das Mittelalter offen.

## L2b – Antike, Teil 2: Stadion und Tempel (25.12.2026)

**Auftrag:** „Weiter“ – die Antwort des Nutzers auf „Schreib „weiter“, dann baue ich L2b, Stadion und Tempel“. Gebaut nach dem angenommenen Vorschlag, Punkte 4 und 5 des Ablaufs, Tab „Level 2 – Antike“ im Plan-Dokument. L2a war dabei noch nicht getestet und nicht hochgeladen.

**So läuft es**

1. **Zwei Dinge fehlen:** Nach dem Verdacht sagt die Erfinderin, was sie für die Brille braucht: einen Reif aus Bronze und einen großen Kristall. Stadion und Tempel sind ab jetzt offen, die Reihenfolge ist frei.
2. **Der Reif aus Bronze.** Vor dem Tor ruft ein Ausrufer die Leute herein. Drinnen lädt Herkules zum Wettwerfen: 60 Sekunden, zwei Reihen fahrender Scheiben, wer öfter trifft, gewinnt. Ab und zu zeigt sich eine goldene Scheibe, sie zählt dreifach. In der zweiten Hälfte wirft Herkules Krüge in die Bahn, das Publikum buht; ein Wurf zerbricht sie. Steht es unentschieden, entscheidet der nächste Treffer. Wer gewinnt, bekommt den Reif und zehn **Kunai**. Wer verliert, darf sofort noch einmal, und Herkules gibt sich etwas weniger Mühe. Danach gibt es jederzeit eine Runde zum Spaß.
3. **Das Auge der Eule.** Die Priesterin schließt den Tempel auf. Drei Räume hintereinander:
   - **Vorhalle:** Zwei Glocken hinter Mauern, zwei Gitter. Nur ein Shuriken, das von einem Bronzeschild abprallt, trifft sie – links einmal, rechts zweimal um die Ecke. Zielt man auf einen Schild, zeigen Punkte den Weg.
   - **Halle der Wächter:** Ein Bronzewächter steht vor dem Durchgang. Vorn prallt an seinem Schild alles ab. Eine Glocke in der Ecke lockt ihn weg – oder man läuft um ihn herum und trifft ihn von hinten. Er lässt ein Stück Bronze fallen. Dahinter eine Truhe.
   - **Kammer der Eule:** Die Eule sitzt hinter einem Gitter, davor stehen zwei Wächter. Das Gitter bleibt nur zwölf Sekunden offen. Von einer Bronzeplatte im Boden aus lenkt man den Wurf über einen Schild in die Glocke hinten rechts: Das Gitter geht auf, und die Wächter laufen zum Lärm. Hinter der langen Mauer kommt man ungesehen hinüber. Ohne das Auge erstarren alle Wächter.
4. **Eine Brille für den Zyklopen:** Reif und Kristall zur Erfinderin, dafür 10 Münzen. Sie schleift das Glas. Bis L2c hält der Zyklop weiter Mittagsschlaf, und die Zeitkapsel ist bereit.

**Gebaut**

- **Abprallen:** Der Baustein `components/reflector/` ist eine Trefferzone, die nichts annimmt, sondern zurückwirft. Wie oft etwas abprallt, steht beim Wurf unter `bounces`: Shuriken dreimal, alles andere gar nicht. Fast getroffene Glocken und Schilde zieht er an, 13 Grad weit. `components/bounce_preview/` an der Figur zeichnet den Weg vorher, mit denselben Regeln.
- **Bronzeschilde** `world/bronze_shield/` in acht Richtungen, **Glocken** `world/bell/` mit drei Werte-Dateien: für immer an, zwölf Sekunden, fünf Sekunden.
- **Bronzewächter** `entities/enemies/bronze_guard/`, erbt die Grundszene der Gegner. Neu daran: Trefferzone mit Deckung vorn, Schild, ein Gehör für laute Geräusche (`components/noise_ear/`) und der Zustand „Nachsehen“ (`states/investigate_state.gd`), den künftig jeder Gegner nutzen kann.
- **Wettwerfen** `world/contest/` mit Herkules `entities/npcs/hercules/`, Anzeige `ui/hud/contest_panel.tscn` und Publikum `world/arena/crowd.gd`.
- **Räume:** `levels/antiquity/arena.tscn` „Stadion“, 320 × 220 Pixel, bei (1820, 240); `levels/antiquity/owl_temple.tscn` „Tempel der Eule“, 288 × 624, bei (2640, 160). Mauern, Säulen, Gitter, Eule und Kerze liegen einzeln in `world/temple/`.
- **Nichts geht verloren:** `world/lost_item/` legt Reif und Kristall noch einmal vor Stadion und Tempel, wenn sie niemand mehr hat.
- **Missionen** in `data/missions/antiquity.tres`: `contest`, `owl_eye` und `glasses`, alle drei Pflicht. `glasses` beginnt erst, wenn beide anderen erfüllt sind; dafür kennt eine Mission jetzt `also_after`. 23 statt 17 Tipps des Bären.
- **Testkammer:** „Tempelhof“, `temple_practice.tscn`, Eingang oben in der Halle, neben dem Hafenhof: ein Gitter mit einmal Abprallen, eins mit zweimal, ein Bronzewächter mit Glocke, das ganze Wettwerfen.
- **Prüfskripte:** `play_temple.gd` spielt Stadion und Tempel durch, mit der Angabe `ganz` das ganze Level; `temple.gd` prüft die Teile einzeln.

**Beim Bau entschieden**

- **Punkte zeigen den Weg des Abprallers.** Ohne sie war es Raten, wohin der Stern nach dem Schild fliegt. Zu sehen sind sie nur, wenn man auf Bronze zielt. Wer es schwerer mag, löscht `BouncePreview` an der Figur.
- **Alles muss man vom Standort aus sehen können.** Der Bildausschnitt ist 15 × 8,4 Kacheln groß. Glocke, Schild und Gitter eines Rätsels passen darum immer gemeinsam ins Bild. Runde Bronzeplatten im Boden sind gute Plätze zum Werfen, Bronzeadern im Boden führen von jeder Glocke zu ihrem Gitter.
- **Die Glocke der Kammer schlägt weiter,** solange das Gitter offen ist. So bleiben die Wächter dort, und man sieht und hört, wie viel Zeit noch ist.
- **Wächter überhören das leise Surren** eines Sterns im Flug, sonst dreht sich jeder nach dem Wurf von hinten um. Laut sind Glocke und Aufschlag.
- **Schaden 20, ein Herz,** wie vorgeschlagen; Leben 30. Der Wächter ist langsamer als die Figur (58 gegen 80). Von hinten zählt ein Treffer auf einen Ahnungslosen doppelt, wie bei allen Gegnern.
- **Herkules passt sich an.** Liegt er zurück, wirft er schneller, führt er, wird er träge und gibt an. Nach jeder Niederlage des Spielers lässt er nach, auch beim Aufholen – sonst brauchte ein Anfänger im Prüflauf vier bis sechs Anläufe.
- **Wurfsterne kostet das Wettwerfen nicht.** Danach hat man so viele wie vorher, mindestens zehn.
- **Kunai prallen nicht ab.** Sie treffen härter und schneller, aber nur ein Ziel. Herkules sagt es dazu.
- **Neue Mission „Eine Brille für den Zyklopen“:** Der Vorschlag endete mit Reif und Kristall. So gibt es einen Grund, zur Erfinderin zurückzugehen, und L2c kann mit der fertigen Brille beginnen.
- **Der Mittagsschlaf bleibt** als Zwischenlösung, bis L2c das richtige Ende bringt.
- Alle Texte sind ein Vorschlag von Claude. Gezeichnet hat Claude auch alle Bilder in `assets/test_art/temple/` und `arena/`; das Publikum besteht aus Figuren des Pakets.

**So ändert man etwas**

- **Wettwerfen:** `data/world/contest.tres` – `duration`, `hit_chance` und `throw_pause` des Herkules, `ease_per_loss`, `jug_pause`, `golden_points`.
- **Wächter:** `data/enemies/bronze_guard*.tres`. Eine Runde gehen lassen: Knoten mit `Marker2D` anlegen und als `route` wählen. Wie weit der Schild deckt: `cover_angle` an seiner `Hurtbox`.
- **Schilde und Glocken** lassen sich verschieben; die Punkte zeigen sofort, ob der Weg noch stimmt. Richtung eines Schilds: eine andere der acht Szenen nehmen.
- **Wie lange ein Gitter offen bleibt:** `ring_time` in `data/world/bell_timed.tres`.
- **Wie oft ein Wurf abprallt:** `bounces` in der Datei des Gegenstands, etwa `data/items/shuriken.tres`.

**Prüfungen** mit Godot für Linux, nicht beim Nutzer

- 1375 Dateien laden mit Warnungen als Fehler, 0 Fehler; alle 26 Szenen unter `levels/` starten; 473 Szenen verlieren beim Speichern nichts.
- Stadion und Tempel mit echten Tasten durchgespielt, `play_temple.gd`, mit `ganz` am Stück von der Landung bis zur fertigen Brille; danach ist die Zeitkapsel bereit. `play_temple.gd` und `temple.gd` je zehnmal hintereinander ohne Fehler.
- **Beim Ansehen der Bilder fiel ein Fehler auf,** den kein Prüflauf gemeldet hatte: Im Wettwerfen blickte die Kamera auf die Figur statt auf die Scheiben, die lagen halb unter der Punktetafel. Nach dem Versetzen einer Figur lässt die Kamera jeden anderen Blick los, und der Wettkampf hatte ihn zu früh gelenkt. Behoben, und `temple.gd` prüft jetzt, ob alle Scheiben im Bild sind.
- Vorschau gegen echten Flug, 36 Würfe: höchstens 5 Pixel daneben.
- Wettwerfen mit Prüf-Spielern, die zögern und streuen, je zwölf Runden: Der Anfänger gewinnt im ersten bis vierten Anlauf, der mittlere elf von zwölf Runden sofort.
- Kampf gegen einen Wächter: von vorn nie zu gewinnen; wer um ihn herumläuft, braucht gut drei Sekunden und verliert zwei Herzen.
- Kammer der Eule: Wer nach dem Läuten bis zu 4,5 Sekunden zögert, kommt unbemerkt hin. Danach wird ein Wächter aufmerksam, nach zwölf Sekunden ist das Gitter wieder zu. Eingesperrt wird man nicht.
- 319-mal je ein Teil weggelassen und Stadion und Tempel angespielt. Zwei Abstürze gefunden und behoben: das Wettwerfen ohne Korb und die Vorschau, wenn der Fernkampf an der Figur fehlt.
- Im letzten Durchlauf schlug einmal die Prüfung der Möwe fehl. Schuld war das Prüfskript: Sie brachte unterwegs ein zweites Stück ins Nest, das nicht mitgezählt war. Beim Nachsehen fiel aber ein kleiner Fehler auf, den es seit L3a gibt: Wer schon im Nest stand, wenn Möwe oder Babydrache etwas brachten, bekam es erst, wenn er hinaus- und wieder hineinlief. Behoben in `hoard.gd`, und `harbor.gd` prüft es jetzt.
- Bär und Wolf warten vor Stadion und Tempel und kommen danach wieder mit.
- Hafenstadt, Steinzeit, Dorf, Burg, Schatzkammer, Zeitkapsel, Tipps, Tiere und Reisen laufen wie vorher.

**Asset-Liste:** 21 neue Einträge, Nr. 225 bis 245, jetzt 245 im Ganzen: die Bilder für Tempel und Stadion, dazu zum ersten Mal Musik und Geräusche der Antike. Nr. 149 und 150, bisher Platzhalter, zeigen jetzt die gebauten Zwischenbilder. `asset_bilder.pdf` hat dieselben Nummern.

**Mehrspieler:** Glocken, Gitter und Wächter gelten für alle; am Wettwerfen nimmt genau die Figur teil, die Herkules anspricht, die anderen sehen zu. Reif und Kristall gibt es einmal; ob jemand sie hat, fragt `LostItem` bei allen Figuren nach. Wer gewinnt, entscheidet nur der `ThrowingContest`. Zwei Spieler gegeneinander werfen zu lassen, wäre später ein kleiner Schritt.

**Prüfliste – Stadion und Tempel**, geliefert als `stadion_tempel_komplett.zip`

1. Godot schließen, `stadion_tempel_komplett.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen. Es enthält alles bisher Gelieferte. Godot öffnen, warten, bis die Bilder eingelesen sind; in „Ausgabe“ nichts Rotes.
2. Testkammer, F6: Pos1 schaltet alles frei. Oben in der Halle, rechts neben dem Hafenhof, durch den dunklen Durchgang in den Tempelhof. Auf einen Bronzeschild zielen: Zeigen Punkte den Weg, und fliegt der Stern genau dort entlang?
3. F5: die Antike bis zum Verdacht der Erfinderin spielen, Prüfliste L2a. Danach stehen Stadion und Tempel offen.
4. Stadion oben rechts: Herkules ansprechen und werfen. Ist er zu leicht, zu schwer? Nach wie vielen Runden gewinnst du? Stören die Krüge auf gute Art?
5. Nach dem Sieg mit dem Mausrad auf die Kunai wechseln und werfen.
6. Tempel über der Treppe: mit der Priesterin sprechen, hineingehen. Vorhalle: beide Glocken treffen. Versteht man ohne Hilfe, was zu tun ist?
7. Halle der Wächter: einmal mit der Glocke weglocken und vorbeigehen, einmal kämpfen. Kommt man hinter den Wächter?
8. Kammer der Eule: Glocke läuten, hinter der Mauer hinüber, mit E das Auge nehmen. Reicht die Zeit? Bleiben die Wächter danach stehen?
9. Reif und Kristall zur Erfinderin bringen. Danach ist die Zeitkapsel bereit.
10. Umsehen: Gefallen Räume und Texte? Ist es im Tempel zu dunkel oder zu hell?

## L2c – Antike, Teil 3: Die Überfahrt und der Zyklop (25.12.2026)

**Auftrag:** „Weiter“ – die Antwort des Nutzers auf „Schreib „weiter“, dann baue ich L2c: die Überfahrt und den Zyklopen“. Gebaut nach dem angenommenen Vorschlag, Punkte 6 bis 8 des Ablaufs, Tab „Level 2 – Antike“ im Plan-Dokument. L2a und L2b waren dabei noch nicht getestet und nicht hochgeladen. Damit ist die Antike einmal ganz spielbar.

**So läuft es**

1. **Die Brille ist fertig:** Für Reif und Kristall gibt die Erfinderin jetzt die Brille selbst, dazu 10 Münzen. Den Mittagsschlaf, die Zwischenlösung aus L2a, gibt es nicht mehr.
2. **Ein Boot am Seil.** Der Händler geht zum Kran. Sein Ruderboot hängt an einem alten Seil: Ein Shuriken lässt es nur schaukeln, ein Kunai schneidet es durch, und das Boot platscht ins Wasser. Wer das schon vorher getan hat, muss es nicht noch einmal tun. Daneben stehen ein Korb mit Kunai und ein Zeitanker, der von selbst Rückkehrpunkt wird.
3. **Die Überfahrt,** 48 Sekunden im Ruderboot. Felsbrocken schlagen ein, der rote Kreis zeigt, wo; etwa jeder dritte platscht daneben. Dreimal tauchen Tintenfische auf: Es blubbert, sie kommen hoch, blähen sich auf, spucken Tinte und tauchen ab. Der Händler rudert und ruft. Am Bug steht ein Korb mit Shuriken. Wer untergeht, erwacht am Steg und fährt noch einmal; wer drüben war, für den gibt es danach nur noch eine kurze Blende.
4. **Die Insel des Zyklopen,** ein eigener Raum: Steg, zwei Krabben, seine Schafe, ein Schild, ein Zeitanker, und oben zwischen Felsen sein Platz vor einer großen Höhle.
5. **Der Zyklop.** „HALT! Wer da?“ Er kommt aus seiner Höhle, ein Felsbrocken versperrt den Rückweg.
   - **Er sieht schlecht, aber er hört gut.** Er wirft dorthin, wo es laut war: Rennen, Dash, ein Aufschlag. Wer geht, ist für ihn nicht da – dann rät er. Ein Wurfstern an die Felswand lenkt den nächsten Brocken dorthin.
   - **Getroffen wird er nur, solange er schaut.** Nach jedem Wurf reißt er das Auge auf. Sonst prallt alles am Fell ab.
   - **Zwei Glocken** am Rand: Läutet eine, dreht er sich zu ihr, und Treffer in den Rücken zählen doppelt. Auf dieselbe fällt er erst nach zehn Sekunden wieder herein.
   - **Drei Runden.** Verletzt wird er nie, es kitzelt nur. Ist er genug gekitzelt, sitzt er benommen da, und mit E setzt man ihm die Brille auf. Zweimal schüttelt er sie ab, sie fliegt auf den Platz, und man muss sie wieder holen. Ab der zweiten Runde wirft er schneller und stampft auf, wenn man ihm zu nahe kommt, in der dritten wirft er zweimal hintereinander.
   - **Verliert man,** geht es am Zeitanker der Insel weiter. Gewonnene Runden bleiben gewonnen, und statt der ganzen Begrüßung sagt er nur einen Satz.
6. **Das Ende.** Beim dritten Mal bleibt die Brille sitzen. Er sieht Blumen, Krabben und einen Ninja mit zwei Augen – und draußen auf dem Meer: „Das sind ja SCHIFFE!“ Er wollte nur seine Schafe beschützen. Dafür gibt es einen Kiesel-Anhänger und 30 Münzen. Auf Wunsch wirft er einen in hohem Bogen in den Hof der Erfinderin; der Händler rudert auch zurück. Dann ist die Zeitkapsel bereit.
7. **Danach in der Stadt:** Kein Brocken fliegt mehr, ein Schiff segelt vor dem Strand auf und ab. Die Erfinderin hat alles durch ihr Fernrohr gesehen; während sie erzählt, blickt die Kamera hinüber, und dort winkt der Zyklop mit beiden Händen. Auch Händler, Fischer und Olivenfrau sagen etwas Neues.
8. **Geheim: Das Goldene Vlies.** Auf der Insel steht ein goldenes Schaf, dem schrecklich warm ist. Der Schmied im Mittelalter verkauft jetzt eine Schere für 8 Münzen. Wer mit ihr zurückkommt, bekommt das Vlies: 7 Rüstung, die beste bis dahin.

**Gebaut**

- **Seil und Last** `world/rope/`: `Rope` reißt ab einer Stärke, `HangingLoad` fällt, platscht und schwimmt. Dazu `components/state_cue/`: meldet einer Mission auch, was schon vorher geschehen ist.
- **Überfahrt** `world/sea_crossing/`: Das Boot steht, das Meer zieht vorbei. Der Fährmann `entities/npcs/ferryman/` ist der Händler; auf der Insel steht er noch einmal und rudert zurück.
- **Tintenfisch** `entities/enemies/octopus/`: 12 Leben, 5 Schaden, taucht nur an seinen Plätzen auf und ist nur oben zu treffen. Geschosse können jetzt einen Fleck hinterlassen (`impact` in `ProjectileSkin`).
- **Zyklop** `entities/enemies/cyclops/`: ein Gegner mit sieben eigenen Zuständen, aus Teilen gezeichnet, damit sein Auge überall hinsehen kann. Neu dafür: `BoulderStrike`, der rote Kreis unter einem Brocken; `world/shockwave/`, die Welle beim Aufstampfen; `components/kick_away/`, damit sich keine Wurfsterne unter ihm stapeln.
- **Regie** `world/cyclops_fight/`: Begrüßung, Runden, Brille, Ende. **Rückwurf** `world/throw_ride/`. **Anzeige** `ui/hud/boss_panel.tscn`, oben rechts, mit einem Einglas je Runde.
- **Räume:** `levels/antiquity/cyclops_island.tscn` „Insel des Zyklopen“, 384 × 448 Pixel, bei (1820, 800); `levels/antiquity/sea_crossing.tscn` „Auf See“ bei (2640, 1200).
- **Missionen:** `boat` und `cyclops`, beide Pflicht, dazu geheim `golden_fleece`. 28 statt 23 Tipps des Bären.
- **Testkammer:** „Inselhof“, `island_practice.tscn`, Eingang oben in der Halle, zwischen Dorf und Hafenhof: Kiste am Seil, Becken mit Tintenfisch, der ganze Kampf, eine Probefahrt.
- **Prüfskripte:** `play_cyclops.gd` spielt alles ab der fertigen Brille durch, mit `ganz` das ganze Level; `cyclops.gd` prüft die Teile einzeln.

**Beim Bau entschieden**

- **Der Kampf passt in einen Bildausschnitt.** Der Platz ist 19 × 8 Kacheln groß; die Kamera zeigt ihn immer in voller Höhe und folgt der Figur nur ein Stück zur Seite. Felsen am unteren Rand sind niedrig, damit kein roter Kreis dahinter verschwindet.
- **Der rote Kreis lügt nicht:** Getroffen wird genau, wer die Füße darin hat. Vom Wurf bis zum Aufschlag sind es 1,05 Sekunden.
- **Der Zyklop wirft nie auf die eigenen Füße** und nie über seinen Platz hinaus.
- **Die Brille ist ein Gegenstand** und kann verloren gehen, etwa bei einem Tod im Kampf. Dann liegt sie am Zeitanker der Insel.
- **Zurück mit dem Boot** steigt man am Strand neben dem Kran aus, nicht auf dem Steg: Dort ist auch für den Bären Platz.
- **Kein Schaden an ihm, keine Zahlen:** Statt Schadenszahlen steht „Hihi!“ über ihm.
- **Mittendrin lässt sich nicht speichern,** aber die erreichte Runde merkt sich der Spielstand.
- **Der Kiesel-Anhänger** gibt Geschossen 3 Schaden mehr und 1 Rüstung.
- **Das Vlies hat 7 Rüstung,** der Fellumhang 5. Die Schere kostet 8 Münzen, der Schmied verkauft sie einmal, und das Schaf behält sie.
- **Der Zyklop heißt Polly.** So steht es auf seinem Schild.
- **Nicht mehr gebraucht,** aber noch im Projekt: `world/town/boat_crane.tscn` mit seinem Bild und `data/dialogs/inventor_polish.tres`. Beide dürfen weg.
- Alle Texte sind ein Vorschlag von Claude. Der Zyklop ist aus Teilen des Pakets zusammengesetzt; Einglas, Boot, Meer, Höhle, Tinte, Wellen, Sterne, Schere, Vlies und Kiesel hat Claude gezeichnet.

**Nebenbei behoben,** gilt in allen Leveln

- **Der Bär und der Wolf blieben an Engstellen hängen** – zum ersten Mal auf dem Steg neben dem Kran. Sie liefen dort hin und her, und weil sie sich bewegten, galten sie nie als festgehängt. Jetzt zählt, ob sie vom Fleck kommen: nach 1,5 Sekunden springen sie neben die Figur. Ist dort kein Platz, warten sie, bis sie weitergeht.
- **Die Taste E verschwindet,** solange ein Gespräch oder ein anderes Fenster offen ist. Vorher stand sie manchem im Gesicht.

**So ändert man etwas**

- **Zyklop:** `data/enemies/cyclops.tres` – Listen mit einem Eintrag je Runde: `extra_health`, `listen_time`, `lift_time`, `look_time`, `throws`, `guess_near`; dazu `sharpness`, wie gut er hört, `turn_time`, `stomp_distance`, `dizzy_time`. Sein Leben in der ersten Runde steht in `cyclops_health.tres`.
- **Brocken:** Flugzeit in `data/world/boulder_hurled.tres`, Schaden und Größe des Kreises in `boulder_strike.tres`. **Welle:** `stomp_wave.tres`.
- **Überfahrt:** `data/world/sea_crossing.tres` – `duration`, `boulder_pause` am Anfang und am Ende, `deck_share`, `octopus_times`, `octopus_counts`. **Tintenfisch:** `data/enemies/octopus*.tres`.
- **Zahl der Runden,** Pausen, wie weit die Brille fliegt: `data/world/cyclops_fight.tres`.
- **Wie fest ein Seil ist:** `cut_damage` am Knoten `Rope`.

**Prüfungen** mit Godot für Linux, nicht beim Nutzer

- 1495 Dateien laden mit Warnungen als Fehler, 0 Fehler; alle 30 Szenen unter `levels/` starten; 503 Szenen verlieren beim Speichern nichts.
- Mit echten Tasten durchgespielt, `play_cyclops.gd`: vom Seil bis zur Zeitkapsel, mit `ganz` die ganze Antike ab der Landung, mit `sterben` samt einer Niederlage, mit `zurueck` im Boot nach Hause statt durch die Luft.
- **Prüf-Spieler, die ausweichen,** mit dem fertigen Code: Geübte schaffen den Kampf in 47 bis 88 Sekunden mit höchstens einem Treffer, fünf Läufe. Anfänger brauchen 90 bis 130 Sekunden und stecken bis zu zwei Treffer ein, sechs Läufe; einer davon verlor in Runde 2 und gewann im zweiten Anlauf. Nach der Überfahrt haben Geübte noch 60 bis 85 von 100 Leben, Anfänger 60 bis 80.
- Das ganze Level am Stück dauert für einen Prüf-Spieler, der den Weg kennt, 5½ bis 7 Minuten.
- **Beim Ansehen der Bilder gefunden** und behoben, was kein Prüflauf melden kann: Der winkende Zyklop war von nirgends zu sehen, der Ruf „Jetzt die Brille!“ stand ihm vor dem Gesicht, die Taste E stand in Gesprächen im Bild, die Figur schwebte beim Rückwurf über seinen Händen, nachts überstrahlten zwei Feuerschalen die Lücke.
- 201-mal je ein Teil weggelassen, einmal vor dem Start und einmal mitten im Spiel. Kein Absturz; eine Fehlermeldung gefunden und behoben, `KickAway` ohne sein Revier. Fehlt einer Figur mitten im Spiel ihr eigenes Bild, meldet `CharacterView` Fehler; das ist seit jeher so und kommt im Spiel nicht vor.
- Alter Spielstand aus L2b, Brille abgegeben, aber noch keine bekommen: `boat` beginnt beim Laden, und die Brille liegt am Zeitanker der Insel.
- Der Schmied schenkt erst das Schwert, dann verkauft er die Schere, genau einmal, auch nach dem Neuladen.
- Bär und Wolf warten am Strand, wenn man mit dem Boot fährt, und stehen nach Boot und Rückwurf neben der Figur.
- `cyclops.gd` schlug anfangs in jedem fünften Lauf fehl. Schuld war das Prüfskript: Das goldene Schaf läuft umher und war manchmal schon außer Reichweite. Danach sechzehnmal hintereinander ohne Fehler.
- Hafenstadt, Stadion, Tempel, Steinzeit, Dorf, Burg, Schatzkammer, Zeitkapsel, Tipps, Tiere und Reisen laufen wie vorher.

**Asset-Liste:** 18 neue Einträge, Nr. 246 bis 263, jetzt 263 im Ganzen: Zyklop, Höhle, Ruderboot, Meer, Tinte, Korb mit Kunai, geschorenes Schaf, drei Symbole, die Anzeige der Runden, dazu Musik und Geräusche. Angepasst sind Nr. 152, 207 und 221. `asset_bilder.pdf` hat dieselben Nummern.

**Mehrspieler:** Es fährt immer genau eine Figur übers Meer, und genau eine fliegt zurück; die anderen können ihr nachkommen. Tintenfische bestellt `SeaCrossing` beim `EnemySpawner`, Brocken entstehen nur an einer Stelle. Die Runden gelten für alle auf dem Platz, und wer dem Zyklopen die Brille aufsetzt, tut es für alle.

**Prüfliste – Überfahrt und Zyklop**, geliefert als `antike_komplett.zip`

1. Godot schließen, `antike_komplett.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen. Es enthält alles bisher Gelieferte. Godot öffnen, warten, bis die Bilder eingelesen sind; in „Ausgabe“ nichts Rotes.
2. Testkammer, F6, dann Pos1: oben in der Halle, zwischen Dorfhof und Hafenhof, durch den dunklen Durchgang in den Inselhof. Erst einen Shuriken, dann ein Kunai auf das Seil der Kiste werfen: Schneidet nur das Kunai es durch?
3. F5: die Antike bis zur fertigen Brille spielen, Prüflisten L2a und L2b. Beim Händler am Kran das Seil durchschneiden. Fällt das Boot ins Wasser, und steigt der Händler mit dir ein?
4. Überfahrt: Ist sie zu lang, zu leicht oder zu schwer? Siehst du die roten Kreise rechtzeitig?
5. Beim Zyklopen: Ist ohne Hilfe klar, dass er nach Gehör wirft und wann du ihn treffen kannst?
6. Eine Glocke läuten und ihn von hinten treffen.
7. Ist ihm schwindlig, mit E die Brille aufsetzen. Zweimal wirft er sie ab, dann holst du sie wieder.
8. Lass dich einmal besiegen: Geht es am Zeitanker der Insel mit derselben Runde weiter?
9. Danach mit E „Wirf mich in die Stadt!“ wählen und mit der Erfinderin sprechen: Winkt der Zyklop drüben?
10. Die Zeitkapsel ist bereit.
11. Mit dem Bären durch die Stadt und auf den Steg: Bleibt er irgendwo hängen?
12. Wer mag: im Mittelalter beim Schmied die Schere kaufen, 8 Münzen, und damit zum goldenen Schaf auf der Insel.

## Z2 – Werkbank, Händler und Heiltrank (25.12.2026)

**Auftrag:** „Weiter“ – die Antwort des Nutzers auf „Schreib „weiter“, dann baue ich Z2: Werkbank, Händler und Heiltrank in der Zeitkapsel“. Der Rahmen stand im angenommenen Vorschlag zur Antike, Abschnitt „Danach in der Zeitkapsel“. Preise, Fenster und Stufen hat Claude festgelegt. Alles ab G3 war dabei noch nicht getestet und nicht hochgeladen. Damit ist die Zeitkapsel komplett.

**So läuft es**

1. **Bis die Antike geschafft ist,** sieht die Zeitkapsel aus wie bisher: Tuch auf der Werkbank, Luke zu.
2. **Danach hängt ein Zettel am Tuch.** Das erste E zieht es weg, es segelt neben die Werkbank. Die Erfinderin hat ihr Zweitwerkzeug dagelassen. Dann geht das Fenster auf, ab dem nächsten Mal gleich mit E.
3. **An der Werkbank** stehen links alle Sachen, die sich verbessern lassen: was man trägt, was man dabeihat, was in der Lagerkiste liegt. Rechts zeigen zwei Karten „Jetzt“ und „Danach“, was besser wird, steht grün; darunter der Preis und wie viel davon da ist. E, Doppelklick oder der Knopf verbessert. Jedes Ding hat zwei Stufen, heißt dann „Schwert +1“ und wirkt sofort.
4. **Shuriken und Kunai** lassen sich schärfen. Das gilt für alle, auch für die aus dem Korb.
5. **In der Luke steht der Händler** aus der Hafenstadt. Beim ersten Mal schenkt er einen Heiltrank, danach öffnet E den Laden: oben die Waren mit Preisen, unten spricht er. Zu jeder Ware sagt er einen Satz.
6. **Drei besondere Stücke** gibt es je nur einmal, eins je Epoche: Bernstein, Wurfhandschuh, und nach dem Mittelalter das Katana. Hat er etwas Neues, steht eine Sprechblase über ihm, und der Bär zeigt hin.
7. **Heiltrank auf Q:** zwei Herzen in einer halben Sekunde, ohne stehen zu bleiben. Höchstens drei hat man dabei. Bei vollem Leben bleibt die Flasche zu, und der Platz im HUD blitzt rot. Er steht unten neben dem Geschoss, sobald man den ersten Trank hatte.
8. **Die Lagerkiste zahlt mit:** Münzen und Material müssen nicht erst herausgeholt werden.

**Preise im Laden**

| Ware | Preis | Wirkung |
| --- | --- | --- |
| Heiltrank | 5 | zwei Herzen |
| 10 Shuriken | 4 | |
| 5 Kunai | 4 | |
| 1 Bronze | 5 | für die Werkbank |
| 1 Wolle | 4 | für die Werkbank |
| Bernstein, einmal | 20 | Anhänger, 40 Ausdauer mehr |
| Wurfhandschuh, einmal | 25 | Fernkampf, jedes Geschoss 2 Schaden mehr |
| Katana, einmal, nach dem Mittelalter | 35 | Waffe, 10 Schaden, schlägt alle 0,25 statt 0,35 s |

**Stufen an der Werkbank,** je Stufe Münzen und Bronze (B) oder Wolle (W)

| Gegenstand | Stufe 1 | Stufe 2 | Bringt je Stufe |
| --- | --- | --- | --- |
| Shuriken, Kunai | 6 + 1 B | 14 + 2 B | Schaden +2, Kunai +3 |
| Schwert | 8 + 1 B | 16 + 3 B | Schaden +2 |
| Breitschwert | 8 + 2 B | 18 + 3 B | Schaden +3 |
| Katana | 10 + 2 B | 20 + 3 B | Schaden +2 |
| Bogen, Wurfhandschuh | 8 + 1 W | 16 + 2 W | Wurfschaden +1 |
| Fellumhang, Lederrüstung | 6 + 1 W | 14 + 2 W | Schutz +1 |
| Goldenes Vlies | 12 + 2 W | 24 + 3 W | Schutz +1 |
| Laterne | 6 + 1 B | 12 + 1 B | Licht +20 % |
| Kiesel-Anhänger | 8 + 1 W | 16 + 2 W | Wurfschaden +1, in Stufe 2 auch Schutz +1 |
| Wolfszahn | 10 + 1 W | 20 + 2 W | ein Herz |
| Rubin-Anhänger | 10 + 1 B | 20 + 2 B | ein Herz |
| Drachenschuppe | 14 + 2 B | 28 + 4 B | ein Herz |
| Bernstein | 8 + 1 B | 16 + 2 B | Ausdauer +20 |

**Gebaut**

- **Verbesserungen:** Baupläne in `upgrades/`, je Gegenstand eine Datei in `data/upgrades/`, der Baustein `components/upgrades/` an der Figur. Die Werte-Dateien der Gegenstände bleiben unverändert; gerechnet wird auf Kopien.
- **Werkbank** `world/workbench/`, Fenster `ui/menus/workbench_window/`.
- **Laden:** `entities/npcs/shop_keeper.gd` und `capsule_trader/`, Vorrat `data/trades/capsule_shop.tres`, Fenster `ui/menus/shop_window/`. Bezahlt wird in `trades/purse.gd`. Beide Fenster benutzen `ui/menus/item_grid/`.
- **Heiltrank:** `items/potion_data.gd`, Baustein `components/potion_belt/`, Anzeige `ui/hud/potion_slot.tscn`. Dazu können `Health` heilen und `Inventory` eine Obergrenze je Gegenstand.
- **Vorher und nachher:** `components/level_gate/` zeigt ein Ding erst, wenn ein Level abgeschlossen ist – oder nur bis dahin.
- **Gespräche:** Zettel der Erfinderin, erstes Gespräch und 20 Sprüche des Händlers. In der Hafenstadt erzählt die Erfinderin am Ende vom Werkzeug, und der Händler fragt nach einer freien Luke – „für einen Freund“.
- **Testkammer:** im Kapselraum stehen Werkbank und Laden, der Händler zeigt dort alles. Pos1 legt auch 60 Münzen, 10 Bronze, 10 Wolle und 3 Heiltränke hin.
- **Prüfskript** `workshop.gd`, `capsule.gd` angepasst.

**Beim Bau entschieden**

- **Eine Stufe gilt für die Sorte,** nicht für das einzelne Stück. So muss niemand geschärfte und stumpfe Kunai auseinanderhalten.
- **Der Händler kauft nichts an.** Sonst würde alles aus den Truhen zu Geld.
- **Er bleibt auch am Hafen.** Auf die Frage danach sagt er: „Der am Hafen? Das bin ich auch. Zeitreisen, du verstehst.“
- **Bronze und Wolle** gibt es auch zu kaufen, damit niemand für eine Stufe zurückreisen muss.
- **Die Preise** richten sich danach, was die Antike einbringt: Die Pflichtmissionen geben 40 Münzen, mit Truhen, Krabben, Schafen und dem Nest der Möwe sind es bis etwa 95. Das reicht beim ersten Besuch für ein besonderes Stück und zwei, drei Stufen.
- **Je besonderes Stück ein anderer Platz:** Anhänger, Fernkampf, Waffe.
- **Das Katana** hatte bisher die Werte der bloßen Hiebe. Es bekommt eigene: 10 Schaden, dafür schneller als alle anderen.
- **Trinken kostet keine Zeit,** danach sind 0,8 Sekunden Pause.
- **Ein zweites schnelles E** kauft nach einem besonderen Stück nicht das nächste mit.
- **Ohne Dialogfenster** öffnet der Händler gleich den Laden.
- Alle Texte sind ein Vorschlag von Claude. Werkbank, Tuch, Zettel, Luke, Bernstein, Handschuh, Sterne und Herzen hat Claude gezeichnet; der Heiltrank ist aus dem Paket.

**Nebenbei behoben,** gilt überall

- **Werte passen wieder ins Inventar:** Beim Kiesel-Anhänger ragte die Zeile seit L2c weit aus dem Fenster. Alle Fenster benutzen jetzt dieselben kurzen Wörter, „Schutz 5“ statt „5 Schaden weniger je Treffer“.
- **Im Inventar klebten die Wörter aneinander.** Die drei Zeilen unten haben jetzt die Schrift mit Wortabstand, wie alle anderen Fenster.
- `tools/refine_sprites.py` kennt auch Tränke.

**So ändert man etwas**

- **Preise, Waren, Sprüche:** `data/trades/capsule_shop.tres`. **Was eine Stufe kostet und bringt:** `data/upgrades/<gegenstand>.tres`.
- **Heiltrank:** wie viel er heilt und wie viele man trägt in `data/items/healing_potion.tres`, `heal` und `carry_limit`; Pause und Heilzeit in `data/player/potion_belt.tres`.
- **Ab wann es beides gibt:** `level_id` an den vier Knoten `LevelGate` in der Zeitkapsel.
- **Zählt die Lagerkiste mit?** `helps_to_pay` an der Kiste.

**Prüfungen** mit Godot für Linux, nicht beim Nutzer

- 1546 Dateien laden mit Warnungen als Fehler, 0 Fehler; alle 30 Szenen unter `levels/` starten; 511 Szenen verlieren beim Speichern nichts.
- `workshop.gd` prüft Werkbank, Laden und Trank mit echten Tasten und Mausklicks: vor und nach der Antike, Bezahlen aus Inventar und Kiste, volle Taschen, zu wenig Münzen, Obergrenze, Einmaliges, Doppelklick, Speichern und Laden, einen alten Spielstand ohne Stufen, Reise, Tod und Abbruch. 98 Prüfungen, ohne Fehler auch bei sechzehn und nach der letzten Änderung noch einmal acht Läufen hintereinander.
- 44-mal je ein Teil weggelassen – Fenster, Händler, Werkbank und ihre Teile, jeder Baustein der Figur –, kein Absturz. Dabei gefunden und behoben: Ohne Dialogfenster kam man nicht in den Laden.
- **Beim Ansehen der Bilder gefunden** und behoben: Zwei Lampen überstrahlten den Händler, der Knopf „Kaufen“ rutschte nach einem Kauf nach oben, die Münze war in den Zellen kaum zu erkennen, die Sprechblase verdeckte den halben Laden. Und das Tuch fiel nicht, es lag nach dem ersten E gleich als Häufchen da: Eine Animation, die schon auf ihrem letzten Bild steht, spielt Godot nicht von vorn. Das prüft `workshop.gd` jetzt mit.
- Jeder Spruch und jede Wertezeile ist gemessen und passt in ihr Feld.
- Das ZIP lief auf einem frischen Klon des Repos und über dem Stand von L2c, beides ohne Fehler.
- Steinzeit, ganze Antike, Dorf, Burg, Schatzkammer, Zeitkapsel, Rückreise, Tipps, Tiere und Reisen laufen wie vorher.

**Asset-Liste:** sieben neue Einträge, Nr. 264 bis 270, jetzt 270 im Ganzen: Fallendes Tuch, Bernstein, Wurfhandschuh, Stern und Pfeil der Werkbank, die Herzen beim Heilen, dazu zwei Töne. Nr. 116 Werkbank und 117 Laden in der Luke haben jetzt ein Zwischenbild, Nr. 113, 114 und 137 sind angepasst. `asset_bilder.pdf` ist neu gebaut, mit denselben Nummern.

**Mehrspieler:** Jeder hat sein eigenes Fenster und verbessert seine eigenen Sachen, auch zwei zugleich. Entschieden wird nur an einer Stelle: Verkauf beim Händler, Verbessern an der Werkbank, Bezahlen in `Purse`. Was es nur einmal gibt, bekommt, wer zuerst fragt. Der Trank liest die Absichten-Quelle der Figur, geht also auch für Mitspieler.

**Prüfliste – Werkbank, Händler und Heiltrank**, geliefert als `werkbank_komplett.zip`

1. Godot schließen, `werkbank_komplett.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen. Es enthält alles bisher Gelieferte. Godot öffnen, warten, bis die Bilder eingelesen sind; in „Ausgabe“ nichts Rotes.
2. Testkammer, F6, dann Pos1 – das gibt auch Münzen, Bronze, Wolle und drei Heiltränke. Oben in der Halle ganz rechts durch den dunklen Durchgang in den Kapselraum.
3. Werkbank links unten, E: Fällt das Tuch, und geht nach dem Zettel das Fenster auf? Etwas verbessern, mit E, mit Doppelklick und mit dem Knopf.
4. Händler oben, E: Heiltrank geschenkt? Danach etwas kaufen. Sind Preise und Stufen richtig, zu billig oder zu teuer?
5. Zurück in der Halle vom Schadensfeld treffen lassen, dann Q: Füllen sich zwei Herzen? Mit vollem Leben noch einmal Q: Die Flasche bleibt zu.
6. F5, leerer Platz: Steinzeit und Antike spielen – oder je mit Bild auf abschließen, dann fehlt aber der Bär. Nach der Steinzeit ist die Luke noch zu; nach der Antike hängt der Zettel am Tuch, und der Händler ist da.
7. Schwert verbessern und in ein altes Level reisen: Heißt es im Inventar „Schwert +1“, und schlägt es stärker?
8. Münzen und Bronze in die Lagerkiste legen, dann an der Werkbank bezahlen: Zählt es mit?
9. Spiel beenden, neu starten: Tuch weg, Stufen noch da, gekaufte Einzelstücke nicht mehr im Laden?
10. Gefallen die Sprüche des Händlers?

## L4 – Industriezeit: Vorschlag (26.12.2026)

**Auftrag:** „Dankeschön das ist perfekt… bitte mach weiter und überleg dir etwas für das Industriezeitalter… setze dann deinen Vorschlag schon in die Tat um (also beginne schon mit der Implementierung)“. Damit ist Z2 gelobt, aber noch nicht getestet, und Claude durfte gleich bauen, ohne auf ein Ja zu warten. Der Vorschlag steht mit Karte im Plan-Dokument, Tab „Level 4 – Industriezeit“; hier das Wichtigste.

**Handlung**

In einer Fabrikstadt ist es seit elf Tagen fünf vor sechs. Die Uhr am Fabrikturm steht, darum hat niemand Feierabend, und alle arbeiten weiter. Die Stadt liegt dort, wo im Mittelalter das Dorf war; auf dem Platz steht ein Denkmal für den Retter, seinen Bären und den befreiten Drachen.

1. **Die Stadt (L4a):** Landung am Güterbahnhof. Fritzi, das Zeitungsmädchen, wartet vor dem Fabriktor auf ihre Mama. Frau Funke baut einen Blitzhandschuh, ihr fehlen sechs Kupferspulen vom Schrottplatz. Damit ist der Stun frei, und das Fabriktor geht auf.
2. **Die Fabrik (L4b):** Packhalle mit Förderbändern, Kesselhaus mit Dampf und Fritzis Mama als Heizerin, Presswerk mit Wachrobotern, das Büro des eingeschlossenen Direktors. Der Schlüssel zum Uhrturm liegt in einem Tresor mit Zeitschloss, er öffnet um sechs – da hilft nur ein Blitz.
3. **Der Uhrturm (L4c):** zwischen großen Zahnrädern hinauf, bis hinter das Zifferblatt. Dort steht der Taktgeber, ein Roboter aus einer Standuhr. Kampf auf dem Zifferblatt in drei Runden: Zahlen leuchten auf, dann schlägt es dort ein; der Minutenzeiger fegt im Kreis; ein Stun hält beide an, seine Tür springt auf, dann zählen Treffer. Nach jeder Runde rückt die Uhr vor, 17:57, 17:59, 18:00.
4. **Ende:** Im größten Zahnrad wohnt eine Mäusefamilie. Der Taktgeber hat die Uhr angehalten, damit ihr nichts passiert, und konnte es niemandem erklären. Die Mäuse ziehen in Frau Funkes Straßenbahn, die Uhr schlägt sechs, alle haben Feierabend – auch er.

**Drei Regeln im ganzen Level:** Was stillsteht, tut dir nichts. Was stillsteht, hält nichts mehr fest. Förderbänder tragen alles, auch dich.

**Nebenmission:** Zeitungen austragen. **Geheim, „Fünfhundert Jahre“ (L4c):** Eine Eichel aus der Steinzeit zum Bauern im Mittelalter bringen, dann steht in der Stadt eine uralte Eiche – das erste Rätsel über drei Epochen.

## L4a – Industriezeit, Teil 1: Die Stadt (26.12.2026)

**Auftrag:** derselbe wie oben. Alles ab G3 war dabei noch nicht getestet und nicht hochgeladen.

**So läuft es**

1. **Landung** am Güterbahnhof (752, 866), neben einem Zug, der um sechs abfährt. Der Schaffner erzählt, seit wann das so ist; die Kamera blickt zu den schlafenden Fahrgästen.
2. **`find_fritzi`:** Fritzi ruft am Fabriktor (728, 384) ihr Extrablatt aus. Sie zeigt auf die Uhr, dann schickt sie einen zu Frau Funke.
3. **`copper`:** Frau Funke wohnt in einer Straßenbahn (210, 546). Sechs Kupferspulen liegen auf dem Schrottplatz. Ein **Magnetkran** fährt einem dort nach: Der Boden wird rot, eine knappe Sekunde später fällt Schrott, ein halbes Herz. Zwei **Kehrer** rempeln weg, wer ihnen in den Weg kommt; ein dritter fegt zwischen den Häusern. Am Eingang ist man sicher.
4. **Der Blitzhandschuh:** Für die Spulen gibt es den **Stun**, Taste 3.
5. **`first_spark`:** In ihrem Hof laufen Lüfter, Hammer und Zahnräder. Nur wer mitten dazwischen steht, hält alle drei zugleich an. Hinten steht eine **Ladesäule**, sie füllt die Energie sofort.
6. **`factory_gate`:** Zwei Pförtner-Roboter halten die Schranke. Stehen beide still, geht sie auf, Fritzi läuft hin und klemmt ihren Stapel Zeitungen hinein. Wer das vor den drei Maschinen schafft, muss nicht zurück in den Hof.
7. **Im Fabrikhof** kommt Fritzi nach. Die Tür zur Packhalle klemmt noch, hier geht es mit L4b weiter. Bis dahin ist die Zeitkapsel bereit.
8. **`newspapers`,** freiwillig: Kalle am Kiosk (646, 384) ist zu müde zum Laufen. Zehn Zeitungen, sechs Haustüren, 45 Sekunden – werfen wie ein Geschoss, vor die Matte oder an die Tür. Dafür 12 Münzen und seine Rollschuhe, einen Anhänger mit 60 Ausdauer. Danach geht es beliebig oft.
9. **Sonst:** Kommissar, Gärtner mit leerem Beet, Bäcker mit elf Tage alten Broten, Denkmal, Extrablatt am Bahnsteig, vier Truhen, zwei Zeitanker, sechs Statisten und eine Katze. Nachts brennen die Gaslaternen, und die Fenster leuchten.

**Werte**

| Was | Wert | Datei |
| --- | --- | --- |
| Stun | 30 Energie, 4 Kacheln rundum, 6 s Pause; Gegner 2 s, Maschinen und Pförtner 3 s | `data/abilities/stun.tres`, `time_factor` am `Stunnable` |
| Energie | lädt sich nach 1 s mit 4 je Sekunde von selbst auf – neu, in allen Leveln; Treffer bringen weiter 10 | `data/player/energy.tres` |
| Ladesäule | füllt ganz auf, danach 6 s leer | an der Säule |
| Magnetkran | Tempo 70, zielt 0,85 s, Kreis 16 Pixel, 10 Schaden | `data/world/magnet_crane.tres` |
| Kehrer | 24 Leben, 10 Schaden, stößt 2,5 Kacheln weg, sieht 5 Kacheln in 130°, lässt 2 Münzen fallen | `data/enemies/sweeper*.tres` |
| Zeitungen | 45 s, 6 Türen und 4 Stück Reserve, 130 Pixel weit | `data/world/paper_round.tres`, `data/items/newspaper.tres` |
| Rollschuhe | 60 Ausdauer mehr, an der Werkbank zweimal je 20 dazu | `data/items/roller_skates.tres`, `data/upgrades/` |

**Gebaut**

- **Karte:** ein Raum `factory_town` „Industriestadt“, 1280 × 928 Pixel, eigenes Kachel-Set `data/tiles/industrial_age.tres`: Kopfsteinpflaster, Platten, Backstein und Gras auf rußiger Erde. 48 Szenen für Häuser, Zug, Zäune und Kleinkram in `world/city/`.
- **Maschinen anhalten:** `world/machine/` für alles, was sich dreht oder stampft. `components/still_cue/` merkt, wenn mehrere Dinge zugleich stillstehen, und öffnet damit eine Tür oder meldet es einer Mission.
- **Magnetkran** `world/crane/`, **Ladesäule** `world/charge_post/`, **Zeitungsrunde** `world/paper_round/`, **Dunst** `world/smog/`, **Schranke** `world/door/gate_barrier.tscn`.
- **Figuren:** Fritzi, Frau Funke, Kalle, Schaffner, Kommissar, Gärtner, Bäcker in `entities/npcs/city/`, die Pförtner in `entities/npcs/porter/`, der Kehrer in `entities/enemies/sweeper/`.
- **Kleine Bausteine:** `speak_up` – ein NPC spricht einen von selbst an, sobald eine Mission so weit ist –, `step_view` – kurze Bildfolge an einer Tür –, `strip_view` – Zäune in beliebiger Länge –, `window_glow` – Fenster leuchten nachts.
- **Der Stun** zeigt jetzt einen Ring aus Blitzen, und um alles, was er trifft, zucken Funken, solange es stillsteht. Das gilt in allen Leveln.
- **Testkammer:** neuer Raum „Werkhof“, Durchgang oben in der Halle (408, 40), mit Maschinen, Kran, Kehrer, Pförtnern und drei Fußmatten.
- **Texte:** 82 Gesprächszeilen, 14 Tipps des Bären, alle ein Vorschlag von Claude.
- **Prüfskripte** `play_city.gd` und `city.gd`.

**Beim Bau entschieden**

- **Die Energie lädt sich jetzt auch von selbst auf.** Im Konzept füllt sie sich nur durch Treffer. In der Stadt gibt es aber kaum jemanden zum Schlagen, und nach drei Blitzen säße man fest. Gebraucht wird Energie erst seit diesem Level. Der Nutzer soll das bestätigen.
- **Der Kran tut nur ein halbes Herz weh.** Er trifft den, der stehen bleibt. Wer in Bewegung ist, den verfehlt er meist.
- **Kupfer ist nicht magnetisch** – darum liegen die Spulen noch da. Das erklärt Frau Funke.
- **Die Pförtner** sind umgefärbt, stahlblau mit roter Mütze, und Fritzi ist rot. In den Farben des Pakets sahen beide der grünen Spielfigur zu ähnlich.
- **Kalle ist neu.** Im Vorschlag kam der Auftrag für die Zeitungen von Fritzi, aber sie kann vom Tor nicht weg.
- **Wer beide Pförtner anhält,** bekommt „Der erste Funke“ gleich mit.
- **Lohn für die Zeitungen** sind die Rollschuhe; sie passen zu jemandem, der nicht mehr laufen mag.

**So ändert man etwas**

- **Kran, Zeitungen, Kehrer:** die Dateien in der Tabelle. Wo der Kran fährt: `yard_size` am `MagnetCrane`.
- **Eine Maschine mehr:** eine Szene aus `world/machine/` ins Level ziehen und beim `StillCue` unter `watched` eintragen.
- **Eine Tür mehr für Zeitungen:** `doormat.tscn` unter `PaperRound/Mats` legen.
- **Boden:** Kachel-Ebenen `Ground`, `Slabs`, `Paving`, `Details` mit dem Terrain-Pinsel. **Zäune:** `length` am Zaun.
- **Wie lange Dinge stillstehen:** `duration` in `stun.tres`, `time_factor` am Ding.

**Prüfungen** mit Godot für Linux, nicht beim Nutzer

- 1705 Dateien laden mit Warnungen als Fehler, 0 Fehler; alle 31 Szenen unter `levels/` starten; 582 Szenen verlieren beim Speichern nichts.
- `play_city.gd` spielt die Stadt mit echten Tasten durch, in drei Fassungen: alles samt Zeitungen, Leuten und Truhen in gut drei Minuten; gleich zu Frau Funke und das Tor vor den Maschinen; einmal auf dem Schrottplatz sterben. Der Prüf-Spieler bleibt dabei an jeder Spule stehen und sieht sich um. Die Zeitungen schafft er mit gut 30 Sekunden Rest.
- `city.gd` prüft 69 Punkte im Level – jeden Text und jeden Tipp auf seine Länge, Wege für Figur und Bär zu 30 Orten, dass man nicht hinter die Zäune kommt, Nacht, Neuladen, alle Tipps in der richtigen Reihenfolge – und 43 im Werkhof der Testkammer: Maschinen, Ladesäule, Kran, Kehrer, Pförtner, Zeitungen.
- 93-mal je ein Teil weggelassen und 60-mal mitten im Spiel: Dabei gefunden und behoben – verschwand ein Pförtner, während der andere stillstand, stürzte Godot ab.
- Bär und Wolf laufen überallhin mit, ohne zu springen, auch durchs Tor.
- **Beim Ansehen der Bilder gefunden** und behoben: Die Missionsliste verdeckte Fritzi am Tor, sie läuft jetzt auf die rechte Seite. Der Bäcker stand vor seiner eigenen Fußmatte und fing Zeitungen ab.
- **Fast überschrieben:** Die Pförtner hießen zuerst `Gatekeeper` wie die Torwache am Thronsaal und ersetzten deren Skript. Aufgefallen beim Lesen der Stand-Datei, jetzt heißen sie `Porter`.
- Das ZIP lief auf einem frischen Klon des Repos und über dem Stand von Z2, beides ohne Fehler.
- Steinzeit, ganze Antike, Dorf, Burg, Schatzkammer, Zeitkapsel, Werkbank, Rückreise, Tipps, Tiere und Reisen laufen wie vorher.

**Asset-Liste:** 34 neue Einträge, Nr. 271 bis 304, jetzt 304 im Ganzen; Nr. 153 bis 156 sind genauer. Fast alles in der Stadt ist gezeichnet und damit ein Zwischenbild, nur die Leute sind aus dem Paket. `asset_bilder.pdf` ist neu gebaut, mit denselben Nummern.

**Mehrspieler:** Zwei Figuren dürfen sich die Arbeit teilen, auch an den Pförtnern: Es zählt, was zugleich stillsteht, nicht wer es war. Der Kran nimmt die nächste Figur. Die Zeitungsrunde gehört dem, der sie angenommen hat. Entschieden wird je an einer Stelle: `StillCue`, `MagnetCrane`, `PaperRound`, `ChargePost`.

**Prüfliste – Industriezeit, Teil 1: Die Stadt**, geliefert als `industriestadt_komplett.zip`

1. Godot schließen, `industriestadt_komplett.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen. Es enthält alles bisher Gelieferte. Godot öffnen, warten, bis die Bilder eingelesen sind; in „Ausgabe“ nichts Rotes.
2. `levels/industrial_age/industrial_age.tscn` öffnen, F6. Gefällt die Stadt? N schaltet die Tageszeit weiter: Leuchten nachts Laternen und Fenster?
3. Fritzi am Fabriktor ansprechen, dann Frau Funke in der alten Straßenbahn.
4. Schrottplatz: sechs Kupferspulen. Kann man dem Kran ausweichen – zu leicht, zu schwer? Rempeln die Kehrer?
5. Zurück zu Frau Funke, dann Taste 3 im Hof: Bleiben alle drei Maschinen stehen, wenn man mitten dazwischen steht? E an der Säule: Ist die Kugel oben links wieder voll?
6. Fabriktor: Stun genau zwischen den Pförtnern. Geht die Schranke auf, und kommt Fritzi angelaufen?
7. In den Fabrikhof: Kommt sie nach? Hier ist Schluss, bis L4b fertig ist.
8. Kalle am Kiosk: Zeitungen austragen, Rechtsklick wirft. Reicht die Zeit, ist es zu leicht? Dafür braucht man den Fernkampf, sonst vorher Pos1.
9. Zurück in die Zeitkapsel: Schließt sie das Level ab?
10. Testkammer, F6: Oben in der Halle geht es in den Werkhof, dort steht jede Mechanik einzeln.
11. Passt es, dass sich die Energie jetzt langsam von selbst auflädt? Im Konzept kommt sie nur durch Treffer.
12. Gefallen die Texte?

## L4b – Industriezeit, Teil 2: Die Fabrik (26.12.2026)

**Auftrag:** „weiter“ – damit der nächste Schritt aus dem Vorschlag, den der Nutzer schon am 26.12.2026 zur Umsetzung freigegeben hatte. Alles ab G3 war dabei noch nicht getestet und nicht hochgeladen.

**So läuft es**

1. **Im Fabrikhof** steht seit der Schranke auch das Tor der Packhalle offen. Fritzi erzählt von ihrer Mama im Kesselhaus. Dessen Tor geht nur von innen auf, aber ein Band mit Kohle fährt hinüber.
2. **Packhalle.** Der Direktor schimpft durch den Lautsprecher. **Band 1:** vorn aufspringen, hinten herunter, bevor die Klappe RETOUREN kommt; wer sitzen bleibt, landet als Retoure am Eingang. Nur auf diesem Weg kommt man an den Fundsachen mit einer Truhe vorbei.
3. **Band 2** läuft einem mit roten Pfeilen entgegen. Der Packer verrät den Trick: Steht der Motor daneben still, steht auch das Band.
4. **Band 3** fährt im Kreis, darüber ein Stempel. Er tut nicht weh, schickt aber zurück. Man hält ihn an oder passt ihn ab. In der Mitte steht eine Truhe.
5. **Band 4** nimmt einen mit der Kohle ins **Kesselhaus** mit. Dort zischt Dampf aus drei Düsen im Takt, die vierte macht nie Pause – da hilft nur der Stun. Eine Ladesäule steht davor.
6. **`find_mother`:** Fritzis Mama schaufelt Kohle. Vor sechs darf sie nicht gehen, sagt der Direktor. Sie gibt einem ihre Stechkarte und ein Brot für Fritzi. Ein Hebel öffnet das Tor zum Hof, für immer.
7. **`lunch`,** freiwillig: das Brot zu Fritzi, dafür 8 Münzen von ihrem Zeitungsgeld.
8. **`director`:** Die Karte in die Stechuhr unten rechts in der Packhalle, dann geht das Rolltor auf. Im **Presswerk** ein Gang mit drei Pressen, ein Lager mit zwei Wachrobotern, dann Band 5 unter drei weiteren Pressen hindurch in den Vorraum.
9. **Das Zeitschloss** an der Bürotür: Sein Zeiger läuft. Wer ihn genau auf der Sechs anhält, ist drin. Ein Hebel im Vorraum öffnet die Abkürzung zurück zum Eingang.
10. **Der Direktor** glaubt nur der Uhr. Dass sie steht, geht ihm erst im Gespräch auf. Der Schlüssel zum Uhrturm liegt im Tresor.
11. **`tower_key`:** Neun Uhren im Büro stehen auf fünf vor sechs, nur die am Tresor läuft noch. Punkt sechs anhalten, der Schlüssel springt heraus. Danach ist die Zeitkapsel bereit. Der Uhrturm selbst klemmt noch, er kommt mit L4c.

**Werte**

| Was | Wert | Datei |
| --- | --- | --- |
| Förderband | 60 Pixel je Sekunde, mit roten Pfeilen 125; die Figur läuft 80 | `data/world/conveyor.tres`, `conveyor_fast.tres` |
| Pakete | alle 2,6 s eins, höchstens 4; ein Hieb macht sie kaputt | `data/world/parcel_line.tres` |
| Dampf | 1,5 s Ruhe, 0,7 s Vorwarnung, 1,1 s Dampf; 10 Schaden, stößt zurück | `data/world/steam_vent.tres` |
| Presse | 1,2 s oben, 0,5 s Vorwarnung; 20 Schaden, Robotern 60 | `data/world/press.tres` |
| Stempel | 1,4 s oben; kein Schaden, aber zurück an den Eingang | `data/world/stamp.tres` |
| Wachroboter | 30 Leben, sieht 6 Kacheln in 100°, Nieten mit 10 Schaden, 3 Münzen | `data/enemies/watch_robot*.tres` |
| Zeitschloss | eine Runde in 5 s, am Tresor in 3,2 s; grün ist er gut 0,7 s und 0,4 s lang. Nach jedem Fehlversuch langsamer | `data/world/time_lock_door.tres`, `time_lock_safe.tres` |
| Beute | Truhen je 10 Münzen und ein Heiltrank, Tresor 11 Münzen, eine für jeden Tag | `data/loot/factory_chest.tres`, `office_safe.tres` |

**Gebaut**

- **Vier Räume** in `levels/industrial_age/`: `packing_hall` 528 × 504, `boiler_house` 400 × 360, `press_hall` 560 × 304, `office` 304 × 208, dazu neun Durchgänge. Begleiter warten im Hof. In jedem Raum außer dem Büro steht ein Zeitanker.
- **Mechaniken**, zuerst in der Testkammer: `world/conveyor/`, `world/parcel/`, `world/steam_vent/`, `world/press/`, `world/time_lock/`, der Wachroboter in `entities/enemies/watch_robot/`. Neuer Raum „Werkhalle“, Eingang im Werkhof bei (648, 402).
- **`world/factory/`:** 23 Szenen für Kessel, Möbel, Türen und Stechuhr. Die Hallen im Hof haben jetzt Tore, die aufgehen.
- **Kleine Bausteine:** `send_back` schickt jemanden zurück, `turn_back` lässt einen NPC nach dem Gespräch weiterarbeiten. `DialogStage` kennt neu `HAND_IN`: Fritzi fragt nach dem Brot, egal, was sie sonst zu sagen hat, aber nur, bis sie es hat.
- **Figuren:** Fritzis Mama, der Direktor, der Packer, zwei Lautsprecher.
- **Texte:** 54 neue Gesprächszeilen und 13 Tipps des Bären, alle ein Vorschlag von Claude. Fritzi und Frau Funke sagen nach dem Tor etwas anderes als in L4a.
- **Prüfskripte** `play_factory.gd` und `factory.gd`.

**Beim Bau entschieden**

- **Die Stechkarte kommt von Mama.** Der Vorschlag sagt nicht, wie man ins Presswerk kommt. So hat der Weg über das Kesselhaus einen Grund, und „Karte bitte!“ geht weiter.
- **Der Direktor ist eingeschlossen,** wie im Vorschlag: Seine Tür hat selbst ein Zeitschloss, auch von innen. Dort übt man ohne Druck, was am Tresor schneller gehen muss.
- **Retouren tun nicht weh.** Wer daneben springt, verliert Zeit, kein Leben – und findet die Fundsachen.
- **Kein Endgegner:** Der kommt mit dem Taktgeber in L4c.
- **Uhr und Tresor hängen rechts.** Zuerst waren sie links, dort verdeckt die Missionsliste, wie der Tresor aufgeht. Darum sind auch drei Ziele in der Liste kürzer.

**So ändert man etwas**

- **Bänder, Dampf, Pressen, Zeitschlösser:** die Dateien in der Tabelle; Takt gegeneinander mit `start_offset` am Ding.
- **Ein Band länger oder andersherum:** `length` und `direction` am Band, die Lücken im Geländer mit `gaps_back` und `gaps_front`.
- **Räume:** Türen, Möbel und Maschinen lassen sich im 2D-Editor verschieben. Die Wände sind gemalt: Wer sie ändern will, ändert Bild und Rechtecke unter `Walls`.
- **Texte:** `data/dialogs/`, Dateien mit `mother_`, `director_`, `packer`, `speaker_`, `fritzi_`.

**Prüfungen** mit Godot für Linux, nicht beim Nutzer

- 1829 Dateien laden mit Warnungen als Fehler, 0 Fehler; alle 36 Szenen unter `levels/` starten; 636 Szenen verlieren beim Speichern nichts.
- `play_factory.gd` spielt die Fabrik mit echten Tasten durch: alles samt Retoure, Truhen, Brot und Hebeln in gut drei Minuten; ohne Umwege; einmal sterben und am Zeitanker weiter. Mit Bedenkzeit wie ein Mensch lief es viermal hintereinander ohne Fehler, je zweieinhalb Minuten, denn wo die Pakete liegen, ist Zufall.
- `factory.gd` prüft 96 Punkte im Level – jeden Text und Tipp auf seine Länge, dass jeder Raum dicht ist, alle neun Durchgänge, die Fundstellen verlorener Dinge, Neuladen – und 37 in der Werkhalle: Band, Pakete, Stempel, Dampf, Presse, Zeitschloss, Wachroboter.
- 147-mal je ein Teil weggelassen und 84-mal mitten im Spiel: Es stürzt nichts ab. Fehlt ein Zeitschloss, ein Band oder die Stechuhr, kommt man dort nicht weiter; das sagt eine Warnung.
- **Im Prüflauf gefunden** und behoben: Fritzi stand im Hof genau im Weg zur Packhalle. Der Motor versperrte den Fuß von Band 2. Zwei Dampfdüsen ohne Pause schubsten die Figur vor der Truhe hin und her, siebenmal getroffen. Fritzi fragte noch nach dem Brot, als sie es schon gegessen hatte.
- **Erst auf den Bildern gesehen:** Uhr und Tresor lagen unter der Missionsliste, das Regal verdeckte den Schlüssel. Büro und Vorraum sind darum gespiegelt.
- Das Level lädt in 0,26 s, auf Claudes Rechner.
- **Nebenbei gefunden, in der Antike (L2c):** Wer im Kampf zwei Sekunden hinter dem Zyklopen stand, vor seiner Höhle, beendete ihn. Der Streifen gehörte nicht zu seinem Platz, jetzt reicht der bis an die Wand; `cyclops.gd` läuft ihn ab. Aufgefallen, weil einer von vielen Läufen in diesem Kampf hängen blieb. Warum genau, ist nicht geklärt: In 84 Wiederholungen – 43 ganze Läufe, 41 reine Kämpfe – kam es nicht wieder. Seither hat jede Runde in `play_cyclops.gd` eine Grenze von vier Minuten und sagt dann, wer wo steht.
- Das ZIP lief auf einem frischen Klon des Repos und über dem Stand von L4a, beides ohne Fehler.
- Stadt, Steinzeit, ganze Antike, Dorf, Burg, Schatzkammer, Zeitkapsel, Werkbank, Rückreise, Tipps, Tiere und Reisen laufen wie vorher.

**Asset-Liste:** 29 neue Einträge, Nr. 305 bis 333, jetzt 333 im Ganzen; Nr. 154 bis 156 sind genauer. Nur der Packer ist unverändert aus dem Paket, Wachroboter, Mama und Direktor sind umgefärbt und ergänzt. `asset_bilder.pdf` ist neu gebaut, mit denselben Nummern.

**Mehrspieler:** Bänder, Dampf, Pressen und Stempel wirken auf jede Figur einzeln, `SendBack` schickt nur die zurück, die es erwischt hat. Den Motor kann einer anhalten, während der andere läuft. Tore, Stechuhr und Zeitschlösser gelten für alle. Die Pakete legt je Band eine Stelle nach, `ParcelLine`.

**Prüfliste – Industriezeit, Teil 2: Die Fabrik**, geliefert als `fabrik_komplett.zip`

1. Godot schließen, `fabrik_komplett.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen. Es enthält alles bisher Gelieferte. Godot öffnen, warten, bis die Bilder eingelesen sind; in „Ausgabe“ nichts Rotes.
2. `levels/industrial_age/industrial_age.tscn` öffnen, F6, bis durchs Fabriktor spielen wie bei L4a. Steht im Hof rechts das Tor der Packhalle offen?
3. Band 1: vorn aufspringen, vor der Klappe RETOUREN herunter. Auch einmal sitzen bleiben: Landet man bei den Fundsachen?
4. Band 2 läuft einem entgegen: den Motor daneben mit Taste 3 anhalten, dann hinauf. Reichen drei Sekunden?
5. Band 3 fährt im Kreis: am Stempel vorbei, anhalten oder abpassen. Ist es lustig oder ärgerlich, wenn er einen zurückschickt?
6. Band 4: mit der Kohle ins Kesselhaus. Sieht man früh genug, wann der Dampf kommt?
7. Fritzis Mama gibt Stechkarte und Brot. Öffnet der Hebel das Tor zum Hof, und freut sich Fritzi über das Brot?
8. Die Karte in die Stechuhr unten rechts in der Packhalle, dann ins Presswerk: Sind Pressen und Wachroboter zu leicht, zu schwer?
9. Zeitschloss an der Bürotür, danach am Tresor: Merkt man ohne Hilfe, dass man den Zeiger auf der Sechs anhalten muss? Ist er am Tresor zu schnell?
10. Mit dem Turmschlüssel zurück in die Zeitkapsel: Schließt sie das Level ab? Der Uhrturm klemmt noch, er kommt mit L4c.
11. Testkammer, F6: Im Werkhof geht es unten rechts in die Werkhalle, dort steht jede Mechanik einzeln.
12. Gefallen die Texte?

## L4c – Industriezeit, Teil 3: Uhrturm und Taktgeber (26.12.2026)

**Auftrag:** „weiter“ – der letzte Teil aus dem Vorschlag, den der Nutzer am 26.12.2026 zur Umsetzung freigegeben hatte. Alles ab G3 war dabei noch nicht getestet und nicht hochgeladen. Damit ist Level 4 einmal ganz spielbar.

**So läuft es**

1. **Der Schlüssel** aus dem Tresor des Direktors passt in die Tür des Uhrturms (816, 236). Frau Funke verrät vorher, wie man den Taktgeber aufbekommt; hören muss man es nicht.
2. **Uhrturm, `clock_tower`:** Unter einem ist es dunkel und tief. Das große Rad trägt einen im Kreis hinüber. Ein Pendel schwingt quer über den Steg, dann eine Ladesäule, dann drei Räder, die ineinandergreifen und gegeneinander laufen, dann zwei Pendel hintereinander. Wer hinunterfällt, verliert ein halbes Herz und steht wieder dort, wo er zuletzt festen Boden hatte. Eine Insel mit einer Truhe erreicht man nur mit dem Dash.
3. **Oben auf dem Absatz:** eine Taube, die nichts sagt, ein winziges Schild – „Bitte leise! Hier schlafen Kinder. Fünf Stück.“ –, ein Zeitanker direkt vor der Treppe und ein Hebel für den Aufzug nach unten.
4. **Mutteruhr:** Am Boden liegt ein Zifferblatt, groß wie ein Platz. Betritt man es, schließt sich das Gitter bei der Sechs. Der **Taktgeber** kann nur Tick und Tack sagen.
5. **Der Kampf, drei Runden:** Bei „Tick“ leuchten Felder auf, bei „Tack“ schlägt es dort ein. Der Minutenzeiger fegt im Kreis. Sein Gehäuse lässt nichts durch; ein **Stun** aus der Nähe hält alles an, seine Tür springt auf, und drei Sekunden lang zählen Treffer. Runde 2 bringt jedes zweite Feld und einen Zeiger, der umkehrt. Runde 3 bringt ein halbes Zifferblatt, einen Schlag rundum und den Stundenzeiger dazu.
6. **Dazwischen** rückt die Uhr vor, 17:57 und 17:59, und im größten Zahnrad piepst es. Er erschrickt jedes Mal.
7. **Sechs Uhr:** Es schlägt, und endlich darf der **Kuckuck** aus seinem Dach. Er erklärt alles: Im größten Zahnrad wohnen Mäuse, und wenn es sich dreht, sind sie platt. Die sieben Mäuse stellen sich vor, der Taktgeber lächelt und schenkt einem seine **Taschenuhr**.
8. **`mice`, Umzug mit sieben Mäusen:** Sie laufen im Gänsemarsch hinter der Figur her, auch durch Türen und im Aufzug, bis zur alten Straßenbahn auf Frau Funkes Hof. Danach wohnen sie dort im Fenster.
9. **Feierabend:** Alle Uhren der Stadt rücken auf sechs, es schlägt sechsmal, es wird Abend. Aus den Hallen strömen die Arbeiter, Mama umarmt Fritzi, der Direktor rennt an ihnen vorbei – er musste elf Tage lang –, und auf dem Platz fliegen Zeitungen. Danach ist die Zeitkapsel bereit.
10. **Nach sechs** steht in der Stadt alles anders: Der Taktgeber sitzt mit dem Kuckuck auf der Bank am Platz, Mama steht bei Fritzi, die Schornsteine rauchen nicht mehr, die Uhren laufen, und fast jeder hat etwas Neues zu sagen.
11. **Geheim, `five_hundred_years`:** Der Gärtner erzählt von dem Baum, der ihm im Rundbeet fehlt. Seitdem liegt in der Steinzeit unter der großen Eiche (207, 209) eine **Eichel**. Im Mittelalter hat der Bauer dafür ein leeres Beet (236, 640). Reist man danach wieder in die Industriezeit, steht im Rundbeet eine fünfhundert Jahre alte Eiche mit einer Schaukel. Der Gärtner darunter hat aus einem Ast den **Bogen** geschnitzt, dazu gibt es 12 Pfeile.

**Werte**

| Was | Wert | Datei |
| --- | --- | --- |
| Abgrund | 10 Schaden, 0,09 s Gnade am Rand, solange der Dash läuft, fällt niemand | `data/world/pit.tres` |
| Zahnräder | das große dreht 40 Grad je Sekunde, die mittleren 60, das kleine 80 | `data/world/gear_wheel.tres` |
| Pendel | 2,6 s hin und her, 52 Pixel nach jeder Seite, 10 Schaden und ein Schubs; die beiden oben 2,4 s und 40 Pixel | `data/world/pendulum.tres`, `pendulum_short.tres` |
| Taktgeber | 72, 96 und 120 Leben je Runde; ein Feld leuchtet 1,35, 1,2 und 1,1 s, ein halbes Zifferblatt 0,3 s länger; 3, 4 und 5 Felder | `data/enemies/timekeeper.tres`, `timekeeper_health.tres` |
| Einschlag | 20 Schaden; es zählen die Füße, am Rand eines Felds sind 7 Pixel Spielraum | `data/world/clock_dial.tres` |
| Zeiger | 10 Schaden; eine Runde in 9,5, 8 und 7 s, der kleine in 13 s | `data/world/clock_hand.tres`, `timekeeper.tres` |
| Ablauf des Kampfs | Uhrzeiten, Pausen, Blick der Kamera | `data/world/timekeeper_fight.tres` |
| Feierabend | sechs Schläge, die Szene dauert gut 18 s | `data/world/closing_time.tres` |
| Taschenuhr | 40 Energie mehr, je Stufe an der Werkbank noch 15 für 10 und 20 Münzen und Bronze | `data/items/pocket_watch.tres`, `data/upgrades/pocket_watch.tres` |
| Lohn | Taschenuhr, 25 Münzen für den Umzug, 10 Münzen und ein Heiltrank in der Truhe | `data/loot/mission_*.tres`, `tower_chest.tres` |

**Gebaut**

- **Zwei Räume** in `levels/industrial_age/`: `clock_tower` 336 × 724 bei (3220, 0) und `master_clock` 336 × 352 bei (3800, 0), dazu sechs Durchgänge. Begleiter warten im Hof.
- **Mechaniken**, zuerst in der Testkammer: `world/pit/`, `world/gear_wheel/`, `world/pendulum/`, `world/clock_dial/` mit Zifferblatt und Zeigern, der Taktgeber in `entities/enemies/timekeeper/`. Neuer Raum „Uhrwerk“, Eingang unten in der Werkhalle bei (580, 460).
- **Regie:** `world/timekeeper_fight/` für den Kampf, `world/closing_time/` für den Feierabend, `entities/creatures/mouse_family/` für den Gänsemarsch, `world/town_clock/` für alle Zeiger der Stadt.
- **Kleine Bausteine:** `flag_mark` und `flag_gate` setzen einen Merker fürs ganze Spiel und zeigen ein Ding, sobald er gesetzt ist; `talk_cue` beginnt ein Gespräch, wenn an einem Ding etwas geschieht.
- **Texte:** 67 neue Gesprächszeilen und 7 Tipps des Bären, alle ein Vorschlag von Claude.
- **Prüfskripte** `play_clock_tower.gd`, `clock_tower.gd`, `play_oak.gd` und `play_industrial_age.gd`, das die drei Teile der Industriezeit hintereinander spielt.

**An Vorhandenem geändert,** weil es anders nicht ging

- `Equipment` und `Supply` kennen mehr Energie durch Ausrüstung, `UpgradeStep` und die Werkbank auch – das brauchte die Taschenuhr.
- `LootSpawner` legt Beute nie in einen Abgrund, `Leftover` lässt Geworfenes dort verschwinden.
- `DayNightClock` hört auf `day_phase_requested`: So wird es zum Feierabend Abend.
- `BossPanel` kann für einen Gegner eigene Rundenzeichen zeigen, hier kleine Uhren.
- `MissionPanel` macht jetzt Platz, solange ein großer Kampf, ein Wettkampf oder ein gelenkter Blick läuft. Das gilt auch beim Zyklopen, beim Wettwerfen, auf der Überfahrt und bei der Befreiung der Drachenmutter.
- Uhrturm, Bahnhof und Platzuhr haben in ihren Bildern keine Zeiger mehr; die malt `TownClock`.
- Neun Figuren der Stadt und der Fabrik haben neue Gesprächsstufen für danach. Eine Zeile von Kalle wäre nach sechs falsch gewesen und ist jetzt zeitlos.

**Beim Bau entschieden**

- **Der Kuckuck erklärt es.** Im Vorschlag stand nur, dass der Taktgeber niemandem etwas sagen kann. Ein Kuckuck, der nur zur vollen Stunde heraus darf, macht daraus einen Witz: Er selbst hat die Uhr fünf Minuten vorher angehalten.
- **Der Abgrund ist nie tödlich gemeint:** Ein halbes Herz, und man steht wieder am Rand. Zurück kommt man nie an eine Stelle, über die ein Pendel schwingt.
- **Gewonnene Runden bleiben gewonnen,** auch nach dem Tod. Der Zeitanker steht direkt vor der Treppe, und statt der Begrüßung kommt nur ein Satz.
- **Die Füße zählen.** Wer sie gerade aus dem Licht hat, dem geschieht nichts, auch wenn sein Bild noch hineinragt.
- **Die letzte Runde ist etwas milder als zuerst gebaut:** Ein geschickter Prüf-Spieler verlor im Kampf ein bis fünf Herzen, jetzt keins bis zwei.
- **Kein großer Schriftzug beim Schlagen:** „DONG!“ steht als kleines Bild neben der Uhr, sonst verdeckt es sein Gesicht.
- **Die Kapsel wartet bis zum Feierabend.** In L4b war sie schon nach dem Turmschlüssel bereit; das war nur, solange es den Turm nicht gab.

**So ändert man etwas**

- **Kampf zu schwer oder zu leicht:** `data/enemies/timekeeper.tres`, `tick_time` für die Zeit bis zum Einschlag, `pause_time` für die Pause danach, `tunes` für das, was er der Reihe nach schlägt. Je Runde ein Eintrag.
- **Wo es hinuntergeht:** im Raum unter `Pit/Holes` die Vielecke verschieben.
- **Ein Zahnrad anders:** `clockwise` beim ersten Rad einer Reihe, `driver` ist das Rad davor; die Zähne passen, wenn der Abstand der Mitten die Summe der Radien ist und `start_angle` stimmt.
- **Wer beim Feierabend mitspielt:** im Level unter `City/ClosingTime` die Figuren in `Cast`, ihre Wege in `Walks`.
- **Texte:** `data/dialogs/`, Dateien mit `timekeeper_` und alle, die auf `_six` enden.

**Prüfungen** mit Godot für Linux, nicht beim Nutzer

- 1956 Dateien laden mit Warnungen als Fehler, 0 Fehler; alle 39 Szenen unter `levels/` starten; 670 Szenen verlieren beim Speichern nichts.
- `play_clock_tower.gd` spielt den Turm mit echten Tasten durch, vom Schlüssel bis zur bereiten Zeitkapsel: alles samt Insel, Aufzug und jedem Gespräch nach sechs in gut drei Minuten; ohne Umwege; einmal sterben und am Zeitanker weiter.
- `play_industrial_age.gd` spielt Level 4 am Stück, von der Landung bis zurück zur Zeitkapsel, mit einem Inventar und einer Uhr: ohne Umwege in sechs Minuten, mit allen Nebenwegen in neun. Ein Mensch braucht deutlich länger.
- **Der Kampf, zwanzigmal gespielt:** Flink gewinnt der Prüf-Spieler zehn von zehn und verliert im Schnitt ein halbes Herz, langsam reagierend neun von zehn und verliert gut zwei Herzen. Eine Runde dauert 15 bis 40 s.
- `play_oak.gd` spielt die geheime Mission über vier Reisen: Gärtner, Eichel, Beet, Eiche.
- `clock_tower.gd` prüft 54 Punkte im Level – jeden Text und Tipp auf seine Länge, dass jeder Boden trägt und es daneben hinuntergeht, dass die Zähne ineinandergreifen, alle sechs Durchgänge, Sturz mit letztem Leben, Runden nach dem Tod, dreimal Neuladen – und 40 im Uhrwerk der Testkammer.
- 137-mal je ein Teil weggelassen und 67-mal mitten im Spiel: Es stürzt nichts ab. Ohne Zahnräder, Schloss oder Regie kommt man an dieser Stelle nicht weiter.
- **Im Prüflauf gefunden** und behoben: Wer von einem Pendel gestoßen wurde, stand danach wieder genau darunter. Fehlte mitten im Kampf das Zifferblatt, stürzte Godot ab. Nach dem Neuladen liefen die Mäuse weiter mit, obwohl sie schon ein Zuhause hatten, und es wurde nie Feierabend. Beute fiel in den Abgrund.
- **Erst beim letzten Durchgang gefunden:** Der Editor hätte beim Speichern des Levels 78 Teile weggeworfen – alle Vielecke der Abgründe, die Figuren und Wege des Feierabends, die Plätze der Mäuse. Fünf Szenen fehlte dafür eine Zeile. Der Prüflauf meldet so etwas jetzt als Fehler.
- **Erst auf den Bildern gesehen:** Das Gitter verdeckte die Sechs, die großen Uhrzeiten und „DONG!“ sein Gesicht.
- Das ZIP lief auf einem frischen Klon des Repos und über dem Stand von L4b, beides ohne Fehler.
- Stadt, Fabrik, Steinzeit, ganze Antike, Dorf, Burg, Schatzkammer, Zeitkapsel, Werkbank, Rückreise, Tipps, Tiere und Reisen laufen wie vorher.

**Asset-Liste:** 31 neue Einträge, Nr. 334 bis 364, jetzt 364 im Ganzen; Nr. 156 ist genauer, bei drei Uhren steht jetzt, dass die Zeiger nicht ins Bild gehören. Mäuse-Eltern und Fritzis Mama sind aus dem Paket umgefärbt, die alte Eiche ist das Bild des Nutzers. `asset_bilder.pdf` ist neu gebaut, mit denselben Nummern.

**Mehrspieler:** Abgrund, Pendel, Zahnräder, Felder und Zeiger wirken auf jede Figur einzeln. Der Taktgeber zielt auf jede und lässt neben jeder ein Feld frei; den Blitz kann einer werfen, während der andere zuschlägt. Runden, Ende und Feierabend entscheidet je ein Knoten. Die Mäuse laufen einer Figur nach, ist sie fort, der nächsten.

**Prüfliste – Industriezeit, Teil 3: Uhrturm und Taktgeber**, geliefert als `uhrturm_komplett.zip`

1. Godot schließen, `uhrturm_komplett.zip` nach `E:\GitHub\TT` entpacken, vorhandene Dateien ersetzen. Es enthält alles bisher Gelieferte. Godot öffnen, warten, bis die Bilder eingelesen sind; in „Ausgabe“ nichts Rotes.
2. `levels/industrial_age/industrial_age.tscn` öffnen, F6, bis zum Turmschlüssel spielen wie bei L4b. Öffnet er die Tür des Uhrturms?
3. Zahnräder: Trägt einen das große Rad hinüber? Auch einmal hinunterfallen: Steht man mit einem halben Herzen weniger wieder am Rand?
4. Pendel: Sieht man, wann der Weg frei ist? Zur Insel mit der Truhe kommt man nur mit dem Dash.
5. Oben stehen Zeitanker, Taube und ein winziges Schild. Öffnet der Hebel den Aufzug nach unten?
6. Taktgeber: Versteht man ohne Hilfe, dass nur ein Blitz mit Taste 3 seine Tür öffnet?
7. Ist der Kampf zu leicht, zu schwer? Vor allem die dritte Runde mit beiden Zeigern.
8. Einmal im Kampf sterben: Geht es am Zeitanker mit derselben Runde weiter?
9. Sechs Uhr: Ist die Szene mit Kuckuck und Mäusen lustig oder zu lang?
10. Die Mäuse laufen hinter einem her bis zu Frau Funke, auch durch Türen und im Aufzug. Gefällt der Feierabend danach?
11. Noch einmal durch die Stadt: Mama bei Fritzi, der Direktor am Bahnhof, der Taktgeber auf der Bank. Ist die Zeitkapsel jetzt bereit?
12. Geheim: mit dem Gärtner am leeren Beet sprechen, die Eichel unter der großen Eiche der Steinzeit holen, dem Bauern im Mittelalter bringen. Steht danach die alte Eiche in der Stadt?
13. Die Missionsliste verschwindet jetzt in großen Kämpfen, beim Wettwerfen und in Szenen, in allen Leveln. Passt das?
14. Testkammer, F6: Unten in der Werkhalle geht es ins Uhrwerk mit Zahnrädern, Pendel und dem ganzen Kampf.
15. Gefallen die Texte?

## Laptop – Container für Claude Code (27.12.2026)

Claude arbeitet seitdem auch auf dem Laptop direkt im Projektordner: mit Claude Code in VS Code, abgeschottet in einem Docker-Container. Gespielt und getestet wird weiter im Godot-Editor auf dem Laptop selbst. Der Schritt kam nach dem Admin-Modus und steht nur davor, damit die Prüfliste für alles ganz unten bleibt.

**Gebaut,** im Repo seit `c3ab97a`

- **Container** in `.devcontainer/`: VS Code öffnet ihn mit „Dev Containers: Reopen in Container“. Von den Dateien des Laptops ist darin nur der Projektordner zu sehen. Er bringt Godot 4.7.2 für die Prüfläufe mit, `xvfb` für Bilder ohne Bildschirm und Python für `tools/`. Anmeldung, Einstellungen und Gespräche liegen im Volume `timetraveller-claude` und bleiben, wenn man ihn neu baut.
- **`CLAUDE.md`:** die Anweisungen für die Arbeit im Ordner. Sie gilt statt der Stellen in der Stand-Datei, die für Chats ohne Zugriff gedacht sind: ZIP liefern, Repo klonen, Godot herunterladen.
- **Freigaben** in `.claude/settings.json`: Prüfläufe über `in_kopie.sh` laufen ohne Rückfrage, ein Commit nur nach Rückfrage. Gesperrt sind `git push` und Änderungen an `project.godot` und am Paket unter `assets/ninja_adventure/`.
- **`docs/pruefung/in_kopie.sh`:** gleicht den Ordner in eine Kopie unter `~/.cache/timetraveller-pruefung` ab und startet dort `pruefen.sh` mit denselben Angaben. Denn `pruefen.sh` legt eine `override.cfg` an und löscht Spielstände; so bleiben Ordner und Spielstände des Nutzers unberührt. Zwei Läufe zugleich lässt das Skript nicht zu.

**Neue Godot-Fassung:** im `Dockerfile` `GODOT_VERSION` und `GODOT_SHA512` ändern, dann „Dev Containers: Rebuild Container“.

**`project.godot`:** Im Repo lag seit M1 die alte Fassung, seit `f4e15d7` die richtige: Hauptszene `res://levels/boot/boot.tscn`, „Snap 2D Transforms to Pixel“ an, Ebenennamen 8 `water` und 9 `companion`.

**Prüfungen** im Container, am Stand von `c3ab97a`

- `import` ohne Fehler, `laden` 1964 Dateien und 0 Fehler, `speichern` 672 Szenen ohne Verlust, `level` 39 Szenen gestartet und 0 Fehler – dieselben Zahlen wie beim Admin-Modus.
- `level` zeigt vier gelbe Warnungen, zweimal „keine Überfahrt gewählt“ und zweimal „kein Ziel gewählt“. Harmlos: Sie kommen nur, wenn Insel und Überfahrt einzeln starten; beides setzt erst das Level oder die Testkammer.
- Nicht gelaufen sind die Abläufe zum Durchspielen, `play_*.gd`, und Bilder mit `BILD=1`.

## Wettwerfen – 30 Sekunden und Abzug (27.12.2026)

Auch dieser Schritt kam nach dem Admin-Modus und steht nur davor, damit die Prüfliste für alles ganz unten bleibt.

**Auftrag,** wörtlich:

> Antike, Wettwerfen gegen Herkules:
> - Dauer nur noch 30 Sekunden statt 60.
> - Wirft der Spieler daneben, verliert er einen Punkt. Sonst kann man einfach Würfe spammen.
>   - Nie unter 0 Punkte.
>   - Einen Krug zu zerbrechen zählt nicht als daneben.
>   - Bei Gleichstand am Ende (nächster Treffer entscheidet) gibt es keinen Abzug.
>   - Der Abzug soll kurz sichtbar sein, zum Beispiel als rotes „-1“.
> - Pass goldene Scheibe, Krüge und Herkules an die kürzere Zeit an, damit es fair bleibt.
> - Herkules soll die neue Regel vorher kurz erklären.

**Gebaut**

- **Danebenwerfen kostet einen Punkt,** nie unter null. Dort, wo der Wurf endet, steigt eine rote „-1“ auf, 0,9 s lang; endet er außerhalb des Bildes, steht sie am Rand. Bei null Punkten erscheint nichts, denn es geht nichts verloren.
- **Nichts kosten:** ein Krug, alles vor dem „Los!“, alles bei Gleichstand am Ende und Würfe, die noch fliegen, wenn die Zeit um ist.
- **Herkules erklärt die Regel** in der Einladung. Wer schon gewonnen hat, hört sie vor der Runde zum Spaß in einem Halbsatz.
- **Ein Krug zerbricht jetzt mit einem Wurf.** So stand es seit L2b im Archiv, gebraucht wurden aber zwei Shuriken: Der Krug hatte 10 Leben, ein Shuriken macht 6 Schaden.

**Wie es gebaut ist**

- `MissWatch` (`world/contest/miss_watch.gd`), Kind des `ThrowingContest`, begleitet jedes Geschoss der Figur bis zum Ende seines Flugs. Traf es bis dahin weder Scheibe noch Krug, meldet er `missed`. Den Abzug entscheidet nur der `ThrowingContest` und meldet ihn mit `penalized`.
- `MissMark` (`world/contest/miss_mark.gd`) zeigt die Zahl und entscheidet nichts.
- Löscht man `MissWatch`, kostet Danebenwerfen nichts; ohne `MissMark` fehlt nur die Zahl. Beides geht auch mitten im Spiel.

**Werte** in `data/world/contest.tres`

| Wert | bisher | jetzt |
| --- | --- | --- |
| `duration`, Dauer | 60 s | 30 s |
| `miss_points`, Abzug je Fehlwurf | – | 1 |
| `down_time`, so lange liegt eine Scheibe | 2,4 s | 3,2 s |
| `throw_pause`, Pause des Herkules | 1,7 s | 2,1 s |
| `behind_factor` und `ahead_factor`, Pause bei Rückstand und Vorsprung | mal 0,65 und 1,6 | mal 0,7 und 1,0 |
| `boast_lead` und `boast_time`, Angeben | ab 4 Punkten, 2,2 s | ab 5 Punkten, 1,0 s |
| `ease_per_loss` und `ease_max`, Nachlassen je Niederlage | 30 %, höchstens 100 % | 20 %, höchstens 80 % |
| `jug_limit`, Krüge zugleich | 3 | 2 |
| `golden_time`, so lange bleibt die goldene Scheibe | 5 s | 4 s |

Die goldene Scheibe kommt nach 13 Sekunden, also etwa zur Hälfte; trifft man sie gleich, kurz vor Schluss noch einmal. Krüge fliegen weiter ab der Hälfte.

**So oft gewinnen die Prüf-Spieler,** gemessen mit dem neuen `contest.gd` im Tempelhof:

| Prüf-Spieler | alte Regel, 60 s | neue Regel, 30 s |
| --- | --- | --- |
| wirft blind, so schnell es geht | 12 von 12 | 5 von 42 |
| ganz neu, zögert lange und zielt schlecht | 1 von 8 | 2 von 21 |
| Anfänger | 5 von 12 | 19 von 42 |
| mittel | 11 von 12 | 27 von 28 |
| gut | 12 von 12 | 14 von 14 |
| ganz neu, nach zwei Niederlagen | – | 6 von 14 |
| ganz neu, nach vier Niederlagen | 8 von 8 | 10 von 14 |
| wirft blind, nach zwei Niederlagen | – | 5 von 28 |

- Der Verdacht des Nutzers stimmte: Blindes Werfen gewann jede Runde, bei nur 39 % Treffern. In L2b fiel es nicht auf, weil kein Prüf-Spieler so warf.
- Nur die Zeit zu halbieren, hätte nicht gereicht: Mit den alten Werten von Herkules gewann Blindwerfen auch mit Abzug noch 6 von 16 Runden. Am meisten half, dass Scheiben länger liegen – dann trifft ein blinder Wurf seltener.
- Der Preis dafür: Wer ganz neu ist, hat es nach mehreren Niederlagen etwas schwerer als bisher, weil Herkules nicht mehr so stark nachlässt. Sonst hätte Blindwerfen nach zwei Niederlagen fast jede zweite Runde gewonnen.

**Entscheidungen von Claude**

- Schnappt Herkules eine Scheibe weg, während dein Wurf schon zu ihr fliegt, kostet das nichts; ebenso, wenn die goldene Scheibe gerade verschwindet. Auf eine Scheibe zu werfen, die schon liegt, kostet einen Punkt.
- Herkules selbst verliert keine Punkte und gibt damit an.
- Alle Zahlen in der Tabelle außer der Dauer und dem Abzug, dazu die Texte.

**Prüfungen** im Container, nicht beim Nutzer

- `import` ohne Fehler, `laden` 1967 Dateien und 0 Fehler, `speichern` 672 Szenen ohne Verlust, `level` 39 Szenen und 0 Fehler, dazu die vier bekannten gelben Warnungen.
- `temple.gd` in der Testkammer und in der Antike, 0 Fehler. Neu darin: jede Regel oben einzeln, die „-1“ in acht Richtungen ganz im Bild und unter der Punktetafel, beide Knoten mitten im Spiel und vor dem Start gelöscht. Mit der Angabe `wettwerfen` läuft in der Testkammer nur das Wettwerfen.
- Gegenprobe: Ohne die Ausnahme für weggeschnappte Scheiben und ohne die Grenze bei null meldet `temple.gd` 7 und 10 Fehler.
- `play_temple.gd` mit echten Tasten in der Antike, einmal zuerst das Stadion, einmal zuerst der Tempel, 0 Fehler. `harbor.gd` und `cyclops.gd` in Testkammer und Antike, 0 Fehler.
- Bilder aus dem Stadion bei Tag und Nacht angesehen: Die „-1“ ist gut zu lesen.

**Dateien:** neu `world/contest/miss_watch.gd`, `world/contest/miss_mark.gd`, `data/destructibles/contest_jug_health.tres`, `docs/pruefung/contest.gd`; geändert `throwing_contest.gd`, `throwing_contest.tscn`, `contest_settings.gd` und `contest_jug.tscn` in `world/contest/`, `data/world/contest.tres`, `hercules_invite.tres` und `hercules_rematch.tres` in `data/dialogs/`, in `docs/pruefung/` `temple.gd`, `play_temple.gd` und `pruefen.sh`.

**Mehrspieler:** `MissWatch` begleitet nur die Würfe der Figur, die gerade antritt. Den Abzug entscheidet wie alle Punkte der `ThrowingContest`.

**Prüfliste:** D1 in der Prüfliste für alles, unten, ist angepasst. Schnell zu testen ist es auch in der Testkammer, im Tempelhof.

## Mittelweg der Grafik und Prompts (27.12.2026)

Auch dieser und der nächste Schritt stehen vor dem Admin-Modus, damit die Prüfliste für alles ganz unten bleibt.

**Auftrag,** wörtlich: „alles klar zu den grafiken bitte (die neuen Grafiken von mir passen nicht so zum SPiel, ich denke aber trotzdem dass man theoretisch einen guten mittelweg schaffen kann. Bitte gehe nochmal zu den Assets und welche noch benötigt werden und fertige prompts an mit denen man (die fehlenden Assets theoretisch mit KI erstellen lassen kann)“

**Woran es lag:** Die Natur-Bilder hatten je Bild eine andere Pixelgröße, weiche Verläufe mit bis zu 32 Tönen und teils keinen Rand. Alles aus dem Paket hat eine Pixelgröße, 3 bis 5 Töne je Material und einen dunklen Rand.

**Der Mittelweg:** Formen und Einzelheiten bleiben die des Nutzers. Dazu kommen vom Spiel eine Pixelgröße für alles – 2 Bildpunkte sind 1 Pixel der Welt –, wenige Töne in harten Stufen, der Rand `#141b1b`, die Farben des Pakets und Licht von links oben.

**Gebaut**

- Alle 26 Bilder in `assets/nature/` neu gerechnet, jeder gemalte Pixel 5 × 5 Bildpunkte. Bäume, Büsche, Farn, Stumpf und großer Stein sind so groß wie vorher, Kleines ist etwas größer, damit man es erkennt. Die Kollisionen sind gleich geblieben.
- Die vier leeren Blumen-Bilder nach der blauen Blume gezeichnet, `flower_patch` hat jetzt vier Farben. Neue Szenen: `flower_purple_single`, `flower_red_single`, `flower_yellow_single`, `flowers`.
- `tools/fit_images.py` macht aus einem Bild der Bild-KI fertige Bilder: Hintergrund weg, Bogen zerlegen, Größe und Platz des vorhandenen Bilds, Farben, Rand. Was wohin gehört, steht in `ai_art/jobs.json`.
- **44 Prompts** für alles, was in der Asset-Liste Bilder braucht: https://claude.ai/artifact/Ascd7nszEpcS43KS96ofkz, mit Stil-Bild und Vorlagen aus `ai_art/`.

## Neue Bilder vom Nutzer (28.12.2026)

**Auftrag,** wörtlich: „Ich habe was hochgeladen. Bitte update dann die ARt“. Im Repo lagen 16 Bögen in `assets/art_new/`, gemacht mit den Prompts von oben. Stil und Anordnung stimmten bei allen.

**Gebaut**

- **Die 16 Bögen sind im Spiel,** 67 Einzelbilder in 62 Dateien, dazu sechs kleine Symbole fürs Inventar. Welcher Bogen wozu wurde, steht im Grafik-Katalog unter „Bilder des Nutzers aus der Bild-KI“.
- **Ohne Umbau,** weil Name, Größe und Platz gleich sind: Burg außen, Burghof, Küche, Thronsaal, Keller, Goldhaufen, Dorfbrunnen, Steg, Beet, Getreide, Höhlenzeichen.
- **Neu eingebaut:**
  - Höhleneingang, ein Bild statt zwanzig Steinen; das dunkle Feld des Durchgangs davor ist aus.
  - Furt mit sieben Trittsteinen, Schilf mit Kolben an Fluss, See und Bach, Ameisenhaufen, Bienenstock, Dornen.
  - Ein zweiter Laubbaum: 47 von 118 in der Steinzeit, 47 von 118 im Dorf. Der Baum des Affen blieb.
  - Fundstücke in der Steinzeit unter `Clearing/Nature/Finds`: drei Stämme, ein Fell am Lager, Schädel und Knochen vor der Höhle und beim Wolf. Nur die Stämme sind fest.
  - Die uralte Eiche der Industriestadt mit der Schaukel an ihrem Ast. Das Rundbeet ist unter ihren Wurzeln nicht mehr zu sehen.
  - Honigwabe, Sense, Königssuppe, Beeren, Gewürz und Lederrüstung, im Inventar und am Boden. Die Suppe steht jetzt auch beim König auf dem Tisch.
  - Das Titelbild hinter Hauptmenü, Spielständen und Optionen. Die einzelne Zeitkapsel dort ist weg, sie ist im Bild. Das Menü steht 28 Pixel weiter links, damit es sie nicht verdeckt.
- **Angepasst** an die neuen Formen: Fußflächen von Herd, Küchentisch, Gewürzregal und Statue, die Flammen im Herd und an den Fackeln.
- **Von Claude ergänzt:** eine leere Wäscheleine zur neuen vollen, `castle/laundry_kids_empty.png`. Sonst hätte die Leine ihre Pfosten gewechselt, sobald man die Kleider nimmt.
- **`fit_images.py`** liest jetzt `assets/art_new/`, kennt die Namen des Nutzers (`Furt`, `titelbild`, `waldboden`, `cave_entrance`, `6_small_items`), kommt mit Dingen zurecht, die an den Bildrand stoßen, nimmt rosa Schimmer weg und lässt jeden Pixel stehen, wenn die Bild-KI schon in Spielgröße gemalt hat.

**Entscheidungen von Claude:** wo die Fundstücke liegen, welche Bäume getauscht sind, Dornen und Bienenstock ein Viertel größer als vorher, weil man auf 16 Pixeln nichts mehr erkannte; der Dampf der Suppe ist weggelassen, er war rosa.

**Die Dateien des Nutzers** bleiben in `assets/art_new/` liegen, wie er sie hochgeladen hat. Auch die mit `.png` sind in Wahrheit JPEG; deshalb übergeht Godot den Ordner (`.gdignore`), sonst meldete der Import Fehler.

**Prüfungen** mit Godot für Linux, nicht beim Nutzer

- `import` ohne Fehler, `laden` 1980 Dateien und 0 Fehler, `speichern` 685 Szenen ohne Verlust, `level` 39 Szenen gestartet mit den vier bekannten gelben Warnungen.
- Durchgespielt ohne Fehler: `play_stone_age.gd`, `play_village.gd`, `play_castle.gd`, `play_treasury.gd`, `play_city.gd`; dazu `castle.gd`, `treasury.gd`, `village.gd`, `animals.gd`, `hints.gd`, `senses.gd`, `temple.gd` in der Testkammer, `admin.gd` und `travel.gd`.
- `play_oak.gd` lief dreimal, zweimal ohne Fehler. Einmal besiegte das Wildschwein den Prüf-Spieler, der ihm nicht ausweicht. Mit den Bildern hat das nichts zu tun: Über dieselbe Wiese kam er im alten Stand in 29 von 30 Läufen, im neuen in 28 von 30.
- Titelbild, Fundstücke, Furt, Dornen, Höhleneingang und die Bilder von Ameisenhaufen und Bienenstock mitten im Spiel gelöscht: Nichts stürzt ab.
- Bilder aus Steinzeit, Höhle, Dorf, Burghof, Küche, Thronsaal, Keller, Schatzkammer, Wachstube, Industriestadt, Inventar und Hauptmenü angesehen, die meisten neben dem alten Stand.

**Mehrspieler:** nur Bilder und Fußflächen, nichts entscheidet hier etwas.

**Prüfliste:** Q1 bis Q8 in der Prüfliste für alles, unten. **Ergebnis,** 28.12.2026: „passt alles“ – bestanden, damit gilt auch der Mittelweg.

## L5 – Zukunft: Vorschlag (28.12.2026)

**Auftrag,** wörtlich: „passt alles... erstelle das konzept für die Zukunft und gib noch mehr sachen zum erstellen also klein oder groß“. Der Vorschlag steht mit Skizzen und Karte im Plan-Dokument, Tab „Level 5 – Zukunft“; hier das Wichtigste. Gebaut wird er erst nach dem Ja des Nutzers.

**Ergebnis,** 28.12.2026: „okay zukunft passt erstmal das Grundgerüst, ich würde es später zu einem anderen Zeitpunkt gerne weitermachen“ – angenommen und zurückgestellt. Offen bleibt, ob der Zeitreisende aus dieser Stadt kommt. Kommt vorher die Samuraizeit dazu, braucht das Museum einen fünften Saal, und Einladungen und Andenken je eins mehr.

**Handlung**

Dieselbe Stadt wie im Mittelalter und in der Industriezeit, dreihundert Jahre später. Hier ist jeder ein Ninja, weil alle so sein wollen wie der auf dem alten Denkmal. Niemand ist zu sehen: Seit hundert Tagen spielen alle Verstecken. Gesucht wird von Argus, einem gutmütigen Roboter, so groß wie ein Haus. Wer gewinnt, wählt das nächste Spiel, und er gewinnt immer.

1. **Die Stadt (L5a):** Landung in einer Bucht, in die die Kapsel genau passt, auf dem Schild steht „Reserviert für den Zeitreisenden“. Nova in der Mülltonne erklärt das Spiel. Professor Flimmer hat seiner Katze Schrödinger die Tarnkappe aufgesetzt und findet beide nicht mehr: Spuren sind ein Haufen Kirschblüten mit Ohren, nasse Pfoten, eine Socke, die spazieren geht. Danach ist die Unsichtbarkeit frei.
2. **Das Museum (L5b):** Seine Tür schließt sich, sobald sie jemanden sieht. Vier Säle, einer je alter Epoche, jeder mit der Fähigkeit von damals; der Audioguide weiß alles falsch. Im letzten Saal die Blitzstiefel von Turbo, der Schildkröte. Alarm, die Schnelligkeit ist frei, Flucht in 40 Sekunden durch alle Säle.
3. **Dächer, Argus und das Ende (L5c):** Platten brechen weg, Drohnen kreisen. Dann das letzte Spiel, drei Runden: Zählt er, zählen Treffer, er verzählt sich. Sucht er, hilft nur ein Versteck, Unsichtbarkeit oder Tempo. Zum Schluss ein Wettlauf zum Denkmal, dem Freimal. Danach darf er sich einmal selbst verstecken: hinter einer Laterne, im Teich, mitten auf dem Platz mit den Händen vor dem Auge. Fest und Abspann.

**Drei Regeln in der ganzen Stadt:** Zählt Argus – 20 s –, darfst du rennen; sucht er – 40 s –, musst du weg sein. Wer gefunden wird, steht wieder am letzten Startfeld. Wer gewinnt, wählt das nächste Spiel.

**Neben:** zwölf Ninjas in zwölf Verstecken, dafür die Suchlinse; Mama friert im Kühlschrank, dafür der Schlüssel zum eigenen Zimmer mit einem Andenken je gelöstem Geheimnis; ein Rennen gegen Hase 2.0 um den Kehrstern. **Geheim:** vier Einladungen in die alten Epochen, dann sind beim nächsten Fest alle da.

**Das Ende der ganzen Geschichte, zu entscheiden:** Der Zeitreisende stammt aus dieser Stadt. Im allerersten Spiel hatte er das beste Versteck, eine Zeitkapsel, und drückte den falschen Knopf. Der neue Prolog zählt darum hinauf bis hundert. Lehnt der Nutzer das ab, ist Nova nur ein Mädchen aus der Stadt.

**Neu zu bauen, jedes zuerst in der Testkammer:** Wechsel von Zählen und Suchen, Lichtkegel, Lichtschranken, schnelle Tore, Platten, die wegbrechen, Statuen, die sich nur bewegen, wenn man wegsieht, Fänger, Argus. Schon da: beide Fähigkeiten, Verstecke, Wachen, die zurückbringen, Abprallen, Förderbänder, Abgrund, Uhr für Wettspiele, Merker über Epochen hinweg.

## Mehr zum Selbermachen: 57 neue Prompts (28.12.2026)

Zweiter Teil desselben Auftrags. Auf der Prompt-Seite stehen jetzt 101 Prompts, 16 erledigt, 85 offen: 45 kleine und 40 große, mit Filter nach Größe und Level und einer Liste „Womit anfangen“.

- **30 für die Zukunft:** Argus in sechs Haltungen und im Lauf, Häuser, Turm, Museum, Labor, Schwebebahn, Böden, Verstecke, Straße, Park, Dächer, Leute, Gegner, Gegenstände, Fest, Zimmer, Andenken. Vorlagen sind Skizzen von Claude.
- **9 ganze Bilder:** drei für den Prolog, eins je Epoche für die Ankunft, das Schlussbild. Prolog und Reise zeigen heute nur Schrift oder Schwarz; der Einbau ist noch zu bauen.
- **18 für die alten Level,** was bisher als zu heikel galt: Bär, Wildschwein, Affe, Schaf, Möwe und Taube, König, Taktgeber, 15 Porträts, Häuser und Fabrik, Stadion, Zeitkapsel innen, Zeitraum, Zeichen der Epochen, Symbole der Fähigkeiten.

**Werkzeug `fit_images.py`,** drei Ergänzungen: Porträts auf einem gemeinsamen Bogen trennt es an den Stegen aus Magenta; der Zeitraum (`sky`) behält seine Sterne und setzt sich weich fort; ein Pixelraster gilt nur, wenn es die Mehrheit der Dinge eines Bogens zeigt – vorher hielt es die Pfosten einer Haltestelle für Pixel.

**Asset-Liste:** 32 neue Einträge, Nr. 365 bis 396; Nr. 157 bis 160 sind jetzt Böden, Wände, Ninjas und Statue; Nr. 148, Prolog, genauer.

**Prüfungen,** nicht beim Nutzer: Die 16 fertigen Bögen ergeben mit dem neuen Werkzeug Bildpunkt für Bildpunkt dasselbe wie vorher. Alle 57 neuen Aufträge mit künstlichen Bögen durchgerechnet, jedes Ding landet in seiner Datei. Seite im Browser geprüft: Filter, Suche, Kopieren, hell, dunkel, Handy.

## Samuraizeit: Vorschlag (28.12.2026)

**Auftrag,** wörtlich: „okay zukunft passt erstmal das Grundgerüst, ich würde es später zu einem anderen Zeitpunkt gerne weitermachen. Zu einer anderen Zeitepoche und zwar Samurei / Asien: Ich möchte das du folgendes für die ERstellung des Levels beachtest: * es soll realistisch sein also am Zeitgeschehen: * ich schlage vor ein großer Tempel und Umgebung des Tempels (Tempel bzw. Kloster) * viele verschiedene und sag mir hier was wir alles brauchen * zu Missionen auf jedenfall etwas mit Nahkampf (z.b. Katana) und Shuriken / Kunai“

Der Vorschlag steht mit Karte, Skizzen, Quellen und der Bedarfsliste im Plan-Dokument, Tab „Samuraizeit“; hier das Wichtigste und was beim Nachsehen im Code herauskam. Gebaut wird erst auf das „weiter“ des Nutzers.

**Das Ereignis ist echt.** Am 21. Juni 1582 stürzt General Akechi Mitsuhide in Kyoto seinen Herrn Oda Nobunaga. Dessen Verbündeter Tokugawa Ieyasu ist mit nur 34 Leuten in Sakai und flieht durch die Berge von Iga nach Hause, unter ihnen Hattori Hanzo. Eine Nacht soll er in einem Tempel in Tsuge geschlafen haben. Erfunden sind das Kloster Kumodera, der Rote Samurai und alle Gespräche. Zu jeder Behauptung steht im Tab eine Quelle.

**Handlung**

1. **Das Kloster bei Tag (J1):** Die Zeitkapsel landet im frisch geharkten Steingarten, du harkst ihn neu, ohne in die eigenen Linien zu treten; Abt Unkai: „Sechzehn. Passt.“ Weil dich jeder ansieht, hilfst du Bäuerin Oto beim Reispflanzen und bekommst blaue Arbeitskleidung. Im Teehaus sitzt Herr Take mit 34 Trägern, die nichts tragen; er leiht dir sein Katana. Meisterin Suzu bringt dir in der Schwertschule die Parade bei: Strohmatten schneiden, dreimal abwehren, dann gegen ihre Schüler Ichi, Ni und San.
2. **Die Nacht (J2):** Der Gärtner, der in jeder Szene stand, ist Hanzo. Bei ihm löschst du fünf Kerzen mit Wurfsternen und lernst, was Kunai wirklich sind: „Schaufeln.“ Mit ihnen kletterst du außen auf die Pagode, vorbei an Krähen. Oben hunderte Lichter: Glühwürmchen und eine lange Reihe Soldaten. Licht aus! Sie sehen dich nur, wo es hell ist. Der Gong ruft zum Essen, und weil in der Mönchshalle niemand sprechen darf, gehst du hinter ihrem Rücken mit allen vorbei.
3. **Flucht und Duell (J3):** Im Morgengrauen durch den Bambuswald mit Räubern und Samurai ohne Herrn, über die Rankenbrücke, die du mit vier Kunai kappst, dann das Duell am Pass. Herr Take verrät seinen echten Namen, und das Katana gehört dir.

**Drei Regeln im Kloster:** Beim Essen, im Bad und auf dem Klo spricht niemand, dort reden alle mit Händen und Füßen. In der Großen Halle wird nicht gekämpft, dorthin folgt auch kein Gegner. Wer verliert, setzt sich hin, verbeugt sich und sagt danke. **Respekt:** Gelacht wird über Leute, nie über ihren Glauben.

**Duell mit Akagane,** dem Roten Samurai, `Actor/Boss/GiantRedSamurai`: Vor jeder Runde verbeugt er sich; wer sich mit E zurückverbeugt, hat den ersten Hieb. Runde 1 zwei Schwerter, 80 Leben, offen nur nach einer Parade. Runde 2 Regen, 110 Leben, man sieht nur die Klingen aufblitzen, und Bambus kippt um. Runde 3 ohne Schwert: seine Klinge mit bloßen Händen fangen. Am Ende hältst du ihn an der Schlucht fest, und er wird ein Freund. Nach einer Niederlage geht es mit derselben Runde weiter.

**Werte, nur ein Anfang**

| Gegner | Leben | Schaden | Eigenheit |
| --- | --- | --- | --- |
| Fußsoldat | 30 | 10 | sticht mit dem Speer weit geradeaus |
| Bogenschütze | 20 | 10 | zielt lange, der Pfeil lässt sich wegschlagen |
| Schütze mit Luntenflinte | 20 | 20 | eine Linie zeigt den Schuss, bei Regen geht die Lunte aus |
| Räuber | 24 | 10 | klaut Münzen, sie fallen heraus, wenn man ihn trifft |
| Samurai ohne Herrn | 40 | 10 | blockt von vorn, offen erst nach einer Parade |
| Krähe | 8 | – | stößt ein Dach tiefer |

**Neben:** Schule ohne Schwert – der Angeber Gonbei auf der Fähre, 15 Münzen; der Wassergeist, der nur Mochi ist, dafür Reisbällchen; such den Gärtner an zehn Stellen, dafür der Fuchs-Anhänger. **Geheim:** der fünfzehnte Stein; „Familientradition“ mit dem Gärtner der Industriestadt, dafür der Fächer.

**Im Code nachgesehen, für den Bau**

- **Eine sechste Epoche:** ein Eintrag in `data/world/epochs.tres` (`id`, `title`, `title_after`, Zeichen 20 × 20, `level_id`, `unlocks`) und einer in `data/world/travel.tres`. Die Stationen der Zeitkarte verteilen sich von selbst; der Strom braucht andere Werte in `data/ui/time_map.tres`, bei 400 Bildpunkten Breite `stream_start` 33,3 und `stream_step` 66,7 statt 40 und 80, und ein neues Bild `time_stream.png`.
- **Alte Spielstände:** `GameState.is_level_open()` öffnet eine Epoche erst nach der vorigen. Wer das Mittelalter fertig und die Industriezeit angefangen hat, stünde dort vor einer geschlossenen Tür. Beim Bau darauf achten: Was schon betreten ist, bleibt offen.
- **Parade:** ein neuer Baustein an der Figur. Trifft im richtigen Moment eine Klinge, nimmt die `Hurtbox` sie kurz nicht an (`accepted_kinds`, `block_hit`, Signal `hit_blocked`), und der Angreifer bekommt `Stunnable.apply_stun`. Nur für `Hitbox.Kind.BLADE` und für Pfeile. Neue Freischaltung `parry` in `data/unlocks/unlocks.tres`. **Das Zeichen:** Auf Wunsch des Nutzers schlagen Gegner seit M13 ohne Ausholen und ohne Blinken zu. Für die Parade muss die Klinge vorher kurz aufblitzen, etwa mit dem Effekt `data/effects/glint.tres` – nur bei den Schwertkämpfern dieses Levels, sonst bleibt es, wie es ist. Im Tab steht das unter „Das entscheidest du“.
- **Katana:** `data/items/katana.tres`, 10 Schaden alle 0,25 s; heute im Laden, `data/trades/capsule_shop.tres`, nach `middle_ages` für 35 Münzen. Wer es dort schon gekauft hat, behält es und bekommt am Ende die Münzen zurück.
- **Kunai** schneiden Seile schon (`cut_damage` 10, Kunai 15, Shuriken 6). Neu: Sie bleiben in Ritzen stecken und tragen.
- **Schon da:** Hiebe zur Maus, Verkleiden mit V, Verstecke mit E, Schleichen, Lärm und Glocken, Wettspiele mit Uhr, der Fährmann, Tag und Nacht, große Kämpfe in Runden, Merker über Epochen hinweg.

**Neu zu bauen, jedes zuerst in der Testkammer:** Parade, Schneiden an einer Linie, Harken, Laternen zum Löschen, Wachen, die nur im Licht sehen, Klettern mit Kunai, Gong und stille Halle, die Schlange aus 34 Trägern, Regen, das Duell.

**Bilder:** 60 neue Einträge in der Asset-Liste, Nr. 397 bis 456, für 49 davon ein Prompt. Auf der Prompt-Seite stehen dafür 50 neue Karten, 27 kleine und 23 große, zusammen jetzt 151 und davon 135 offen; Vorlagen sind Skizzen von Claude. Alles liegt später unter `assets/test_art/samurai/`. Aus dem Paket kommen der Rote Samurai, die Samurai ohne Herrn, die Leute im Dorf, Regen, Funken und drei Stücke Musik. Für den Anfang taugen auch das kleine rote Tor, die Steinfiguren, die Banner und der Bambus aus dem Paket; die Zellen stehen im Grafik-Katalog, letzte Tabelle.

**Prüfungen,** nicht beim Nutzer: Alle 50 neuen Aufträge mit künstlichen Bögen durchgerechnet, 182 Dateien, jedes Ding landet in seiner Datei. Die alten 101 Aufträge und ihre Vorlagen sind unverändert. Die 60 Einträge stimmen Zelle für Zelle mit den Aufträgen überein. Seite im Browser geprüft: Filter, Suche, Startliste, Kopieren, drei Breiten. Am Spiel selbst wurde nichts geändert.

## Cozy-Stil: Häuser, Licht und neue Prompts (28.12.2026)

**Auftrag,** wörtlich, mit sechs Bildern – Wirtshaus, kleine Hütte, normales Haus, je bei Tag und bei Nacht: „hey, es gibt ein kleines Problem bei den Grafiken. Ich würde die Grafiken gerne in so einem COzy-realistic-style machen und wenn ich die vorlagen einfüge dann kommt immer was anderes raus. Ich würde dir mal die Bilder geben (welchen Style ich mir vorstelle) und dann kannst du die Prompts nochmal überarbeiten und dann gehen wir nochmal alle gegenstände durch (ich würde später aber nur ein Tag bild generieren sodass man das mit licht einfach in godot machen könnte, oder wäre Tag und nacht beides sinvoll?)“

**Woran es lag:** Bei jedem Prompt gingen drei Stile durcheinander: das alte Stil-Bild aus flachen Paketbildern, eine grobe Skizze von Claude und ein Text, der „3 bis 5 Töne“ und „keine feine Struktur“ verlangte. Dazu bis zu zwölf Dinge auf einem Bogen. Jedes Mal gewann ein anderer Teil.

**Gemessen an seinen Bildern:** 200 × 200 gemalte Pixel, beim normalen Haus 400 × 400. Das passt genau zum Spiel, wo 2 Bildpunkte 1 Pixel der Welt sind: Das Wirtshaus wird 82 × 81 Pixel der Welt, die Tür ist etwas höher als die Figur. Tag und Nacht decken sich, nur hat das Wirtshaus nachts eine Laterne, die am Tag fehlt. Der Hintergrund ist ein gemaltes Schachbrett.

**Tag oder Tag und Nacht?** Beides im Spiel nebeneinander aufgenommen: Das Tagbild mit Tönung, leuchtenden Scheiben und kleinen Lichtern sieht nachts fast aus wie das gemalte Nachtbild, nur weniger blau, und passt besser zu Fässern und Laternen daneben. Darum nur Tagbilder, die Gründe stehen in `regeln.md`. Der Vergleich ist auf der Prompt-Seite zu sehen, mit Regler.

**Gebaut**

- **Drei Häuser im Dorf,** in ihren vorhandenen Szenen: Wirtshaus in `world/village/tavern.tscn`, Hütte in `house_thatch.tscn`, normales Haus in `house_gable.tscn`. Bilder in `assets/cozy/village/`: `inn` 165 × 162, `small_hut` 149 × 115, `cottage` 164 × 133, dazu je ein Nachtblatt `_glow` – seit dem Nachtrag unten andere Bilder und Maße. Neu daran: `WindowGlow`, neun kleine `NightLight`, `ChimneySmoke` an Wirtshaus und Haus. Fußfläche 74 × 62, 60 × 40 und 73 × 48. Die alten Paketbilder bleiben liegen; die Hütte des Narren im Burghof benutzt noch eins.
- **Boden:** `tools/make_cozy_ground.py` färbt das Bodenblatt um, Gras `#8aa84a` und `#6d8b3c`, Weg `#bd9264` und `#a87d54`, nach `assets/cozy/ground/village_floor.png`. `data/tiles/middle_ages.tres` zeigt darauf, `floor_color` in Dorf und Burghof ist dasselbe Grün. Kacheln und Terrains sind unverändert.
- **Die 16 Bögen** neu gerechnet mit ihren eigenen Farben, 67 Dateien, alle gleich groß wie vorher.
- **`tools/fit_images.py`:** entfernt ein gemaltes Schachbrett; `cozy` behält die Farben des Bilds; doppelt so feine Bilder werden halbiert, dabei bleiben dunkle Linien stehen; Bilder ohne festen Platz werden so groß wie das Ding; hellblaue Scheiben ergeben das Nachtblatt (`panes`); Folgebilder behalten den Maßstab des ersten (`like`).
- **`tools/make_cozy_house.py`,** neu: schreibt die Szene eines Hauses mit Fuß, Durchsicht, Nachtblatt, Lichtern und Rauch aus einer Zeile in `HOUSES`; ohne Namen misst es nur. `tools/make_village.py` schreibt die drei Szenen nicht mehr, auch nicht mit `--neu`.

**Prompts:** 214 Karten statt 135, dafür je Bild nur ein bis vier Dinge, nach zwölf Orten sortiert. Ein einziges Stil-Bild aus seinen eigenen Bildern, `ai_art/anhang/stil.png`, seit dem Nachtrag `stil_2.png`, immer dasselbe Gerüst: Stil, Ding, Ort, Ansicht, Licht, Pixel, Hintergrund. Tiere haben Folgebilder, zum Beispiel `wolf_step`: das fertige Bild anhängen, nur den Schritt ändern. Neu dabei sind die Dinge aus dem Paket, die bisher als „passt“ galten: Häuser, Fässer, Zäune, Möbel, Hafenstadt, Truhen. Weggefallen sind Bögen mit Laufbildern von Leuten, Gesichter, Böden und Zeichen der Oberfläche; die macht Claude. Vier Sätze zum Nachbessern stehen auf der Seite.

**Alle Gegenstände durchgegangen:** In der Asset-Liste steht je Eintrag neu in Spalte E, wer das Bild macht, und in Spalte F die Karte: 181 mit Prompt, 130 macht Claude, 52 sind fertig, 19 bleiben aus dem Paket; bei zweien fehlt nur die Quelle, 74 sind Ton. Neu sind Nr. 457, Truhen, und Nr. 458, kleine Dinge in allen Leveln.

**Entscheidungen von Claude:** Scheiben und Lampenglas am Tag hellblau, auch an seinen Häusern; die Laterne vom Nachtbild hängt am Wirtshaus jetzt auch am Tag; Rauch nur aus zwei Schornsteinen; der ruhigere Boden vorerst nur in Dorf und Burghof; das Dorf als erster Ort; die Reihenfolge der übrigen.

**Grenze:** Claude kann keine Bild-KI aufrufen. Ob die neuen Prompts treffen, zeigt erst der Versuch des Nutzers mit den drei ersten Karten.

**Prüfungen** mit Godot für Linux, nicht beim Nutzer

- `import` ohne Fehler, `laden` 1980 Dateien und 0 Fehler, `speichern` ohne Verlust, `level` alle Szenen gestartet mit den vier bekannten gelben Warnungen.
- Durchgespielt ohne Fehler: `play_village.gd`, `play_castle.gd`, `play_treasury.gd`, `play_stone_age.gd`, `play_oak.gd`, `play_return.gd`; dazu `village.gd`, `castle.gd`, `treasury.gd`, `animals.gd`, `senses.gd` und `travel.gd`.
- Alle 16 Läufe noch einmal mit dem fertigen ZIP auf einer frischen Kopie des Repos, wieder ohne Fehler. `fit_images.py`, `make_cozy_house.py` und `make_cozy_ground.py` rechnen dort Bildpunkt für Bildpunkt dasselbe.
- Bilder angesehen: Dorf zu allen vier Tageszeiten, Übersicht von Dorf und Burghof, Küche, Thronsaal, Keller, Schatzkammer, Steinzeit, Eiche.
- Alle 214 neuen Aufträge mit künstlichen Bildern durchgerechnet, jedes fünfte mit Schachbrett: Alle 589 Dinge landen in der richtigen Datei, Größe und Zeile.
- Seite im Browser geprüft: Karte, Suche, Orte, Haken, hell, dunkel, Handy.

**Mehrspieler:** nur Bilder, Lichter und Fußflächen, nichts entscheidet hier etwas.

**Prüfliste:** R1 bis R5 in der Prüfliste für alles, unten.

### Nachtrag: eine Kamera für alles (28.12.2026)

**Hinweis des Nutzers,** wörtlich: „Eine Sache, die häuser sehen im Vergleich zu den anderen Assets ziehmlich gerade aus, dass heißt von der perspective her passen sie noch nicht ganz (würde ich sagen) man müsste da auch nochmal den Prompt anpassen (glaube ich) oder was ist deine Meinung zur Perspective“

**Befund:** Er hat recht, und der Fehler steckte auch in den Prompts. Seine Häuser sind auf Augenhöhe und über Eck gemalt: Man sieht Front und Seitenwand zugleich, darunter läuft aber eine gerade Linie, links schaut man unter das Dach, der Schornstein ist oben zu. In die Fässer daneben schaut man dagegen etwa 39 Grad von oben hinein, in seinen eigenen Brunnen 20 bis 30. Claude hatte diese Ansicht für alle Häuser sogar vorgeschrieben – „the right side wall can be seen“ – und zwei seiner Häuser ins Stil-Bild gesetzt; daraus hätte die Bild-KI jedes weitere Haus genauso gemalt.

**Umgebaut:** Wirtshaus, Hütte und normales Haus aus seinen eigenen Bildpunkten. Wand, Tür, Fenster, Laterne, Schild und Efeu stammen aus seinen Bildern, die rechte Wand ist aufgehellt, weil sie jetzt vorn steht. Dach, Quergiebel, First und Schornstein hat Claude in seinen Farben und nach seinen Ziegeln neu gezeichnet, gerechnet für 40 Grad: Der Giebel wird flacher, sein First läuft nach hinten ins Hauptdach. Jetzt 166 × 173, 144 × 124 und 162 × 134 Bildpunkte, Fußflächen 64 × 62, 60 × 40 und 73 × 48. Weggefallen sind die kleinen Kisten und das Fass am Wirtshaus – sie wären im Spiel nur kniehoch, und richtige Fässer stehen daneben –, das Giebelfenster am normalen Haus ist kleiner. Die Ausgangsbilder in `assets/art_new/` sind die umgebauten; seine eigenen liegen bei ihm. Will er sie selbst neu malen lassen, ersetzt ein Bild mit demselben Namen sie wieder.

**Prompts:** 152 der 214 Karten haben einen neuen Text. Alle 45 Karten mit Häusern, Türmen und Toren haben jetzt dieselbe Ansicht mit einem Satz zum Dach, passend zur Bauart: ein Geschoss, zwei Geschosse, tiefes Strohdach, Giebel, Flachdach, Kuppel, Turm, mehrere Dächer. Vorher galten dafür zwei verschiedene. Kleine Dinge folgen Brunnen und Kessel, Fahrzeuge zeigen einen Streifen Dach. Acht Häuser im Dorf und in der Burg dürfen etwas höher werden. Das Stil-Bild heißt neu `ai_art/anhang/stil_2.png`, damit niemand das alte anhängt. Fünfter Satz zum Nachbessern: „Haus steht zu gerade oder über Eck“. Auf der Seite zeigt ein Regler die Häuser vorher und jetzt.

**Werkzeug:** Liegen zu einem Auftrag zwei Bilder da, nimmt `tools/fit_images.py` das jüngere. Die alten Dateinamen seiner drei Bilder stehen nicht mehr in `jobs.json`, sonst kämen die Häuser auf Augenhöhe zurück.

**Grenze:** Wachhaus, Burgmauer und Bühne sind ebenfalls ganz von vorn gemalt. Er hat sie abgenommen, darum bleiben sie; Prompts dafür gibt es auf Wunsch. Ob die Bild-KI die neue Ansicht trifft, zeigt erst sein Versuch.

**Prüfungen** mit Godot für Linux, nicht beim Nutzer

- Alle 16 Läufe mit dem fertigen ZIP auf einer frischen Kopie des Repos ohne Fehler: `import`, `laden` mit 1980 Dateien, `speichern`, `level` mit den vier bekannten gelben Warnungen, dazu die Abläufe von Dorf, Burg, Schatzkammer, Steinzeit, Eiche, Rückreise und Reisen.
- Bilder angesehen: alte und neue Häuser an derselben Stelle, Dorf bei Tag und Nacht, die Figur hinter allen drei Häusern.
- `fit_images.py` macht aus den umgebauten Ausgangsbildern wieder genau die Bilder im Spiel. Die acht höheren Häuser und vier weitere Aufträge mit künstlichen Bildern durchgerechnet.
- Seite im Browser in drei Breiten geprüft.


## 26 Bilder vom Nutzer: Dorf, Innenräume, Hafenhäuser (29.12.2026)

**Auftrag,** wörtlich: „yo, ich habe jetzt ein Teil der Art neu hinzugefügt bitte schau dir das mal an“

**Angesehen:** 26 Bilder in `assets/art_new/`, Commit `a6f096f`. Alle 26 passen: Blick von oben, gerade Front, Stil, Rand, vollständig, je gemaltem Pixel genau 8 oder 16 Bildpunkte. Von den 18 Karten fürs Dorf fehlt nur die Mühle. Szenen hatte der Nutzer nicht geändert. `cozy_stil.zip` vom 28.12.2026 lag noch nicht im Repo, darum steckt es in dieser Lieferung mit drin; sie heißt wieder `cozy_stil.zip`.

**Gebaut**

- **Häuser,** 12 Szenen: im Dorf Schmiede, Bäckerei, Bauernhaus, Stall, Schuppen und Haus aus Feldstein, das auch das Gesindehaus der Burg und vorläufig die Mühle ist; im Burghof Narrenhütte und Küche; in der Hafenstadt `house_flat`, `house_long`, `house_corner` und `house_terrace`. Fuß, Durchsicht, leuchtende Scheiben und Lichter wie bei den drei Häusern vom 28.12.2026. Neu ist die **Glut** in Esse, Backofen und Schmelzofen: Sie brennt auch am Tag, nachts kommt rötliches Licht dazu.
- **Kleine Dinge im Dorf:** Marktstände, vier Fässer mit Inhalt, drei Kisten, Heuballen, Holzstoß, Hackklotz, Vogelscheuche, Amboss, Ofen, zwei Waffenständer, Zäune, Laterne, Wäscheleine, Drachennest und neu ein Handkarren am Hof, `world/village/hand_cart.tscn`.
- **Innenräume:** Betten, Schrank, Tische, Stuhl, Truhe, Regale, Kommode, Pflanze, Krug, Matte und Vorhänge. Sie stehen in Narrenhütte, Wachstube, Küche, Thronsaal und Zeitkapsel.
- **In allen Leveln:** Truhen, Zeitanker, Hebel, Druckplatte, Holztür, Gitter, Wegweiser, Fels, Kiste, Fass, Krug, Lagerfeuer und der Kühlkrug der Zeitkapsel, 14 Skins in `data/skins/`.
- **Werkzeuge:** `tools/make_cozy_things.py`, neu, setzt kleine Dinge in ihre Szenen ein und rechnet abgeleitete Bilder. `tools/make_cozy_house.py` kann mehrere Füße, Glut und ein Nachtblatt von einem anderen Haus. `tools/fit_images.py` hat vier neue Schalter: `wide`, `embers`, `no_pink` und `panes` mit Feldern. `make_village.py`, `make_interior.py` und `make_town.py` lassen Szenen mit Bildern des Nutzers auch mit `--neu` in Ruhe.

**Von Claude aus seinen Bildern abgeleitet,** weil es sie nur in einem Zustand gab

- Hebel: zwei Stellungen, der Knauf aus rot und an blau, damit man sie unterscheidet. Druckplatte: gedrückt.
- Fass: offen, als Versteck. Wagen der Dorfmagd: gespiegelt, und einmal ohne Heu.
- Zaun: langes und kurzes Stück, zwei Enden, von der Seite, das Gatter des Pferchs offen und zu.
- Narrenhütte mit offener Tür. Die Burgküche ist seine Bäckerei mit offener Tür und einem Kessel statt der Brezel auf dem Schild.

**Verschoben,** weil die neuen Häuser und Dinge größer sind

- Dorf: Stall, Schuppen, Handkarren, Heu, Wäscheleine, Mehl- und Brotstand, eine Laterne, Schwertständer, Schmelzofen, Holz, ein altes Fass, der Händler hinter seinem Stand.
- Burg: Küche mit ihren Vorräten und dem Schild, Gesindehaus, Kinderwäsche, eine Kiste, ein Busch; in der Wachstube eine Kiste, im Keller der Zeitanker, in der Narrenhütte der Vorhang.
- Hafenstadt: drei Häuser um höchstens 4 Pixel, der Zeitanker am Steg um 11, eine Feuerschale, zwei Amphoren, ein Schaf.
- Gras und Agaven, die sonst hinter den Häusern verschwunden wären.

**Entscheidungen von Claude:** wo der Handkarren steht; Glut auch am Tag; Hebel mit rotem und blauem Knauf; Kessel auf dem Schild der Burgküche; Größen der kleinen Dinge – ein Fass ist 18 Pixel der Welt breit, eine Kiste 20 –, gemessen an der Figur. Bett in Rot, Ladentisch, leere Wäscheleine und das Regal `shelf` zeigen das neue Bild, stehen aber in keinem Level.

**Fehler unterwegs, vor der Lieferung behoben**

- Gesindehaus, Busch und Brotkiste versperrten den Schleichweg an der Burgmauer, und der Bär kam nicht mehr zwischen Eckhaus und Zeitanker durch. Gefunden haben es `play_castle.gd` und `cyclops.gd`: Nach größeren Häusern immer die Abläufe laufen lassen, nicht nur Bilder ansehen.
- Blaue Türen und Fensterläden der Hafenhäuser galten als leuchtende Scheiben. Jetzt nennt der Auftrag die Felder.
- Der Krug, den Herkules wirft, sah in der Luft anders aus als am Boden.

**Grenze:** In der Hafenstadt stehen neue Häuser neben alten Kuppelhäusern, Ständen und Bäumen, bis der Nutzer sie malt. Im Dorf fehlen die Mühle und ihr Rad; das Rad macht Claude, sobald das Bild da ist.

**Prüfungen** mit Godot für Linux, nicht beim Nutzer

- Alle Läufe mit dem fertigen ZIP auf frischen Kopien des Repos, 44 Stück, ohne Fehler: `import`, `laden` mit 1981 Dateien, `speichern`, `level` mit den vier bekannten gelben Warnungen; durchgespielt Dorf, Burg, Schatzkammer, Steinzeit, Eiche, Rückreise, Hafenstadt, Tempel, Zyklop und die ganze Industriezeit; dazu die Einzelprüfungen aller Orte, der Testkammer, der Zeitkapsel und des Admin-Modus.
- Neu ist `lights.gd`: Es zählt nachts die Lichter im Bild. Godot beleuchtet ein Bildelement mit höchstens 16, und der Boden eines Raums ist eins; wären es mehr, fehlte dem Gras der Schein mancher Laterne. Im Dorf sind es höchstens 11, in der Hafenstadt 12, am meisten hat das Presswerk mit 16. Übersichtsbilder, die mehr zeigen als die Kamera im Spiel, haben den Fehler trotzdem.
- Glut, Nachtblätter, Rauch, Handkarren und ganze Häuser mitten im Spiel gelöscht: Nichts stürzt ab.
- `fit_images.py`, `make_cozy_things.py` und `make_cozy_house.py` machen aus allen 45 Originalen wieder genau dieselben Bilder und Szenen.
- Bilder angesehen: Dorf, Burghof und Hafenstadt bei Tag und Nacht, alle Innenräume mit neuen Möbeln, die Figur hinter jedem Haus, Verstecke in Fass und Wagen, Türen, Schalter, Truhen, Pferch, Steinzeit, Zeitkapsel, Testkammer.
- Prompt-Seite im Browser in drei Breiten geprüft.

**Mehrspieler:** nur Bilder, Lichter, Fußflächen und Orte, nichts entscheidet hier etwas.

**Prüfliste:** R1 bis R9 in der Prüfliste für alles, unten.

## 22 Bilder vom Nutzer: die Antike, und die Figuren bleiben (30.12.2026)

**Auftrag,** wörtlich: „Okay ich habe einige assets der antike angepasst“ und „zum allgemeinen würde ich die SPielfiguren in dem Style lassen nur die Gebäude und Umgebung ändern“

**So verstanden:** Mit „Spielfiguren“ sind alle Menschen, Tiere, Gegner und Bosse gemeint. Sie bleiben im Stil des Pakets, auch neue; der Cozy-Stil gilt für Gebäude und Umgebung. Darum sind 33 Karten für Figuren von der Prompt-Seite genommen und ihre Aufträge aus `ai_art/jobs.json`, dazu der Junge mit der Schale auf der Karte der kleinen Steinfiguren. In der Asset-Liste macht diese Figuren jetzt Claude.

**Angesehen:** 22 Bilder in `assets/assets_new/`, Commit `01b2b72`. Das sind alle Karten der Antike bis auf Schaf und Möwe. Alle 22 passen in Stil und Blick. `cozy_stil.zip` vom 29.12.2026 lag noch nicht im Repo, darum steckt es wieder mit in dieser Lieferung. Der Ordner heißt anders als bisher und hatte keine `.gdignore`; das Werkzeug liest jetzt beide Ordner, und die `.gdignore` kommt mit.

**Einschränkung:** Das Stadion ist fast das alte Bild geblieben, dieselbe Form mit dicken schwarzen Strichen. Vermutlich hing das alte Bild mit am Prompt. Es ist eingebaut, nur der Sand ist gesäubert. Will der Nutzer es feiner, malt er es noch einmal, nur mit dem Stil-Bild als Anhang.

**Gebaut**

- **Gebäude:** `house_dome`, `house_dome_corner`, `workshop` und `lighthouse` mit Fuß, Durchsicht, leuchtenden Scheiben und Lichtern, `lighthouse_lit` mit Feuer unter dem Dach. Tempel zu und offen, Stadion zu und offen, die Höhle des Zyklopen, groß und von weitem.
- **Umgebung:** vier Marktstände, Brunnen, Löwe, Brunnen der Weide, Trog, Ölbaum, Pinie, Orangenbaum, Agaven, vier Palmen, vier große Felsen, kleine Steine, Busch, Körbe, Netz, Feuerschalen, zwei Eulen, Tonkrug des Philosophen, Nest der Möwe.
- **Hafen und Überfahrt:** Kran, Boot am Seil, Segelschiffe, Ruderboot, das große Boot der Überfahrt mit Rudern und Schaum.
- **Stadion und Tempel innen:** Zielscheiben, goldene Scheibe, der Wurfstern des Herkules, Säulen, Kerzen, Glocken, die steinerne Eule mit und ohne Auge.

**Von Claude aus seinen Bildern abgeleitet**

- Das offene Tor des Stadions, das Schiff nach links, Schiffe und Boote mit Wasserlinie und Schaum, der Kran nach rechts, lange Ruder.
- Aus dem Tempel die Treppe davor; aus der Höhle die zugenagelte am Hang und die kleine von weitem; aus der Palme zwei junge; die Kiste am Seil; die breite Agave.

**Verschoben,** weil die neuen Dinge eine andere Größe haben

- Tempel um 6 Pixel nach unten, mit Wächtern und Tür; die Werkstatt um 14, dazu Heu und Scheibe. Der Korb steht links neben ihrer Tür, die Feuerschale rechts am Weg, die Erfinderin zwei Schritte weiter vorn.
- Obstkörbe, drei Feuerschalen, zwei Amphoren, der grüne Stand, das Kuppelhaus an der Treppe um 4 Pixel, ein Segelschiff, Ruderboot, Seil und Boot am Kran, Löwe.
- Am Strand zwei Palmen und ein Zahnrad, denn die neuen Kronen sind höher und hätten Zahnräder und Krabben verdeckt. Dazu Palmen an der Mole, Agaven, zwei Büsche, ein Ölbaum, eine Pinie, auf der Insel ein Fels und der Korb mit Kunai.

**Fehler unterwegs, vor der Lieferung behoben**

- Zwischen der Erfinderin und ihrer größeren Werkstatt blieben 11 Pixel: Der Prüf-Spieler klemmte dort in jedem dritten Lauf fest. Die Wegkarte kennt sie nicht, weil sie erst später dorthin geht. Jetzt sind es 25.
- Der Korb vor der Werkstatt fing Würfe auf die fahrende Scheibe ab, wenn man rechts stand. Er ist jetzt aus der Schusslinie.
- Der Prüf-Spieler schaffte den Strand bisher nur, weil er immer zur selben Zeit losging. Mit 20 verschiedenen Startzeiten starb er schon in der alten Fassung 16-mal: Er wich einer Krabbe aus, bis er zwischen ihr und dem Ufer feststeckte. Jetzt läuft er dann erst ein Stück ins Freie. `play_harbor.gd` kennt dafür die Angabe `warte=`.
- „vor das Tor“ in `play_temple.gd` und `play_cyclops.gd` hing. Die Wegkarte entsteht beim Start des Levels, und wo da Herkules steht, bleibt ein Loch, auch wenn er später im Stadion ist. Der Prüf-Spieler geht jetzt daneben; für den Spieler ändert das nichts.
- Blaue Kuppeln, Türen und Sonnensegel galten als leuchtende Scheiben; der Auftrag nennt jetzt Felder und die dunkelste Scheibe.
- Zwei Felsen waren doppelt so grob gemalt wie der Rest; Raster und Rand stehen jetzt im Auftrag.

**Grenze:** Böden, Felskanten, Stege, das Meer und die Räume von Tempel und Stadion innen, dazu Schilde und Gitter, sind noch die alten; die macht Claude. Im Dorf fehlen Mühle und Mühlrad.

**Prüfungen** mit Godot für Linux, nicht beim Nutzer

- Alle Läufe mit dem fertigen ZIP auf frischen Kopien des Repos, 44 Stück: `import`, `laden` mit 1981 Dateien, `speichern`, `level` mit den vier bekannten gelben Warnungen; durchgespielt Dorf, Burg, Schatzkammer, Steinzeit, Eiche, Rückreise, Hafenstadt, Tempel, Zyklop und die ganze Industriezeit; dazu die Einzelprüfungen aller Orte, der Testkammer, der Zeitkapsel und des Admin-Modus. 43 ohne Fehler. Beim Eichenlauf blieb der Prüf-Spieler in der Steinzeit einmal eine Sekunde hängen, danach achtmal hintereinander nicht; an der Steinzeit ist nichts geändert.
- Den Pflichtweg der Hafenstadt mit 40 verschiedenen Startzeiten: 40-mal geschafft. Fünfmal hielt eine Krabbe den Prüf-Spieler ein paar Sekunden auf. Am Strand allein gegen die Fassung davor: 40 von 40 gegen 38 von 40, das Level ist also nicht schwerer geworden.
- `lights.gd`: In der Hafenstadt liegen nachts höchstens 14 Lichter auf einem Bildelement, erlaubt sind 16.
- Häuser, Leuchtturm, Kran, Boot, Seil, Brunnen, Tempel, Stadion, Höhle, Nest, Tonkrug, Flammen, Lichter und Durchsichten mitten im Spiel gelöscht: Nichts stürzt ab.
- `fit_images.py`, `make_cozy_things.py` und `make_cozy_house.py` machen aus allen Originalen wieder genau dieselben Bilder und Szenen.
- Bilder angesehen: die ganze Hafenstadt bei Tag und Nacht, die Figur hinter jedem Gebäude, Tempel zu, offen und innen, Stadion, Überfahrt, Insel, das Boot am Seil, im Fallen und im Wasser, die Eule mit und ohne Auge, Scheiben, Glocke, Testkammer.
- Prompt-Seite im Browser in drei Breiten geprüft.

**Mehrspieler:** nur Bilder, Lichter, Fußflächen und Orte, nichts entscheidet hier etwas.

**Prüfliste:** R9 bis R13 in der Prüfliste für alles, unten.

## 21 Bilder vom Nutzer: Zeitkapsel und Industriestadt (31.12.2026)

**Auftrag,** wörtlich: „so ich habe neue Assets hochgeladen bitte schau ob sie da sind und aktualisiere alles“

**Angesehen:** 21 neue Bilder, Commit `92076b5`, sechs in `assets/art_new/timecapsula/`, fünfzehn in `assets/art_new/industrial/`. Alle sind da, alle passen in Stil und Blick. `cozy_stil.zip` vom 30.12.2026 liegt vollständig im Repo, 443 von 443 Dateien gleich. Die Zeitkapsel hat damit alle sechs Karten, die Industriestadt 13 von 21. Zwei Bilder standen auf keiner Karte: `house_different`, ein breites Haus mit Erker, und `house_without_door`, dasselbe ohne Tür. Beide sind eingebaut, denn fünfmal dasselbe Haus nebeneinander war eintönig.

**Es fehlen noch:** Denkmal, Dampflok, Personenwagen, Kohle- und Güterwagen, Schrott und Signal, Rund um die Kohle, Packhalle, Büro, dazu die Mühle im Dorf.

**Gebaut**

- **Zeitkapsel:** Podest, Pult mit schwebendem Kristall, Schaltwand, Wassertank, Regal, zwei Sessel, Lagerkiste zu und offen, Kissen, Korb, Lampen mit leuchtender Birne, Bodenluke, Fensterrahmen, Werkbank mit und ohne Tuch, Luke des Händlers zu und offen als Laden.
- **Häuser:** Reihenhaus, Haus mit Erker, Haus ohne Tür, Bäckerei, Kiosk, Bahnhof, Frau Funkes Straßenbahn, jedes mit Fuß, Durchsicht, leuchtenden Scheiben und Lichtern.
- **Fabrik:** drei Hallen, Uhrturm, vier Schornsteine, Tor mit zwei Lampen, Mauer, im Kesselhaus der Dampfkessel.
- **Straße:** Bank, Briefkasten, Ölfass, Kiste, Kohle, Beet, Kanaldeckel, Koffer, Prellbock, Eisenzaun und Wellblech.

**Von Claude aus seinen Bildern abgeleitet,** alles in `tools/cozy_city.py`

- Vier weitere Türfarben. Schrift auf den leeren Schildern: BÄCKEREI, ZEITUNG, FUNKE, TAKT & CO, BAHNHOF, TAKT auf der Kiste.
- Gaslaterne und Straßenuhr aus Laterne und Uhr des Bahnhofs, denn dafür gab es keine Karte.
- Hallentor und Turmtür, die aufgehen, in drei Bildern; das Messingschloss am Turm.
- Fabrikmauer, Eisenzaun und Wellblech, die nach hinten laufen; Wellblech und Mauer so geschnitten, dass sie mit einem Pfosten beginnen und enden.
- Feuer im Kessel, das fallende Tuch in den Farben seines Tuchs, die Mäuse auf drei freie Fenster der Straßenbahn verteilt.
- Das Kreuz auf dem Dach des Uhrturms ist gekürzt, sonst ragt er oben aus der Karte.

**Verschoben,** weil die neuen Dinge eine andere Größe haben

- Die Hallen sind breiter und haben zwei Tore. Benutzt wird je Halle das rechte: Kesselhaus (740, 236), Packhalle (980, 236), Uhrturm (816, 232). Schilder, Laternen, Kisten, Fässer, Schornsteine und die Wege zum Feierabend sind mitgezogen.
- Oben stehen rot, gelb, das Haus mit Erker, blau und violett, unten Bäckerei, das Haus ohne Tür, grün und rot; zwei Häuser fielen dafür weg. Die sechs Matten der Zeitungsrunde liegen vor den neuen Türen.
- Der Hof ist jetzt ganz geschlossen: Zwei kurze Stücke Mauer verbinden die Seiten mit den Hallen, wo vorher nur eine unsichtbare Wand war.
- Schranke, Plakate, Bank und Koffer am Bahnhof, das Fass neben der Straßenbahn, das Ziel der Mäuse an ihrer rechten Tür (168, 533).

**Fehler unterwegs, vor der Lieferung behoben**

- Die Tore der Hallen und die Turmtür lagen über der Figur: Wer davor stand, dem fehlte der Kopf. Das war seit L4b so und fiel mit den helleren Bildern auf. Jetzt liegt der Ort von Halle, Turm und Tür 6 Pixel hinter der Front, und wer im Tor steht, steht davor.
- Das Schloss am Uhrturm lag hinter der Tür und war nicht zu sehen.
- Dateinamen mit Leerzeichen und Unterordner fand das Werkzeug nicht, jetzt schon.
- Bei Reihenhaus und Straßenbahn hielt das Nachtblatt Dachglanz für Scheiben; der Auftrag nennt jetzt Felder.
- Vor dem linken Tor und neben der Straßenbahn blieben Lücken von 12 bis 16 Pixeln, in denen man klemmen konnte. Sie sind zu oder breit genug.

**Grenze:** Noch alt und Sache von Claude sind in der Stadt die Böden, Gleise, Magnetkran, die drei Maschinen, Ladesäule, Plakat, Matten, Schranke und Gleisschild, in Fabrik und Turm die Räume mit allem, was sich bewegt, in der Zeitkapsel der Raum selbst, der Zeitstrudel und der Zettel.

**Prüfungen** mit Godot für Linux, nicht beim Nutzer

- Alle Läufe mit dem fertigen ZIP auf frischen Kopien des Repos, 44 Stück: `import`, `laden` mit 1983 Dateien, `speichern`, `level` mit den vier bekannten gelben Warnungen; durchgespielt Dorf, Burg, Schatzkammer, Steinzeit, Eiche, Rückreise, Hafenstadt, Tempel, Zyklop und die ganze Industriezeit; dazu die Einzelprüfungen aller Orte, der Testkammer, der Zeitkapsel und des Admin-Modus. Alle ohne Fehler.
- Davor mit demselben Stand Stadt, Fabrik und Uhrturm auch einzeln durchgespielt: `play_city`, `play_factory`, `play_clock_tower`, ohne Fehler.
- `lights.gd`: In der Stadt liegen nachts höchstens 14 Lichter auf einem Bildelement, in der Zeitkapsel 6, im Presswerk wie bisher 16; mehr als 16 dürfen es nicht sein.
- Häuser, Mauern, Tore, Möbel, Nachtblätter, Lichter und Durchsichten in Stadt und Zeitkapsel mitten im Spiel gelöscht: Nichts stürzt ab.
- Lücken zwischen festen Dingen vorher und nachher gemessen: keine neue zum Festklemmen.
- `fit_images.py`, `make_cozy_things.py`, `make_cozy_house.py` und `refine_sprites.py` machen aus allen Originalen wieder genau dieselben Bilder und Szenen.
- Bilder angesehen: die ganze Stadt bei Tag und Nacht, alle Türen zu, halb und offen, die Figur im Tor und hinter jedem Gebäude, die Mäuse in der Straßenbahn, der Feierabend vom ersten Schlag bis zum Abend, das Kesselhaus, die Zeitkapsel vor und nach der Antike, Kiste und Laden offen, die Testkammer.
- Prompt-Seite im Browser in drei Breiten geprüft.

**Mehrspieler:** nur Bilder, Lichter, Fußflächen und Orte, nichts entscheidet hier etwas.

**Prüfliste:** R14 bis R18 in der Prüfliste für alles, unten.

## Admin-Modus und Prüfliste für alles (27.12.2026)

**Auftrag,** wörtlich: „vorher mehrere DInge: 1. ich kann jetzt alles prüfen: 1. sag mir nochmal was ich alles wo und wie prüfen soll 2. Dann wäre es gut wenn es aktuell noch so eine Art "Admin-Modus" gibt indem man die Level spielen kann sodass man schneller ist, durch die Objekte gleiten kann und kein Schchaden nimmt usw." Beides kommt vor dem Vorschlag für Level 5.

**Schon da war** seit G2: Einfg gleitet durch alles, Entf macht unverwundbar, Pos1 schaltet alles frei, Bild auf schließt das Level ab. Es fehlten ein Schalter für alles, das Tempo und jeder schnelle Weg an eine bestimmte Stelle.

**Gebaut**, alles nur im Debug-Build

- **P, der Admin-Modus:** Laufen, Sprinten und Schleichen mal 2,5, dazu zehnmal so viel Anlauf und Bremse, sonst rutscht man an allem vorbei. Gleiten durch Wände, Leute und Wasser, über Abgründe, aber nicht aus der Karte hinaus. Jeder Treffer zählt null, ohne dass die Figur dabei blinkt wie mit Entf. Wachen packen einen nicht, Stempel und Klappen schicken einen nicht zurück. Die Energie ist immer voll. Er bleibt an über Tod, Neuladen und Reisen. Schaltet man ihn in einer Wand aus, rückt die Figur an die nächste freie Stelle.
- **O, das Admin-Fenster:** zum nächsten Ziel springen – dorthin, wohin auch der Bär schickt –, die laufende Pflichtmission auf der Stelle erfüllen, in jeden Raum des Levels springen, alle Gegner im Raum besiegen, alles freischalten samt Waffen und Münzen, jedes Level von vorn beginnen, das Level abschließen.
- **T halten, der Zeitraffer:** Das ganze Spiel läuft vierfach. Die Schritte der Physik bleiben gleich lang, es sind nur viermal so viele – so verhält sich alles wie sonst.
- **Level von vorn:** Alles davor gilt als abgeschlossen, mit Freischaltungen und dem Bären; dieses Level und alle späteren sind zurückgesetzt. Beginnt man von einem früheren Level aus, zählt mit, was man dabeihat.
- **Schranke und Packhalle** stehen jetzt auch offen, wenn die Mission am Fabriktor nur abgehakt ist. Sonst kam man nach einem Sprung aus dem Fabrikhof nicht mehr in die Stadt.
- **Pos1** und das Fenster geben jetzt auch das Schwert vom Schmied, nicht nur das Katana.

**Wie es gebaut ist**

- Neu: `components/admin_mode/` an der Figur, `ui/menus/admin_window/` im LevelFrame und in der Testkammer, Werte in `data/player/admin_mode.tres` und `data/ui/admin_window.tres`.
- Der Admin-Modus tauscht die Bewegungswerte der Figur gegen schnellere und gibt sie danach zurück; die Werte-Datei bleibt, wie sie ist. Das Gleiten macht der Nachbar `DebugPowers`. Über Abgründe trägt er sich selbst: Er steht dann in der Gruppe `pit_bridges`.
- Das Fenster entscheidet nichts. Missionen erfüllt der `MissionTracker` (`finish`): Er meldet ihre Ereignisse, gibt fehlende Gegenstände und die Belohnung. Das Ziel nennt der `HintGuide`. Den Sprung in ein Level macht der `SceneManager`, den Stand dazu bereitet `GameState.prepare_level()` vor.
- Eine Epoche nennt jetzt auch ihre Begleiter (`EpochInfo.companions`). So fehlt der Bär nicht mehr, wenn man die Steinzeit mit Bild auf überspringt.

**Entscheidungen von Claude:** Tasten P, O und T – F5 bis F10 gehören dem Editor –; Faktor 2,5 und Zeitraffer 4; das Fenster zusätzlich zum Schalter, weil zwölf Schritte auf einmal zu prüfen sind; ein großer Gegner verliert mit „Gegner hier besiegen“ nur eine Runde.

**Prüfungen** mit Godot für Linux, nicht beim Nutzer

- 1964 Dateien laden mit Warnungen als Fehler, 0 Fehler; alle 39 Szenen unter `levels/` starten; 672 Szenen verlieren beim Speichern nichts.
- `admin.gd`: alle drei Tasten, Tempo, Treffer, Rand der Karte, Ausschalten in einem Baum, Neuladen; dann springt es in alle 21 Räume der vier Level und in 20 der Testkammer, erfüllt nacheinander alle 28 Pflichtmissionen und springt vor jeder zum nächsten Ziel.
- Jeden Weg aus der Prüfliste, der mit „Hin:“ beginnt, einmal gegangen und von dort normal weitergespielt: Stadion, Seil, Insel, Burghof, Küche, Packhalle, Uhrturm, Mutteruhr. Dabei fiel die zugefallene Schranke auf.
- Steinzeit, Dorf, Überfahrt und Zyklop, König bis Drachenmutter, Taktgeber bis Feierabend im Admin-Modus gespielt: Nichts hängt, nichts stürzt ab. Ein Kampf bleibt ein Kampf, er kostet nur nichts.
- Zwölf Teile je einmal weggelassen, von Anfang an und mitten im Modus: Nichts stürzt ab.

**Mehrspieler:** Jede Figur hat ihren eigenen Schalter. Den Zeitraffer gibt es nur im Einzelspiel. Im fertigen Spiel gibt es von all dem nichts.

**Prüfliste für alles,** geliefert als `pruefen_komplett.zip`. Sie steht zum Abhaken im Plan-Dokument, Tab „Prüfen“, und ersetzt alle Prüflisten seit G3. Der Nutzer meldet mit den Nummern, was nicht passt; was er nicht nennt, gilt als gut.

**So geht es los**

1. Godot schließen. `pruefen_komplett.zip` nach `E:\GitHub\TT` entpacken und alle vorhandenen Dateien ersetzen. Es enthält alles, was seit deinem letzten Hochladen dazukam.
2. Godot öffnen und warten, bis die neuen Bilder eingelesen sind. Unten in „Ausgabe“ darf nichts Rotes stehen.
3. F5, „Start“, einen leeren Platz nehmen. Esc überspringt den Prolog.
4. Mit P den Admin-Modus einschalten, mit O das Admin-Fenster öffnen.

**Der Admin-Modus**

| Taste | Was sie tut |
| --- | --- |
| P | Admin-Modus an und aus: zweieinhalbmal so schnell, durch alles gleiten, kein Schaden, Energie immer voll. Unten rechts steht dann ADMIN |
| O | Admin-Fenster: zum nächsten Ziel springen, die Mission erfüllen, in jeden Raum springen, ein Level von vorn beginnen, Gegner besiegen, alles freischalten |
| T halten | Zeitraffer: Alles läuft viermal so schnell, auch Gespräche, Szenen und Fahrten |
| Einfg | nur das Gleiten an und aus, das Tempo bleibt |
| N | nächste Tageszeit |
| F1 | Anzeige mit den Bildern je Sekunde an und aus |

- **Mit Admin-Modus** prüfst du Aussehen, Texte und Ablauf.
- **Ohne Admin-Modus** prüfst du, was schwer ist, wo man hängen bleibt, was wehtut und was nach dem Tod geschieht.
- Bist du an etwas vorbeigeglitten oder gesprungen und die Mission geht nicht weiter: O, „Mission erfüllen“. Ist nach einem Sprung eine Tür zu: kurz P und hindurch.
- Nach einem Sprung fehlen dir Waffen und Münzen: O, „Alles frei, Waffen, Münzen“, dann mit Tab das Schwert anlegen.
- „Level von vorn“ setzt dieses Level und alle späteren zurück. Alles davor gilt als geschafft, der Bär ist dabei.

**So meldest du es mir**

Nenne nur, was nicht passt, mit der Nummer: „C4 zu schwer, G4 hängt am Brunnen“. Was du nicht nennst, gilt als gut. Bei roten Zeilen in „Ausgabe“ schick die erste davon mit.

**A – Steinzeit**

Hin: Dort beginnst du. Später jederzeit mit O, „Steinzeit“.

**Mit Admin-Modus**

- A1 Einmal rundherum: Eiche, Fluss, See, Lager, Höhle, Waldrand. Stimmen die Größen neben der Figur? Fehlt oder stört etwas?
- A2 Zeigt die Zeitkapsel alle Einzelheiten deines Originals?
- A3 In der Höhle hängen oben drei Malereien, E zeigt den Text dazu. Gefallen sie?

**Ohne Admin-Modus, einmal bis zum Einsteigen**

- A4 Bleibst du irgendwo hängen, wo eine Lücke ist? Läuft es flüssig?
- A5 Schriftrolle aufnehmen, dann die Dornen darunter: zu Fuß ein halbes Herz, mit dem Dash keins?
- A6 Wasser, Kühlsystem, Beeren, Honig: Geht alles mit E, auch wenn der Bär danebensteht?
- A7 Eiche von vorn, E: Blätter fallen, der Bär kommt und spricht. Frag ihn mit E: Stimmt die Richtung? Meldet er sich nach zwölf Sekunden mit einer Sprechblase?
- A8 Wildschwein, Affe, Dornen: zu stark, zu schwach, zu schnell?
- A9 Lass dich einmal besiegen: Erwachst du an der Kapsel, und ist der Bär wieder da?
- A10 N, bis es Nacht ist: Leuchten Feuer und Bullauge? Warnt der Bär vor dem Werwolf?

**B – Zeitkapsel**

Hin: Steinzeit beenden und einsteigen, oder O, „Level abschliessen“.

- B1 Stimmt das Größenverhältnis? Ist es zu dunkel, zu blau?
- B2 Lagerkiste links oben: Dinge ablegen, Spiel beenden, neu starten. Liegt alles noch da?
- B3 Kristall in der Mitte: Zeitkarte mit Pfeilen und Maus bedienen. Versteht man sie?
- B4 Kissen des Bären rechts: Schickt ihn E schlafen und nimmt ihn wieder mit?
- B5 Bis zur Antike liegt ein Tuch auf der Werkbank, und die Luke des Händlers ist zu.

**C – Antike: Hafenstadt**

Hin: am Kristall, oder O, „Antike“.

**Mit Admin-Modus**

- C1 Landung: Fliegt der Brocken vorbei, und kommt die Erfinderin angelaufen?
- C2 Umsehen, auch nachts mit N: Stimmen Größen und Abstände? Kommt der Bär überall mit?
- C3 Nach den drei Scheiben die Erfinderin ansprechen: Blickt die Kamera zum Zyklopen?

**Ohne Admin-Modus**

- C4 Sechs Zahnräder am Strand: Sind die Krabben zu leicht, zu schwer?
- C5 Drei Scheiben im Hof: Trifft man gut? Lässt sich Geworfenes wieder aufheben?
- C6 Hirte oben links: Ist das Schafetreiben ohne Erklärung zu verstehen? Wie viele Würfe braucht ein Schaf?
- C7 Philosoph im Fass am Markt: drei Rätsel, dann mit Tab die Laterne anlegen und mit N in die Nacht. Sieht man weiter?
- C8 Einen Wurfstern liegen lassen: Holt ihn die Möwe? Findest du ihr Nest?

**D – Antike: Stadion und Tempel**

Hin: O, „Mission erfüllen“, bis „Der Reif aus Bronze“ dran ist. Dann O, „Stadion“ oder „Tempel der Eule“.

**Ohne Admin-Modus**

- D1 Herkules ansprechen und werfen, seit dem 27.12.2026 nur 30 Sekunden: zu leicht, zu schwer? Nach wie vielen Runden gewinnst du? Ist der Abzug fürs Danebenwerfen fair? Stören die Krüge auf gute Art?
- D2 Nach dem Sieg mit dem Mausrad auf die Kunai wechseln und werfen.
- D3 Tempel, Vorhalle: beide Glocken über die Bronzeschilde treffen. Zeigen die Punkte den Weg, und versteht man es ohne Hilfe?
- D4 Halle der Wächter: einmal mit der Glocke weglocken, einmal kämpfen. Kommt man hinter den Wächter?
- D5 Kammer der Eule: Glocke läuten, mit E das Auge nehmen. Reicht die Zeit? Bleiben die Wächter danach stehen?
- D6 Reif und Kristall zur Erfinderin: Gibt sie dir die Brille? Ist es im Tempel zu dunkel oder zu hell?

**E – Antike: Überfahrt und Zyklop**

Hin: O, „Mission erfüllen“, bis „Ein Boot am Seil“ dran ist. Direkt zum Kampf: bis „Besuch beim Zyklopen“, dann O, „Insel des Zyklopen“, und nach dem Sieg noch einmal „Mission erfüllen“.

**Ohne Admin-Modus**

- E1 Beim Händler am Kran: Schneidet nur ein Kunai das Seil durch? Steigt er mit dir ein?
- E2 Überfahrt: zu lang, zu leicht, zu schwer? Siehst du die roten Kreise rechtzeitig?
- E3 Zyklop: Ist klar, dass er nach Gehör wirft und wann du ihn treffen kannst?
- E4 Eine Glocke läuten und ihn von hinten treffen.
- E5 Ist ihm schwindlig, mit E die Brille aufsetzen. Zweimal wirft er sie ab, dann holst du sie wieder.
- E6 Einmal sterben: Geht es am Zeitanker der Insel mit derselben Runde weiter?
- E7 „Wirf mich in die Stadt!“ wählen, dann zur Erfinderin: Winkt der Zyklop drüben? Ist die Zeitkapsel bereit?

**F – Zeitkapsel nach der Antike: Werkbank und Händler**

Hin: O, „Level abschliessen“ in der Antike. Geld und Material gibt O, „Alles frei, Waffen, Münzen“.

- F1 Werkbank links unten, E: Fällt das Tuch, und öffnet sich nach dem Zettel das Fenster?
- F2 Etwas verbessern: mit E, mit Doppelklick und mit dem Knopf. Sind Preise und Stufen richtig?
- F3 Händler rechts oben: Ist der erste Heiltrank geschenkt? Ist etwas zu billig oder zu teuer? Gefallen seine Sprüche?
- F4 Münzen und Bronze in die Lagerkiste legen: Zählen sie beim Bezahlen mit?
- F5 In ein altes Level reisen: Heißt es im Inventar „Schwert +1“, und schlägt es stärker?
- F6 Dort ohne Admin-Modus treffen lassen, dann Q: Füllen sich zwei Herzen? Mit vollem Leben bleibt die Flasche zu.
- F7 Beenden und neu starten: Tuch weg, Stufen noch da, gekaufte Einzelstücke nicht mehr im Laden?

**G – Mittelalter: Dorf**

Hin: am Kristall, oder O, „Mittelalter“.

- G1 Mit Admin-Modus umsehen: Wirken Häuser, Wege und Burg richtig groß? Leuchten nachts die Laternen, und schläft der Drache im Nest?
- G2 Ohne Admin-Modus einmal durch: Magd am Brunnen, Schmied, Münzen aus den Fässern, Fisch, Getreide, zurück zur Magd, in den Wagen.
- G3 Babydrache: Nervt er zu oft oder zu selten? Holst du ihn ein? Kommen die Münzen zurück?
- G4 Bleibst du irgendwo hängen, auch hinter Häusern? Läuft es flüssig?

**H – Mittelalter: Burg**

Hin: im Wagen, oder O, „Mission erfüllen“, bis „Die Mütze des Narren“ dran ist. Dann O, „Burghof“.

**Ohne Admin-Modus**

- H1 Narr in der Hütte, Kinderkleider von der Leine, V, das Kind fangen: Macht es Spaß? Reichen 45 Sekunden?
- H2 Wachen: Ist klar, wann sie dich sehen? Zu streng, zu leicht?
- H3 Wachstube: Kommt der Witz mit Fass und Drachen an? Ist der Kampf zu schwer oder zu leicht?
- H4 Einmal nicht verstecken, einmal im Kampf sterben: Stehst du danach am Tor der Burg und kannst es noch einmal versuchen?
- H5 Wartet der Bär vor Hütte und Wachstube, und ist er danach wieder da?

**I – Mittelalter: König und Schatzkammer**

Hin: O, „Mission erfüllen“, bis „Ein Gericht für den König“ dran ist. Dann O, „Burgküche“.

**Ohne Admin-Modus**

- I1 Küche: einmal schnell zum Koch, einmal vom Drachen bestehlen lassen und das Gewürz wiederfinden.
- I2 Frack mit V anziehen, zur linken Wache am großen Tor, dem König servieren.
- I3 Schlüssel neben dem Thron holen: Ist klar, wann der König gleich schaut? Zu streng, zu leicht?
- I4 Weinkeller: Findest du einen Weg an den zwei Wachen vorbei? Ist es hell genug?
- I5 Schatzkammer: Ist klar, dass der Hauptmann die Pfeiler zerbrechen soll? Ist er zu schwer oder zu leicht?
- I6 Einmal sterben: Geht es vor der dicken Tür weiter?
- I7 Heimfliegen: Wohnen Mutter und Kind im Dorf, und ist die Zeitkapsel bereit?

**J – Industriezeit: Stadt**

Hin: am Kristall, oder O, „Industriezeit“.

- J1 Mit Admin-Modus umsehen: Gefällt die Stadt? Leuchten nachts Laternen und Fenster?
- J2 Schrottplatz ohne Admin-Modus, sechs Kupferspulen: Kann man dem Kran ausweichen? Rempeln die Kehrer zu oft?
- J3 Bei Frau Funke im Hof Taste 3 zwischen den drei Maschinen: Bleiben alle stehen? Lädt die Säule die Energie wieder auf?
- J4 Fabriktor: Taste 3 genau zwischen den Pförtnern. Geht die Schranke auf, und kommt Fritzi angelaufen?
- J5 Kalle am Kiosk: Zeitungen mit Rechtsklick vor sechs Türen werfen. Reicht die Zeit, ist es zu leicht?

**K – Industriezeit: Fabrik**

Hin: O, „Mission erfüllen“, bis „Fritzis Mama“ dran ist. Dann O, „Packhalle“, „Kesselhaus“, „Presswerk“ oder „Büro“.

**Ohne Admin-Modus**

- K1 Band 1: vorn aufspringen, vor der Klappe RETOUREN herunter. Einmal sitzen bleiben: Landest du bei den Fundsachen?
- K2 Band 2 läuft dir entgegen: den Motor mit Taste 3 anhalten. Reichen drei Sekunden?
- K3 Band 3 mit dem Stempel: lustig oder ärgerlich, wenn er dich zurückschickt?
- K4 Kesselhaus: Sieht man früh genug, wann der Dampf kommt?
- K5 Fritzis Mama gibt Stechkarte und Brot. Öffnet der Hebel das Tor zum Hof, und freut sich Fritzi?
- K6 Stechuhr, dann Presswerk: Sind Pressen und Wachroboter zu leicht, zu schwer?
- K7 Zeitschloss an der Bürotür und am Tresor: Merkt man ohne Hilfe, dass der Zeiger auf der Sechs stehen muss? Ist er am Tresor zu schnell?

**L – Industriezeit: Uhrturm**

Hin: O, „Mission erfüllen“, bis „Der Uhrturm“ dran ist. Dann O, „Zum nächsten Ziel“ oder „Uhrturm“. Direkt zum Kampf: „Mutteruhr“, und nach dem Sieg noch einmal „Mission erfüllen“, solange „Der Uhrturm“ dran ist.

**Ohne Admin-Modus**

- L1 Öffnet der Schlüssel die Tür? Tragen dich die Zahnräder? Einmal fallen: ein halbes Herz weniger und wieder am Rand?
- L2 Pendel: Sieht man, wann der Weg frei ist? Kommt man nur mit dem Dash zur Insel mit der Truhe?
- L3 Oben Zeitanker, Taube und ein winziges Schild. Öffnet der Hebel den Aufzug?
- L4 Taktgeber: Versteht man ohne Hilfe, dass nur der Blitz mit Taste 3 seine Tür öffnet?
- L5 Ist der Kampf zu leicht, zu schwer? Vor allem Runde 3 mit beiden Zeigern.
- L6 Einmal sterben: Geht es am Zeitanker mit derselben Runde weiter?

**Mit Admin-Modus**

- L7 Sechs Uhr: Ist die Szene mit Kuckuck und Mäusen lustig oder zu lang?
- L8 Laufen die Mäuse mit bis zu Frau Funke, auch durch Türen? Gefällt der Feierabend?
- L9 Noch einmal durch die Stadt: Mama bei Fritzi, der Direktor am Bahnhof, der Taktgeber auf der Bank. Ist die Zeitkapsel bereit?

**M – Geheimes über mehrere Epochen**

Hin: erst alle vier Level abschließen, dann über den Kristall in der Zeitkapsel reisen – nicht mit „Level von vorn“, das setzt zurück. Der Admin-Modus darf an sein.

- M1 Wolf: in der Steinzeit mit einer Waffe, nachts, über die Furt zum Werwolf und ihn besiegen. Kommt er danach mit, wenn du ihn ansprichst?
- M2 Den Wolf an seinem Korb in der Zeitkapsel wählen und ins Mittelalter reisen: Warnt er vor den Wachen, bevor man sie sieht?
- M3 Goldenes Vlies: beim Schmied im Mittelalter die Schere kaufen, 8 Münzen, damit zum goldenen Schaf auf der Insel des Zyklopen.
- M4 Alte Eiche: in der Industriezeit mit dem Gärtner am leeren Beet sprechen, die Eichel unter der großen Eiche der Steinzeit holen, im Mittelalter ins Beet beim Bauern stecken. Steht danach in der Stadt eine alte Eiche?

**N – Überall**

- N1 Die Missionsliste verschwindet in großen Kämpfen, beim Wettwerfen und in Szenen. Passt das?
- N2 Die Energie lädt sich langsam von selbst auf. Darf das so bleiben, oder soll sie nur durch Treffer kommen?
- N3 Gefallen die Texte? Schreib einfach dazu, welche nicht.
- N4 Hiebe, Dash, Geschosse, Tab, M, J, V und Esc: alles wie gewohnt?

**O – Testkammer, nur wenn dir etwas auffällt**

Hin: O, „Testkammer“. Dort steht jede Mechanik einzeln: Dorfhof, Übungshof, Übungssaal, Kapselraum, Hafenhof, Tempelhof, Inselhof, Werkhof, Werkhalle, Uhrwerk. Mit O springst du hin.

- O1 Was in einem Level hakt, hier noch einmal probieren. So sehen wir, ob es an der Mechanik oder am Level liegt.

**Q – Neue Bilder vom 28.12.2026** – bestanden am selben Tag: „passt alles“

Am schnellsten mit Admin-Modus: P an, mit O in die Räume springen.

- Q1 Hauptmenü: Gefällt das Titelbild? Sind Titel, Knöpfe und die Hilfezeile gut zu lesen, auch bei „Start“ und „Optionen“?
- Q2 Steinzeit: Höhleneingang, Furt, Dornen, Bienenstock, Schilf, Ameisenhaufen. Stimmen Größe und Farben neben der Figur?
- Q3 Passt die Natur jetzt besser zum Rest als vorher – Bäume, Büsche, Steine, Blumen? Gefällt der zweite Laubbaum?
- Q4 Fell, Stämme und Knochen am Lager und vor der Höhle: gut so, zu viel, woanders?
- Q5 Burg: Tor, Mauer, Türme, Burghof mit Bühne und Brunnen, Wachhaus.
- Q6 Küche, Thronsaal, Weinkeller, Schatzkammer: Bleibst du an einem Möbel hängen, wo keins zu sehen ist?
- Q7 Inventar: Erkennst du Honigwabe, Sense, Suppe, Beeren, Gewürz und Lederrüstung?
- Q8 Industriezeit, nach M4: die uralte Eiche mit der Schaukel.

**R – Cozy-Stil vom 28. bis 31.12.2026**

Hin: O, „Mittelalter“, du landest im Dorf. N schaltet die Tageszeit weiter, in die Burg und ihre Räume springst du mit O.

- R1 Dorf bei Tag: Passen alle Häuser und Dinge in Größe, Farbe und Blickwinkel zusammen und zur Figur?
- R2 N drücken bis zur Nacht: Leuchten Fenster, Laternen, Esse und Backofen so, wie du es dir vorstellst? Oder soll die Nacht blauer sein?
- R3 Um die Häuser herum und hinter ihnen durchgehen: Bleibst du irgendwo hängen, wo nichts steht?
- R4 Gefällt dir der ruhigere Boden im Dorf und im Burghof? Dann bekommt ihn die Steinzeit auch.
- R5 Burg, Küche, Keller, Schatzkammer: Deine Bögen haben jetzt ihre eigenen Farben. Besser so?
- R6 Burghof: in die Hütte des Narren und in die Küche gehen, dich im offenen Fass verstecken, im Westen an der Mauer entlangschleichen.
- R7 Wachstube, Narrenhütte und Küche von innen: Passen die Möbel, kommst du überall durch?
- R8 Eine Truhe öffnen, an einem Zeitanker speichern. In der Testkammer Hebel, Druckplatte, Holztür und Gitter: Sieht man, was an ist und was aus?
- R9 Beladener Wagen im Dorf: Sieht man deine Augen im Heu?
- R10 O, „Antike“: einmal durch die ganze Stadt, dann mit N dasselbe bei Nacht. Passen Häuser, Stände, Bäume und Schiffe in der Größe zusammen und zu den Figuren? Bleibst du irgendwo hängen, wo nichts steht?
- R11 Hinter Tempel, Kuppelhäusern, Werkstatt und Leuchtturm durchgehen: Werden sie blass, damit du dich siehst?
- R12 O, „Mission erfüllen“, bis „Der Reif aus Bronze“ dran ist: Geht das Tor am Stadion auf? Am Tempel die Stufen hoch, zwischen den Säulen durch und hinein: Glocken, Kerzen, die Eule mit ihrem Auge.
- R13 Am Kran mit einem Kunai das Seil durchschneiden, dann hinüberfahren: Fällt das Boot richtig, liegt es gut im Wasser, passen Ruder und Schaum? Auf der Insel die Höhle.
- R14 In die Zeitkapsel gehen: Passen Podest, Pult mit Kristall, Sessel, Regal, Tank, Kissen und Korb in Größe und Farbe zusammen? Lagerkiste öffnen, am Kristall die Zeitkarte. Ist die Antike geschafft: das Tuch von der Werkbank ziehen, im Laden einkaufen.
- R15 O, „Industriezeit“: einmal durch die ganze Stadt, dann mit N dasselbe bei Nacht. Passen Häuser, Bahnhof, Straßenbahn, Zäune und Laternen in der Größe zusammen und zu den Figuren? Bleibst du irgendwo hängen, wo nichts steht?
- R16 Durch das Fabriktor auf den Hof, dann in Packhalle, Kesselhaus und Uhrturm: Gehen Tore und Turmtür richtig auf, stehst du davor und nicht dahinter? Sitzen die Zeiger an Turm, Bahnhof und Straßenuhr mittig?
- R17 Hinter Reihenhäusern, Bahnhof, Straßenbahn, Fabrikmauer und Blechzaun durchgehen: Werden sie blass, damit du dich siehst?
- R18 Zeitungen austragen: Liegen die Matten vor den richtigen Türen, triffst du sie gut? Ganz am Ende: Schauen die Mäuse aus den Fenstern der Straßenbahn?

**P – Wenn alles passt**

- P1 In GitHub Desktop alles übernehmen und hochladen, auch die `.uid`- und `.import`-Dateien und `project.godot`.
