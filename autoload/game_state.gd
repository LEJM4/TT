extends Node
## GameState - der Spielfortschritt, an genau einer Stelle (M16).
##
## Hier steht, was die Spielfiguren tragen, wie es um die Dinge der Welt steht,
## welche Level abgeschlossen sind und wo die Figur wieder erwacht. Wer davon
## etwas wissen oder ändern will, fragt hier. Über Fortschritt entscheidet nur
## dieser Dienst; im Online-Spiel führt ihn später der Gastgeber.
##
## Portalstand und Levelstand: Vor einem Level wird der Fortschritt im Portal -
## der Zeitkapsel - gesichert (portal). Im Level ändert sich eine Kopie davon,
## der Levelstand (level). Zeitanker speichern ihn, Tod und Beenden behalten ihn.
## complete_level() macht ihn zum neuen Portalstand, leave_level() verwirft ihn.
## active() liefert den Stand, der gerade gilt: im Lauf den Levelstand, sonst
## den Portalstand. Ein Stand ist ein Dictionary:
##   players    je Spielfigur ("1", "2" ...) Inventar, Ausrüstung und seit Z2, was sie an
##              der Werkbank verbessert hat, etwa {"upgrades": {"iron_sword": 1}}
##   objects    je Level und Ding der Welt ein kleiner Eintrag, etwa {"open": true}
##   missions   je Level und Mission ihr Stand (M17), etwa
##              {"state": "active", "progress": [1, 0]}; ohne Eintrag ist sie
##              noch nicht angenommen
##   completed  die abgeschlossenen Level
##   unlocks    die Freischaltungen, die im Spiel dazukamen (M19), etwa ["dash"];
##              sie gelten für alle Spielfiguren
##   companions die Begleiter, die sich angeschlossen haben (L1a), etwa ["bear"];
##              sie gelten für alle Spielfiguren
##   flags      Merker für das ganze Spiel (T2), etwa ["werewolf_curse_broken"]:
##              Was einmal geschehen ist, gilt in jedem Level - der Fluch des
##              Werwolfs ist gebrochen
##   chosen     je Spielfigur der Begleiter, den sie mitnimmt (Z), etwa {"1": "wolf"};
##              ein leerer Name heißt: keinen. Ohne Eintrag nimmt die erste Figur den
##              mit, der sich zuerst angeschlossen hat
##   storages   je Lagerkiste ihr Inhalt (Z), etwa {"capsule": [...]} - Plätze wie im
##              Inventar; die Kiste gehört allen Spielfiguren
##   newcomers  nur im Levelstand (Z): wer sich in diesem Lauf angeschlossen hat und
##              welcher Figur er folgt, etwa {"wolf": 1}. Bis zum Ende des Levels kommt
##              er mit, auch neben dem gewählten; der Abschluss nimmt das nicht mit
##   day_time   nur im Levelstand (T1): die Uhrzeit des Laufs in Sekunden ab dem
##              Morgen, abgelegt von der DayNightClock; fehlt sie, beginnt der Lauf
##              am Morgen. Der Abschluss nimmt sie nicht in den Portalstand mit -
##              jede Reise beginnt am Morgen
## Nicht im Stand:
## Gegner, Beute am Boden, Leben und Energie - nach Rasten, Tod und Laden sind
## beide voll.
## Daneben gilt ein Rückkehrpunkt (respawn): der Zeitanker, an dem die Figur nach
## dem Tod und beim nächsten Start erwacht; ohne ihn der Landepunkt des Levels.
##
## Ein Level meldet sich beim Betreten mit enter_level(). Dinge der Welt merken
## sich ihren Zustand über den Baustein Persistent, die Spielfigur über
## PlayerProgress. In die Datei schreibt der SaveManager; er bekommt alles über
## to_save_data(). Ohne SaveManager gilt der Fortschritt, bis das Spiel endet.
## Im Online-Spiel gilt ein Lauf für alle Spieler; jede Figur hat ihr eigenes
## Inventar unter players.
## Freischaltungen (M19): Was gesperrt sein kann, steht in UNLOCKS_PATH. Ob etwas
## frei ist, sagt is_unlocked(); frei wird es nur hier, mit unlock() - wer etwas
## freischalten will, Fundstück, Mission oder Gespräch, bittet darum mit
## EventBus.unlock_requested.
## Erkundete Räume (M20b) für die Karte gibt es seit der Nachbesserung von L1a
## nicht mehr - die Karte ist entfallen. Ein Eintrag "rooms" aus einem älteren
## Spielstand bleibt unbeachtet liegen.
## Epochen (M21): Die Reihenfolge der Zeitreise steht in EPOCHS_PATH. Offen ist
## eine Epoche, sobald die vorige abgeschlossen ist - is_level_open() entscheidet
## das, aus den abgeschlossenen Leveln; im Stand kommt dafür nichts dazu. Der
## Abschluss einer Epoche schaltet ihre Mechaniken frei, falls das Level sie nicht
## hergab - leise, ohne Hinweis. Testlevel sind nur im Debug-Build offen.
## Begleiter (L1a): Wer sich anschließen kann, steht in COMPANIONS_PATH. Wer es
## getan hat, sagt has_companion(); anschließen tut nur join_companion() - wer
## einen Begleiter gewinnen will, etwa die große Eiche, bittet darum mit
## EventBus.companion_join_requested. Wie alles im Stand gilt es im Lauf erst im
## Levelstand: Tod und Beenden behalten es, ein Abbruch verwirft es, der Abschluss
## nimmt den Begleiter mit in die Zeitkapsel und in jedes weitere Level.
## Begleiter wählen (Z): Mitnehmen kann jede Spielfigur einen; die anderen warten in der
## Zeitkapsel an ihrem Platz. Wer mitkommt, sagen get_companion_of() und get_party();
## wählen tut nur choose_companion() - wer wählen will, bittet darum mit
## EventBus.companion_choice_requested. Zwei Figuren können nicht denselben mitnehmen.
## Lagerkisten (Z): Was darin liegt, sagt get_storage(); schreiben tut nur die Kiste
## selbst (StorageChest) mit set_storage().
## Merker (T2): Ob etwas geschehen ist, sagt has_flag(); setzen tut nur set_flag() -
## wer einen Merker setzen will, etwa der besiegte Werwolf, bittet darum mit
## EventBus.flag_requested. Wie alles im Stand gilt er im Lauf erst im Levelstand:
## Tod und Beenden behalten ihn, ein Abbruch verwirft ihn, der Abschluss nimmt ihn
## mit. Die Version des Formats bleibt 2 - ältere Spielstände haben keine Merker.
## Spielzeit (M20): play_time zählt die Sekunden im Spiel - nur solange ein Level
## oder die Zeitkapsel läuft, nicht im Hauptmenü und nicht, solange das
## Pausenmenü die Welt anhält. Sie steht im Spielstand, nicht im Kapsel- oder
## Levelstand: Ein Abbruch nimmt keine Zeit zurück. Ein neues Spiel beginnt bei 0,
## ebenso ein Spielstand aus der Zeit vor M20.
##
## Abschalten: in den Projekteinstellungen unter Autoload den Eintrag GameState
## entfernen - die Welt läuft wie vor M16 und vergisst alles beim Neustart des Raums.

## Version des Formats; der SaveManager schreibt sie in die Datei. Seit M21 die 2:
## Spielstände mit 1 lädt from_save_data() weiter und hebt sie an.
const FORMAT_VERSION := 2
## Freischaltungen, die erst ab einer Version des Formats gesperrt sein können: Wer
## einen älteren Spielstand lädt, hatte sie damals schon - etwa den Nahkampf,
## sperrbar seit M21 (Version 2).
const UNLOCKS_BY_VERSION := {2: ["melee"]}
## Werte-Datei mit allen Freischaltungen (M19).
const UNLOCKS_PATH := "res://data/unlocks/unlocks.tres"
## Werte-Datei mit den Epochen und dem Freischaltplan (M21).
const EPOCHS_PATH := "res://data/world/epochs.tres"
## Werte-Datei mit allen Begleitern (L1a).
const COMPANIONS_PATH := "res://data/companions/companions.tres"
## Diese Spielfigur nimmt den ersten Begleiter mit, solange sie noch nie gewählt hat (Z).
const FIRST_PLAYER := 1

## Portalstand: der Fortschritt, gesichert im Portal, bevor das Level begann.
var portal := {}
## Levelstand: die Kopie, die sich im laufenden Level ändert. Leer ohne Lauf.
var level := {}
## Level des laufenden Laufs, etwa "test_chamber"; leer, wenn keiner läuft.
var current_level := ""
## Rückkehrpunkt: {"level": ..., "anchor": ...}. Leer: der Landepunkt des Levels.
var respawn := {}
## Spielzeit in Sekunden (M20); zählt nur in einem Level oder in der Zeitkapsel.
var play_time := 0.0

var _unlock_settings: UnlockSettings
var _unlock_settings_loaded := false
var _epoch_settings: EpochSettings
var _epoch_settings_loaded := false
var _companion_settings: CompanionSettings
var _companion_settings_loaded := false


func _init() -> void:
	portal = _empty_state()


func _ready() -> void:
	EventBus.unlock_requested.connect(_on_unlock_requested)
	EventBus.companion_join_requested.connect(_on_companion_join_requested)
	EventBus.companion_choice_requested.connect(_on_companion_choice_requested)
	EventBus.flag_requested.connect(_on_flag_requested)


func _process(delta: float) -> void:
	# Hält das Pausenmenü die Welt an, läuft dieser Dienst nicht - die Zeit steht.
	if _counts_play_time():
		play_time += delta


## Der Stand, der gerade gilt: im Lauf der Levelstand, sonst der Portalstand.
func active() -> Dictionary:
	if has_run():
		return level
	return portal


## Läuft gerade ein Level?
func has_run() -> bool:
	return not current_level.is_empty()


## Neues Spiel: kein Fortschritt, kein Lauf, kein Rückkehrpunkt, Spielzeit 0.
func new_game() -> void:
	portal = _empty_state()
	level = {}
	current_level = ""
	respawn = {}
	play_time = 0.0
	EventBus.level_run_changed.emit("", "new_game")
	EventBus.respawn_changed.emit("", "")


## Ein Level wird betreten. Läuft dort schon ein Lauf - nach Tod, Neustart oder
## Laden -, geht er weiter; sonst beginnt ein neuer.
func enter_level(level_id: String) -> void:
	if level_id.is_empty() or current_level == level_id:
		return
	if has_run():
		push_warning("GameState: Der Lauf in %s endet ohne Abschluss, weil %s betreten wird." % [current_level, level_id])
	begin_level(level_id)


## Beginnt einen Lauf: Der Portalstand bleibt, wie er ist; im Level ändert sich
## eine Kopie davon. Rückkehrpunkt ist der Landepunkt des Levels.
func begin_level(level_id: String) -> void:
	if level_id.is_empty():
		return
	level = portal.duplicate(true)
	current_level = level_id
	respawn = {}
	EventBus.level_run_changed.emit(level_id, "begin")
	EventBus.respawn_changed.emit(level_id, "")


## Schließt das laufende Level ab: Der Levelstand wird zum neuen Portalstand,
## das Level gilt als abgeschlossen, der Lauf ist vorbei. Bittet ums Speichern.
## Liefert false, wenn kein Lauf läuft.
func complete_level() -> bool:
	if not has_run():
		return false
	var done := current_level
	var finished := _list(level, "completed")
	if not finished.has(done):
		finished.append(done)
	_grant_epoch_unlocks(done)
	portal = level.duplicate(true)
	# Die Uhrzeit gehört nur zum Lauf (T1): Die nächste Reise beginnt am Morgen.
	portal.erase("day_time")
	# Wer neu dabei ist, bekommt jetzt seinen Platz in der Zeitkapsel (Z).
	portal.erase("newcomers")
	_end_run(done, "complete")
	EventBus.save_requested.emit("Level abgeschlossen")
	return true


## Verlässt das laufende Level: Der Levelstand wird verworfen, es gilt wieder der
## Portalstand. Bittet ums Speichern. Liefert false, wenn kein Lauf läuft.
func leave_level() -> bool:
	if not has_run():
		return false
	_end_run(current_level, "leave")
	EventBus.save_requested.emit("Level verlassen")
	return true


## Zum Prüfen (Admin-Fenster, 27.12.2026): macht alles bereit, um dieses Level von vorn zu spielen, als
## käme man zum ersten Mal dorthin. Jede Epoche davor gilt als abgeschlossen, mit ihren Freischaltungen
## und Begleitern; läuft gerade eine davon, zählt, was die Figur dabeihat. Das Level selbst vergisst
## seinen Stand, und was erst dort oder später frei wird, ist wieder gesperrt. Ist es keine Epoche,
## endet nur der laufende Lauf.
func prepare_level(level_id: String) -> void:
	var settings := _get_epoch_settings()
	var target := settings.index_of_level(level_id) if settings != null else -1
	var running := settings.index_of_level(current_level) if settings != null else -1
	if has_run():
		if running >= 0 and running < target:
			complete_level()
		else:
			leave_level()
	if target < 0:
		return
	for index in settings.epochs.size():
		var epoch := settings.epochs[index]
		if epoch == null:
			continue
		if index < target:
			if not is_level_completed(epoch.level_id):
				begin_level(epoch.level_id)
				complete_level()
			continue
		for unlock_id in epoch.unlocks:
			_list(portal, "unlocks").erase(String(unlock_id))
		_list(portal, "completed").erase(epoch.level_id)
		_dict(portal, "missions").erase(epoch.level_id)
		_dict(portal, "objects").erase(epoch.level_id)
	EventBus.unlocks_changed.emit(&"", "prepare")


## Ist das Level abgeschlossen?
func is_level_completed(level_id: String) -> bool:
	return _list(active(), "completed").has(level_id)


## Ist das Level offen - lässt es sich bereisen (M21)? Die erste Epoche ist es
## immer, jede weitere, sobald die vorige abgeschlossen ist. Ein Testlevel aus
## EPOCHS_PATH ist es nur im Debug-Build, jedes andere Level immer. Ohne die
## Werte-Datei der Epochen ist alles offen, wie vor M21.
func is_level_open(level_id: String) -> bool:
	var settings := _get_epoch_settings()
	if settings == null or level_id.is_empty():
		return true
	if settings.is_test_level(level_id):
		return OS.is_debug_build()
	if is_level_completed(level_id):
		return true
	var previous := settings.previous_of(level_id)
	return previous == null or is_level_completed(previous.level_id)


## Setzt den Rückkehrpunkt: Hier erwacht die Figur nach dem Tod und beim nächsten
## Start - etwa an einem Zeitanker. anchor_id leer: der Landepunkt.
func set_respawn(level_id: String, anchor_id: String) -> void:
	if anchor_id.is_empty():
		respawn = {}
	else:
		respawn = {"level": level_id, "anchor": anchor_id}
	EventBus.respawn_changed.emit(level_id, anchor_id)


## Der Rückkehrpunkt als Kopie: {"level": ..., "anchor": ...}; leer: der Landepunkt.
func get_respawn() -> Dictionary:
	return respawn.duplicate()


## Ist dieser Anker der Rückkehrpunkt?
func is_respawn(level_id: String, anchor_id: String) -> bool:
	if anchor_id.is_empty():
		return false
	return _text(respawn.get("level")) == level_id and _text(respawn.get("anchor")) == anchor_id


## Der gemerkte Zustand eines Dings der Welt; leer, wenn es noch wie in der Level-Szene ist.
func get_object_state(level_id: String, object_id: String) -> Dictionary:
	var in_level: Variant = _dict(active(), "objects").get(level_id)
	if not in_level is Dictionary:
		return {}
	var data: Variant = (in_level as Dictionary).get(object_id)
	if not data is Dictionary:
		return {}
	return (data as Dictionary).duplicate(true)


## Merkt sich den Zustand eines Dings der Welt; ein leerer Zustand löscht den Eintrag.
func set_object_state(level_id: String, object_id: String, data: Dictionary) -> void:
	if level_id.is_empty() or object_id.is_empty():
		return
	var in_level := _dict(_dict(active(), "objects"), level_id)
	if data.is_empty():
		in_level.erase(object_id)
	else:
		in_level[object_id] = data.duplicate(true)


## Der Stand einer Mission im Level (M17), als Kopie: {"state": "active" | "ready"
## | "done", "progress": [Zahl je Ziel]}; leer, wenn sie noch nicht angenommen ist.
## Lesen darf jeder, schreiben nur der MissionTracker des Levels.
func get_mission_state(level_id: String, mission_id: String) -> Dictionary:
	var in_level: Variant = _dict(active(), "missions").get(level_id)
	if not in_level is Dictionary:
		return {}
	var data: Variant = (in_level as Dictionary).get(mission_id)
	if not data is Dictionary:
		return {}
	return (data as Dictionary).duplicate(true)


## Merkt sich den Stand einer Mission (M17); ein leerer Stand löscht den Eintrag -
## die Mission gilt dann als nicht angenommen.
func set_mission_state(level_id: String, mission_id: String, data: Dictionary) -> void:
	if level_id.is_empty() or mission_id.is_empty():
		return
	var in_level := _dict(_dict(active(), "missions"), level_id)
	if data.is_empty():
		in_level.erase(mission_id)
	else:
		in_level[mission_id] = data.duplicate(true)


## Ist diese Freischaltung frei (M19)? Ja auch, wenn die Kennung leer ist, die
## Werte-Datei sie nicht kennt oder sie von Anfang an frei ist.
func is_unlocked(unlock_id: StringName) -> bool:
	if unlock_id == &"":
		return true
	var info := _find_unlock(unlock_id)
	if info == null or info.unlocked_at_start:
		return true
	return _list(active(), "unlocks").has(String(unlock_id))


## Schaltet frei (M19) und meldet es: unlocks_changed und ein Hinweis oben in der
## Mitte. Gilt im Lauf erst im Levelstand: Ein Abbruch verwirft es, der Abschluss
## übernimmt es. Liefert false, wenn es nichts freizuschalten gab - schon frei
## oder unbekannt.
func unlock(unlock_id: StringName) -> bool:
	if unlock_id == &"":
		return false
	var info := _find_unlock(unlock_id)
	if info == null:
		push_warning("GameState: Die Freischaltung \"%s\" steht nicht in %s." % [unlock_id, UNLOCKS_PATH])
		return false
	if is_unlocked(unlock_id):
		return false
	_list(active(), "unlocks").append(String(unlock_id))
	EventBus.unlocks_changed.emit(unlock_id, "unlock")
	EventBus.notice_requested.emit(_unlock_settings.notice_kind, info.get_notice_title())
	return true


## Schaltet alles frei, was noch gesperrt ist - Pos1 im Debug-Build (M19).
## Liefert, wie viele es waren.
func unlock_all() -> int:
	var settings := _get_unlock_settings()
	if settings == null:
		return 0
	var count := 0
	for info in settings.unlocks:
		if info != null and info.id != &"" and not is_unlocked(info.id):
			_list(active(), "unlocks").append(String(info.id))
			count += 1
	if count > 0:
		EventBus.unlocks_changed.emit(&"", "all")
		EventBus.notice_requested.emit(settings.notice_kind, settings.notice_all)
	return count


## Hat sich dieser Begleiter angeschlossen (L1a)?
func has_companion(companion_id: StringName) -> bool:
	if companion_id == &"":
		return false
	return _list(active(), "companions").has(String(companion_id))


## Die Begleiter, die sich angeschlossen haben (L1a), in der Reihenfolge, in der
## sie dazukamen, etwa ["bear"].
func get_companions() -> PackedStringArray:
	var result := PackedStringArray()
	for companion_id: Variant in _list(active(), "companions"):
		var text := _text(companion_id)
		if not text.is_empty() and not result.has(text):
			result.append(text)
	return result


## Ein Begleiter schließt sich an (L1a) und wird gemeldet: companion_joined - er
## erscheint bei position und läuft zur Figur player_id - und ein Hinweis oben in
## der Mitte. Gilt im Lauf erst im Levelstand. Liefert false, wenn er schon dabei
## oder unbekannt ist.
func join_companion(companion_id: StringName, player_id := 1, position := Vector2.ZERO) -> bool:
	if companion_id == &"":
		return false
	var settings := _get_companion_settings()
	var info: CompanionInfo = settings.find(companion_id) if settings != null else null
	if info == null:
		push_warning("GameState: Den Begleiter \"%s\" gibt es nicht in %s." % [companion_id, COMPANIONS_PATH])
		return false
	if has_companion(companion_id):
		return false
	_list(active(), "companions").append(String(companion_id))
	if has_run():
		# Bis zum Ende des Levels kommt er mit, wen die Figur auch gewählt hat (Z).
		_dict(active(), "newcomers")[String(companion_id)] = player_id
	EventBus.companion_joined.emit(player_id, companion_id, position)
	EventBus.notice_requested.emit(settings.notice_kind, info.title)
	return true


## Der Begleiter, den diese Spielfigur mitnimmt (Z), etwa "bear"; leer: keinen. Hat sie
## noch nie gewählt, ist es bei der ersten Figur der, der sich zuerst angeschlossen hat -
## bei jeder anderen keiner.
func get_companion_of(player_id: int) -> StringName:
	var chosen := _dict(active(), "chosen")
	if chosen.has(str(player_id)):
		var companion_id := StringName(_text(chosen[str(player_id)]))
		return companion_id if has_companion(companion_id) else &""
	if player_id != FIRST_PLAYER:
		return &""
	for companion_id in get_companions():
		if not chosen.values().has(companion_id):
			return StringName(companion_id)
	return &""


## Wer gerade mitkommt (Z): je Begleiter die Nummer der Spielfigur, der er folgt, etwa
## {"bear": 1} - die gewählten und wer sich in diesem Lauf angeschlossen hat. player_ids
## sind die Nummern der Figuren im Level.
func get_party(player_ids: Array[int]) -> Dictionary:
	var party := {}
	if player_ids.is_empty():
		return party
	for player_id in player_ids:
		var companion_id := String(get_companion_of(player_id))
		if not companion_id.is_empty() and not party.has(companion_id):
			party[companion_id] = player_id
	var newcomers: Variant = active().get("newcomers")
	if newcomers is Dictionary:
		for companion_id: String in newcomers:
			if party.has(companion_id) or not has_companion(StringName(companion_id)):
				continue
			var leader := int((newcomers as Dictionary)[companion_id])
			party[companion_id] = leader if player_ids.has(leader) else player_ids[0]
	return party


## Diese Spielfigur nimmt ab jetzt companion_id mit (Z); leer: keinen. Folgte er einer
## anderen Figur, geht die danach allein. Meldet companion_choice_changed und einen
## Hinweis oben in der Mitte. Liefert false, wenn er sich noch nicht angeschlossen hat
## oder sich nichts ändert.
func choose_companion(player_id: int, companion_id: StringName) -> bool:
	if companion_id != &"" and not has_companion(companion_id):
		push_warning("GameState: Der Begleiter \"%s\" hat sich noch nicht angeschlossen." % companion_id)
		return false
	var before := get_party([player_id])
	var chosen := _dict(active(), "chosen")
	var newcomers: Variant = active().get("newcomers")
	if newcomers is Dictionary:
		# Wer wählt, für den zählt nur noch die Wahl.
		for other: String in (newcomers as Dictionary).keys():
			if int((newcomers as Dictionary)[other]) == player_id or other == String(companion_id):
				(newcomers as Dictionary).erase(other)
	if companion_id != &"":
		for key: String in chosen:
			if key != str(player_id) and _text(chosen[key]) == String(companion_id):
				chosen[key] = ""
	chosen[str(player_id)] = String(companion_id)
	if get_party([player_id]) == before:
		return false
	EventBus.companion_choice_changed.emit(player_id, companion_id)
	var settings := _get_companion_settings()
	if settings != null:
		EventBus.notice_requested.emit(settings.choice_kind, settings.choice_text(companion_id))
	return true


## Ist dieser Merker gesetzt (T2), etwa "werewolf_curse_broken"?
func has_flag(flag_id: StringName) -> bool:
	if flag_id == &"":
		return false
	return _list(active(), "flags").has(String(flag_id))


## Setzt einen Merker (T2) und meldet ihn mit flag_changed. Gilt im Lauf erst im
## Levelstand. Liefert false, wenn er schon gesetzt oder die Kennung leer ist.
func set_flag(flag_id: StringName) -> bool:
	if flag_id == &"" or has_flag(flag_id):
		return false
	_list(active(), "flags").append(String(flag_id))
	EventBus.flag_changed.emit(flag_id)
	return true


## So heißt "keiner" bei der Wahl des Begleiters (Z), aus COMPANIONS_PATH.
func get_nobody_text() -> String:
	var settings := _get_companion_settings()
	return settings.nobody if settings != null else ""


## Der Eintrag eines Begleiters aus COMPANIONS_PATH (L1a); null, wenn es ihn nicht gibt.
func get_companion_info(companion_id: StringName) -> CompanionInfo:
	var settings := _get_companion_settings()
	if settings == null:
		return null
	return settings.find(companion_id)


## Der Inhalt einer Lagerkiste (Z), als Kopie: je belegtem Platz {"slot", "item",
## "count"}, wie Inventory.get_saved_state(); leer, wenn nichts darin liegt.
func get_storage(storage_id: StringName) -> Array:
	var data: Variant = _dict(active(), "storages").get(String(storage_id))
	if not data is Array:
		return []
	return (data as Array).duplicate(true)


## Merkt sich den Inhalt einer Lagerkiste (Z); das tut nur die Kiste selbst.
func set_storage(storage_id: StringName, data: Array) -> void:
	if storage_id == &"":
		return
	_dict(active(), "storages")[String(storage_id)] = data.duplicate(true)


## Die Epochen in der Reihenfolge der Reise (M21), aus EPOCHS_PATH - etwa für das
## Zeitreise-Fenster; null ohne die Datei.
func get_epochs() -> EpochSettings:
	return _get_epoch_settings()


## Die Namen der Freischaltungen in der Reihenfolge der Werte-Datei, etwa
## ["Dash", "Stun"]: mit free die freien, sonst die gesperrten - für die
## Debug-Anzeige (M19).
func get_unlock_titles(free: bool) -> PackedStringArray:
	var titles := PackedStringArray()
	var settings := _get_unlock_settings()
	if settings == null:
		return titles
	for info in settings.unlocks:
		if info != null and info.id != &"" and is_unlocked(info.id) == free:
			titles.append(info.title)
	return titles


## Gibt es gemerkte Daten zu dieser Spielfigur? Ohne sie beginnt sie mit dem Startinhalt.
func has_player_data(player_id: int) -> bool:
	return _dict(active(), "players").get(str(player_id)) is Dictionary


## Inventar und Ausrüstung einer Spielfigur, als Kopie; leer, wenn nichts gemerkt ist.
func get_player_data(player_id: int) -> Dictionary:
	var data: Variant = _dict(active(), "players").get(str(player_id))
	if not data is Dictionary:
		return {}
	return (data as Dictionary).duplicate(true)


## Merkt sich Inventar und Ausrüstung einer Spielfigur.
func set_player_data(player_id: int, data: Dictionary) -> void:
	_dict(active(), "players")[str(player_id)] = data.duplicate(true)


## Die Uhrzeit des laufenden Levels in Sekunden ab dem Morgen (T1); -1: noch keine -
## dann beginnt der Lauf am Morgen.
func get_day_time() -> float:
	if not has_run():
		return -1.0
	var value: Variant = level.get("day_time")
	if value is float or value is int:
		return maxf(float(value), 0.0)
	return -1.0


## Merkt sich die Uhrzeit des laufenden Levels (T1) - die DayNightClock tut das in
## jedem Bild. Ohne Lauf geschieht nichts.
func set_day_time(seconds: float) -> void:
	if has_run():
		level["day_time"] = maxf(seconds, 0.0)


## Die Level-Szene, zu der ein Knoten gehört: sein oberster Besitzer.
func level_root_of(node: Node) -> Node:
	var root := node
	while root != null and root.owner != null:
		root = root.owner
	return root


## Kennung des Levels, zu dem ein Knoten gehört: level_id der Level-Szene, sonst
## ihr Dateiname, etwa "test_chamber".
func level_id_of(node: Node) -> String:
	var root := level_root_of(node)
	if root == null:
		return ""
	var id := _text(root.get("level_id"))
	if not id.is_empty():
		return id
	return root.scene_file_path.get_file().get_basename()


## Kennung eines Dings in seinem Level: sein Pfad von der Level-Szene aus,
## etwa "InteractionCorner/WoodDoor".
func object_id_of(node: Node) -> String:
	var root := level_root_of(node)
	if root == null or root == node:
		return String(node.name)
	return String(root.get_path_to(node))


## Die Spielzeit in ganzen Sekunden (M20).
func get_play_time() -> int:
	return int(play_time)


## Alles für die Datei, als einfache Werte für JSON.
func to_save_data() -> Dictionary:
	return {
		"version": FORMAT_VERSION,
		"play_time": get_play_time(),
		"current_level": current_level,
		"respawn": respawn.duplicate(true),
		"portal": portal.duplicate(true),
		"level": level.duplicate(true),
	}


## Übernimmt einen Stand aus der Datei. Liefert false, wenn er unbrauchbar ist;
## dann bleibt alles, wie es war.
func from_save_data(data: Dictionary) -> bool:
	var version: Variant = data.get("version")
	if not (version is int or version is float):
		return false
	var saved_version := int(version)
	if saved_version < 1 or saved_version > FORMAT_VERSION:
		return false
	var loaded_portal: Variant = data.get("portal")
	if not loaded_portal is Dictionary:
		return false
	portal = loaded_portal
	current_level = _text(data.get("current_level"))
	var loaded_level: Variant = data.get("level")
	level = loaded_level if loaded_level is Dictionary else {}
	if has_run() and level.is_empty():
		level = portal.duplicate(true)
	if not has_run():
		level = {}
	_upgrade(saved_version)
	respawn = {}
	# Spielzeit (M20): Spielstände von vorher haben keine, sie beginnen bei 0.
	var played: Variant = data.get("play_time")
	play_time = maxf(float(played), 0.0) if (played is float or played is int) else 0.0
	var loaded_respawn: Variant = data.get("respawn")
	if loaded_respawn is Dictionary:
		var anchor := _text(loaded_respawn.get("anchor"))
		if not anchor.is_empty():
			respawn = {"level": _text(loaded_respawn.get("level")), "anchor": anchor}
	EventBus.level_run_changed.emit(current_level, "load")
	EventBus.respawn_changed.emit(_text(respawn.get("level")), _text(respawn.get("anchor")))
	return true


func _on_unlock_requested(_player_id: int, unlock_id: StringName) -> void:
	unlock(unlock_id)


func _on_companion_join_requested(player_id: int, companion_id: StringName, position: Vector2) -> void:
	join_companion(companion_id, player_id, position)


func _on_companion_choice_requested(player_id: int, companion_id: StringName) -> void:
	choose_companion(player_id, companion_id)


func _on_flag_requested(flag_id: StringName) -> void:
	set_flag(flag_id)


# Hebt einen Spielstand einer älteren Version an (M21): Was damals nicht sperrbar
# war, bleibt frei.
func _upgrade(saved_version: int) -> void:
	for version in range(saved_version + 1, FORMAT_VERSION + 1):
		var added: Array = UNLOCKS_BY_VERSION.get(version, [])
		for stand: Dictionary in [portal, level]:
			if stand.is_empty():
				continue
			var list := _list(stand, "unlocks")
			for unlock_id: String in added:
				if not list.has(unlock_id):
					list.append(unlock_id)


# Sicherheitsnetz (M21): Der Abschluss einer Epoche schaltet ihre Mechaniken frei,
# wenn das Level sie nicht hergab. Leise, ohne Hinweis - die Szene wechselt gleich.
func _grant_epoch_unlocks(level_id: String) -> void:
	var settings := _get_epoch_settings()
	if settings == null:
		return
	var epoch := settings.find_by_level(level_id)
	if epoch == null:
		return
	for unlock_id in epoch.unlocks:
		if unlock_id == &"" or is_unlocked(unlock_id):
			continue
		if _find_unlock(unlock_id) == null:
			push_warning("GameState: Die Epoche \"%s\" nennt \"%s\" - das steht nicht in %s." % [epoch.id, unlock_id, UNLOCKS_PATH])
			continue
		_list(level, "unlocks").append(String(unlock_id))
		EventBus.unlocks_changed.emit(unlock_id, "epoch")
	# Wer sich in dieser Epoche anschließt, kommt auch mit, wenn man sie beim Prüfen überspringt (27.12.2026).
	for companion_id in epoch.companions:
		var friends := _list(level, "companions")
		if companion_id != &"" and not friends.has(String(companion_id)):
			friends.append(String(companion_id))


# Läuft gerade ein Level oder die Zeitkapsel? Daran erkennt die Spielzeit, dass
# gespielt wird: Jede Level-Szene hat level_id, die Startszene mit dem Hauptmenü nicht.
func _counts_play_time() -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.get("level_id") != null


func _find_unlock(unlock_id: StringName) -> UnlockInfo:
	var settings := _get_unlock_settings()
	if settings == null:
		return null
	return settings.find(unlock_id)


# Liest die Werte-Datei der Freischaltungen beim ersten Bedarf.
func _get_unlock_settings() -> UnlockSettings:
	if not _unlock_settings_loaded:
		_unlock_settings_loaded = true
		if ResourceLoader.exists(UNLOCKS_PATH):
			_unlock_settings = load(UNLOCKS_PATH) as UnlockSettings
		if _unlock_settings == null:
			push_warning("GameState: %s fehlt - nichts ist gesperrt." % UNLOCKS_PATH)
		else:
			for problem in _unlock_settings.check():
				push_warning("GameState: %s: %s" % [UNLOCKS_PATH, problem])
	return _unlock_settings


# Liest die Werte-Datei der Begleiter beim ersten Bedarf (L1a).
func _get_companion_settings() -> CompanionSettings:
	if not _companion_settings_loaded:
		_companion_settings_loaded = true
		if ResourceLoader.exists(COMPANIONS_PATH):
			_companion_settings = load(COMPANIONS_PATH) as CompanionSettings
		if _companion_settings == null:
			push_warning("GameState: %s fehlt - kein Begleiter kann sich anschließen." % COMPANIONS_PATH)
		else:
			for problem in _companion_settings.check():
				push_warning("GameState: %s: %s" % [COMPANIONS_PATH, problem])
	return _companion_settings


# Liest die Werte-Datei der Epochen beim ersten Bedarf (M21).
func _get_epoch_settings() -> EpochSettings:
	if not _epoch_settings_loaded:
		_epoch_settings_loaded = true
		if ResourceLoader.exists(EPOCHS_PATH):
			_epoch_settings = load(EPOCHS_PATH) as EpochSettings
		if _epoch_settings == null:
			push_warning("GameState: %s fehlt - jedes Level ist offen." % EPOCHS_PATH)
		else:
			for problem in _epoch_settings.check():
				push_warning("GameState: %s: %s" % [EPOCHS_PATH, problem])
	return _epoch_settings


func _end_run(level_id: String, event: String) -> void:
	level = {}
	current_level = ""
	respawn = {}
	EventBus.level_run_changed.emit(level_id, event)
	EventBus.respawn_changed.emit(level_id, "")


func _empty_state() -> Dictionary:
	return {"players": {}, "objects": {}, "missions": {}, "completed": [], "unlocks": [], "companions": [], "flags": [], "chosen": {}, "storages": {}}


# Das Dictionary unter key; legt es an, wenn es fehlt.
func _dict(holder: Dictionary, key: String) -> Dictionary:
	var value: Variant = holder.get(key)
	if value is Dictionary:
		return value
	var created := {}
	holder[key] = created
	return created


# Die Liste unter key; legt sie an, wenn sie fehlt.
func _list(holder: Dictionary, key: String) -> Array:
	var value: Variant = holder.get(key)
	if value is Array:
		return value
	var created := []
	holder[key] = created
	return created


# Text aus einem Wert der Datei; alles andere als Text wird leer.
func _text(value: Variant) -> String:
	if value is String or value is StringName:
		return String(value)
	return ""
