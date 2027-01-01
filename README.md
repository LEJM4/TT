# TimeTraveller

2D-Action-RPG über einen Zeitreisenden, gebaut mit Godot 4 – Modul für Modul.

- Wo das Projekt steht und was im Code existiert: `docs/projekt_stand.md`
- Der ausführliche Plan als Richtlinie: https://claude.ai/artifact/VsJhWxFHsnRPmCMFcH483R

## Öffnen

1. Godot 4.7 starten, im Projektmanager „Importieren“ wählen und diesen Ordner angeben.
2. F5 startet die Startszene `levels/boot/boot.tscn` mit dem Hauptmenü: „Start“ öffnet die Spielstand-Auswahl mit drei Plätzen – ein leerer beginnt ein neues Spiel mit dem Prolog und dann in der Steinzeit, ohne Waffen und Geschosse; ein belegter setzt dort fort, wo er aufgehört hat –, dazu „Optionen“ und „Beenden“.
3. Jede Mechanik entsteht zuerst in der Testkammer (`levels/test_chamber/`). Im Debug-Build erreicht man sie über die Zeitkarte in der Zeitkapsel oder mit F6 im Editor; Pos1 schaltet dort alles frei und legt Geschosse und Katana hin.

## Ordner

| Ordner | Inhalt |
| --- | --- |
| `autoload/` | Globale Dienste: EventBus, Tastenbelegung, Spielstand mit drei Plätzen, Szenenwechsel, Ton |
| `components/` | Bausteine für alle: Bild, Effekte, Splitter, Leben, Lebensleiste, Trefferzonen, Angriffe, Dash, Vorräte, Inventar, Geschoss-Wahl, Interaktion, Beute, Aufsammeln, Beute-Einblendung, Ausrüstung, Zustandsautomat, Sehen und Hören, Sprechblase, Blick im Gespräch, Spielstand (`persistent/` für Dinge der Welt, `player_progress/` für die Spielfigur), Ereignisse für Missionen (`mission_cue/`), seit dem 12.12.2026 der Rückstoß (`knockback/`), seit L1a Bedingung aus einem Missionsziel (`mission_condition/`), Gespräch mit Aktion (`talk_action/`), Sperre für Gesperrtes an der Spielfigur (`unlock_gate/`), Freiflug und Unverwundbarkeit zum Testen (`debug_powers/`), seit T1 ein Licht, das nachts angeht (`night_light/`), und das Dasein nach Tageszeit (`day_phase_gate/`), seit T2 das Revier (`territory/`), seit C4 Ereignisse für Missionen aus Merkern (`flag_cue/`), seit N1 die Wegfindung: die begehbare Fläche eines Levels (`level_navigation/`) und der Weg für alles, was läuft (`navigator/`), seit N2 das Gehen von selbst – Wegpunkte, Pausen, Schlafplatz (`wander/`), seit A4b durchsichtige Bäume, wenn jemand dahinter steht (`see_through/`), seit L1d Tipps eines Begleiters (`hint_giver/`), seit L3a sich verstecken (`hideable/`) und ein NPC, der nach einer Mission an einen anderen Platz geht (`spot_mover/`), seit L3b sich verkleiden (`disguise/`), jemanden packen und wegbringen (`catcher/`) und Dinge, die erst mit einer Mission da sind (`mission_gate/`), seit L3c ein leichter Schläfer (`napper/`), Ansturm, der Dinge zerbricht (`rammer/`), und Meldung auf einem Kanal (`switch_cue/`), seit Z Tiere, die sich anschließen wollen (`companion_offer/`), und das Wittern des Wolfs (`danger_sense/`) |
| `entities/` | Figuren und Bewegliches: `player/` – seit A4a mit dem `PlayerTeleporter`, der Figuren durch Durchgänge versetzt –, `enemies/` – Grundszene, Gegnertypen (Nahkämpfer, Fernkämpfer, seit C1 Stürmer, seit C3 Flieger), fertige Gegner, Angriffs-Module in `attacks/`, Zustände in `states/`, seit T2 in `wolf/` der Wolf, der nachts zum Werwolf wird, seit T3 in `bee_swarm/` der Bienenschwarm und der `EnemySpawner`, der gerufene Gegner erscheinen lässt, seit C1 in `wild_boar/` das Wildschwein und `SleepyEnemy` für Gegner, die schlafen, seit C3 in `monkey/` der Affe und in `bat/` die Fledermaus –, `npcs/` – Grundszene, fertige NPCs und Auftraggeber, seit T4 in `extras/` die Statisten: die Klasse `ExtraNpc`, in `ant_hill/` der Ameisenhaufen mit seinen Ameisen und seit N2 in `wanderer/` der Statist, der geht und steht –, seit C4 in `clan/` die Sippe der Steinzeit: Jäger, Sammlerin und Schamane –, seit L3a der `Trader`, ein Händler, und in `village/` die Leute des Dorfs, seit L3b in `castle/` die der Burg und `tag_kid/` das Fangen, seit L3c `king/` der König und `gatekeeper/` die Torwache, `creatures/` – seit L3a der Babydrache und die Klasse `Thief`, seit L3c `mother_dragon/` –, seit L1a `companions/` – Begleiter wie der Bär, ihr `CompanionSpawner` und die Baupläne der Liste aller Begleiter –, `dummy/`, `projectile/`, `effect/`, `debris/`, `pickup/` |
| `abilities/` | Fähigkeiten: Schnelligkeit, Unsichtbarkeit, Stun; der Dash ist ein Baustein in `components/dash/` |
| `items/` | Baupläne für Gegenstände, Geschosse, Ausrüstung, Tränke (Z2) und Beute-Listen; die Gegenstände selbst liegen in `data/items/` – Geschosse, Materialien, Schlüssel, Ausrüstung –, die Listen in `data/loot/` |
| `dialogs/` | Baupläne für Gespräche: Gespräch, Zeile, Antwort, Sprecher und der DialogRunner, der den Weg durch ein Gespräch kennt; die Gespräche selbst liegen in `data/dialogs/` |
| `unlocks/` | Baupläne für Freischaltungen – eine Freischaltung und die Liste aller; die Liste selbst steht in `data/unlocks/unlocks.tres` |
| `options/` | Die Einstellungen des Spielers – `GameOptions`, statisch, ohne globalen Dienst – und der Bauplan ihrer Grundwerte; die Grundwerte stehen in `data/ui/options.tres`, die Einstellungen des Spielers in `user://options.cfg` |
| `missions/` | Baupläne für Missionen – Missionen-Datei eines Levels, Mission, Ziele – und der `MissionTracker`, die eine Stelle für die Missionen eines Levels; die Missionen selbst liegen je Level in `data/missions/` |
| `hints/` | Tipps des Begleiters (L1d): Baupläne für Tipp, Liste und Werte und der `HintGuide`, der weiß, welcher Tipp gerade weiterhilft; die Tipps selbst liegen je Level in `data/hints/levels/` |
| `trades/` | Bauplan für Angebote eines Händlers (L3a): was er gibt und was es kostet; seit Z2 auch für einen Laden mit vielen Angeboten (`shop_stock.gd`, `shop_offer.gd`) und das Bezahlen aus Inventar und Lagerkiste (`purse.gd`); die Angebote selbst liegen in `data/trades/` |
| `upgrades/` | Baupläne für die Werkbank (Z2): Stufe, Stufen eines Gegenstands, Liste aller; die Stufen selbst liegen in `data/upgrades/` |
| `world/` | Dinge der Welt: `view/` die Ansicht – Zoom der Welt, die Kachel als Maß und seit A4b die volle Auflösung (`SharpView`) –, seit A4b `nature/` Bäume, Büsche, Steine, Gras, Pilze und Blumen zum Hineinziehen ins Level, seit A4c dazu fertige Flecken aus Gras, Blumen und Schilf und der Höhleneingang `cave_mouth`, `thorns/` Dornenranken, die verletzen, Schadensfeld, Türen, Hebel, Druckplatten, Zerstörbares, Truhen, Zeitanker, Ausgang eines Levels, `room/` Räume und der `RoomWatcher`, `time_capsule/` die Zeitkapsel im Level, `time_console/` die Zeitsteuerung in der Zeitkapsel, `unlock_pickup/` Fundstücke, die eine Mechanik freischalten, seit M21 `harvestable/` Erntbares – Beerenbusch, Quelle, seit der Nachbesserung von L1a `water_shore` für Wasser am ganzen Ufer –, `deposit/` Abgabestellen – das Kühlsystem der Zeitkapsel –, `sign_post/` Schilder, seit A4a `passage/` Durchgänge an andere Orte im Level, etwa in eine Höhle, seit L1a `great_oak/` die große Eiche aus dem Rätsel, `cave_sign/` Zeichen an der Höhlenwand, `mission_area/` Flächen, die Missionen melden, seit T1 `day_night/` Tag & Nacht – Uhr, Tönung, Räume drinnen – und `campfire/` das Lagerfeuer, seit T3 `beehive/` der Bienenstock mit seinen Bienen – bis T3 lag er in `harvestable/` – und `flower/` Blumen für die Bienen, seit C4 `branch/` Äste zum Aufheben, seit L3a `village/` Häuser, Buden, Zäune und Kleinkram fürs Dorf, `castle/` Mauer, Turm, Tor und Banner der Burg, `hide_spot/` Verstecke, `wagon/` der Wagen der Dorfmagd, `hoard/` das Nest des Babydrachen, seit L3b `interior/` Möbel, `ambush/` der Hinterhalt in der Wachstube und in `castle/` Bühne, Wachhaus und Brunnen, seit L3c `search_spot/` Stellen zum Durchsuchen, `chain/` Ketten, `rescue/` die Rettung der Drachenmutter und in `castle/` alles für Küche, Thronsaal, Keller und Schatzkammer, seit Z `storage_chest/` die Lagerkiste, `companion_place/` Kissen und Korb und `capsule/` die Einrichtung der Zeitkapsel |
| `levels/` | `boot/` die Startszene, `prologue/` der Prolog, `level.gd` die Grundlage der Level, `level_frame/` was jedes Level braucht, die fünf Epochen `stone_age/`, `antiquity/`, `middle_ages/`, `industrial_age/`, `future/` – die Zukunft noch ein Platzhalter, die Industriezeit seit L4a mit der Stadt, seit L4b mit der Fabrik, seit L4c mit dem Uhrturm, die Antike seit L2a mit der Hafenstadt, seit L2b mit Stadion und Tempel, seit L2c mit der Überfahrt und der Insel des Zyklopen, das Mittelalter ist seit L3c einmal ganz spielbar –, `test_chamber/` die Testkammer, `test_field/` das Testfeld, `time_capsule/` die Zeitkapsel innen; dazu die Baupläne der Reisedaten (`level_info.gd`, `travel_settings.gd`) und der Epochen (`epoch_info.gd`, `epoch_settings.gd`) – die Daten selbst stehen in `data/world/travel.tres` und `data/world/epochs.tres` |
| `ui/` | Oberfläche: `hud/` die Anzeige am Bildrand, `inventory/` das Inventarfenster, `theme/` das Holz-Thema für Fenster, `dialog/` das Dialogfenster mit eigenem Thema, `missions/` die Missionsliste und die Hinweise, `menus/` die Menüs – Hauptmenü, Spielstand-Auswahl, Optionen, Tastenbelegung, Pausenmenü, Nachfrage, das Missionsfenster, die Zeitkarte, das Lagerfenster, seit Z2 Werkbank und Laden, das Zeitreise-Fenster – mit eigenem Holz-Thema, `crosshair/`, `debug/` für Entwickler-Anzeigen |
| `data/` | Werte-Dateien (`.tres`): Balancing, Gegner, Skins, Gegenstände, Effekte, Beute, Gespräche, Missionen, Freischaltungen, Oberfläche, Reisedaten, Epochen, seit T1 Tag & Nacht (`world/day_night.tres`), seit N1 die Wegfindung (`world/navigation.tres`), `story/` der Text des Prologs, seit A4a `tiles/` die Kachel-Sets der Level, seit L1a `companions/` die Begleiter, seit N2 `npcs/` das Gehen der Statisten (`npcs/wander.tres`), seit L1d `hints/` die Tipps des Bären, seit L3a `trades/` die Angebote der Händler und `creatures/` der Babydrache, seit L3b `costumes/` die Verkleidungen, seit Z2 `upgrades/` die Stufen der Werkbank |
| `assets/` | Grafik und Ton – siehe `assets/README.md` |
| `docs/` | Stand-Datei und Grafik-Katalog, in `archiv/` alle Einzelheiten und die Geschichte, in `pruefung/` Prüfskripte von Claude; von Godot ignoriert |
| `CLAUDE.md`, `.claude/`, `.devcontainer/` | Claude Code auf dem Laptop: Anweisungen, Freigaben und der Container, in dem es läuft – VS Code öffnet ihn mit „Dev Containers: Reopen in Container“; von Godot ignoriert |
| `tools/` | Hilfsskripte in Python, von Godot ignoriert: `fit_images.py` macht aus Bildern der Bild-KI fertige Bilder für das Spiel, `make_cozy_house.py` daraus die Szene eines Hauses mit Fuß, Lichtern und Rauch, `make_cozy_things.py` setzt kleine Dinge ein und leitet weitere Bilder ab, etwa den umgelegten Hebel oder das Schiff im Wasser, `cozy_city.py` hilft ihm bei Stadt und Zeitkapsel mit Schildern, Türen und Türfarben, `cozy_paint.py` ist das Malwerkzeug dazu, `make_cozy_ground.py` färbt Böden um, `refine_sprites.py` macht Figuren, Dinge, Effekte und Beute des Pakets feiner, `make_nature_scenes.py` macht aus Bildern in `assets/nature/` fertige Szenen, `make_village.py` baut Häuser und Dinge fürs Dorf aus Kacheln des Pakets, `make_interior.py` ebenso Möbel, `make_town.py` Häuser, Schiffe, Bäume und Felsen für die Antike; wie man sie aufruft, steht oben in jeder Datei |
| `ai_art/` | Aufträge für die Bild-KI: das Stil-Bild in `anhang/` und `jobs.json`, das sagt, welches Bild wohin gehört; Anleitung in `ai_art/LIESMICH.md`; von Godot ignoriert |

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
| Q | `use_potion` – trinkt einen Heiltrank (Z2); geht auch im Inventar |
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
| Pos1 | `debug_unlock_all` | nur im Debug-Build: alles freischalten und Test-Gegenstände vor die Figur legen – Pfeile, Kunai, Shuriken, Dynamit, Katana und Schwert aus `data/loot/debug_items.tres`. Das gilt für den ganzen Spielstand: Nach dem Abschluss eines Levels ist es in allen frei. Wer die Steinzeit wie ein neues Spiel testen will, nimmt einen leeren Platz |
| Einfg | `debug_free_flight` | nur im Debug-Build: Freiflug an und aus – die Figur geht durch Wände, Blöcke und Gegner |
| Entf | `debug_invulnerable` | nur im Debug-Build: Unverwundbarkeit an und aus |
| N | `debug_next_daytime` | nur im Debug-Build: zum Beginn der nächsten Tageszeit springen – Morgen, Tag, Abend, Nacht; nur wo die Uhr läuft, also nicht in der Zeitkapsel |
| P | `debug_admin_mode` | nur im Debug-Build: Admin-Modus an und aus – zweieinhalbmal so schnell, durch alles gleiten, kein Schaden, Energie immer voll |
| O | `debug_admin_window` | nur im Debug-Build: Admin-Fenster – zum nächsten Ziel, in jeden Raum und in jedes Level springen, Missionen erfüllen, Gegner besiegen, alles freischalten |
| T halten | `debug_time_lapse` | nur im Debug-Build: Zeitraffer, das Spiel läuft vierfach |

F2, F4, Bild auf, Bild ab, Ende, Pos1, Einfg und Entf gelten in jedem Level und in der Zeitkapsel; sie liegen im Knoten `DebugKeys`. Freiflug und Unverwundbarkeit setzt der Baustein `DebugPowers` an der Spielfigur um (`components/debug_powers/`); beide bleiben an, bis die Taste noch einmal gedrückt wird oder das Spiel endet, und oben in der Mitte steht kurz „Freiflug an“ oder „Unverwundbar aus“. N liegt in der Uhr für Tag & Nacht (`DayNightClock`). F5 bis F10 gehören im eingebetteten Spiel dem Editor – F9 hält das Spiel an und lässt es weiterlaufen, F10 rückt das angehaltene Spiel ein Bild weiter –, deshalb liegt dort keine Test-Taste. P, O und T liegen im `AdminWindow` (`ui/menus/admin_window/`), den Modus selbst setzt `AdminMode` an der Figur um (`components/admin_mode/`).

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
- Über dem Kopf der Figur steht kurz, was dazukam: Symbol, Name und Menge, etwa „Wasser 1x“; Gleiches zählt hoch. Passt nichts mehr hinein, steht dort rot „Inventar voll“ (`components/loot_toast/`, Werte in `data/ui/loot_toast.tres`) – oder „Mehr trägst du nicht“, wenn ein Gegenstand eine Obergrenze hat, `carry_limit` (Z2).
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
- Zeitreise-Fenster (`ui/menus/time_travel/`, seit M21): E am Kristall zeigt alle Epochen in der Reihenfolge der Reise – abgeschlossen, offen oder grau „erst nach der Antike“ –, darunter im Debug-Build Testkammer und Testfeld. Fehlt das Fenster, führt der Kristall wie früher das Gespräch. Seit Z öffnet sich davor die Zeitkarte; dieses Fenster ist der Rückfall, wenn sie fehlt.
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
- Natur: fertige Szenen aus `world/nature/` in den Raum ziehen, am besten in eine Gruppe – ein `Node2D` mit Y-Sort. Der Ort ist die Mitte des Fußes. Bäume, Büsche, große Steine und Stümpfe halten auf, alles andere nicht; Baumkronen werden durchsichtig, wenn jemand dahinter steht. Kleines gibt es als Fleck: `gras_patch`, `gras_patch_2`, `flower_patch`, `reed_patch` (Schilf). Zwischen festen Dingen entweder gar keine Lücke lassen oder mindestens 26 Pixel, damit auch der Bär hindurchkommt.
- Räume: `world/room/room.tscn`, Kante an Kante, ohne Überlappung. `draw_floor` malt eine Grundfarbe unter die Kacheln.
- Höhle und andere Orte im Level: `world/passage/passage.tscn` ins Level ziehen, darunter eine `CollisionShape2D` als Feld legen, `target` auf den Durchgang der anderen Seite stellen, `arrival_offset` als Ankunftspunkt außerhalb des Felds. Betritt die Figur das Feld, blendet das Bild aus und ein, und sie steht auf der anderen Seite. In der Steinzeit: `Clearing/CaveEntrance` und `Cave/CaveExit`; die Höhle liegt in derselben Szene bei (0, 2048), weit weg von der Oberwelt.
- Wasser schöpfen: einmal `world/harvestable/water_shore.tscn` ins Level ziehen, Ort egal. Beim Start sucht es alles Wasser im Level – Körper auf der Kollisions-Ebene 8 „water“ und Kacheln mit Physik-Ebene 1 – und macht das ganze Ufer bedienbar: Wer am Wasser steht, sieht E und schöpft 1 Wasser, es springt vor ihm heraus. Gemaltes Wasser gehört von selbst dazu.
- Wege und Pflaster (seit L3a, Mittelalter): Ebene `Ground` anklicken, unten im Reiter „TileMap“ auf „Terrains“ gehen, „Weg“ oder „Pflaster“ wählen und malen – die Ränder setzt Godot selbst. Diese Kacheln sind doppelt so fein, deshalb hat die Ebene den Maßstab 0,5.
- Werte an einem inneren Teil einer eingesetzten Szene ändern: vorher Rechtsklick auf die Szene, „Bearbeitbare Unterknoten“ anhaken. Sonst verwirft der Editor die Änderung beim Speichern.
- Nicht kaputtmachen: Name und Eltern von Dingen mit Zustand – ihr Pfad ist die Kennung im Spielstand –, `level_id`, `room_id`, die Kennungen der Missionen, den Pfad der Level-Szene. `LevelFrame` bleibt das letzte Kind.
- Kamera: Sie schaut bis zu 64 Pixel voraus. Hinter begehbaren Stellen etwa 11 Kacheln seitlich und 8 oben und unten füllen, sonst ist der dunkle Hintergrund zu sehen.

## Steinzeit und Begleiter (seit L1a)

Level 1 ist vom Start bis zur Zeitkapsel durchspielbar; seit A4c stehen Wald, Büsche, Steine und Gras. Die Anordnung folgt der Skizze des Nutzers: ein Raum `Clearing` mit 60 × 60 Kacheln, die Zeitkapsel in der Mitte, oben links die große Eiche mit Pilzen, unten links die Höhle, unten rechts der See, oben rechts der Fluss als Grenze zur Zone des Wolfes.

- Missionen in `data/missions/stone_age.tres`, alle Pflicht: „Besorge Wasser für das Kühlsystem“ – Wasser am Fluss oder am See, ins Kühlsystem neben der Zeitkapsel –, „Besorge Proviant“ – 5 Beeren und 1 Honig – und „Löse das Rätsel an der Höhlenwand“ – die Höhle betreten, das Rätsel lösen, zurück zur Zeitkapsel.
- Rätsel: In der Höhle hängen drei Zeichen (`world/cave_sign/`); E zeigt, was sie darstellen; seit A4c ist es dazu an die Wand gemalt (`painting` am Zeichen). Wer die Höhle betreten hat – die Fläche `Cave/CaveVisit` meldet „cave_entered“ –, kann mit der großen Eiche (`world/great_oak/`) sprechen, vorher zeigt sie kein E. Seit der Nachbesserung genügt ein E, nur von vorn – unten vor dem Stamm: Viele Blätter fallen, und der Bär tritt hinter der Eiche hervor, stellt sich neben die Figur, beide sehen sich an, er brummt. Dann folgt er; ist er an der Zeitkapsel, ist das Rätsel gelöst.
- Begleiter (`entities/companions/`): Wer sich anschließt, entscheidet `GameState`; darum bittet etwa die Eiche mit `companion_join_requested`. Der `CompanionSpawner` im LevelFrame setzt jeden Begleiter in jedem Level und in der Zeitkapsel neben die Figur, auch nach Tod und Laden. Er folgt, holt auf, springt mit durch Durchgänge und neben die Figur, wenn er festhängt. Ein Abbruch der Reise verwirft ihn wie alles, was im Level dazukam. Alle Begleiter stehen in `data/companions/companions.tres`, die Werte des Bären in `data/companions/bear.tres`.
- Natur (A4c): Alles liegt unter `Clearing/Nature`, nach Gegend in Gruppen – `NorthEdge`, `WestEdge`, `SouthEdge`, `EastEdge` der Waldrand, `NorthWoods` zwischen Eiche und Fluss, `OakGrove` um die Eiche, `BoarMeadow`, `BerryWoods`, `CaveHill`, `CampSurroundings`, `MonkeyGrove`, `LakeWoods`, `WolfWoods` hinter dem Fluss, `RiverShore`, `LakeShore`, `HoneyMeadow`, `LandingSite` –, dazu `Backdrop`, der Wald hinter dem Rand, den nur die Kamera sieht. Im 2D-Editor anklicken und verschieben, Entf löscht, Strg+D verdoppelt. Frei bleiben sollten die Wiese des Wildschweins (`BoarTerritory`), die Wege der Statisten und die Ameisenstraße. Rote Pilze stehen nur um die Eiche – sie gehören zum Rätsel. In der Höhle liegen Felsen, Kiesel und Pilze unter `Cave/Rocks`.
- Platzhalter: Fluss, Furt und See liegen unter `Clearing/Water` – Wasser auf der Kollisions-Ebene 8 „water“, die Furt ohne Kollision; `Shore` und `Deep` sind nur Farbe, der erdige Rand und das tiefere Wasser. Wer Wasser malt, löscht sie und malt Wasserkacheln mit Physik-Ebene 1; `WaterShore` findet das gemalte Wasser von selbst. Dazu `Clearing/Walls` – der dunkle Waldboden rundum – und der einfarbige Boden. Dinge mit Verhalten – Eiche, Büsche, Bienenstock, Zeichen, Durchgänge, die Flächen `CapsuleArrival` an der Zeitkapsel und `CaveVisit` in der Höhle – bleiben Szenen und werden nur verschoben.
- Kollisions-Ebene 9 „companion“: Darauf liegen die Begleiter. Niemand stößt an sie; eine `MissionArea` mit Maske 9 und der Gruppe „companions“ erkennt sie – so `CapsuleArrival` an der Zeitkapsel.
- Zwischenbilder, bis eigene kommen: der Bär aus dem Paket, braun und größer (`data/skins/bear.tres`, Bild `assets/test_art/animals/bear.png`), Wolf, Wildschwein, Affe, Bienen und Ameisen. Malereien, Bienenstock, Höhleneingang, Dornen, Furt und Schilf sind seit dem 28.12.2026 vom Nutzer.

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
- Werte: `data/animals/bees.tres` (Zahl, Flug, Nektar, Pausen, Aussehen), `data/enemies/bee_swarm.tres` (Tempo im Anflug und danach, Dauer, Stich), `data/destructibles/beehive_health.tres` (30 Leben), Beute in `data/loot/beehive_destroyed.tres`, der neue Gegenstand Bienenwabe in `data/items/honeycomb.tres`. Bilder sind Platzhalter: Die Bienen malt der Code, bis in `bees.tres` ein Bild eingetragen ist; Stock und Blumen sind seit A4c feine Bilder aus dem Paket, die Bienenwabe ist das Symbol `GemYellow.png`. Zerstört wird das Bild des Stocks dunkel (`broken_tint`).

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

- Fläche: `components/level_navigation/` rechnet beim Start jedes Levels aus, wo man gehen kann – je Raum (`Room`) die ganze Fläche ohne alles, was dort fest steht: feste Körper und gemalte Kacheln mit Kollision auf den Ebenen „world“, „enemy“ (Töpfe, Kisten, Bäume, Übungspuppen) und „water“. Figuren, Gegner und Begleiter zählen nicht. Von Hand gebacken wird nichts, auch nicht nach dem Umbauen eines Levels. Geht eine Tür auf oder zu oder zerbricht etwas, rechnet sie neu – seit A4c in einem Hintergrund-Faden, damit ein Wald mit hundert Bäumen nicht ruckelt, und nur, wenn sich an den festen Dingen etwas geändert hat. Sie liegt im `LevelFrame`; die Testkammer hat sie direkt. Seit L3c rechnet sie je Raum: Räume, die sich berühren, zusammen, alle anderen für sich – und nach einer Änderung nur den Raum, in dem sich etwas getan hat.
- Weg: `components/navigator/` als Kind „Navigator“ an einer Figur, die sich selbst bewegt. Gegner fragen ihn in `move_to()` – in jedem Zustand: Verfolgen, Suchen, Zurück, Patrouille, Streifen –, der Begleiter beim Folgen und Begrüßen. Führt kein Weg zum Ziel, etwa über den Fluss, geht die Figur so nah heran, wie es geht.
- Größenklassen: Jede Figur geht auf der Fläche, die zu ihrem Körper passt – der Navigator misst ihre Kollisionsform selbst. 7 Pixel Abstand für normale Figuren mit Körpern bis 12 Pixel – Durchgänge ab 16 Pixeln bleiben begehbar –, 12 Pixel für große bis 22, etwa den Bär – Durchgänge ab 24 Pixeln. Dazu 1 Pixel Spielraum. Jede größere Klasse ist eine eigene Fläche, als Kind `Radius12` usw. unter `LevelNavigation`.
- Genau gehen: Gegner erreichen jede Ecke ganz, bevor sie abbiegen, und streifen so keine Kanten (`exact` am Navigator, der Standard). Der Begleiter hat Schwung und nimmt Ecken etwas früher (`exact` aus).
- Wer ihn hat: der Bär (alle Begleiter, `companion.tscn`), Höhlenmensch, Steinwerferin und Wolf/Werwolf. Ohne: Wildschwein, Affe, Fledermaus und Bienen – sie bleiben bewusst einfach oder fliegen. Für einen neuen Gegner: `components/navigator/navigator.tscn` als Kind in seine Szene ziehen.
- Werte in `data/world/navigation.tres`: Größenklassen (`agent_radii` 7 und 12), Spielraum (`margin` 1 – größer schiebt normale Figuren in die Klasse 12), Hindernis-Ebenen, Wartezeit vor dem Neurechnen, Abstand zum Wegpunkt (2 Pixel, genau gehend 0,5), ab wann ein neuer Weg gesucht wird. Eine Figur größer als 22 Pixel braucht eine Klasse mehr: einen Wert an `agent_radii` hängen.
- Ansehen: In Godot unter „Debuggen → Sichtbare Navigation“ zeigt das laufende Spiel die Flächen – die der größeren Klassen kleiner darüber – und die Wege.
- Testkammer: im Affenhain unten rechts der Durchgang in den Parcours – oben ein Höhlenmensch mit Wegfindung, unten einer ohne (`enabled` am Navigator aus), vor beiden ein niedriger Felsbogen, über den Gegner hinwegsehen.
- Meldet Godot nach dem Umstellen von Bäumen gelb „Navigation region synchronization had … edge error(s)“, liegen Hindernisse ungünstig schräg zueinander. Seit A4c räumt `LevelNavigation` die üblichen Fälle selbst weg; bleibt die Meldung, einen Baum ein paar Pixel verschieben. Sie schadet nichts.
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

## Hafenstadt der Antike (seit L2a)

Teil 1 von Level 2: von der Landung bis zum Verdacht der Erfinderin, `levels/antiquity/antiquity.tscn`. Stadion und Tempel, die Überfahrt und der Zyklop stehen in den nächsten beiden Abschnitten.

- Missionen in `data/missions/antiquity.tres`: „Felsen vom Himmel“, „Zahnräder im Sand“, „Ins Schwarze“ und „Vierzig Mal daneben“ sind Pflicht, „Schäfchen zählen“ und „Der Mann im Fass“ freiwillig, dazu eine geheime.
- Fernkampf: Die Zahnräder abgeben schaltet ihn frei. Was man wirft, bleibt liegen und lässt sich aufheben (`components/leftover/`); im Wasser versinkt es. Welcher Gegenstand liegen bleibt, steht in seiner Werte-Datei unter `leaves_behind` – leer heißt: weg. Körbe (`world/ammo_basket/`) füllen kostenlos auf zehn auf.
- Lärm: Jeder Wurf surrt (`components/flight_noise/`), Aufschlag und Explosion sind lauter. Er läuft über `EventBus.noise_made`; wer hören soll, hört dort zu.
- Schafe (`entities/creatures/sheep/`): laufen vom Lärm weg, bleiben auf ihrer Weide (`Pasture/Meadow`) und gehen durch das offene Gatter von selbst in den Pferch (`world/sheep_pen/`). Tempo und Strecke in `data/creatures/sheep.tres`.
- Zielscheiben (`world/throw_target/`): kippen um und stehen wieder auf; mit `travel` fahren sie hin und her. Damit eine für die Mission zählt, hängt ein `MissionCue` daran.
- Krabben (`entities/enemies/crab/`): bleiben in ihrem Stück Strand (`Beach/CrabTerritory…`). Werte in `data/enemies/crab*.tres`.
- Möwe (`entities/creatures/gull/`): trägt weg, was am Boden glitzert, und legt es in ihr Nest (`world/hoard/gull_nest.tscn`). Dort holt man es zurück.
- Zyklop in der Ferne (`world/boulder/`): wirft Brocken in das Gebiet `CyclopsIsland/BoulderZone`, sie verletzen niemanden. Pausen und Flug im Inspektor und in `data/world/boulder.tres`.
- Leute mit mehreren Gesprächen: `entities/npcs/staged_npc.gd` nimmt eine Liste `stages`; jede Stufe sagt, ab wann sie gilt. So braucht eine Figur für drei Missionen kein eigenes Skript. Auf jemanden zulaufen kann sie mit `components/run_up/`, den Blick lenken mit `components/look_cue/`.
- Kacheln: `data/tiles/antiquity.tres` mit den Terrains Meer, Gras, Pflaster, Steg und Platten. Das Meer ist fest auf der Ebene „water“. Unter einen Steg gehört in der Ebene `Sea` dieselbe Kachel ohne Kollision – im Reiter „Kacheln“ rechts neben der ersten Fassung.
- Häuser und Dinge: `world/town/`. Laterne: Ein Anhänger mit `light_bonus` lässt das eigene Licht nachts weiter reichen.
- Testkammer: oben in der Halle der Eingang zum „Hafenhof“ mit allem im Kleinen.
- Abschalten: jeden Knoten einzeln löschen. Ohne Erfinderin, Zahnräder oder Scheiben lässt sich die jeweilige Mission nicht erfüllen; ohne Krabben, Möwe oder Zyklop wird es nur ruhiger.

## Stadion und Tempel der Eule (seit L2b)

Teil 2 von Level 2, vom Verdacht der Erfinderin bis zur fertigen Brille. Zwei eigene Räume, `levels/antiquity/arena.tscn` und `owl_temple.tscn`; die Reihenfolge ist frei.

- Missionen: „Der Reif aus Bronze“ im Stadion, „Das Auge der Eule“ im Tempel, danach „Eine Brille für den Zyklopen“ bei der Erfinderin – alle drei Pflicht. Die letzte beginnt erst, wenn beide anderen erfüllt sind: `starts_after` nennt die eine Mission, `also_after` die übrigen.
- Abprallen: Shuriken fliegen von Bronze weiter, bis zu dreimal. Wie oft, steht beim Gegenstand unter `bounces`; 0 heißt gar nicht, so bei Kunai und Pfeilen. Blank macht ein Ding der Baustein `components/reflector/`. Zielt man auf Bronze, zeigen Punkte den Weg (`components/bounce_preview/` an der Figur, Aussehen in `data/player/bounce_preview.tres`).
- Bronzeschilde (`world/bronze_shield/`): acht Szenen, der Name sagt, wohin die blanke Seite zeigt. Einen Schild verschieben oder austauschen; die Punkte zeigen gleich, ob der Weg noch stimmt.
- Glocken (`world/bell/`): Ein Treffer lässt sie läuten. Mit einem `SwitchCue` als Kind öffnet sie ein Gitter auf demselben Kanal. Wie lange, steht in ihrer Werte-Datei unter `ring_time` – 0 heißt für immer.
- Bronzewächter (`entities/enemies/bronze_guard/`): vorn deckt der Schild, von hinten trifft man. Lärm lenkt ihn ab: Der Baustein `components/noise_ear/` schickt jeden Gegner nachsehen, der im `Brain` einen Zustand mit `investigate_state.gd` hat. Für eine Runde einen Knoten mit `Marker2D` anlegen und als `route` wählen, sonst steht er auf seinem Posten. Werte in `data/enemies/bronze_guard*.tres`.
- Wettwerfen (`world/contest/`): Scheiben, Linie, Korb und Regeln sind eine Szene; Dauer, Punkte, was ein Fehlwurf kostet (`miss_points`), wie gut Herkules trifft und wie sehr er nach einer Niederlage nachlässt, stehen in `data/world/contest.tres`. Der Gegner ist ein NPC mit `contest_rival.gd`. Ohne den Knoten `MissWatch` kostet Danebenwerfen nichts, ohne `MissMark` fehlt nur die rote „-1“.
- Mauern und Brüstungen (`world/temple/`): Mauern halten auch Würfe auf, über Brüstungen wirft man hinweg.
- Fundstellen (`world/lost_item/`): Gehen Reif oder Kristall verloren, liegen sie vor dem Stadion oder dem Tempel noch einmal da.
- Testkammer: oben in der Halle, rechts neben dem Hafenhof, der Eingang zum „Tempelhof“ mit Schilden, Glocken, einem Wächter und dem ganzen Wettwerfen.
- Abschalten: jeden Knoten einzeln löschen. Ohne Vorschau schätzt man den Winkel, ohne Publikum ist es still; ohne Herkules, Glocken oder Eule lässt sich die Mission nicht erfüllen.

## Überfahrt und Zyklop (seit L2c)

Teil 3 von Level 2, von der fertigen Brille bis zum Ende. Zwei eigene Räume: `levels/antiquity/sea_crossing.tscn` und `cyclops_island.tscn`.

- Missionen: „Ein Boot am Seil“ und „Besuch beim Zyklopen“, beide Pflicht; geheim „Das Goldene Vlies“. Danach ist die Zeitkapsel bereit.
- Seile (`world/rope/`): `Rope` hält eine Last (`HangingLoad`) – Boot oder Kiste. Ab `cut_damage` reißt es, darunter schaukelt es nur; so schneiden Kunai, aber keine Shuriken. Damit es für eine Mission zählt, hängt ein `StateCue` daran. Der meldet auch, was schon vor der Mission geschehen ist.
- Überfahrt (`world/sea_crossing/`): Das Boot steht still, das Meer zieht vorbei. Dauer, Pausen zwischen den Brocken, wie viele das Deck treffen, wann und wie viele Tintenfische kommen: `data/world/sea_crossing.tres`. Wer rudert, ist ein `Ferryman`; bei ihm wählt man die Überfahrt und mit `goes_back`, ob er hin- oder zurückfährt. War die Figur schon drüben, bleibt von der Fahrt eine kurze Blende.
- Tintenfische (`entities/enemies/octopus/`): tauchen nur an den `Marker2D` auf, die man ihnen als `spots` gibt, und sind nur oben zu treffen. Werte in `data/enemies/octopus*.tres`.
- Zyklop (`entities/enemies/cyclops/`): sieht nichts, hört aber jeden Lärm. In `data/enemies/cyclops.tres` stehen Listen mit einem Eintrag je Runde: wie lange er horcht, hebt und schaut, wie oft er hintereinander wirft, wie gut er rät. `stomp_from_round` sagt, ab wann er aufstampft, `bell_pause`, wann er wieder auf dieselbe Glocke hereinfällt.
- Kampf (`world/cyclops_fight/`): Begrüßung, Runden, die Brille und das Ende. Der Knoten `Fight` braucht den Zyklopen, die Brille als Gegenstand und seine Plätze `Spots`. Die gewonnenen Runden merkt sich der Spielstand. Werte in `data/world/cyclops_fight.tres`.
- Roter Kreis: `world/boulder/boulder_strike.tscn` zeigt, wo ein Brocken einschlägt, und trifft genau, wer darin steht. Er lässt sich auch ohne Zyklop benutzen, ebenso die Welle `world/shockwave/`.
- Rückwurf (`world/throw_ride/`): trägt die Figur in hohem Bogen an `destination`. Ohne den Knoten versetzt sie eine Blende.
- `components/kick_away/`: Was einem Gegner vor die Füße fällt, kickt er weg – so stapeln sich keine Wurfsterne unter ihm.
- Goldenes Schaf (`entities/creatures/golden_sheep/`): Mit der Schere vom Schmied im Mittelalter bekommt man das Goldene Vlies.
- Danach in der Stadt: `Town/CyclopsIsland/CyclopsFriend` winkt, `SailingShip` fährt auf und ab; beide erscheinen erst nach der Mission `cyclops`.
- Testkammer: oben in der Halle, zwischen Dorfhof und Hafenhof, der Eingang zum „Inselhof“ mit Seil und Kiste, einem Tintenfisch, dem ganzen Kampf und einer Probefahrt.
- Abschalten: jeden Knoten einzeln löschen. Ohne Überfahrt redet der Händler nur, ohne Zyklop oder `Fight` geschieht auf seinem Platz nichts – dann lässt sich die Mission nicht erfüllen. Ohne Glocken, Wellen, Tintenfische oder Anzeige läuft alles übrige weiter.

## Dorf im Mittelalter (seit L3a)

Teil 1 von Level 3 nach dem Ablauf des Nutzers: vom Landen bis in den Burghof, `levels/middle_ages/middle_ages.tscn`. Weiter geht es im nächsten Abschnitt.

- Missionen in `data/missions/middle_ages.tres`: „Finde die Dorfmagd“, „Hilf der Dorfmagd“ – ein Fisch, acht Getreide – und „In die Burg“ sind Pflicht, „Die Sense des Bauern“ ist freiwillig. Den Nahkampf bringt der Schmied, das Schleichen eine Schriftrolle im Burghof.
- Münzen sind ein Gegenstand (`data/items/coin.tres`) und stecken in alten Fässern (`world/destructible/barrel.tscn`). Neben der Ausdauer steht, wie viele die Figur hat; ohne Münzen ist die Anzeige weg.
- Händler: `entities/npcs/village/fishmonger.tscn` ist das Muster. Ware und Preis stehen in `data/trades/fish.tres`, der Preis auch in seinem Gespräch.
- Getreide: `world/destructible/wheat.tscn`, ein Hieb und ein Bündel je Büschel.
- Babydrache (`entities/creatures/baby_dragon/`): stiehlt Münzen und trägt sie in sein Nest (`world/hoard/dragon_nest.tscn`). Er braucht ein Revier (`Territory`) und ein Nest. Ein Hieb, und er lässt alles fallen. Tempo, Menge und Pausen in `data/creatures/baby_dragon.tres`.
- Verstecke: `world/hide_spot/hiding_barrel.tscn` ins Level ziehen. E hinein, E, Dash oder Loslaufen heraus. Niemand bemerkt eine versteckte Figur.
- Wagen (`world/wagon/`): fährt mit der versteckten Figur die Marker unter `route` ab, hält an `stop_index` für ein Gespräch, öffnet das Tor am Kanal `gate_channel` und lässt bei `destination` aussteigen.
- Häuser und Dinge: `world/village/`, die Burg `world/castle/`. Ein Haus ist bis kurz unter den First fest; steht jemand dahinter, wird es durchsichtig.
- Testkammer: oben in der Halle der Eingang zum „Dorfhof“ mit allem im Kleinen.
- Zwischenbilder von Claude, bis eigene kommen: Burgmauer, Turm, Tor, Banner, Brunnen, Steg, Getreide, die Flügel des Drachen (`assets/test_art/`).
- Abschalten: jeden Knoten einzeln löschen. Ohne Drachen hat das Dorf Ruhe, ohne Fischhändler lässt sich „Hilf der Dorfmagd“ nicht erfüllen.

## Burg im Mittelalter (seit L3b)

Teil 2 von Level 3: Dorfnarr, Kind mit Mütze, Wachen und die Wachstube. Jeder Raum ist eine eigene Szene: `levels/middle_ages/castle_yard.tscn`, `jester_hut.tscn`, `guardroom.tscn`; im Level stehen nur sie und die Durchgänge dazwischen. Weiter geht es im nächsten Abschnitt.

- Missionen in `data/missions/middle_ages.tres`: „Die Mütze des Narren“ und „Der Plan der Burg“, beide Pflicht.
- Verkleiden: Kinderkleider von der Leine nehmen, V zieht sie an und aus. Hieb, Geschoss, Fähigkeit oder ein Treffer lassen einen auffliegen. Eine neue Verkleidung ist eine Datei in `data/costumes/` mit Skin, Symbol und `costume_id`; wer darauf hereinfällt, trägt sie bei `Perception` unter `fooled_by`.
- Wachen im Hof (`entities/enemies/watch_guard/`): Runde als Marker unter `Watch/Route…`, Revier `Watch/Beat`, abgesetzt wird bei `Watch/ReleaseSpot`. Sicht und Tempo in `data/enemies/watch_guard*.tres`.
- Fangen (`entities/npcs/castle/hat_kid.tscn`): Spielfeld `Kids/Playground`, Zahlen in `data/npcs/tag_kid.tres`.
- Hinterhalt (`world/ambush/`): Plätze unter `Ambush/Spots` in der Wachstube, Zeiten in `data/world/guard_ambush.tres`. Zwei Wachen als Gegner: `data/enemies/castle_guard*.tres`.
- Vor und nach einer Mission: Was erst danach da ist – der Narr auf der Bühne, die Zuschauer – oder nur davor – die Wachen –, trägt `components/mission_gate/`. Im Editor sind immer alle zu sehen.
- Innenräume bauen: Boden und Wände mit dem TileSet `data/tiles/interior.tres`, Möbel aus `world/interior/`. Kleine Räume haben `companions_fit` aus, dann wartet der Bär davor.
- Der Zeitanker am Tor wird bei der Ankunft von selbst Rückkehrpunkt (`activate_on_event`).
- Testkammer: im Dorfhof rechts unten der Eingang zum „Übungshof“, von dort rechts in die Wachstube.
- Abschalten: jeden Knoten einzeln löschen. Ohne Leine oder Kind lässt sich „Die Mütze des Narren“ nicht erfüllen, ohne `Ambush` nicht „Der Plan der Burg“.

## Küche, König und Schatzkammer (seit L3c)

Teil 3 von Level 3, sein Ende: `levels/middle_ages/kitchen.tscn`, `throne_room.tscn`, `cellar.tscn`, `vault.tscn`.

- Missionen in `data/missions/middle_ages.tres`: „Ein Gericht für den König“, „Der Schlüssel des Königs“ und „Das Weinen in der Tiefe“, alle Pflicht. Jede beginnt von selbst nach der vorigen (`starts_after`).
- Suchen: `world/search_spot/search_spot.tscn` auf ein Ding legen; `item` leer heißt, dort ist nichts. Mit `only_without` findet man es nur, solange man keins hat, dafür immer wieder.
- Torwache: `entities/npcs/gatekeeper/gatekeeper.gd` an einem NPC, dazu Kanal des Tors, verlangte Verkleidung und verlangter Gegenstand.
- König (`entities/npcs/king/`): wie lange er schläft und schaut, steht in `data/npcs/king_nap.tres`. Wo er etwas merkt: `WatchArea` im Thronsaal, so groß wie das Podest. Der Baustein `components/napper/` geht auch für andere Schläfer, etwa einen Wachhund.
- Kellerwachen (`entities/enemies/watch_guard/cellar_guard.tscn`): wie die im Hof, mit Laterne, und sie fallen auf keine Verkleidung herein.
- Hauptmann (`entities/enemies/captain/`): Werte in `data/enemies/captain*.tres`. Rennt er gegen einen Pfeiler, zerbricht der (`components/rammer/`); ein Pfeiler hält sonst 120 Leben aus, `data/destructibles/chain_post.tres`.
- Rettung (`world/rescue/`): Der Knoten liegt genau auf der Drachenmutter. Plätze unter `Spots`, wohin sie fliegt `destination`, Zeiten in `data/world/dragon_rescue.tres`.
- Danach im Dorf: Mutter und Kind sitzen unter `Village/DragonFamily`, der Dieb ist weg.
- Testkammer: im Übungshof oben rechts die Treppe in den Übungssaal, dahinter die Schatzkammer.
- Abschalten: jeden Knoten einzeln löschen. Ohne Koch, König, Tür oder `Rescue` lässt sich die jeweilige Mission nicht erfüllen; ohne Hauptmann oder Drachen in der Küche wird es nur leichter.

## Industriestadt (seit L4a)

Teil 1 von Level 4: von der Landung bis in den Fabrikhof, `levels/industrial_age/industrial_age.tscn`. Fabrik und Uhrturm stehen in den nächsten beiden Abschnitten.

- Missionen in `data/missions/industrial_age.tres`: „Fünf vor sechs“, „Kupfer für Frau Funke“, „Der erste Funke“ und „Karte bitte!“ sind Pflicht, „Extrablatt!“ freiwillig.
- Stun: Die Kupferspulen abgeben schaltet ihn frei, Taste 3. Kosten, Dauer und Umkreis in `data/abilities/stun.tres`. Die Energie lädt sich seit L4a langsam von selbst auf, `regen_per_second` in `data/player/energy.tres`; mit 0 kommt sie wieder nur durch Treffer.
- Was der Stun anhält: alles mit dem Baustein `Stunnable`. In `paused_node` steht, was dann ruht, `time_factor` macht die Zeit länger, `spark_size` die Blitze größer.
- Maschinen (`world/machine/`): Lüfter, Hammer, Zahnräder. Eine neue braucht nur ein `AnimatedSprite2D` namens `Picture` und einen `Stunnable`.
- Mehrere zugleich: `StillCue` (`components/still_cue/`) mit der Liste `watched`. Sein Kind `SwitchCue` öffnet eine Tür, ein `MissionCue` mit dem Signal `all_still` meldet es der Mission. Mit `latch` bleibt es dabei.
- Ladesäule (`world/charge_post/`): E füllt die Energie, danach ist sie `rest_time` Sekunden leer.
- Magnetkran (`world/crane/`): Sein Ort ist die linke obere Ecke seines Felds, `yard_size` die Größe. Tempo, Zielzeit, Schaden und Kreis in `data/world/magnet_crane.tres`.
- Kehrer (`entities/enemies/sweeper/`): erbt den Stürmer, braucht `patrol_tiles` und ein `Territory`. Werte in `data/enemies/sweeper*.tres`.
- Zeitungen (`world/paper_round/`): Unter `PaperRound/Mats` liegt je Tür eine `doormat.tscn`. Zeit und Reserve in `data/world/paper_round.tres`. Los geht es, wenn der NPC `giver` eine Gesprächszeile mit der `action` „paper_round“ sagt.
- Pförtner (`entities/npcs/porter/`) und Schranke (`world/door/gate_barrier.tscn`, Kanal `factory_gate`).
- Von selbst sprechen: `SpeakUp` (`components/speak_up/`) als Kind eines NPC; sein Kind `Condition` sagt, ab wann.
- Zäune, Mauern und Gleise: im Level nur `length` ändern (`components/strip_view/`). Häuser und Dinge: `world/city/`.
- Boden: `data/tiles/industrial_age.tres` mit den Terrains Gras, Kopfsteinpflaster, Platten und Backstein, Ebenen `Ground`, `Slabs`, `Paving`, `Details`.
- Nachts leuchten Laternen (`NightLight`) und Fenster (`WindowGlow`, `components/window_glow/`). Wer ein Hausbild austauscht, braucht auch das Bild mit `_glow`.
- Testkammer: oben in der Halle der Eingang zum „Werkhof“ mit allem im Kleinen.
- Abschalten: jeden Knoten einzeln löschen. Ohne Frau Funke, Spulen, Pförtner oder Schranke lässt sich die jeweilige Mission nicht erfüllen; ohne Kran, Kehrer oder Dunst wird es nur ruhiger.

## Fabrik (seit L4b)

Teil 2 von Level 4: vier Räume neben der Stadt, jeder eine eigene Szene in `levels/industrial_age/` – `packing_hall`, `boiler_house`, `press_hall`, `office`. Hinein geht es durch die beiden Hallentore im Fabrikhof.

- Missionen: „Fritzis Mama“, „Der Direktor“ und „Punkt sechs“ sind Pflicht, „Ein Brot von Mama“ freiwillig, alle in `data/missions/industrial_age.tres`.
- Förderband (`world/conveyor/`): Szene ins Level ziehen, `direction` und `length` setzen; man sieht es sofort im Editor. Lücken im Geländer: `gaps_back` und `gaps_front`, je (von, bis) vom linken oder oberen Ende. Tempo in `data/world/conveyor.tres`, mit roten Pfeilen `conveyor_fast.tres`.
- Band anhalten: unter `motor` ein `machine_motor.tscn` wählen. Mit `channel` hört es auf einen Schalter und läuft dann andersherum oder erst dann.
- Pakete (`world/parcel/parcel_line.tscn`): bei `belt` das Band, bei `end` einen Marker an der Klappe. Ohne `end` kreisen sie.
- Dampf (`world/steam_vent/`) und Pressen (`world/press/`): Takt und Schaden in `data/world/steam_vent.tres` und `press.tres`, `start_offset` versetzt sie gegeneinander. `rest_time` 0 heißt: zischt immer.
- Zurückschicken: `SendBack` (`components/send_back/`) als Kind eines Dings, `target` ist der Ort.
- Zeitschloss (`world/time_lock/`): läuft um, der Stun hält es an. Kind `SwitchCue` mit dem Kanal der Tür. Wie genau man treffen muss: `tolerance` in `data/world/time_lock_door.tres`, in Stunden.
- Türen (`world/factory/`): `hall_door`, `roller_door`, `office_door`, `grid_gate`, `safe` hören auf ihren Kanal. Die Stechuhr `time_clock` ist eine Abgabestelle für die Stechkarte.
- Wachroboter (`entities/enemies/watch_robot/`): erbt den Fernkämpfer, braucht `patrol_tiles` und ein `Territory`. Werte in `data/enemies/watch_robot*.tres`.
- Durchgänge zwischen Hof und Räumen liegen im Level selbst, nicht in den Räumen.
- Testkammer: im Werkhof unten rechts der Eingang zur „Werkhalle“ mit allem im Kleinen.
- Abschalten: jeden Knoten einzeln löschen. Ohne ein Band, die Stechuhr oder ein Zeitschloss kommt man an dieser Stelle nicht weiter; ohne Pressen, Dampf, Stempel oder Roboter wird es nur leichter.

## Uhrturm (seit L4c)

Teil 3 von Level 4: zwei Räume neben der Fabrik, `clock_tower` und `master_clock` in `levels/industrial_age/`. Hinein geht es mit dem Turmschlüssel durch die Tür im Fabrikhof, hinunter schneller mit dem Aufzug.

- Missionen: „Der Uhrturm“ und „Umzug mit sieben Mäusen“ sind Pflicht, „Fünfhundert Jahre“ ist geheim, alle in `data/missions/industrial_age.tres`.
- Abgrund (`world/pit/`): Szene in den Raum ziehen, „Bearbeitbare Kinder“ einschalten, unter `Holes` Vielecke zeichnen – dort geht es hinunter. `fallback` ist ein Marker auf festem Boden. Schaden in `data/world/pit.tres`.
- Zahnrad (`world/gear_wheel/`): groß, mittel, klein. `clockwise` beim ersten Rad einer Reihe, bei den übrigen `driver` das Rad davor. Damit die Zähne greifen: Abstand der Mitten = Summe der Radien, dann `start_angle` drehen, bis es passt; man sieht es sofort im Editor.
- Pendel (`world/pendulum/`): Ort ist die Mitte seines Wegs. `start_share` 0,5 schwingt andersherum. Werte in `data/world/pendulum.tres` und `pendulum_short.tres`.
- Zifferblatt und Zeiger (`world/clock_dial/`), Taktgeber (`entities/enemies/timekeeper/`): Leben, Tempo und Reihenfolge der Schläge je Runde in `data/enemies/timekeeper.tres`. Zu schwer? `tick_time` und `pause_time` größer machen.
- Ablauf des Kampfs: `TimekeeperFight` im Level unter `MasterClock`, Zeiten in `data/world/timekeeper_fight.tres`.
- Feierabend: `ClosingTime` im Level unter `City`. Wer mitspielt, steht unter `Cast`, die Wege unter `Walks`. Zeiten in `data/world/closing_time.tres`.
- Uhren in der Stadt: `world/town_clock/` malt nur die Zeiger, `minute_time` ist das Tempo danach.
- Merker über alle Epochen: `FlagMark` an einem Ding setzt ihn, `FlagGate` an einem anderen zeigt es erst danach. So wächst die Eiche.
- Testkammer: in der Werkhalle unten der Eingang zum „Uhrwerk“ mit Rädern, Pendel, Insel und dem ganzen Kampf.
- Abschalten: jeden Knoten einzeln löschen. Ohne Zahnräder kommt man nicht hinüber, ohne `TimekeeperFight` oder `ClosingTime` hat das Level kein Ende.

## Die Zeitkapsel innen (seit Z)

Der Raum zwischen den Reisen: `levels/time_capsule/time_capsule.tscn`.

- Raum: Boden, Wand und Hülle sind ein Bild (`Inside/Hull`), Möbel und Lampen liegen einzeln unter `Inside/Things` und lassen sich verschieben. Wer ein eigenes Bild in derselben Größe malt, ersetzt `assets/test_art/capsule/room.png`.
- Lagerkiste (`world/storage_chest/`): 36 Plätze, Zahl in `data/world/storage_chest.tres`. Der Inhalt gehört zum Spielstand; eine zweite Kiste mit anderer `storage_id` hat ihren eigenen.
- Zeitkarte am Kristall (`ui/menus/time_map/`): Stand jeder Epoche und Reise, auch zurück. Texte in `data/ui/time_map.tres`, Zeichen je Epoche in `data/world/epochs.tres`.
- Begleiter: E an Kissen oder Korb (`world/companion_place/`) tauscht, wer mitkommt; der Knopf auf der Zeitkarte tut dasselbe. Wer mitkommt, merkt sich `GameState`.
- Der Wolf: Ist sein Fluch gebrochen, lässt er sich mit E einladen (`components/companion_offer/`). Er wittert Gegner (`components/danger_sense/`), Werte in `data/companions/wolf_sense.tres`.
- Ein neuer Begleiter: eine Szene, die `entities/companions/companion.tscn` erbt, ein Eintrag in `data/companions/companions.tres`, ein Platz in der Zeitkapsel.
- Testkammer: oben in der Halle ganz rechts geht es in den Kapselraum; seit Z2 stehen dort auch Werkbank und Laden, der Händler zeigt alles, was er je verkauft.
- Abschalten: jeden Knoten einzeln löschen. Ohne Zeitkarte geht am Kristall das einfache Zeitreise-Fenster auf, ohne Lagerfenster tut E an der Kiste nichts, der Inhalt bleibt im Spielstand.

## Werkbank, Laden und Heiltrank (seit Z2)

Nach der Antike hängt in der Zeitkapsel ein Zettel an der Werkbank, und in der Luke steht der Händler.

- Vorher und nachher: Beides liegt doppelt unter `Inside/Things` – `WorkbenchCovered` und `TraderHatch` bis zum Abschluss der Antike, `Workbench` und `CapsuleTrader` danach. Das regelt je ein `LevelGate` (`components/level_gate/`) mit `level_id` und `show_when_done`.
- Werkbank (`world/workbench/`): Das erste E zieht das Tuch weg und zeigt den Zettel `note`, danach öffnet E das Fenster. Besser wird, was die Figur trägt, dabeihat oder in der Lagerkiste liegt.
- Stufen: je Gegenstand eine Datei in `data/upgrades/`, etwa `iron_sword.tres` – je Stufe `cost` und was sie bringt: `damage`, `projectile_damage`, `armor`, `max_health`, `max_stamina`, `light`. Eine neue Datei gehört in die Liste `catalog.tres`. Zwei Stufen sind üblich, mehr als drei Sterne zeigt das Fenster nicht.
- Eine Stufe gilt für den Gegenstand, nicht für das einzelne Stück: Geschärfte Shuriken sind alle scharf, auch die aus dem Korb. Gemerkt wird sie an der Figur, im Baustein `Upgrades` (`components/upgrades/`). Die Datei des Gegenstands bleibt unverändert.
- Händler (`entities/npcs/capsule_trader/`, Skript `shop_keeper.gd`): Waren, Preise und Sprüche stehen in `data/trades/capsule_shop.tres`. Je Angebot: `goods`, `amount`, `price`, `line`, dazu `after_level` – erst nach diesem Level – und `only_once`. Hat er etwas Einmaliges, das noch niemand gesehen hat, steht die Sprechblase über ihm.
- Bezahlen (`trades/purse.gd`): Es zählt mit, was in der Lagerkiste daneben liegt; an der Kiste abschalten mit `helps_to_pay`. Händler unterwegs nehmen nur, was man dabeihat.
- Heiltrank: Q trinkt ihn, das macht der Baustein `PotionBelt` an der Figur (`components/potion_belt/`). Pause und Heilzeit in `data/player/potion_belt.tres`, wie viel er heilt und wie viele man trägt in `data/items/healing_potion.tres` – `heal`, `carry_limit`. Bei vollem Leben bleibt die Flasche zu.
- Ein neuer Trank: eine Werte-Datei mit `items/potion_data.gd`. Getrunken wird immer der erste im Inventar.
- Ein weiterer Laden: `capsule_trader.tscn` in ein Level ziehen, `shop_id` und `stock` ändern.
- Abschalten: jeden Knoten einzeln löschen. Ohne Werkbank bleibt, was schon besser ist. Ohne `Upgrades` an der Figur hat alles wieder seine einfachen Werte, ohne `PotionBelt` bewirkt Q nichts, ohne Ladenfenster redet der Händler nur.

## Freischaltungen

- Dash, Nahkampf (seit M21), Fernkampf, Schleichen, Stun, Unsichtbarkeit und Schnelligkeit sind zu Beginn gesperrt; die Taste bewirkt dann nichts, und das HUD zeigt nur, was frei ist. Laufen, Sprinten, E und Inventar sind immer frei. In einem neuen Spiel hat die Figur in der Steinzeit also nur den Dash – sobald sie die Schriftrolle unter der Zeitkapsel aufnimmt –, keine Fähigkeiten auf 1, 2, 3 und keinen Schlag; der Nahkampf kommt seit L3a mit dem Mittelalter.
- Freischaltplan seit L3a (`data/world/epochs.tres`): Steinzeit Dash, Antike Fernkampf, Mittelalter Nahkampf und Schleichen, Industriezeit Stun, Zukunft Unsichtbarkeit und Schnelligkeit. Bis dahin brachte die Antike den Nahkampf und das Mittelalter den Fernkampf.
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
