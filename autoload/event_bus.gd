extends Node
## EventBus - die zentrale Meldestelle des Spiels.
##
## Module kennen sich nicht direkt. Wer etwas mitzuteilen hat, sendet hier
## eine Meldung; wer es wissen will, hört zu.
##
## Neue Meldung:  eine Zeile "signal ..." in dieser Datei ergänzen
## Senden:        EventBus.name_der_meldung.emit(werte)
## Zuhören:       EventBus.name_der_meldung.connect(funktion)

## Testmeldung für den Setup-Check (M0).
@warning_ignore("unused_signal")
signal setup_checked(source: String)

## Ein Modul meldet einen Wert für die Debug-Anzeige (M1).
## Ein leerer Wert entfernt den Eintrag wieder.
@warning_ignore("unused_signal")
signal debug_value_changed(key: String, value: String)

## Ein Level meldet seine Grenzen; Kameras bleiben innerhalb (M3).
@warning_ignore("unused_signal")
signal camera_bounds_changed(bounds: Rect2)

## Das Leben einer Spielfigur ist auf 0 gefallen (M4).
@warning_ignore("unused_signal")
signal player_died(player_id: int)

## Jemand schießt: Der ProjectileSpawner des Levels soll ein Geschoss erzeugen (M6).
## scene ist die Geschoss-Szene, stats die Werte-Datei des Schusses (RangedStats),
## target_mask nennt die Ebenen der Hurtboxen, die getroffen werden.
@warning_ignore("unused_signal")
signal projectile_requested(scene: PackedScene, origin: Vector2, direction: Vector2, stats: Resource, target_mask: int)

## Ein Schalter meldet, ob er an ist - ein Hebel oder eine Druckplatte (M8).
## channel nennt den Kanal, switch_id den Schalter (seine Instanz-Kennung).
## Eine Tür ist offen, solange mindestens ein Schalter auf ihrem Kanal an ist.
@warning_ignore("unused_signal")
signal switch_changed(channel: StringName, switch_id: int, is_on: bool)

## Ein Ding lässt Beute fallen: Der LootSpawner des Levels soll sie hinlegen (M9).
## item ist der Gegenstand (ein ItemData), amount seine Anzahl, origin der Ort,
## von dem die Beute wegspringt.
@warning_ignore("unused_signal")
signal loot_requested(item: Resource, amount: int, origin: Vector2)

## Beute für eine bestimmte Figur (05.12.2026): Der LootSpawner des Levels legt sie
## direkt in ihr Inventar - etwa aus der Truhe, die sie mit E geöffnet hat. Was
## nicht mehr hineinpasst, springt wie bei loot_requested vom Ort origin weg.
## receiver ist die Figur; ohne Kind "Collector" fällt alles auf den Boden.
@warning_ignore("unused_signal")
signal loot_granted(item: Resource, amount: int, origin: Vector2, receiver: Node)

## Ein Menü einer Spielfigur ist auf- oder zugegangen, etwa das Inventar (M11).
## Solange es offen ist, nimmt die Figur keine Eingaben an; die Welt läuft weiter.
@warning_ignore("unused_signal")
signal menu_changed(player_id: int, is_open: bool)

## Ein NPC möchte mit einer Spielfigur sprechen: Ihr Dialogfenster soll das
## Gespräch zeigen (M15). dialog ist das Gespräch (DialogData), source_id die
## Instanz-Kennung des NPC. Ist das Fenster belegt, bleibt die Bitte ohne Antwort.
@warning_ignore("unused_signal")
signal dialog_requested(player_id: int, dialog: Resource, source_id: int)

## Ein Gespräch hat begonnen: Das Dialogfenster der Figur zeigt es jetzt (M15).
@warning_ignore("unused_signal")
signal dialog_started(player_id: int, source_id: int)

## Das Dialogfenster zeigt eine neue Zeile (M15); line ist die Zeile (DialogLine).
## Der NPC mit source_id entscheidet daran, ob er etwas gibt.
@warning_ignore("unused_signal")
signal dialog_line_shown(player_id: int, source_id: int, line: Resource)

## Ein Gespräch ist vorbei (M15). completed heißt: bis zum Ende gelaufen;
## falsch: abgebrochen, etwa mit Esc.
@warning_ignore("unused_signal")
signal dialog_finished(player_id: int, source_id: int, completed: bool)

## Jemand bittet, den Spielstand in die Datei zu schreiben (M16), etwa der
## Zeitanker beim Rasten oder das Level beim Tod. reason nennt den Anlass, etwa
## "Rasten". Der SaveManager schreibt; ohne ihn geschieht nichts.
@warning_ignore("unused_signal")
signal save_requested(reason: String)

## Der Spielstand steht jetzt in der Datei (M16); reason wie bei save_requested.
@warning_ignore("unused_signal")
signal game_saved(reason: String)

## Der Rückkehrpunkt hat sich geändert (M16): Hier erwacht die Figur nach dem Tod
## und beim nächsten Start. anchor_id ist die Kennung des Zeitankers im Level
## level_id; leer heißt: der Landepunkt des Levels.
@warning_ignore("unused_signal")
signal respawn_changed(level_id: String, anchor_id: String)

## Ein Lauf durch ein Level hat sich geändert (M16). event ist "begin" (begonnen),
## "complete" (abgeschlossen), "leave" (verlassen), "load" (aus der Datei geladen)
## oder "new_game" (neues Spiel, level_id leer).
@warning_ignore("unused_signal")
signal level_run_changed(level_id: String, event: String)

## Etwas ist geschehen, das Missionen zählen (M17), etwa "caveman_defeated": Ein
## Höhlenmensch ist gefallen. Melden tun es Bausteine wie MissionCue; welche
## Mission es zählt, entscheidet der MissionTracker des Levels. amount ist meist 1.
@warning_ignore("unused_signal")
signal mission_event(event: StringName, amount: int)

## Eine Gesprächszeile möchte eine Mission starten (M17). player_id ist die
## Spielfigur im Gespräch, mission_id der Name der Mission in der Missionen-Datei
## des Levels. Ob sie beginnt, entscheidet der MissionTracker.
@warning_ignore("unused_signal")
signal mission_start_requested(player_id: int, mission_id: StringName)

## Eine Gesprächszeile möchte eine Mission abgeben (M17). Ist sie bereit, nimmt
## der MissionTracker die verlangten Gegenstände aus dem Inventar dieser Figur
## und gibt die Belohnung.
@warning_ignore("unused_signal")
signal mission_hand_in_requested(player_id: int, mission_id: StringName)

## Eine Mission hat ihren Stand gewechselt (M17). state ist "active" (läuft),
## "ready" (bereit zur Abgabe) oder "done" (erfüllt). Gemeldet vom MissionTracker,
## nachdem er den Stand in GameState abgelegt hat.
@warning_ignore("unused_signal")
signal mission_changed(level_id: String, mission_id: StringName, state: String)

## Alle Missionen eines Levels für die Anzeige (M17), je Mission ein Dictionary:
## id, title, seit M20b description, required (Pflicht), hand_in, state - leer
## heißt: nicht angenommen - und objectives, je Ziel text, current, count und done. Die erste Meldung nach
## dem Betreten zeigt den Stand aus dem Spielstand; was danach beginnt oder
## erfüllt wird, kommt mit den folgenden Meldungen.
@warning_ignore("unused_signal")
signal mission_list_changed(level_id: String, entries: Array)

## Eine Spielfigur möchte das Level abschließen und zurück in die Zeitkapsel (M17):
## am Ausgang, seit M18 mit "Einsteigen" an der Zeitkapsel oder mit Bild auf. Der
## SceneManager schließt das Level ab - der Levelstand wird zum Kapselstand - und
## bringt alle in die Zeitkapsel (M18).
@warning_ignore("unused_signal")
signal level_exit_requested(player_id: int)

## Eine Spielfigur möchte die Reise abbrechen (M18): mit "Abbrechen" an der
## Zeitkapsel oder mit Bild ab. Der SceneManager verwirft den Levelstand und bringt
## alle in die Zeitkapsel; ist noch kein Level abgeschlossen, beginnt das Level von vorn.
@warning_ignore("unused_signal")
signal level_leave_requested(player_id: int)

## Eine Spielfigur möchte verreisen (M18), etwa an der Zeitsteuerung in der
## Zeitkapsel. level_id ist das Ziel aus data/world/travel.tres, etwa "test_field";
## reisen tut der SceneManager - die Reise gilt für alle Spielfiguren.
@warning_ignore("unused_signal")
signal travel_requested(player_id: int, level_id: String)

## Eine Spielfigur möchte das Zeitreise-Fenster sehen (M21) - am Kristall in der
## Zeitkapsel. Das Fenster dieser Figur geht auf; gewählt wird dort, gereist über
## travel_requested. Hört niemand zu, führt der Kristall das Gespräch wie vor M21.
@warning_ignore("unused_signal")
signal travel_window_requested(player_id: int)

## Eine Spielfigur ist in einen anderen Raum gegangen (M18). room_id ist die
## Kennung des Raums, bounds seine Fläche in der Welt. Gemeldet vom RoomWatcher;
## mit der Kamera-Einstellung ROOM gleitet die Kamera dieser Figur in die Grenzen
## des neuen Raums (seit M20 folgt sie sonst frei).
@warning_ignore("unused_signal")
signal room_changed(player_id: int, room_id: String, bounds: Rect2)

## Etwas möchte eine Mechanik freischalten (M19): ein Fundstück, die Belohnung
## einer Mission, eine Zeile im Gespräch. unlock_id ist die Kennung aus
## data/unlocks/unlocks.tres, etwa "dash". Ob sie frei wird, entscheidet GameState;
## Freischaltungen gelten für alle Spielfiguren.
@warning_ignore("unused_signal")
signal unlock_requested(player_id: int, unlock_id: StringName)

## Die Freischaltungen haben sich geändert (M19): unlock_id ist frei geworden
## (reason "unlock"), oder alles auf einmal (unlock_id leer, reason "all"); seit
## M21 auch beim Abschluss einer Epoche, leise (reason "epoch").
## Gemeldet von GameState; Spielfiguren und HUD fragen dann neu nach.
@warning_ignore("unused_signal")
signal unlocks_changed(unlock_id: StringName, reason: String)

## Ein Hinweis soll kurz oben in der Mitte stehen (M19), etwa "Neu freigeschaltet"
## und darunter "Dash (Leertaste)". Gezeigt von der Anzeige der Missionen, die
## seit M17 die Hinweise oben in der Mitte bringt.
@warning_ignore("unused_signal")
signal notice_requested(kind: String, title: String)

## Eine Test-Taste schaltet etwas an einer Spielfigur um (G2), nur im Debug-Build:
## power "free_flight" (Einfg, Freiflug durch Wände) oder "invulnerable" (Entf,
## Unverwundbarkeit). Gemeldet von DebugKeys; angewandt vom Baustein DebugPowers
## an der Figur mit dieser player_id.
@warning_ignore("unused_signal")
signal debug_power_requested(player_id: int, power: StringName)

## Eine Spielfigur soll an einen anderen Ort im selben Level (A4), etwa durch einen
## Durchgang in eine Höhle (Passage). target ist der Ort in der Welt. Versetzt wird
## sie vom PlayerTeleporter des Levels - mit Überblendung, jede Figur für sich.
@warning_ignore("unused_signal")
signal teleport_requested(player_id: int, target: Vector2)

## Eine Spielfigur steht jetzt am neuen Ort (A4); gemeldet vom PlayerTeleporter.
## Ihre Kamera springt mit, statt hinüberzugleiten; seit L1a springt ihr Begleiter mit.
@warning_ignore("unused_signal")
signal player_teleported(player_id: int, position: Vector2)

## Etwas möchte, dass sich ein Begleiter anschließt (L1a), etwa die große Eiche,
## wenn ihr Rätsel gelöst ist. companion_id ist die Kennung aus
## data/companions/companions.tres, etwa "bear"; position der Ort, an dem er
## erscheint; player_id die Spielfigur, zu der er zuerst läuft. Ob er sich
## anschließt, entscheidet GameState; Begleiter gelten für alle Spielfiguren.
@warning_ignore("unused_signal")
signal companion_join_requested(player_id: int, companion_id: StringName, position: Vector2)

## Ein Begleiter hat sich angeschlossen (L1a); gemeldet von GameState, nachdem er
## ihn im Stand abgelegt hat. Der CompanionSpawner des Levels lässt ihn bei
## position erscheinen; er läuft zur Spielfigur player_id und begrüßt sie.
@warning_ignore("unused_signal")
signal companion_joined(player_id: int, companion_id: StringName, position: Vector2)

## Der Stand der Uhr für Tag & Nacht (T1): seconds ab dem Beginn des Morgens; phase
## die Tageszeit - "dawn" (Morgen), "day" (Tag), "dusk" (Abend) oder "night" (Nacht);
## darkness von 0 am Tag bis 1 in der Nacht. Gemeldet von der DayNightClock des
## Levels in jedem Bild und sofort als Antwort auf day_time_requested. Ohne Uhr - etwa
## in der Zeitkapsel - kommt nichts: Dann ist Tag.
@warning_ignore("unused_signal")
signal day_time_changed(seconds: float, phase: StringName, darkness: float)

## Eine neue Tageszeit beginnt (T1), etwa phase "night" nach previous "dusk".
## Gemeldet von der DayNightClock - nicht schon beim Betreten eines Levels: Wer den
## Stand dann braucht, fragt mit day_time_requested.
@warning_ignore("unused_signal")
signal day_phase_changed(phase: StringName, previous: StringName)

## Wer den Stand der Uhr gleich braucht, etwa beim Erscheinen, fragt hiermit (T1);
## die DayNightClock antwortet sofort mit day_time_changed. Ohne Uhr antwortet
## niemand - dann ist Tag.
@warning_ignore("unused_signal")
signal day_time_requested()

## Etwas möchte einen Merker für das ganze Spiel setzen (T2), etwa
## "werewolf_curse_broken": Der Werwolf ist besiegt, sein Fluch gebrochen. Ob er
## gesetzt wird, entscheidet GameState; Merker gelten für alle Spielfiguren.
@warning_ignore("unused_signal")
signal flag_requested(flag_id: StringName)

## Ein Merker ist gesetzt (T2); gemeldet von GameState, nachdem er ihn im Stand
## abgelegt hat - etwa für den Wolf, der danach friedlich bleibt.
@warning_ignore("unused_signal")
signal flag_changed(flag_id: StringName)

## Etwas möchte einen Gegner erscheinen lassen (T3), etwa der zerstörte Bienenstock
## seinen Schwarm: scene ist die Szene des Gegners, origin der Ort in der Welt, setup
## sind Angaben für ihn - beim Schwarm "attack_direction", die Richtung des letzten
## Treffers am Stock. Bauen tut ihn allein der EnemySpawner des Levels - die eine
## Stelle für Gegner im Mehrspieler; ohne ihn erscheint keiner.
@warning_ignore("unused_signal")
signal enemy_requested(scene: PackedScene, origin: Vector2, setup: Dictionary)
