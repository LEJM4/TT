#!/bin/bash
# Prüfläufe in einer Kopie des Projekts - ein Werkzeug für Claude Code.
# Gleicht den Projektordner in eine Kopie ab und startet dort pruefen.sh mit denselben Angaben:
#
#   bash docs/pruefung/in_kopie.sh import
#   bash docs/pruefung/in_kopie.sh laden
#   ZEIT=500 bash docs/pruefung/in_kopie.sh play_stone_age.gd levels/stone_age/stone_age.tscn
#
# Alle Angaben stehen oben in pruefen.sh. Die Kopie hat ihren eigenen Speicherort für
# Spielstände. Der Projektordner und die Spielstände des Nutzers bleiben unberührt, auch wenn
# das Skript einmal außerhalb des Containers läuft.
# PRUEF_ORT legt die Kopie woanders hin, sonst liegt sie in ~/.cache/timetraveller-pruefung.
cd "$(dirname "$0")/../.." || exit 1
ort=${PRUEF_ORT:-$HOME/.cache/timetraveller-pruefung}
export GODOT=${GODOT:-$(command -v godot)}
mkdir -p "$ort/projekt" "$ort/home" || exit 1

# Zwei Läufe zugleich kämen sich in der Kopie in die Quere.
exec 9> "$ort/sperre"
flock -n 9 || { echo "Es läuft schon eine Prüfung in $ort - warte, bis sie fertig ist."; exit 1; }

# Was Godot in der Kopie selbst angelegt hat, bleibt dort liegen: .godot, .import und .uid.
rsync -a --delete --filter='P *.import' --filter='P *.uid' \
	--exclude=/.git --exclude=/.godot --exclude=/override.cfg ./ "$ort/projekt/" || exit 1

env -u XDG_DATA_HOME -u XDG_CONFIG_HOME -u XDG_CACHE_HOME HOME="$ort/home" \
	bash "$ort/projekt/docs/pruefung/pruefen.sh" "$@"
