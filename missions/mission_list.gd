class_name MissionList
extends Resource
## MissionList - die Missionen-Datei eines Levels (M17), etwa data/missions/test_chamber.tres.
##
## Alle Missionen eines Levels stehen hier beisammen: Wer ein Level baut, sieht
## sie auf einen Blick, und das Level braucht nur diese eine Datei - eingetragen
## beim MissionTracker. Jede Mission ist ein Eintrag mit eigenem Namen (id); die
## Namen müssen im Level eindeutig sein. Neue Missionen entstehen im Inspektor,
## ohne Code. Fehler wie doppelte Namen oder Ziele ohne Ereignis findet check();
## der MissionTracker schreibt sie beim Start ins Ausgabefenster.
## Missionen, die zu keinem Level gehören - etwa in der Zeitkapsel (M18) -,
## bekommen eine eigene Datei im selben Format.

## Die Missionen des Levels, in der Reihenfolge der Anzeige.
@export var missions: Array[MissionData] = []


## Die Mission mit diesem Namen; null, wenn es keine gibt.
func find(mission_id: StringName) -> MissionData:
	if mission_id == &"":
		return null
	for mission in missions:
		if mission != null and mission.id == mission_id:
			return mission
	return null


## Prüft die Datei und liefert die Fehler als Sätze; leer heißt: alles gut.
func check() -> PackedStringArray:
	var problems := PackedStringArray()
	var names := {}
	for index in missions.size():
		var mission := missions[index]
		if mission == null:
			problems.append("Mission %d ist leer." % (index + 1))
			continue
		if mission.id == &"":
			problems.append("Mission %d hat keinen Namen." % (index + 1))
		elif names.has(mission.id):
			problems.append("Der Name \"%s\" steht an mehreren Missionen." % mission.id)
		names[mission.id] = true
		problems.append_array(mission.check())
	# Wartet eine Mission auf eine andere (starts_after), muss es die geben (L3c).
	for mission in missions:
		if mission == null:
			continue
		if mission.starts_after == &"":
			if not mission.also_after.is_empty():
				problems.append("Mission \"%s\" hat also_after, aber kein starts_after." % mission.id)
			continue
		if mission.starts_after == mission.id or not names.has(mission.starts_after):
			problems.append("Mission \"%s\" soll nach \"%s\" beginnen - die gibt es nicht." % [mission.id, mission.starts_after])
		# Dasselbe für jede weitere, auf die sie wartet (L2b).
		for other_id in mission.also_after:
			if other_id == mission.id or not names.has(other_id):
				problems.append("Mission \"%s\" soll auch auf \"%s\" warten - die gibt es nicht." % [mission.id, other_id])
	return problems
