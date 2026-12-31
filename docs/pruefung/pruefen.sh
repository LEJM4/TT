#!/bin/bash
# Prüfläufe für TimeTraveller mit Godot für Linux - ein Werkzeug für Claude.
# Nur in einer Kopie des Repos benutzen, nie im Ordner des Nutzers: Das Skript legt
# dort kurz eine override.cfg an und löscht die Spielstände dieses Rechners.
# Es ersetzt nie den Test des Nutzers.
#
#   export GODOT=/pfad/zu/Godot_v4.7.2-stable_linux.x86_64
#   bash docs/pruefung/pruefen.sh import      neue Bilder einlesen - immer zuerst
#   bash docs/pruefung/pruefen.sh laden       alles laden, Warnungen zählen als Fehler
#   bash docs/pruefung/pruefen.sh speichern   verliert der Editor beim Speichern einer Szene etwas?
#   bash docs/pruefung/pruefen.sh level       jede Level-Szene sechs Sekunden laufen lassen
#   bash docs/pruefung/pruefen.sh admin.gd levels/stone_age/stone_age.tscn [level=antiquity]   (ZEIT=500)
#   bash docs/pruefung/pruefen.sh play_stone_age.gd levels/stone_age/stone_age.tscn
#   bash docs/pruefung/pruefen.sh hints.gd levels/stone_age/stone_age.tscn
#   bash docs/pruefung/pruefen.sh animals.gd levels/stone_age/stone_age.tscn
#   bash docs/pruefung/pruefen.sh play_village.gd levels/middle_ages/middle_ages.tscn
#   bash docs/pruefung/pruefen.sh village.gd levels/middle_ages/middle_ages.tscn
#   bash docs/pruefung/pruefen.sh play_castle.gd levels/middle_ages/middle_ages.tscn [ohne_fass]
#   bash docs/pruefung/pruefen.sh castle.gd levels/middle_ages/middle_ages.tscn
#   bash docs/pruefung/pruefen.sh play_treasury.gd levels/middle_ages/middle_ages.tscn [abgeben] [schwert] [sterben] [ab=keller] [ab=schatz]
#   bash docs/pruefung/pruefen.sh treasury.gd levels/middle_ages/middle_ages.tscn
#   bash docs/pruefung/pruefen.sh play_harbor.gd levels/antiquity/antiquity.tscn [kurz] [warte=30]
#   bash docs/pruefung/pruefen.sh harbor.gd levels/antiquity/antiquity.tscn
#   bash docs/pruefung/pruefen.sh harbor.gd levels/test_chamber/test_chamber.tscn
#   bash docs/pruefung/pruefen.sh play_temple.gd levels/antiquity/antiquity.tscn [ganz] [tempel]
#   bash docs/pruefung/pruefen.sh temple.gd levels/antiquity/antiquity.tscn
#   bash docs/pruefung/pruefen.sh temple.gd levels/test_chamber/test_chamber.tscn [wettwerfen]
#   bash docs/pruefung/pruefen.sh contest.gd levels/test_chamber/test_chamber.tscn [wer=mittel] [runden=14] [niederlagen=0,1]
#   bash docs/pruefung/pruefen.sh play_cyclops.gd levels/antiquity/antiquity.tscn [ganz] [neuling] [sterben] [zurueck]
#   bash docs/pruefung/pruefen.sh cyclops.gd levels/antiquity/antiquity.tscn
#   bash docs/pruefung/pruefen.sh cyclops.gd levels/test_chamber/test_chamber.tscn
#   bash docs/pruefung/pruefen.sh play_city.gd levels/industrial_age/industrial_age.tscn [ganz] [direkt] [sterben] [mensch]
#   bash docs/pruefung/pruefen.sh city.gd levels/industrial_age/industrial_age.tscn
#   bash docs/pruefung/pruefen.sh city.gd levels/test_chamber/test_chamber.tscn
#   bash docs/pruefung/pruefen.sh play_factory.gd levels/industrial_age/industrial_age.tscn [ganz] [ohne] [sterben] [mensch]
#   bash docs/pruefung/pruefen.sh factory.gd levels/industrial_age/industrial_age.tscn
#   bash docs/pruefung/pruefen.sh factory.gd levels/test_chamber/test_chamber.tscn
#   bash docs/pruefung/pruefen.sh play_clock_tower.gd levels/industrial_age/industrial_age.tscn [ganz] [sterben] [langsam]
#   bash docs/pruefung/pruefen.sh play_clock_tower.gd levels/test_chamber/test_chamber.tscn
#   bash docs/pruefung/pruefen.sh clock_tower.gd levels/industrial_age/industrial_age.tscn
#   bash docs/pruefung/pruefen.sh clock_tower.gd levels/test_chamber/test_chamber.tscn
#   bash docs/pruefung/pruefen.sh play_industrial_age.gd levels/industrial_age/industrial_age.tscn [ganz]   (ZEIT=580)
#   bash docs/pruefung/pruefen.sh play_oak.gd levels/time_capsule/time_capsule.tscn
#   bash docs/pruefung/pruefen.sh travel.gd levels/boot/boot.tscn
#   bash docs/pruefung/pruefen.sh capsule.gd levels/time_capsule/time_capsule.tscn
#   bash docs/pruefung/pruefen.sh workshop.gd levels/time_capsule/time_capsule.tscn
#   bash docs/pruefung/pruefen.sh workshop.gd levels/test_chamber/test_chamber.tscn
#   bash docs/pruefung/pruefen.sh play_return.gd levels/time_capsule/time_capsule.tscn [tag]
#   bash docs/pruefung/pruefen.sh senses.gd levels/stone_age/stone_age.tscn
#   bash docs/pruefung/pruefen.sh lights.gd levels/middle_ages/middle_ages.tscn   nie mehr als 16 Lichter im Bild? Geht mit jedem Level
#   BILD=1 bash docs/pruefung/pruefen.sh pictures.gd levels/stone_age/stone_age.tscn pic=name,400,520,r
#
# BILD=1 startet mit Bildschirm (xvfb). ZEIT begrenzt den Lauf in Sekunden.
# Die Angabe admin schaltet in jedem Ablauf (play_...) den Admin-Modus ein (27.12.2026).
cd "$(dirname "$0")/../.." || exit 1
: "${GODOT:?Bitte GODOT auf die Linux-Fassung von Godot setzen}"
trap 'rm -f override.cfg' EXIT

schreibe() { # Prüfskript
	cat > override.cfg <<X
[application]
run/main_scene="res://levels/boot/boot.tscn"
[autoload]
Pruefung="*res://docs/pruefung/$1"
[rendering]
2d/snap/snap_2d_transforms_to_pixel=true
[display]
window/size/window_width_override=1440
window/size/window_height_override=810
X
}

lauf() { # Szene, Angaben ...
	local szene=$1; shift
	rm -rf "$HOME/.local/share/godot/app_userdata/TimeTraveller/saves"
	if [ -n "$BILD" ]; then
		timeout "${ZEIT:-300}" xvfb-run -a -s "-screen 0 1920x1080x24" "$GODOT" --path . --audio-driver Dummy --rendering-driver opengl3 --fixed-fps 60 "$szene" -- "$@" 2>&1
	else
		timeout "${ZEIT:-300}" "$GODOT" --headless --path . --fixed-fps 60 "$szene" -- "$@" 2>&1
	fi | grep -vE 'Godot Engine|OpenGL API|V-Sync|^[[:space:]]*$|TextServer|XDG'
}

case "$1" in
	import)
		timeout 600 "$GODOT" --headless --path . --import 2>&1 | grep -iE 'error|warn' || echo "Import ohne Fehler" ;;
	laden)
		schreibe load_all.gd
		echo "[debug]" >> override.cfg
		for w in unassigned_variable unassigned_variable_op_assign unused_variable unused_local_constant unused_private_class_variable unused_parameter unused_signal shadowed_variable shadowed_variable_base_class shadowed_global_identifier unreachable_code unreachable_pattern standalone_expression standalone_ternary incompatible_ternary unsafe_void_return static_called_on_instance missing_tool redundant_static_unload redundant_await assert_always_true assert_always_false integer_division narrowing_conversion int_as_enum_without_cast int_as_enum_without_match enum_variable_without_default empty_file deprecated_keyword confusable_identifier confusable_local_declaration confusable_local_usage confusable_capture_reassignment confusable_temporary_modification property_used_as_function constant_used_as_function function_used_as_property; do
			echo "gdscript/warnings/$w=2" >> override.cfg
		done
		lauf res://levels/boot/boot.tscn ;;
	speichern)
		schreibe save_check.gd
		lauf res://levels/boot/boot.tscn ;;
	level)
		schreibe start_level.gd
		for szene in levels/*/*.tscn; do
			[ "$szene" = levels/level_frame/level_frame.tscn ] || lauf "res://$szene"
		done ;;
	*.gd)
		skript=$1; szene=$2; shift 2
		schreibe "$skript"
		lauf "res://$szene" "$@" ;;
	*) sed -n '2,53p' "$0" ;;
esac
