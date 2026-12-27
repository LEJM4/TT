extends Camera2D
## PlayerCamera - folgt der Spielfigur des eigenen Spielers (M3).
##
## Die Kamera steht immer auf dem Pixelraster des Bildes: Bildmitte = Ort der
## Figur + Versatz, beide auf das Raster gerundet. So zittert die Figur nicht
## gegen den Hintergrund. Der Versatz ist die Vorausschau - ein Stück Richtung
## Mauszeiger und ein Stück in Laufrichtung - und gleitet weich zu seinem Ziel.
## Wie sie an Rändern folgt, sagt mode in der Werte-Datei (M20):
##   FREE   Standard seit M20, Wunsch des Nutzers: Sie folgt immer der Figur,
##          ohne Halt an Raum- und Levelrändern und ohne Gleiten beim Raumwechsel.
##          Außerhalb des Levels ist outside_color zu sehen - die Farbe stellt sie
##          beim Start als Hintergrund des Bildes ein.
##   LEVEL  Sie bleibt in den Grenzen, die das Level über
##          EventBus.camera_bounds_changed meldet, wie bis M17.
##   ROOM   Sie bleibt im Raum ihrer Figur (M18): Der RoomWatcher meldet jeden
##          Wechsel (room_changed), und die Kamera gleitet in room_glide_time
##          Sekunden in die Grenzen des neuen Raums; den ersten nimmt sie sofort.
## Grenzen und Räume merkt sie sich immer; so lässt sich mode auch im Spiel umstellen.
## Wird ihre Figur versetzt, etwa durch einen Durchgang in eine Höhle
## (player_teleported, A4), springt sie mit: Auch mit ROOM gleitet sie dann nicht,
## sondern nimmt den neuen Raum sofort.
## In einer kurzen Szene blickt sie auf Wunsch auf einen Punkt der Welt statt auf ihre Figur
## (camera_focus_changed, L3c), etwa zur Drachenmutter, solange die spricht; sie gleitet hin
## und zurück wie bei der Vorausschau. Ein Sprung der Figur beendet das.
## Den Zoom nimmt sie aus der Ansicht data/world/view.tres (M13). Er vergrößert
## nur das Bild; die Welt rechnet weiter in Pixeln der Grafik. Bei Zoom 2 liegt
## das Raster auf halben Pixeln der Grafik. Ändert sich der Zoom im Spiel - F3 in
## der Testkammer -, folgt sie sofort.
## In voller Auflösung (SharpView, A4b) ist das Raster feiner: die Bildpunkte des
## Bildschirms. So steht die Figur beim Laufen ruhig in der Mitte.
## Alle übrigen Zahlen stehen in der Werte-Datei data/player/camera.tres.
##
## Abschalten: Knoten aus dem Level löschen - das Bild steht dann still.

## Werte-Datei mit Vorausschau und Weichheit.
@export var stats: CameraStats
## Ansicht mit dem Zoom der Welt (M13); dieselbe Datei lesen die Gegner.
@export var view: ViewSettings
## Nummer des Spielers, dem die Kamera folgt.
@export var follow_player_id := 1

var _target: Node2D
var _look_offset := Vector2.ZERO
var _bounds := Rect2()
var _has_bounds := false
# Grenzen des Raums, in dem die Figur ist (M18); sie gehen den Grenzen des Levels vor.
var _room_bounds := Rect2()
var _has_room := false
# Gleiten in einen neuen Raum (M18): von hier, noch so viele Sekunden.
var _glide_from := Vector2.ZERO
var _glide_left := 0.0
# Blick auf einen Punkt der Welt, solange eine Szene es will (L3c).
var _focus := Vector2.ZERO
var _has_focus := false


func _ready() -> void:
	if stats == null:
		push_warning("PlayerCamera: keine Werte-Datei gesetzt, nutze Standardwerte.")
		stats = CameraStats.new()
	if view == null:
		push_warning("PlayerCamera: keine Ansicht gesetzt, nutze Standardwerte.")
		view = ViewSettings.new()
	_apply_zoom()
	# Hintergrund außerhalb des Levels (M20) - zu sehen, wenn sie frei folgt.
	RenderingServer.set_default_clear_color(stats.outside_color)
	EventBus.camera_bounds_changed.connect(_on_camera_bounds_changed)
	EventBus.room_changed.connect(_on_room_changed)
	EventBus.player_teleported.connect(_on_player_teleported)
	EventBus.camera_focus_changed.connect(_on_camera_focus_changed)


func _physics_process(delta: float) -> void:
	_apply_zoom()
	if not is_instance_valid(_target):
		_target = _find_target()
		if _target == null:
			return
		_look_offset = Vector2.ZERO
		_glide_left = 0.0
	var wanted := _wanted_offset()
	var gap := _look_offset.distance_to(wanted)
	var speed := maxf(stats.min_speed, gap / maxf(stats.smooth_time, 0.001))
	_look_offset = _look_offset.move_toward(wanted, speed * delta)
	var center := _snap(_target.global_position) + _snap(_look_offset)
	var goal := _clamp_to_bounds(center)
	if _glide_left > 0.0:
		# Beim Wechsel des Raums gleitet das Bild weich hinüber (M18).
		_glide_left = maxf(_glide_left - delta, 0.0)
		var progress := 1.0 - _glide_left / maxf(stats.room_glide_time, 0.001)
		goal = _glide_from.lerp(goal, smoothstep(0.0, 1.0, progress))
	global_position = _snap(goal)
	var place := "%d, %d" % [roundi(global_position.x), roundi(global_position.y)]
	EventBus.debug_value_changed.emit("Kamera", place)


func _find_target() -> Node2D:
	for node in get_tree().get_nodes_in_group("players"):
		var candidate := node as Node2D
		if candidate != null and candidate.get("player_id") == follow_player_id:
			return candidate
	return null


# Zoom aus der Ansicht (M13); nur ganze Zahlen, damit die Pixel scharf bleiben.
func _apply_zoom() -> void:
	var factor := float(maxi(view.world_scale, 1))
	if zoom.x != factor or zoom.y != factor:
		zoom = Vector2(factor, factor)


# Rundet auf das Pixelraster des Bildes - bei Zoom 2 auf halbe Pixel der Grafik (M13),
# in voller Auflösung auf die Bildpunkte des Bildschirms (A4b).
func _snap(point: Vector2) -> Vector2:
	var grid := zoom * get_viewport().get_stretch_transform().get_scale()
	return (point * grid).round() / grid


func _wanted_offset() -> Vector2:
	if _has_focus:
		return _focus - _target.global_position
	# Weg von der Bildmitte zur Maus in Pixeln der Welt: bei Zoom 2 halb so lang wie auf dem Bild.
	var from_center := (get_viewport().get_mouse_position() - get_viewport_rect().size * 0.5) / zoom
	var wanted := (from_center * stats.mouse_look_factor).limit_length(stats.mouse_look_max)
	var body := _target as CharacterBody2D
	if body != null:
		wanted += (body.velocity * stats.move_look_seconds).limit_length(stats.move_look_max)
	return wanted


func _clamp_to_bounds(center: Vector2) -> Vector2:
	var limits := Rect2()
	match stats.mode:
		CameraStats.Mode.ROOM:
			# Mit Räumen gelten die Grenzen des Raums, sonst die des Levels (M18).
			if not _has_bounds and not _has_room:
				return center
			limits = _room_bounds if _has_room else _bounds
		CameraStats.Mode.LEVEL:
			if not _has_bounds:
				return center
			limits = _bounds
		_:
			# Frei (M20): kein Halt an Rändern.
			return center
	var half := get_viewport_rect().size * 0.5 / zoom
	var result := center
	if limits.size.x <= half.x * 2.0:
		result.x = limits.position.x + limits.size.x * 0.5
	else:
		result.x = clampf(center.x, limits.position.x + half.x, limits.end.x - half.x)
	if limits.size.y <= half.y * 2.0:
		result.y = limits.position.y + limits.size.y * 0.5
	else:
		result.y = clampf(center.y, limits.position.y + half.y, limits.end.y - half.y)
	return result


func _on_camera_bounds_changed(bounds: Rect2) -> void:
	_bounds = bounds
	_has_bounds = true


# Die Figur dieser Kamera ist in einen anderen Raum gegangen (M18).
func _on_room_changed(player_id: int, _room_id: String, bounds: Rect2) -> void:
	if player_id != follow_player_id:
		return
	# Den ersten Raum nach dem Laden nimmt sie sofort, jeden weiteren gleitend -
	# nur, wenn sie im Raum bleibt (ROOM).
	if stats.mode == CameraStats.Mode.ROOM and _has_room and stats.room_glide_time > 0.0 and is_instance_valid(_target):
		_glide_from = global_position
		_glide_left = stats.room_glide_time
	_room_bounds = bounds
	_has_room = true


# Die Figur dieser Kamera ist versetzt worden (A4), etwa in eine Höhle: kein Gleiten -
# den nächsten Raum nimmt sie sofort, wie den ersten nach dem Laden.
func _on_player_teleported(player_id: int, _position: Vector2) -> void:
	if player_id != follow_player_id:
		return
	_glide_left = 0.0
	_has_room = false
	_has_focus = false
	_look_offset = Vector2.ZERO


# Eine Szene lenkt den Blick auf einen Punkt - oder gibt ihn wieder frei (L3c).
func _on_camera_focus_changed(player_id: int, point: Vector2, is_on: bool) -> void:
	if player_id != follow_player_id:
		return
	_focus = point
	_has_focus = is_on
