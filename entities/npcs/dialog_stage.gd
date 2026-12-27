class_name DialogStage
extends Resource
## DialogStage - was ein StagedNpc sagt, sobald eine Mission so weit ist (L2a).
##
## Teil seiner Liste stages. Es gilt immer die letzte Stufe der Liste, deren Mission weit
## genug ist.

## So weit muss die Mission sein: ALWAYS - sie zählt nicht, die Stufe gilt von Anfang an;
## STARTED - angenommen; READY - bereit zur Abgabe; DONE - erfüllt. Was einmal so weit ist, gilt
## weiter. Nur HAND_IN (L4b) gilt bloß, solange sie bereit ist und noch nicht abgegeben: So fragt
## Fritzi nach ihrem Brot, egal, was sie sonst gerade zu sagen hätte.
enum Need { ALWAYS, STARTED, READY, DONE, HAND_IN }

## Name der Mission in der Missionen-Datei des Levels, etwa "gears".
@export var mission_id: StringName = &""
## So weit muss sie sein.
@export var need := Need.STARTED
## Dieses Ziel der Mission muss außerdem schon erfüllt sein, ab 0 gezählt (L2b) - so sagt die
## Priesterin nach dem ersten Gespräch etwas anderes, obwohl ihre Mission noch läuft. -1: egal.
@export_range(-1, 9) var objective := -1
## Das Gespräch dieser Stufe.
@export var dialog: DialogData
## Hat er damit etwas Neues zu sagen? Dann steht die Sprechblase über ihm.
@export var is_news := false
## Dieses Ereignis meldet er an die Missionen, wenn das Gespräch dieser Stufe bis zum Ende
## gelaufen ist, etwa "suspicion_heard". Leer: keins.
@export var done_event: StringName = &""
