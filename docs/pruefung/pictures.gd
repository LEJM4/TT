extends "res://docs/pruefung/check_base.gd"
## Bilder aus Sicht des Spielers. Angaben, beliebig viele:
##   pic=NAME,X,Y,BLICK[,PHASEN]  Ort der Figur in der Welt, Blick u, d, l oder r;
##                                PHASEN schaltet vorher so oft die Tageszeit weiter
##   out=/pfad                    Ordner für die Bilder, sonst /tmp/tt_bilder
## Nur mit BILD=1.


func run() -> void:
	var folder := argument("out") if argument("out") != "" else "/tmp/tt_bilder"
	DirAccess.make_dir_recursive_absolute(folder)
	for node_name: String in ["DebugOverlay", "MissionPanel", "Crosshair", "Hud"]:
		if find(node_name) != null:
			find(node_name).call("hide")
	for text in OS.get_cmdline_user_args():
		if not text.begins_with("pic="):
			continue
		var parts := text.trim_prefix("pic=").split(",")
		for i in int(parts[4]) if parts.size() > 4 else 0:
			find("DayNightClock").call("skip_to_next_phase")
			await wait(10)
		player.global_position = Vector2(float(parts[1]), float(parts[2]))
		player.velocity = Vector2.ZERO
		await wait(5)
		player.set_physics_process(false)
		player.set("facing", {"u": Vector2.UP, "d": Vector2.DOWN, "l": Vector2.LEFT, "r": Vector2.RIGHT}[parts[3]])
		await wait(130)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [folder, parts[0]])
		player.set_physics_process(true)
		print("BILD %s/%s.png" % [folder, parts[0]])
