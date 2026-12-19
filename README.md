# TimeTraveller

2D-Action-RPG über einen Zeitreisenden, gebaut mit Godot 4 – Modul für Modul.

- Wo das Projekt steht und was im Code existiert: `docs/projekt_stand.md`
- Der ausführliche Plan als Richtlinie: https://claude.ai/artifact/VsJhWxFHsnRPmCMFcH483R

## Öffnen

1. Godot 4.7 starten, im Projektmanager „Importieren“ wählen und diesen Ordner angeben.
2. F5 startet die Startszene `levels/boot/boot.tscn` mit dem Hauptmenü: „Start“ öffnet die Spielstand-Auswahl mit drei Plätzen – ein leerer beginnt ein neues Spiel mit dem Prolog und dann in der Steinzeit, ohne Waffen und Geschosse; ein belegter setzt dort fort, wo er aufgehört hat –, dazu „Optionen“ und „Beenden“.
3. Jede Mechanik entsteht zuerst in der Testkammer (`levels/test_chamber/`). Im Debug-Build erreicht man sie über das Zeitreise-Fenster in der Zeitkapsel oder mit F6 im Editor; Pos1 schaltet dort alles frei und legt Geschosse und Katana hin.

## Ordner

| Ordner | Inhalt |
| --- | --- |
| `autoload/` | Globale Dienste: EventBus, Tastenbelegung, Spielstand mit drei Plätzen, Szenenwechsel, Ton |
| `components/` | Bausteine für alle: Bild, Effekte, Splitter, Leben, Lebensleiste, Trefferzonen, Angriffe, Dash, Vorräte, Inventar, Geschoss-Wahl, Interaktion, Beute, Aufsammeln, Beute-Einblendung, Ausrüstung, Zustandsautomat, Sehen und Hören, Sprechblase, Blick im Gespräch, Spielstand (`persistent/` für Dinge der Welt, `player_progress/` für die Spielfigur), Ereignisse für Missionen (`mission_cue/`), seit dem 12.12.2026 der Rückstoß (`knockback/`), seit L1a Bedingung aus einem Missionsziel (`mission_condition/`), Gespräch mit Aktion (`talk_action/`), Sperre für Gesperrtes an der Spielfigur (`unlock_gate/`), Freiflug und Unverwundbarkeit zum Testen (`debug_powers/`), seit T1 ein Licht, das nachts angeht (`night_light/`), und das Dasein nach Tageszeit (`day_phase_gate/`), seit T2 das Revier (`territory/`), seit C4 Ereignisse für Missionen aus Merkern (`flag_cue/`), seit N1 die Wegfindung: die begehbare Fläche eines Levels (`level_navigation/`) und der Weg für alles, was läuft (`navigator/`), seit N2 das Gehen von selbst – Wegpunkte, Pausen, Schlafplatz (`wander/`) |
| `entities/` | Figuren und Bewegliches: `player/` – seit A4a mit dem `PlayerTeleporter`, der Figuren durch Durchgänge versetzt –, `enemies/` – Grundszene, Gegnertypen (Nahkämpfer, Fernkämpfer, seit C1 Stürmer, seit C3 Flieger), fertige Gegner, Angriffs-Module in `attacks/`, Zustände in `states/`, seit T2 in `wolf/` der Wolf, der nachts zum Werwolf wird, seit T3 in `bee_swarm/` der Bienenschwarm und der `EnemySpawner`, der gerufene Gegner erscheinen lässt, seit C1 in `wild_boar/` das Wildschwein und `SleepyEnemy` für Gegner, die schlafen, seit C3 in `monkey/` der Affe und in `bat/` die Fledermaus –, `npcs/` – Grundszene, fertige NPCs und Auftraggeber, seit T4 in `extras/` die Statisten: die Klasse `ExtraNpc`, in `ant_hill/` der Ameisenhaufen mit seinen Ameisen und seit N2 in `wanderer/` der Statist, der geht und steht –, seit C4 in `clan/` die Sippe der Steinzeit: Jäger, Sammlerin und Schamane –, seit L1a `companions/` – Begleiter wie der Bär, ihr `CompanionSpawner` und die Baupläne der Liste aller Begleiter –, `dummy/`, `projectile/`, `effect/`, `debris/`, `pickup/` |
| `abilities/` | Fähigkeiten: Schnelligkeit, Unsichtbarkeit, Stun; der Dash ist ein Baustein in `components/dash/` |
| `items/` | Baupläne für Gegenstände, Geschosse, Ausrüstung und Beute-Listen; die Gegenstände selbst liegen in `data/items/` – Geschosse, Materialien, Schlüssel, Ausrüstung –, die Listen in `data/loot/` |
| `dialogs/` | Baupläne für Gespräche: Gespräch, Zeile, Antwort, Sprecher und der DialogRunner, der den Weg durch ein Gespräch kennt; die Gespräche selbst liegen in `data/dialogs/` |
| `unlocks/` | Baupläne für Freischaltungen – eine Freischaltung und die Liste aller; die Liste selbst steht in `data/unlocks/unlocks.tres` |
| `options/` | Die Einstellungen des Spielers – `GameOptions`, statisch, ohne globalen Dienst – und der Bauplan ihrer Grundwerte; die Grundwerte stehen in `data/ui/options.tres`, die Einstellungen des Spielers in `user://options.cfg` |
| `missions/` | Baupläne für Missionen – Missionen-Datei eines Levels, Mission, Ziele – und der `MissionTracker`, die eine Stelle für die Missionen eines Levels; die Missionen selbst liegen je Level in `data/missions/` |
| `world/` | Dinge der Welt: `view/` die Ansicht – Zoom der Welt und die Kachel als Maß –, Schadensfeld, Türen, Hebel, Druckplatten, Zerstörbares, Truhen, Zeitanker, Ausgang eines Levels, `room/` Räume und der `RoomWatcher`, `time_capsule/` die Zeitkapsel im Level, `time_console/` die Zeitsteuerung in der Zeitkapsel, `unlock_pickup/` Fundstücke, die eine Mechanik freischalten, seit M21 `harvestable/` Erntbares – Beerenbusch, Quelle, seit der Nachbesserung von L1a `water_shore` für Wasser am ganzen Ufer –, `deposit/` Abgabestellen – das Kühlsystem der Zeitkapsel –, `sign_post/` Schilder, seit A4a `passage/` Durchgänge an andere Orte im Level, etwa in eine Höhle, seit L1a `great_oak/` die große Eiche aus dem Rätsel, `cave_sign/` Zeichen an der Höhlenwand, `mission_area/` Flächen, die Missionen melden, seit T1 `day_night/` Tag & Nacht – Uhr, Tönung, Räume drinnen – und `campfire/` das Lagerfeuer, seit T3 `beehive/` der Bienenstock mit seinen Bienen – bis T3 lag er in `harvestable/` – und `flower/` Blumen für die Bienen, seit C4 `branch/` Äste zum Aufheben |
| `levels/` | `boot/` die Startszene, `prologue/` der Prolog, `level.gd` die Grundlage der Level, `level_frame/` was jedes Level braucht, die fünf Epochen `stone_age/`, `antiquity/`, `middle_ages/`, `industrial_age/`, `future/` – noch Platzhalter –, `test_chamber/` die Testkammer, `test_field/` das Testfeld, `time_capsule/` die Zeitkapsel innen; dazu die Baupläne der Reisedaten (`level_info.gd`, `travel_settings.gd`) und der Epochen (`epoch_info.gd`, `epoch_settings.gd`) – die Daten selbst stehen in `data/world/travel.tres` und `data/world/epochs.tres` |
| `ui/` | Oberfläche: `hud/` die Anzeige am Bildrand, `inventory/` das Inventarfenster, `theme/` das Holz-Thema für Fenster, `dialog/` das Dialogfenster mit eigenem Thema, `missions/` die Missionsliste und die Hinweise, `menus/` die Menüs – Hauptmenü, Spielstand-Auswahl, Optionen, Tastenbelegung, Pausenmenü, Nachfrage, das Missionsfenster, das Zeitreise-Fenster – mit eigenem Holz-Thema, `crosshair/`, `debug/` für Entwickler-Anzeigen |
| `data/` | Werte-Dateien (`.tres`): Balancing, Gegner, Skins, Gegenstände, Effekte, Beute, Gespräche, Missionen, Freischaltungen, Oberfläche, Reisedaten, Epochen, seit T1 Tag & Nacht (`world/day_night.tres`), seit N1 die Wegfindung (`world/navigation.tres`), `story/` der Text des Prologs, seit A4a `tiles/` die Kachel-Sets der Level, seit L1a `companions/` die Begleiter, seit N2 `npcs/` das Gehen der Statisten (`npcs/wander.tres`) |
| `assets/` | Grafik und Ton – siehe `assets/README.md` |
| `docs/` | Stand-Datei und Grafik-Katalog; von Godot ignoriert |
| `tools/` | Hilfsskripte; von Godot ignoriert |

## Tastenbelegung

Sie steht in `autoload/input_setup.gd` und lässt sich dort ändern.

| Eingabe | Aktion im Code |
| --- | --- |
| W A S D | `move_up`, `move_left`, `move_down`, `move_right` |
| Maus bewegen | Fadenkreuz; die Figur blickt dann zur Maus, sonst in Laufrichtung – Werte in `data/player/look.tres` |
| Linksklick | `attack_primary` |
| Rechtsklick | `attack_secondary` |
| Mausrad runter / hoch | `ammo_next`, `ammo_previous` – nächstes oder voriges Geschoss |
| Leertaste, Maustaste 4 | `dash` |
| Umschalt | `sprint` |
| Strg | `sneak` |
| E | `interact` |
| Q | `use_potion` |
| 1 2 3 | `ability_1`, `ability_2`, `ability_3` |
| Tab | `inventory` |
| M | `mission_window` – Fenster mit allen Missionen; M oder Esc schließt es. Bis zur Nachbesserung von L1a hieß die Aktion `map` und öffnete auch die Karte |
| J | `mission_toggle` – Missionsliste ein- und ausklappen; ein Klick auf ihre Überschrift geht auch |
| Esc | `pause` – öffnet und schließt das Pausenmenü; ist ein Inventar oder Gespräch offen, schließt Esc zuerst das |

**In den Menüs** – Pfeiltasten oder W A S D wählen, Enter oder Leertaste drücken, Esc geht zurück; die Maus geht überall. Ein Schieberegler wird mit Pfeil links und rechts oder A und D verstellt. Das Lösch-Symbol der Spielstände geht nur mit der Maus. Die Tastenbelegung zeigen die Optionen an; ändern lässt sie sich dort noch nicht. Im Missionsfenster auf M blättern W und S, die Pfeiltasten hoch und runter und das Mausrad.

**Im Gespräch** – die Figur nimmt dann keine Eingaben an, deshalb dürfen die Tasten doppelt belegt sein:

| Eingabe | Aktion im Code | Wirkung |
| --- | --- | --- |
| E, Leertaste, Linksklick | `dialog_next` | Text ganz zeigen, dann weiter |
| 1 2 3 | `dialog_choice_1`, `dialog_choice_2`, `dialog_choice_3` | Antwort wählen; die Maus geht auch |
| Esc | `pause` | Gespräch abbrechen |

**Entwickler-Tasten**

| Eingabe | Aktion im Code | Wirkung |
| --- | --- | --- |
| F1 | `debug_toggle_overlay` | Debug-Anzeige ein- und ausblenden |
| F2 | `debug_restart_room` | Raum neu laden wie ein Tod ohne Tod |
| F3 | `debug_cycle_zoom` | in der Testkammer: Zoom der Welt 1 bis 4 durchschalten; der Wert steht in `data/world/view.tres` |
| F4 | `debug_delete_save` | nur im Debug-Build: Spielstand des offenen Platzes löschen, dort neues Spiel – mit Prolog, Esc überspringt ihn – in der Steinzeit |
| Bild auf | `debug_complete_level` | nur im Debug-Build: Level abschließen ohne Nachfrage – wie „Einsteigen“ an der Zeitkapsel |
| Bild ab | `debug_leave_level` | nur im Debug-Build: Reise abbrechen ohne Nachfrage – wie „Abbrechen“ an der Zeitkapsel |
| Ende | `debug_quit_game` | nur im Debug-Build: Spiel beenden wie mit dem X am Fenster, mit Speichern |
| Pos1 | `debug_unlock_all` | nur im Debug-Build: alles freischalten und Test-Gegenstände vor die Figur legen – Pfeile, Kunai, Shuriken, Dynamit, Katana aus `data/loot/debug_items.tres`. Das gilt für den ganzen Spielstand: Nach dem Abschluss eines Levels ist es in allen frei. Wer die Steinzeit wie ein neues Spiel testen will, nimmt einen leeren Platz |
| Einfg | `debug_free_flight` | nur im Debug-Build: Freiflug an und aus – die Figur geht durch Wände, Blöcke und Gegner |
| Entf | `debug_invulnerable` | nur im Debug-Build: Unverwundbarkeit an und aus |
| N | `debug_next_daytime` | nur im Debug-Build: zum Beginn der nächsten Tageszeit springen – Morgen, Tag, Abend, Nacht; nur wo die Uhr läuft, also nicht in der Zeitkapsel |

F2, F4, Bild auf, Bild ab, Ende, Pos1, Einfg und Entf gelten in jedem Level und in der Zeitkapsel; sie liegen im Knoten `DebugKeys`. Freiflug und Unverwundbarkeit setzt der Baustein `DebugPowers` an der Spielfigur um (`components/debug_powers/`); beide bleiben an, bis die Taste noch einmal gedrückt wird oder das Spiel endet, und oben in der Mitte steht kurz „Freiflug an“ oder „Unverwundbar aus“. N liegt in der Uhr für Tag & Nacht (`DayNightClock`). F5 bis F10 gehören im eingebetteten Spiel dem Editor – F9 hält das Spiel an und lässt es weiterlaufen, F10 rückt das angehaltene Spiel ein Bild weiter –, deshalb liegt dort keine Test-Taste.

F5 bis F8 sind im Godot-Editor belegt (Starten, Szene starten, Pause, Stopp); läuft das Spiel im Editor eingebettet, kämen sie nicht im Spiel an.

## Spielstand

- Drei Plätze, je eine Datei: `user://saves/slot_1.json` bis `slot_3.json`, unter Windows in `%APPDATA%\Godot\app_userdata\TimeTraveller\saves\`. Sie sind lesbares JSON. Der Spielstand von vor M20 ist Platz 1.
- Seit M21 schreibt das Spiel Version 2. Ältere Spielstände mit Version 1 laufen weiter: Den Nahkampf, damals immer frei, behalten sie.
- Gewählt wird in der Spielstand-Auswahl des Hauptmenüs; dort zeigt jeder belegte Platz, wo es weitergeht, die Spielzeit und wann zuletzt gespeichert wurde. Löschen geht nur dort, mit der Maus und mit Nachfrage.
- Gespeichert wird beim Rasten am Zeitanker, beim Tod, bei F2, beim Einsteigen in die Zeitkapsel und beim Abbrechen einer Reise, vor jeder Reise in ein Level, mit „Hauptmenü“ und „Spiel beenden“ im Pausenmenü und beim Schließen des Fensters. Im Hauptmenü wird nichts geschrieben. Der Stopp-Knopf des Editors beendet ohne Speichern.
- Den Fortschritt und die Spielzeit führt `GameState`, in die Datei schreibt `SaveManager`. Ein leerer Platz beginnt ein neues Spiel.

## Menüs und Optionen

- Hauptmenü in der Startszene: „Start“ – Spielstand-Auswahl –, „Optionen“, „Beenden“ sofort, ohne Rückfrage.
- Pausenmenü mit Esc in jedem Level und in der Zeitkapsel; im Einzelspiel hält die Welt an. „Weiter“, „Optionen“, „Reise abbrechen“ – nur in einem Level, mit derselben Frage wie an der Zeitkapsel –, „Hauptmenü“ und „Spiel beenden“, beide mit Speichern.
- Optionen: Lautstärke für alles, Musik und Geräusche – zu hören erst mit dem Ton (A3) –, Vollbild und die Tastenbelegung zum Ansehen. Sie gelten sofort und stehen in `user://options.cfg`, dazu, ob die Missionsliste eingeklappt ist. Die Audio-Busse `Music` und `Sounds` stehen in `default_bus_layout.tres`.
- Vollbild lässt Godot nicht umschalten, solange das Spiel im Editor eingebettet läuft; die Optionen zeigen dann einen Hinweis.
- Missionsfenster auf M, in jedem Level und in der Zeitkapsel (`ui/menus/mission_window/`): alle angenommenen Missionen mit Beschreibung und Zielen, oben der Name des Levels. Die Welt läuft dabei weiter, nur die Figur bleibt stehen. Werte in `data/ui/mission_window.tres`. Die Karte aus M20b ist mit der Nachbesserung von L1a auf Wunsch ganz entfallen.
- Ein neues Menü: eine Szene mit einem `CanvasLayer` und einem Skript, das von `ui/menus/menu_screen.gd` erbt, darin `Root` mit dem Thema `ui/menus/menu_theme.tres` und `Window`; Muster sind die Menüs in `ui/menus/`.

## Beute

- Was die Figur mit E holt – Truhen, Beerenbüsche, Bienenstock, Wasser – und Belohnungen von NPCs und Missionen kommen seit dem 05.12.2026 direkt in ihr Inventar. Passt etwas nicht mehr hinein, springt der Rest heraus und liegt am Boden.
- Was beim Kämpfen und Zerschlagen herausfällt – Gegner, Töpfe, Kisten, Bäume, Steine –, liegt am Boden; die Figur sammelt es beim Drüberlaufen ein.
- Über dem Kopf der Figur steht kurz, was dazukam: Symbol, Name und Menge, etwa „Wasser 1x“; Gleiches zählt hoch. Passt nichts mehr hinein, steht dort rot „Inventar voll“ (`components/loot_toast/`, Werte in `data/ui/loot_toast.tres`).
- Gewürfelt wird im `LootDropper`, verteilt im `LootSpawner` des Levels – die eine Stelle für Beute. Beute für eine bestimmte Figur bestellt man mit `EventBus.loot_granted`; ein Ding, dessen Beute direkt kommen soll, bekommt am `LootDropper` `give_to_actor` – sein Signal schickt die Figur als ersten Wert mit, etwa `opened(actor)`.

## Missionen

- Je Level eine Datei mit allen seinen Missionen, etwa `data/missions/test_chamber.tres`; das Level trägt sie beim Knoten `MissionTracker` ein. Jede Mission hat einen Namen, einen Titel, Ziele – ein Ereignis oder Gegenstände – und auf Wunsch eine Belohnung.
- Ein Ereignis meldet der Baustein `components/mission_cue/`, etwa am Höhlenmenschen „caveman_defeated“, wenn er fällt. Seit L1a auch eine `MissionArea` (`world/mission_area/`), wenn jemand ihre Fläche betritt – „Ort erreichen“, etwa „Höhle betreten“ –, und Dinge wie die Zeichen an der Höhlenwand.
- Ein Ding, das erst nach einem Missionsziel reagieren soll, bekommt den Baustein `components/mission_condition/` (seit L1a): Mission und Ziel wählen, das Ding fragt `is_met`.
- Was einmal geschieht und als Merker in `GameState` steht, zählt mit dem Baustein `components/flag_cue/` (seit C4) für Missionen: Er meldet sein Ereignis, sobald der Merker gesetzt wird, und noch einmal, wenn eine Mission beginnt, während er schon gesetzt ist – so zählt auch, was vor der Mission geschah.
- Nebenmissionen, die erst bei einer späteren Reise erfüllbar sind, bleiben einfach offen: Der Abschluss des Levels nimmt sie mit in die Zeitkapsel, die nächste Reise lädt sie wieder – so „Der Fluch des Wolfes“.
- Geheime Nebenmissionen (seit dem 19.12.2026): In der Missionen-Datei bei einer Nebenmission `hidden` anhaken. Man erfährt nur im Gespräch von ihr – ein kleines Easter Egg. Solange sie läuft oder bereit ist, steht sie weder in der Liste unter den Herzen noch im Fenster auf M, und es kommt kein „Neue Mission“. Ist sie erfüllt, steht kurz „Geheimnis gelüftet“ mit ihrem Titel oben in der Mitte; danach steht sie im Fenster auf M bei den erfüllten, als „Geheim – erfüllt“. Den Text des Hinweises ändert `secret_done_text` in `data/ui/missions.tres`; leer: kein Hinweis. Eine Pflichtmission bleibt immer sichtbar – sonst wüsste niemand, warum der Weg zu ist. Geheim ist bisher „Der Fluch des Wolfes“.
- Gesprächszeilen starten oder übergeben eine Mission (`start_mission`, `hand_in_mission`); ein Auftraggeber ist ein NPC mit dem Skript `entities/npcs/quest_giver.gd`.
- Sind alle Pflichtmissionen erfüllt, meldet der `MissionTracker` den Kanal `missions_done`: Die Zeitkapsel im Level ist dann bereit zur Rückreise.

## Zeitkapsel, Level und Räume

- Die Zeitkapsel steht am Landepunkt jedes Levels (`world/time_capsule/`). Vor ihr erscheint die Figur bei der Ankunft – die Zeitkapsel landet – und nach dem Tod, solange sie an keinem Zeitanker gerastet hat.
- E an der Zeitkapsel: Sind alle Pflichtmissionen erfüllt, geht es mit „Einsteigen“ zurück – das Level ist abgeschlossen. Sonst fragt sie, ob die Reise abgebrochen wird; dann ist der Fortschritt im Level verloren.
- Innen ist die Zeitkapsel die Lobby (`levels/time_capsule/`): ausrüsten mit Tab, am Kristall – der Zeitsteuerung – das Ziel wählen. Es gibt sie, sobald ein Level abgeschlossen ist; vorher beginnt ein Abbruch das Level von vorn.
- In der Steinzeit ist die Zeitkapsel bei der Landung beschädigt: Ihre Texte sagen das, und erst die Pflichtmissionen – seit L1a Wasser fürs Kühlsystem, Proviant, das Rätsel an der Höhlenwand – machen sie wieder flott. Erst danach gibt es die Lobby.
- Zeitreise-Fenster (`ui/menus/time_travel/`, seit M21): E am Kristall zeigt alle Epochen in der Reihenfolge der Reise – abgeschlossen, offen oder grau „erst nach der Antike“ –, darunter im Debug-Build Testkammer und Testfeld. Fehlt das Fenster, führt der Kristall wie früher das Gespräch.
- Epochen (`data/world/epochs.tres`, seit M21): Steinzeit, Antike, Mittelalter, Industriezeit, Zukunft. Eine Epoche ist offen, sobald die vorige abgeschlossen ist – das entscheidet `GameState`. Dazu der Freischaltplan: welche Mechanik in welcher Epoche frei wird; spätestens der Abschluss der Epoche schaltet sie frei.
- Szenenwechsel macht nur der `SceneManager`, mit Überblendung. Die Ziele stehen in `data/world/travel.tres`.
- Ein neues Level: eine Szene mit dem Skript `levels/level.gd` an der Wurzel, Räume aus `world/room/room.tscn`, Wände, die Zeitkapsel, ein `MissionTracker` mit seiner Missionen-Datei und als letztes Kind `levels/level_frame/level_frame.tscn`; dazu ein Eintrag in `data/world/travel.tres` und – als Epoche – in `data/world/epochs.tres`, sonst unter `test_levels`.
- Räume: Ein Level besteht aus Räumen in seiner Szene. Die Kamera folgt seit M20 immer der Figur, auch über Raum- und Levelränder hinaus; außerhalb ist der dunkle Hintergrund zu sehen. Die Raumkamera aus M18 – im Raum bleiben, beim Wechsel hinübergleiten – lässt sich in `data/player/camera.tres` mit `mode` „ROOM“ zurückholen.

## Level bauen (seit A4)

Die Level malt der Nutzer im Godot-Editor. Muster ist die Steinzeit, `levels/stone_age/stone_age.tscn`.

- Ebenen: direkt unter der Wurzel fünf `TileMapLayer` mit dem Kachel-Set des Levels, für die Steinzeit `data/tiles/stone_age.tres`:

  | Ebene | Zeichenebene | Wofür |
  | --- | --- | --- |
  | `Ground` | -10 | Boden: Gras, Erde, Sand, Höhlenboden, Wasser |
  | `Details` | -5 | flach auf dem Boden: Spuren, Knochen, Fell, kleines Gras, Kiesel |
  | `Objects` | 0, nach Höhe | was aufragt: Bäume, Stümpfe, Stämme, Felsen, Sträucher, Farne, Schilf, Pilze, großes Gras, Klippen, Mauern |
  | `Objects2` | 0, nach Höhe | wie `Objects`, für Überlappungen |
  | `Overhead` | 10 | liegt immer über der Figur: Höhlendecke, Kronendach |

- Nach Höhe (Y-Sort): Wurzel, Räume und die beiden `Objects`-Ebenen haben Y-Sort an; der LevelFrame sortiert Figur, Beute und Geschosse mit hinein. Wer weiter unten im Bild steht, wird später gezeichnet. Ein neuer Knoten, der Dinge gruppiert, braucht ebenfalls Y-Sort. Kacheln, die zu einem hohen Ding gehören, bekommen im Kachel-Set einen Sortierpunkt („Y Sort Origin“) an dessen Fuß.
- Zeichenebenen von unten: Boden der Räume -20, Bodenkacheln -10, Flaches -5, die Welt 0, darüber 10; Lebensleisten und Sprechblasen 40, Effekte 50, Hinweise 100.
- Kollision im Kachel-Set: Physik-Ebene 0 liegt auf `world` – Wände, Felsen, Stämme halten Figuren, Gegner, Geschosse und Blicke auf. Physik-Ebene 1 liegt auf `water` (Ebene 8) – Wasser und Gruben halten nur Figuren und Gegner auf; Geschosse und Blicke gehen darüber.
- Kachel oder Szene: Alles mit Verhalten ist eine Szene, die man in einen Raum zieht – Beerenbusch, Bienenstock, Truhe, fällbarer Baum, Tür, NPC, Gegner, Zeitanker, ein Ast zum Aufheben (`entities/pickup/pickup.tscn`). Keine Szenen-Kacheln im Kachel-Set: Deren Zustand merkt sich der Spielstand nicht.
- Räume: `world/room/room.tscn`, Kante an Kante, ohne Überlappung. `draw_floor` malt eine Grundfarbe unter die Kacheln.
- Höhle und andere Orte im Level: `world/passage/passage.tscn` ins Level ziehen, darunter eine `CollisionShape2D` als Feld legen, `target` auf den Durchgang der anderen Seite stellen, `arrival_offset` als Ankunftspunkt außerhalb des Felds. Betritt die Figur das Feld, blendet das Bild aus und ein, und sie steht auf der anderen Seite. In der Steinzeit: `Clearing/CaveEntrance` und `Cave/CaveExit`; die Höhle liegt in derselben Szene bei (0, 2048), weit weg von der Oberwelt.
- Wasser schöpfen: einmal `world/harvestable/water_shore.tscn` ins Level ziehen, Ort egal. Beim Start sucht es alles Wasser im Level – Körper auf der Kollisions-Ebene 8 „water“ und Kacheln mit Physik-Ebene 1 – und macht das ganze Ufer bedienbar: Wer am Wasser steht, sieht E und schöpft 1 Wasser, es springt vor ihm heraus. Gemaltes Wasser gehört von selbst dazu.
- Nicht kaputtmachen: Name und Eltern von Dingen mit Zustand – ihr Pfad ist die Kennung im Spielstand –, `level_id`, `room_id`, die Kennungen der Missionen, den Pfad der Level-Szene. `LevelFrame` bleibt das letzte Kind.
- Kamera: Sie schaut bis zu 64 Pixel voraus. Hinter begehbaren Stellen etwa 11 Kacheln seitlich und 8 oben und unten füllen, sonst ist der dunkle Hintergrund zu sehen.

## Steinzeit und Begleiter (seit L1a)

Die Logik von Level 1 steht, mit Platzhaltern statt Grafik. Die Anordnung folgt der Skizze des Nutzers: ein Raum `Clearing` mit 60 × 60 Kacheln, die Zeitkapsel in der Mitte, oben links die große Eiche mit Pilzen, unten links die Höhle, unten rechts der See, oben rechts der Fluss als Grenze zur Zone des Wolfes.

- Missionen in `data/missions/stone_age.tres`, alle Pflicht: „Besorge Wasser für das Kühlsystem“ – Wasser am Fluss oder am See, ins Kühlsystem neben der Zeitkapsel –, „Besorge Proviant“ – 5 Beeren und 1 Honig – und „Löse das Rätsel an der Höhlenwand“ – die Höhle betreten, das Rätsel lösen, zurück zur Zeitkapsel.
- Rätsel: In der Höhle hängen drei Zeichen (`world/cave_sign/`); E zeigt, was sie darstellen – bis es Bilder gibt, als Text. Wer die Höhle betreten hat – die Fläche `Cave/CaveVisit` meldet „cave_entered“ –, kann mit der großen Eiche (`world/great_oak/`) sprechen, vorher zeigt sie kein E. Seit der Nachbesserung genügt ein E, nur von vorn – unten vor dem Stamm: Viele Blätter fallen, und der Bär tritt hinter der Eiche hervor, stellt sich neben die Figur, beide sehen sich an, er brummt. Dann folgt er; ist er an der Zeitkapsel, ist das Rätsel gelöst.
- Begleiter (`entities/companions/`): Wer sich anschließt, entscheidet `GameState`; darum bittet etwa die Eiche mit `companion_join_requested`. Der `CompanionSpawner` im LevelFrame setzt jeden Begleiter in jedem Level und in der Zeitkapsel neben die Figur, auch nach Tod und Laden. Er folgt, holt auf, springt mit durch Durchgänge und neben die Figur, wenn er festhängt. Ein Abbruch der Reise verwirft ihn wie alles, was im Level dazukam. Alle Begleiter stehen in `data/companions/companions.tres`, die Werte des Bären in `data/companions/bear.tres`.
- Platzhalter: Fluss, Furt und See liegen unter `Clearing/Water` – Wasser auf der Kollisions-Ebene 8 „water“, die Furt ohne Kollision. Wer Wasser malt, löscht sie und malt Wasserkacheln mit Physik-Ebene 1; `WaterShore` findet das gemalte Wasser von selbst. Dazu `Clearing/Walls`, `Clearing/CaveRock` und die Pilze `Clearing/Mushrooms`. Dinge mit Verhalten – Eiche, Büsche, Bienenstock, Zeichen, Durchgänge, die Flächen `CapsuleArrival` an der Zeitkapsel und `CaveVisit` in der Höhle – bleiben Szenen und werden nur verschoben.
- Kollisions-Ebene 9 „companion“: Darauf liegen die Begleiter. Niemand stößt an sie; eine `MissionArea` mit Maske 9 und der Gruppe „companions“ erkennt sie – so `CapsuleArrival` an der Zeitkapsel.
- Bilder für Bär, Eiche, Bienenstock und Zeichen kommen mit den Grafiken: der Bär als Kind `CharacterView` mit Skin, die anderen über ihre Platzhalter.

## Tag & Nacht (seit T1)

- Ein Tag dauert 12 Minuten: 30 s Morgen, 7 min Tag, 30 s Abend, 4 min Nacht. Dauer, Farben, Hinweise und Levels ohne Tageszeiten stehen in `data/world/day_night.tres`.
- Die Uhr (`world/day_night/day_night_clock.tscn`, im LevelFrame) läuft nur im Level mit laufender Reise. Jede Reise beginnt am Morgen; in der Zeitkapsel steht die Zeit still. Die Uhrzeit gehört zum Levelstand: Nach Rasten, Tod und Laden geht es dort weiter; Rasten überspringt die Nacht nicht; das Pausenmenü hält die Uhr an.
- Meldungen im EventBus: `day_time_changed` in jedem Bild, `day_phase_changed` beim Wechsel, `day_time_requested` – wer den Stand sofort braucht, fragt so. Ohne Uhr ist Tag.
- Tönung: `DayNightView` im LevelFrame färbt die Welt – Abend orange, Nacht bläulich gedimmt, Morgen rosa. Anzeigen in der Welt bleiben hell mit einem `CanvasItemMaterial`, Light Mode „Unshaded“ – so Taste E, Beute-Einblendung, Schadenszahlen, Sprechblasen, Lebensleisten und Hinweise; neue Anzeigen bekommen es auch, Effekte über `unshaded` in ihrer Werte-Datei.
- Drinnen: `world/day_night/room_ambient.tscn` als Kind eines Raums – dort gilt eine feste Farbe, und Lichter leuchten immer; so die Höhle.
- Licht: `components/night_light/night_light.tscn` als Kind eines Dings; Farbe, Reichweite (`texture_scale`), Stärke (`full_energy`) und Flackern (`flicker`) im Inspektor. Es geht mit der Dunkelheit an – an der Figur, der Zeitkapsel und dem Lagerfeuer.
- Nach Tageszeit da sein: `components/day_phase_gate/day_phase_gate.tscn` als Kind, im Inspektor die Tageszeiten wählen (`phases`); sonst ist das Ding unsichtbar und angehalten. Seit T2 kann es nur Bescheid sagen: `hide_when_away` und `stop_when_away` aus, dann hört das Ding auf `active_changed` – so der Wolf.
- Gegner sehen nachts 60 % so weit: `night_sight_factor` in ihren Sicht-Werten (`PerceptionStats`); 1 heißt wie am Tag.
- Lagerfeuer: `world/campfire/campfire.tscn` – brennt von Abend bis Morgen; in der Testkammer neben der Zeitkapsel.
- HUD: Sonne oder Mond unten rechts.

## Wolf & Werwolf (seit T2)

- Ein Tier, zwei Gestalten: `entities/enemies/wolf/wolf.tscn`. Am Morgen und am Tag ein friedlicher Wolf, am Abend und in der Nacht ein Werwolf. Zu Beginn des Abends verwandelt er sich – etwa 1,5 s, das Bild wechselt immer schneller zwischen beiden Gestalten, am Ende eine Staubwolke –, zu Beginn des Morgens zurück, auch mitten in der Jagd. Gesteuert von der Uhr aus T1 über sein Kind `NightGate`, ein `DayPhaseGate`, das nur Bescheid sagt.
- Revier: `components/territory/territory.tscn` ins Level legen und im 2D-Editor die Ecken setzen; beim Wolf im Inspektor bei `territory` wählen. Ohne Eintrag nimmt er das Revier, in dem er steht. Im Spiel ist es unsichtbar, außer mit `debug_draw` – in der Testkammer an, F1 blendet es aus.
- Wolf am Tag: streift im Revier umher, weicht der Figur ab 3 Kacheln aus, greift nie an, ist nicht zu treffen und nicht zu betäuben.
- Werwolf in der Nacht: ein Nahkämpfer aus dem Baukasten – sieht nachts so weit wie am Tag, verfolgt und beißt, ein Herz je Biss. Er jagt nur im Revier: Verlässt die Figur es, sucht er kurz an der Grenze und kehrt um. Den Bären greift er nicht an.
- Besiegt stirbt er nicht: Der Fluch bricht – oben in der Mitte „Der Fluch ist gebrochen“ –, und er bleibt für immer der friedliche Wolf. Gemerkt als Merker `werewolf_curse_broken` in `GameState` (`has_flag`, `set_flag`; Bitte mit `flag_requested`); ein Abbruch der Reise verwirft ihn. Der Wolf der Testkammer hat einen eigenen Merker.
- Steinzeit: das Revier oben rechts jenseits des Flusses (`Clearing/WolfTerritory`), die Furt gehört dazu – der gefährliche Übergang. Dort gibt es nur den Dash: ausweichen und fliehen. Testkammer: die Wolfswiese unter der Halle, durch die Lücke in der unteren Wand.
- Werte: `data/enemies/wolf.tres` (Bilder, Wolf am Tag, Verwandlung, Hinweis) und für den Werwolf `werewolf.tres`, `werewolf_health.tres`, `werewolf_perception.tres`, `werewolf_bite.tres`, `werewolf_attack.tres`. Bilder sind Platzhalter: `data/skins/wolf.tres` – der graue Hund aus dem Paket, nur von der Seite (`side_view`) – und `werewolf.tres`.
- Jeder Gegner kann ein Revier bekommen (`territory` an `Enemy`): Er bemerkt und verfolgt dann nur Figuren darin. Streifen statt Patrouille: dem Zustand `Patrol` das Skript `entities/enemies/states/roam_state.gd` geben.

## Bienen (seit T3)

- Bienenstock: `world/beehive/beehive.tscn`. E gibt einmal Honig, die Bienen bleiben friedlich – die Mission „Proviant“ braucht ihn. Am Morgen und am Tag fliegen drei bis fünf Bienen zu den Blumen in der Nähe, sammeln ein paar Sekunden Nektar und fliegen zurück; am Abend kehren sie heim, nachts bleiben sie im Stock. Sie fliegen über allem, ohne Kollision, mit Schatten am Boden; rein fürs Auge.
- Blumen: `world/flower/flower.tscn` (rot) und `flower_white.tscn` (weiß) in die Nähe eines Stocks legen – Bienen fliegen Blumen im Umkreis von 8 Kacheln an, ohne Blumen schwirren sie um den Stock.
- Zerstören mit jeder Waffe – Schwert, Steine, Wurfwaffen, Dynamit –, in der Steinzeit also erst bei einer späteren Reise. 30 Leben: drei Schwerthiebe oder zwei Steine. Zerstört: Splitter, Bienenwabe und Honig fallen heraus, die Bienen sind weg, E gibt nichts mehr, Ereignis `beehive_destroyed` für Missionen. Er bleibt zerstört, auch nach Tod und Laden; ein Abbruch der Reise stellt ihn wieder her.
- Schwarm: `entities/enemies/bee_swarm/bee_swarm.tscn` quillt aus dem zerstörten Stock und fliegt zu der Figur, von der der letzte Treffer kam, auch wenn sie aus der Ferne geworfen hat. Ist sie weiter weg als 8 Kacheln, fliegt er sie mit 110 Pixeln je Sekunde an – schneller, als sie geht –; ist sie ihm einmal so nah, jagt er mit 90 – langsamer, als sie sprintet. Er jagt etwa 15 s, je Stich ein Viertel Herz, höchstens einer je Sekunde. Sprinten und der Dash helfen, gehen nicht; ist die Figur nach dem Erreichen eine Sekunde weiter als 8 Kacheln weg oder unsichtbar, verfliegt er früher. Treffen lässt er sich nicht.
- Gegner, die erst im Spiel dazukommen, bestellt man über `EventBus.enemy_requested(szene, ort, angaben)`; gebaut werden sie allein vom `EnemySpawner` im `LevelFrame` – in der Testkammer direkt unter der Wurzel. Die Angaben reicht er an `apply_setup()` des Gegners, beim Schwarm die Richtung des letzten Treffers.
- Werte: `data/animals/bees.tres` (Zahl, Flug, Nektar, Pausen, Aussehen), `data/enemies/bee_swarm.tres` (Tempo im Anflug und danach, Dauer, Stich), `data/destructibles/beehive_health.tres` (30 Leben), Beute in `data/loot/beehive_destroyed.tres`, der neue Gegenstand Bienenwabe in `data/items/honeycomb.tres`. Bilder sind Platzhalter: Die Bienen malt der Code, bis in `bees.tres` ein Bild eingetragen ist; Blumen aus `TilesetFloorDetail.png`, die Bienenwabe ist das Symbol `GemYellow.png`.

## Statisten (seit T4)

- Statisten sind NPCs, die die Welt nur beleben: Sie gehen ihre Wege, lassen sich nicht ansprechen, nicht angreifen und vom Spieler nicht beeinflussen, haben keine Kollision und entscheiden nichts. Jeder Rechner lässt seine Statisten selbst laufen, der Spielstand merkt sich nichts von ihnen.
- Grundlage: die Klasse `ExtraNpc` (`entities/npcs/extras/extra_npc.gd`), Gruppe `extras`. Ein neuer Statist erbt sie und liegt in einem eigenen Ordner unter `entities/npcs/extras/`. Hat er ein Kind `DayGate` (ein `DayPhaseGate`, das nur Bescheid sagt), ist er nur zu dessen Tageszeiten aktiv.
- Die ersten Statisten sind die Ameisen; seit N2 dazu der Wanderer, der geht und steht – siehe „Statisten, die gehen (seit N2)“.

## Ameisen (seit T4)

- Ameisenhaufen: `entities/npcs/extras/ant_hill/ant_hill.tscn` ins Level ziehen, etwa in einen Raum, in die Nähe eines Ziels wie eines Buschs. Ein kleiner Hügel flach am Boden, ohne Kollision – die Figur geht darüber.
- Ameisenstraße: Der Haufen ist selbst die Linie. Den Knoten wählen, oben in der Leiste die Werkzeuge für Punkte nehmen und die Linie Punkt für Punkt vom Haufen zum Ziel ziehen – wie das Revier des Wolfs; „Editierbare Kinder“ braucht es nicht. Im Spiel ist sie unsichtbar, außer mit `debug_draw` – in der Testkammer an, F1 blendet sie aus. Ohne Punkte laufen die Ameisen zu einem Punkt in der Nähe.
- Ameisen: sechs bis zwölf je Haufen, Statisten. Sie verlassen den Bau nacheinander mit kleinen Abständen und laufen als Kolonne bis zum Ende der Linie, bleiben dort kurz stehen und laufen zurück; hin und zurück je ein Pixel neben der Linie, leicht schlängelnd. Am Morgen und am Tag unterwegs, am Abend laufen alle heim, nachts sind sie im Bau. Beginnt das Level am Tag, sind sie schon unterwegs.
- Unbeeinflusst: Figuren und Begleiter laufen über sie hinweg, die Ameisen gehen einfach weiter. Unter allen Figuren, nicht angreifbar.
- Werte: `data/animals/ants.tres` (Zahl, Tempo, Abstände, Pausen, Spur, Aussehen). Bilder sind Platzhalter: Die Ameisen malt der Code – zwei dunkelbraune Pixel –, bis in `ants.tres` ein Bild eingetragen ist; der Hügel besteht aus Flächen im Kind `Mound` – für ein eigenes Bild `Mound` löschen und ein `Sprite2D` anhängen. Den Eingang des Baus stellt `entrance` am Kind `AntColony`.
- Später als Bonus: Die Ameisen tragen kleine Dinge, etwa Blätter.
- Abschalten: den Haufen löschen; nur `AntColony` löschen gibt einen Hügel ohne Ameisen; ohne das Kind `AntColony/DayGate` laufen sie auch nachts.

## Wildschwein (seit C1)

- Gegnertyp Stürmer: `entities/enemies/charge_enemy.tscn` – ein Gegner aus dem Baukasten mit dem Angriffs-Modul `EnemyChargeAttack` (`entities/enemies/attacks/`) als `Attacks/Charge` und der Trefferzone `ChargeHitbox`. Er verfolgt nicht: `Brain/Alert` hat das Skript `states/wary_state.gd` – wachsam –, `Brain/Chase` das Skript `states/settle_state.gd` – nach dem Angriff zurück in den gewohnten Ablauf. Ein fertiger Gegner erbt die Szene und bringt Skin und Werte mit – so das Wildschwein.
- Ablauf (seit dem Test von C1): Er grast. Bemerkt er die Figur, bleibt er stehen, blickt zu ihr, und über ihm steht „?“, solange er wachsam ist. Kommt sie ihm näher als 3 Kacheln, erscheint „!“: Er dreht sich 0,4 s zu ihr und zittert – Staub an den Hufen –, läuft 10 Pixel im Trab an und stürmt dann mit 250 Pixeln je Sekunde los. Jeder Ansturm ist 8 Kacheln lang, der Anlauf zählt mit: Den Endpunkt errechnet er beim Loslaufen (seit dem 12.12.2026). Solange die Figur in seinem Sichtfeld beim Ansturm ist – 30°, 15° nach jeder Seite –, lenkt er leicht nach, höchstens 30° je Sekunde; der Endpunkt wandert mit. Verlässt sie es, rennt er geradeaus bis zum Endpunkt ins Leere und hält dort an. Trifft er sie, ist der Angriff vollendet: Er hält an, sie verliert ein Herz und wird 2 Kacheln in seine Laufrichtung zurückgestoßen. Prallt er gegen Fels, Baum oder Wand, ist er 2,5 s benommen – der weiße Ring wie bei Stun; am Rand seines Reviers hält er an. Danach grast er weiter; sieht er die Figur noch, wird er wieder wachsam. Verliert er sie 1,5 s, grast er weiter. Nach 1,5 s kann er wieder stürmen.
- Ausweichen: beim „!“ oder sobald er anläuft zur Seite gehen – schnell genug, dass er nicht nachlenken kann; sicher mit dem Dash. Wer zu spät ausweicht oder schräg wegläuft, wird getroffen. Steht hinter der Figur ein Fels auf seiner Strecke, prallt er dagegen.
- Rückstoß: `components/knockback/knockback.tscn` neben die Hurtbox einer Figur hängen – die Spielfigur hat ihn. Eine Hitbox mit `knockback` über 0 schiebt das Ziel, wenn sie Schaden macht, so weit weg, in `knockback_time`; der Ansturm setzt beides aus `knockback_tiles` und `knockback_time` seiner Werte und als Richtung seine Laufrichtung. Solange der Rückstoß läuft, lenkt die Figur nicht, dasht, schlägt und schießt nicht; an Wänden rutscht sie entlang.
- Wildschwein: `entities/enemies/wild_boar/wild_boar.tscn` – grast am Morgen und am Tag in seinem Revier (`territory`, wie beim Wolf), 40 Leben. Das Bild ist ein Platzhalter: das Wildschwein aus dem Paket, nur von der Seite (`side_view`).
- Schlafen: Gegner mit dem Skript `entities/enemies/sleepy_enemy.gd` (`SleepyEnemy`) schlafen zu den Tageszeiten ihres Kinds `SleepGate`, eines `DayPhaseGate`, das nur Bescheid sagt – das Wildschwein am Abend und in der Nacht. Dann steht er still im Zustand `Sleep` (`states/sleep_state.gd`), bemerkt niemanden, und über ihm steht „zZ“ (`SleepEmote`). Ist er wachsam oder stürmt er, schläft er erst, wenn er wieder grast. Ein Treffer weckt ihn – ahnungslos zählt er doppelt –, danach legt er sich wieder hin.
- Steinzeit: links der Zeitkapsel auf der Lichtung, `Clearing/BoarTerritory` mit den Felsen `BoarRockA` und `BoarRockB`. Testkammer: links auf der Wolfswiese, das Revier gelb.
- Werte: `data/enemies/wild_boar.tres` (Tempo, Zeiten), `wild_boar_health.tres`, `wild_boar_perception.tres`, `wild_boar_attack.tres` (freie Sicht, Verschnaufen) und `wild_boar_charge.tres` (Abstand, Vorwarnung, Anlauf, Tempo, Lenken, Strecke, Schaden, Rückstoß, Benommenheit; Bauplan `ChargeStats`). Bild `data/skins/wild_boar.tres`, Effekte `data/effects/charge_windup.tres`, `charge_crash.tres` und `emote_sleep.tres`, das „?“ ist `emote_search.tres`, Beute `data/loot/wild_boar.tres` – noch leer.
- Abschalten: den Knoten löschen; `Attacks/Charge` mit `enabled` aus – er ist dann nur wachsam; ohne `SleepGate` schläft er nie; ohne `WaryEmote` fehlt nur das „?“.

## Affe & Fledermäuse (seit C3)

- Affe: `entities/enemies/monkey/monkey.tscn` – ein Fernkämpfer aus dem Baukasten, der an seinem Baum sitzt und nie weggeht: In `data/enemies/monkey.tres` sind alle Tempi 0. Sieht er die Figur – rundum bis 6 Kacheln, nur mit freier Sicht –, zeigt er „!“ und wirft Früchte: 100 Pixel je Sekunde, höchstens 7 Kacheln, ein Viertel Herz, etwa alle 2 s. Felsen, Bäume und Wände halten die Frucht auf; steht etwas zwischen ihm und der Figur, wirft er nicht. Am Abend und in der Nacht schläft er wie das Wildschwein (`SleepyEnemy`). 20 Leben.
- Ins Level: einen Baum mit Kollision auf `world` hinstellen und den Affen davor, nicht in den Stamm. Gegner bemerken nur, wer sie auf dem eigenen Bild hat – bei Zoom 2 senkrecht gut 3 Kacheln, waagerecht 6,5 –; Deckung wirkt deshalb vor allem links und rechts von ihm.
- Fledermäuse zurückgestellt: Seit dem 12.12.2026 steht keine Fledermaus mehr in einem Level – in Godot des Nutzers griffen sie nicht an; darum geht es später. Gegnertyp Flieger, Fledermaus und ihre Werte bleiben als Dateien im Projekt.
- Gegnertyp Flieger: `entities/enemies/flyer_enemy.tscn` – fliegt über allen Figuren, niemand stößt an ihn, er selbst nur an Wände. Sein Angriff ist der Sturzflug: der Ansturm aus C1 ohne Anlauf und ohne Lenken als `Attacks/Dive` mit der Trefferzone `DiveHitbox`. Statt zu verfolgen lauert er – `Brain/Chase` hat das Skript `entities/enemies/states/hover_state.gd`: Ist der Sturzflug bereit, fliegt er auf die Figur zu und stößt herab, sobald sie nah genug ist – seit dem Test von C3, vorher wartete er an seinem Platz –; danach fliegt er an seinen Platz zurück und lauert, bis der nächste bereit ist.
- Fledermaus: `entities/enemies/bat/bat.tscn` – hängt an ihrem Platz und bemerkt die Figur rundum auf 2,5 Kacheln, auch nachts. Dann fliegt sie mit 60 Pixeln je Sekunde auf sie zu – langsamer als die Figur –; ist sie höchstens 3 Kacheln weg, zittert sie 0,4 s und stößt mit 150 Pixeln je Sekunde herab, höchstens 4 Kacheln weit; ein Viertel Herz. Danach fliegt sie zurück an ihren Platz; der nächste Sturzflug frühestens 2 s danach. Sieht sie die Figur 1 s lang nicht – weiter als 5 Kacheln oder nicht mehr auf deren Bild –, hängt sie wieder. Ausweichen: zur Seite, durchdashen oder weggehen. 10 Leben.
- Testkammer: im Ostraum unten rechts der Durchgang in den neuen Affenhain (`Rooms/MonkeyGrove`) mit Baum, Affe und zwei Felsen. Steinzeit: der Affe an einem Baum auf dem Weg von der Zeitkapsel zum See, mit zwei Felsen. Die Fledermäuse standen bis zum 12.12.2026 in der Testhöhle neben dem Zeichen und zwischen den Zeichen der Höhle der Steinzeit.
- Werte: Affe `data/enemies/monkey.tres`, `monkey_health.tres`, `monkey_perception.tres`, `monkey_attack.tres`, die Frucht in `monkey_throw.tres` (Bild `Items/Food/Seed1.png`); Fledermaus `bat.tres`, `bat_health.tres`, `bat_perception.tres`, `bat_attack.tres`, der Sturzflug in `bat_dive.tres` (Bauplan `ChargeStats`). Bilder sind Platzhalter: `data/skins/monkey.tres` – der Affe aus dem Paket, nur von der Seite – und `bat.tres` – die blaue Fledermaus. Beute in `data/loot/monkey.tres` und `bat.tres` – noch leer.
- Abschalten: den Knoten löschen; ohne `SleepGate` schläft der Affe nie; `Attacks/Ranged` beim Affen oder `Attacks/Dive` bei der Fledermaus mit `enabled` aus – sie greifen nicht an.

## Sippe (seit C4)

Die Menschen der Steinzeit sind Freunde: drei NPCs, die es schon gab, als Sippe mit neuen Gesprächen in `entities/npcs/clan/`; die Gespräche in `data/dialogs/clan_*.tres`, die Missionen in der Missionen-Datei des Levels.

- Sammlerin (`clan_gatherer.tscn`, Auftraggeberin) am Lagerfeuer: Nebenmission „Feuerholz“ (`firewood`) – fünf Äste vom Boden, abgegeben bei ihr –, dafür der Fellumhang (`data/items/fur_cloak.tres`), eine Rüstung: jeder Treffer 5 Schaden weniger, ein Viertel Herz; mindestens 1 bleibt.
- Äste: `world/branch/branch.tscn` – ein Pickup mit dem Ast. Drüberlaufen sammelt ihn ein; der Spielstand merkt sich, was aufgesammelt ist.
- Jäger (`clan_hunter.tscn`, Auftraggeber) an der Furt: warnt vor der Nacht und gibt „Der Fluch des Wolfes“ (`wolf_curse`) – seit dem 19.12.2026 eine geheime Nebenmission, von der man nur von ihm erfährt; bereit, sobald der Werwolf besiegt ist –, dafür der Wolfszahn (`data/items/wolf_tooth.tres`), ein Anhänger mit einem Herz mehr. In der Steinzeit hat die Figur keine Waffe: Die Mission bleibt offen, kommt mit dem Abschluss in die Zeitkapsel und läuft bei jeder späteren Reise in die Steinzeit weiter.
- Schamane (`clan_shaman.tscn`) am Lagerfeuer: erzählt vom Reisenden aus den alten Liedern und deutet auf die Höhle; danach spricht er nur noch seinen kurzen Satz.
- Der gebrochene Fluch zählt über den `FlagCue` `CurseCue` – Merker `werewolf_curse_broken`, Ereignis „werewolf_cured“ – auch dann, wenn er vor der Mission gebrochen wurde; in dem Augenblick selbst meldet es auch der `MissionCue` am Wolf.
- Steinzeit: `Clearing/Camp` mit Lagerfeuer, Sammlerin und Schamane unterhalb der Dornen, der Jäger `Clearing/Hunter` unterhalb der Furt, fünf Äste unter `Clearing/Branches` über die Lichtung verteilt – wie auf der Karte im Plan-Dokument. Wer die Steinzeit anordnet, verschiebt `Camp` als Ganzes, den Jäger und die Äste einzeln; umbenennen oder in einen anderen Knoten hängen besser nicht, sonst vergisst ein alter Spielstand, was dort schon erledigt war.
- Testkammer: auf der Wolfswiese unten in der Mitte ein Durchgang ins Lager der Sippe (`Rooms/ClanCamp`) – Lagerfeuer, alle drei, fünf Äste; der Fluch hängt am Werwolf der Wolfswiese mit seinem eigenen Merker.
- Bilder: Die NPCs tragen ihre Skins aus M15 und M17; die Symbole für Fellumhang und Wolfszahn sind Platzhalter, 16 × 16 in den Farben des Pakets, in `assets/test_art/items/`.
- Abschalten: den Knoten löschen – ohne Sammlerin oder Jäger lässt sich ihre Mission nicht annehmen, ohne Äste „Feuerholz“ nicht erfüllen; ohne `CurseCue` zählt der gebrochene Fluch nur, wenn die Mission in dem Augenblick schon läuft.

## Wegfindung (seit N1)

Wer den Baustein `Navigator` hat, geht um Wände, Felsen, Bäume, Kisten und Wasser herum, statt geradewegs aufs Ziel zuzulaufen und hängen zu bleiben.

- Fläche: `components/level_navigation/` rechnet beim Start jedes Levels aus, wo man gehen kann – je Raum (`Room`) die ganze Fläche ohne alles, was dort fest steht: feste Körper und gemalte Kacheln mit Kollision auf den Ebenen „world“, „enemy“ (Töpfe, Kisten, Bäume, Übungspuppen) und „water“. Figuren, Gegner und Begleiter zählen nicht. Von Hand gebacken wird nichts, auch nicht nach dem Umbauen eines Levels. Geht eine Tür auf oder zu oder zerbricht etwas, rechnet sie neu. Sie liegt im `LevelFrame`; die Testkammer hat sie direkt.
- Weg: `components/navigator/` als Kind „Navigator“ an einer Figur, die sich selbst bewegt. Gegner fragen ihn in `move_to()` – in jedem Zustand: Verfolgen, Suchen, Zurück, Patrouille, Streifen –, der Begleiter beim Folgen und Begrüßen. Führt kein Weg zum Ziel, etwa über den Fluss, geht die Figur so nah heran, wie es geht.
- Größenklassen: Jede Figur geht auf der Fläche, die zu ihrem Körper passt – der Navigator misst ihre Kollisionsform selbst. 7 Pixel Abstand für normale Figuren mit Körpern bis 12 Pixel – Durchgänge ab 16 Pixeln bleiben begehbar –, 12 Pixel für große bis 22, etwa den Bär – Durchgänge ab 24 Pixeln. Dazu 1 Pixel Spielraum. Jede größere Klasse ist eine eigene Fläche, als Kind `Radius12` usw. unter `LevelNavigation`.
- Genau gehen: Gegner erreichen jede Ecke ganz, bevor sie abbiegen, und streifen so keine Kanten (`exact` am Navigator, der Standard). Der Begleiter hat Schwung und nimmt Ecken etwas früher (`exact` aus).
- Wer ihn hat: der Bär (alle Begleiter, `companion.tscn`), Höhlenmensch, Steinwerferin und Wolf/Werwolf. Ohne: Wildschwein, Affe, Fledermaus und Bienen – sie bleiben bewusst einfach oder fliegen. Für einen neuen Gegner: `components/navigator/navigator.tscn` als Kind in seine Szene ziehen.
- Werte in `data/world/navigation.tres`: Größenklassen (`agent_radii` 7 und 12), Spielraum (`margin` 1 – größer schiebt normale Figuren in die Klasse 12), Hindernis-Ebenen, Wartezeit vor dem Neurechnen, Abstand zum Wegpunkt (2 Pixel, genau gehend 0,5), ab wann ein neuer Weg gesucht wird. Eine Figur größer als 22 Pixel braucht eine Klasse mehr: einen Wert an `agent_radii` hängen.
- Ansehen: In Godot unter „Debuggen → Sichtbare Navigation“ zeigt das laufende Spiel die Flächen – die der größeren Klassen kleiner darüber – und die Wege.
- Testkammer: im Affenhain unten rechts der Durchgang in den Parcours – oben ein Höhlenmensch mit Wegfindung, unten einer ohne (`enabled` am Navigator aus), vor beiden ein niedriger Felsbogen, über den Gegner hinwegsehen.
- Gut zu wissen: Gegner hören eine Figur nur, wenn sie sich bewegt; wer still steht, wird nur gesehen.
- Abschalten: `LevelNavigation` löschen – alle gehen geradewegs wie vor N1, der Bär springt, wenn er hängt. Einen `Navigator` löschen oder `enabled` aus – nur diese Figur geht geradewegs.

## Statisten, die gehen (seit N2)

- Statist `entities/npcs/extras/wanderer/wanderer.tscn`: ins Level ziehen, in einen Raum, und am Statisten einstellen – Aussehen (`skin`), Wegpunkte (`route`), hin und zurück oder im Kreis (`back_and_forth`), ohne Wegpunkte ein Revier (`area`) oder ein Umkreis (`roam_radius`), Schlafplatz (`sleep_spot`) und wohin er dort blickt (`sleep_look_at`). Nicht am Kind `Wander` einstellen – das bekommt die Werte vom Statisten.
- Wegpunkte: ein `Node2D` neben dem Statisten, darunter je Wegpunkt ein `Marker2D` in der Reihenfolge des Weges; im 2D-Editor verschieben. Den `Node2D` am Statisten als `route` wählen. Ein Wegpunkt im Wasser oder in einem Felsen wird auf den nächsten Punkt gerückt, den man erreicht.
- Er geht um Hindernisse herum (`Navigator`, siehe Wegfindung), bleibt an jedem Punkt 2 bis 5 s stehen und schaut sich um. Steht die Figur oder ein Begleiter im Weg, wartet er und schaut sie an; nach 1,5 s kehrt er um. Keine Kollision, nicht ansprechbar, nicht angreifbar.
- Tageszeit: am Morgen und am Tag unterwegs, abends und nachts am Schlafplatz – das sagt sein Kind `DayGate` (`phases`).
- Werte in `data/npcs/wander.tres`: Tempo 24, Pausen 2 bis 5 s, Umschauen alle 1,3 s, wann jemand im Weg steht, Wartezeit 1,5 s.
- Das Gehen ist der Baustein `components/wander/`; später bekommen ihn auch NPCs, mit denen man spricht – mit `enabled` aus bleiben sie stehen.
- Steinzeit: zwei aus der Sippe unter `Clearing/ClanWalkers` – einer zwischen Lager und Fluss, einer zwischen Lager und Beerenbüschen. Testkammer: zwei im Lager der Sippe unter `Rooms/ClanCamp/Walkers`.
- Abschalten: einen Statisten löschen. Ohne `Navigator` geht er geradewegs, ohne `DayGate` auch nachts, ohne `Wander` steht er still.

## Freischaltungen

- Dash, Nahkampf (seit M21), Fernkampf, Schleichen, Stun, Unsichtbarkeit und Schnelligkeit sind zu Beginn gesperrt; die Taste bewirkt dann nichts, und das HUD zeigt nur, was frei ist. Laufen, Sprinten, E und Inventar sind immer frei. In einem neuen Spiel hat die Figur in der Steinzeit also nur den Dash – sobald sie die Schriftrolle unter der Zeitkapsel aufnimmt –, keine Fähigkeiten auf 1, 2, 3 und keinen Schlag; der Nahkampf kommt mit der Antike.
- Freischaltplan seit M21 (`data/world/epochs.tres`): Steinzeit Dash, Antike Nahkampf, Mittelalter Fernkampf und Schleichen, Industriezeit Stun, Zukunft Unsichtbarkeit und Schnelligkeit.
- Alle Freischaltungen stehen in `data/unlocks/unlocks.tres`: Kennung, Name, Taste für den Hinweis, Symbol, von Anfang an frei oder nicht.
- Frei schaltet nur `GameState`. Darum bitten ein Fundstück (`world/unlock_pickup/`, E daran), die Belohnung einer Mission (`reward_unlocks`) und eine Gesprächszeile (`unlock`). Oben in der Mitte steht dann „Neu freigeschaltet“.
- Freischaltungen gelten für alle Spielfiguren und stehen im Spielstand wie alles andere: Tod und Beenden behalten sie, ein Abbruch der Reise verwirft, was im Level dazukam.
- An der Spielfigur fragt der Baustein `Unlocks` (`components/unlock_gate/`), was frei ist; eine Fähigkeit nennt ihre Freischaltung selbst (`unlock_id`).

## Regeln

- Ein Modul ist ein Ordner mit eigener Szene und eigenem Skript.
- Module kennen sich nicht direkt; Übergreifendes läuft über den EventBus.
- Zahlenwerte stehen in Werte-Dateien, nicht im Code.
- Jedes Modul lässt sich abschalten, ohne dass der Rest abstürzt.
- Dateinamen und Code sind englisch, Texte im Spiel deutsch.
