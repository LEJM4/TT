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
| `components/` | Bausteine für alle: Bild, Effekte, Splitter, Leben, Lebensleiste, Trefferzonen, Angriffe, Dash, Vorräte, Inventar, Geschoss-Wahl, Interaktion, Beute, Aufsammeln, Ausrüstung, Zustandsautomat, Sehen und Hören, Sprechblase, Blick im Gespräch, Spielstand (`persistent/` für Dinge der Welt, `player_progress/` für die Spielfigur), Ereignisse für Missionen (`mission_cue/`), Gespräch mit Aktion (`talk_action/`), Sperre für Gesperrtes an der Spielfigur (`unlock_gate/`), Freiflug und Unverwundbarkeit zum Testen (`debug_powers/`) |
| `entities/` | Figuren und Bewegliches: `player/`, `enemies/` – Grundszene, Gegnertypen (Nahkämpfer, Fernkämpfer), fertige Gegner, Angriffs-Module in `attacks/`, Zustände in `states/` –, `npcs/` – Grundszene, fertige NPCs und Auftraggeber –, `dummy/`, `projectile/`, `effect/`, `debris/`, `pickup/` |
| `abilities/` | Fähigkeiten: Schnelligkeit, Unsichtbarkeit, Stun; der Dash ist ein Baustein in `components/dash/` |
| `items/` | Baupläne für Gegenstände, Geschosse, Ausrüstung und Beute-Listen; die Gegenstände selbst liegen in `data/items/` – Geschosse, Materialien, Schlüssel, Ausrüstung –, die Listen in `data/loot/` |
| `dialogs/` | Baupläne für Gespräche: Gespräch, Zeile, Antwort, Sprecher und der DialogRunner, der den Weg durch ein Gespräch kennt; die Gespräche selbst liegen in `data/dialogs/` |
| `unlocks/` | Baupläne für Freischaltungen – eine Freischaltung und die Liste aller; die Liste selbst steht in `data/unlocks/unlocks.tres` |
| `options/` | Die Einstellungen des Spielers – `GameOptions`, statisch, ohne globalen Dienst – und der Bauplan ihrer Grundwerte; die Grundwerte stehen in `data/ui/options.tres`, die Einstellungen des Spielers in `user://options.cfg` |
| `missions/` | Baupläne für Missionen – Missionen-Datei eines Levels, Mission, Ziele – und der `MissionTracker`, die eine Stelle für die Missionen eines Levels; die Missionen selbst liegen je Level in `data/missions/` |
| `world/` | Dinge der Welt: `view/` die Ansicht – Zoom der Welt und die Kachel als Maß –, Schadensfeld, Türen, Hebel, Druckplatten, Zerstörbares, Truhen, Zeitanker, Ausgang eines Levels, `room/` Räume, der `RoomWatcher` und der `RoomExplorer` für die Karte, `time_capsule/` die Zeitkapsel im Level, `time_console/` die Zeitsteuerung in der Zeitkapsel, `unlock_pickup/` Fundstücke, die eine Mechanik freischalten, seit M21 `harvestable/` Erntbares – Beerenbusch, Quelle –, `deposit/` Abgabestellen – das Kühlsystem der Zeitkapsel –, `sign_post/` Schilder |
| `levels/` | `boot/` die Startszene, `prologue/` der Prolog, `level.gd` die Grundlage der Level, `level_frame/` was jedes Level braucht, die fünf Epochen `stone_age/`, `antiquity/`, `middle_ages/`, `industrial_age/`, `future/` – noch Platzhalter –, `test_chamber/` die Testkammer, `test_field/` das Testfeld, `time_capsule/` die Zeitkapsel innen; dazu die Baupläne der Reisedaten (`level_info.gd`, `travel_settings.gd`) und der Epochen (`epoch_info.gd`, `epoch_settings.gd`) – die Daten selbst stehen in `data/world/travel.tres` und `data/world/epochs.tres` |
| `ui/` | Oberfläche: `hud/` die Anzeige am Bildrand, `inventory/` das Inventarfenster, `theme/` das Holz-Thema für Fenster, `dialog/` das Dialogfenster mit eigenem Thema, `missions/` die Missionsliste und die Hinweise, `menus/` die Menüs – Hauptmenü, Spielstand-Auswahl, Optionen, Tastenbelegung, Pausenmenü, Nachfrage, das Fenster mit Karte und Missionen, das Zeitreise-Fenster – mit eigenem Holz-Thema, `crosshair/`, `debug/` für Entwickler-Anzeigen |
| `data/` | Werte-Dateien (`.tres`): Balancing, Gegner, Skins, Gegenstände, Effekte, Beute, Gespräche, Missionen, Freischaltungen, Oberfläche, Reisedaten, Epochen, `story/` der Text des Prologs |
| `assets/` | Grafik und Ton – siehe `assets/README.md` |
| `docs/` | Stand-Datei und Grafik-Katalog; von Godot ignoriert |
| `tools/` | Hilfsskripte; von Godot ignoriert |

## Tastenbelegung

Sie steht in `autoload/input_setup.gd` und lässt sich dort ändern.

| Eingabe | Aktion im Code |
| --- | --- |
| W A S D | `move_up`, `move_left`, `move_down`, `move_right` |
| Maus bewegen | Fadenkreuz |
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
| M | `map` – Fenster mit Karte und Missionen; M oder Esc schließt es |
| J | `mission_toggle` – Missionsliste ein- und ausklappen; ein Klick auf ihre Überschrift geht auch |
| Esc | `pause` – öffnet und schließt das Pausenmenü; ist ein Inventar oder Gespräch offen, schließt Esc zuerst das |

**In den Menüs** – Pfeiltasten oder W A S D wählen, Enter oder Leertaste drücken, Esc geht zurück; die Maus geht überall. Ein Schieberegler wird mit Pfeil links und rechts oder A und D verstellt. Das Lösch-Symbol der Spielstände geht nur mit der Maus. Die Tastenbelegung zeigen die Optionen an; ändern lässt sie sich dort noch nicht. Im Fenster auf M wechseln A und D, Pfeil links und rechts oder Tab die Seite, W und S blättern.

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
| Pos1 | `debug_unlock_all` | nur im Debug-Build: alles freischalten, alle Räume auf der Karte aufdecken und Test-Gegenstände vor die Figur legen – Pfeile, Kunai, Shuriken, Dynamit, Katana aus `data/loot/debug_items.tres` |
| Einfg | `debug_free_flight` | nur im Debug-Build: Freiflug an und aus – die Figur geht durch Wände, Blöcke und Gegner |
| Entf | `debug_invulnerable` | nur im Debug-Build: Unverwundbarkeit an und aus |

F2, F4, Bild auf, Bild ab, Ende, Pos1, Einfg und Entf gelten in jedem Level und in der Zeitkapsel; sie liegen im Knoten `DebugKeys`. Freiflug und Unverwundbarkeit setzt der Baustein `DebugPowers` an der Spielfigur um (`components/debug_powers/`); beide bleiben an, bis die Taste noch einmal gedrückt wird oder das Spiel endet, und oben in der Mitte steht kurz „Freiflug an“ oder „Unverwundbar aus“.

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
- Karte und Missionen auf M, in jedem Level und in der Zeitkapsel (`ui/menus/map_window/`): Die Karte zeigt die Räume, die schon betreten wurden, dazu die Figuren und die Zeitkapsel; die zweite Seite alle angenommenen Missionen mit Beschreibung und Zielen. Die Welt läuft dabei weiter, nur die Figur bleibt stehen. Was erkundet ist, merkt `GameState` wie offene Truhen; Werte in `data/ui/map.tres`.
- Ein neues Menü: eine Szene mit einem `CanvasLayer` und einem Skript, das von `ui/menus/menu_screen.gd` erbt, darin `Root` mit dem Thema `ui/menus/menu_theme.tres` und `Window`; Muster sind die Menüs in `ui/menus/`.

## Missionen

- Je Level eine Datei mit allen seinen Missionen, etwa `data/missions/test_chamber.tres`; das Level trägt sie beim Knoten `MissionTracker` ein. Jede Mission hat einen Namen, einen Titel, Ziele – ein Ereignis oder Gegenstände – und auf Wunsch eine Belohnung.
- Ein Ereignis meldet der Baustein `components/mission_cue/`, etwa am Höhlenmenschen „caveman_defeated“, wenn er fällt.
- Gesprächszeilen starten oder übergeben eine Mission (`start_mission`, `hand_in_mission`); ein Auftraggeber ist ein NPC mit dem Skript `entities/npcs/quest_giver.gd`.
- Sind alle Pflichtmissionen erfüllt, meldet der `MissionTracker` den Kanal `missions_done`: Die Zeitkapsel im Level ist dann bereit zur Rückreise.

## Zeitkapsel, Level und Räume

- Die Zeitkapsel steht am Landepunkt jedes Levels (`world/time_capsule/`). Vor ihr erscheint die Figur bei der Ankunft – die Zeitkapsel landet – und nach dem Tod, solange sie an keinem Zeitanker gerastet hat.
- E an der Zeitkapsel: Sind alle Pflichtmissionen erfüllt, geht es mit „Einsteigen“ zurück – das Level ist abgeschlossen. Sonst fragt sie, ob die Reise abgebrochen wird; dann ist der Fortschritt im Level verloren.
- Innen ist die Zeitkapsel die Lobby (`levels/time_capsule/`): ausrüsten mit Tab, am Kristall – der Zeitsteuerung – das Ziel wählen. Es gibt sie, sobald ein Level abgeschlossen ist; vorher beginnt ein Abbruch das Level von vorn.
- In der Steinzeit ist die Zeitkapsel bei der Landung beschädigt: Ihre Texte sagen das, und erst die Pflichtmissionen – Beeren sammeln, Wasser fürs Kühlsystem – machen sie wieder flott. Erst danach gibt es die Lobby.
- Zeitreise-Fenster (`ui/menus/time_travel/`, seit M21): E am Kristall zeigt alle Epochen in der Reihenfolge der Reise – abgeschlossen, offen oder grau „erst nach der Antike“ –, darunter im Debug-Build Testkammer und Testfeld. Fehlt das Fenster, führt der Kristall wie früher das Gespräch.
- Epochen (`data/world/epochs.tres`, seit M21): Steinzeit, Antike, Mittelalter, Industriezeit, Zukunft. Eine Epoche ist offen, sobald die vorige abgeschlossen ist – das entscheidet `GameState`. Dazu der Freischaltplan: welche Mechanik in welcher Epoche frei wird; spätestens der Abschluss der Epoche schaltet sie frei.
- Szenenwechsel macht nur der `SceneManager`, mit Überblendung. Die Ziele stehen in `data/world/travel.tres`.
- Ein neues Level: eine Szene mit dem Skript `levels/level.gd` an der Wurzel, Räume aus `world/room/room.tscn`, Wände, die Zeitkapsel, ein `MissionTracker` mit seiner Missionen-Datei und als letztes Kind `levels/level_frame/level_frame.tscn`; dazu ein Eintrag in `data/world/travel.tres` und – als Epoche – in `data/world/epochs.tres`, sonst unter `test_levels`.
- Räume: Ein Level besteht aus Räumen in seiner Szene. Die Kamera folgt seit M20 immer der Figur, auch über Raum- und Levelränder hinaus; außerhalb ist der dunkle Hintergrund zu sehen. Die Raumkamera aus M18 – im Raum bleiben, beim Wechsel hinübergleiten – lässt sich in `data/player/camera.tres` mit `mode` „ROOM“ zurückholen.

## Freischaltungen

- Dash, Nahkampf (seit M21), Fernkampf, Schleichen, Stun, Unsichtbarkeit und Schnelligkeit sind zu Beginn gesperrt; die Taste bewirkt dann nichts, und das HUD zeigt nur, was frei ist. Laufen, Sprinten, E und Inventar sind immer frei.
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
