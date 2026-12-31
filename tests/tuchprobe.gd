extends SceneTree
## Cloth test without a picture: turns, stops and strikes with the figure and checks that the skirt stays down and settles.
## godot --headless --path . --fixed-fps 30 --script tests/tuchprobe.gd -- luna
func _init() -> void: _los()
func _los() -> void:
	var wer: String = OS.get_cmdline_user_args()[0]
	await process_frame; var schlecht := 0; var halt := Node3D.new(); root.add_child(halt); var f := Figur.new(); halt.add_child(f); f.baue(wer); var an := Anim.new(f)
	for k: String in ["stehen", "drehen", "laufen", "rennen", "schlag", "sprung", "gleiten", "klettern"]:
		halt.position = Vector3.ZERO; halt.rotation = Vector3.ZERO; f.tuch.neu = true; var gipfel := -9.0; var vt := 0.0; var pos := Vector3.ZERO
		while vt < 3.0:
			await process_frame; var dt := root.get_process_delta_time(); vt += dt; var lauf := vt < 1.7; var v := Vector3.ZERO; var z := {}
			match k:
				"drehen": halt.rotation.y += dt * 16.0 if lauf else 0.0; z = an.ziel("stehen", dt, 0)
				"laufen", "rennen": var g := 5.6 if k == "laufen" else 8.6; v = Vector3(0, 0, -g if lauf else 0.0); z = an.ziel(k if lauf else "stehen", dt, g if lauf else 0.0)
				"schlag": z = an.folge(Anim.SCHLAG["schwert"][int(vt * 2.2) % 3].f, fmod(vt, .45)) if lauf else an.ziel("kampf", dt, 0); halt.rotation.y = sin(vt * 9.0) * 1.4 if lauf else halt.rotation.y; v = Vector3(0, 0, -5.0 if lauf and fmod(vt, .45) < .12 else 0.0)
				"sprung": v = Vector3(0, 7.7 - 19.0 * fmod(vt, .8) if lauf else 0.0, -5.0 if lauf else 0.0); z = an.ziel("luft" if lauf else "stehen", dt, 5.0)
				"gleiten": v = Vector3(0, -1.9, -8.6); z = an.ziel("gleiten", dt, 8.6, {"neig": 0.0})
				"klettern": v = Vector3(0, 1.6, 0); z = an.ziel("klettern", dt, 1.6)
				_: z = an.ziel("stehen", dt, 0)
			pos += v * dt; halt.position = pos; an.setze(z, dt, 14.0); f.wind(Vector3(1.0, 0, .7) - v * Vector3(1, .55, 1)); if vt > .3: gipfel = maxf(gipfel, f.tuch.saum())
		var ende := f.tuch.saum(); var gut := gipfel < .27 and ende < .20 and f.tuch.fehler() < .12; schlecht += int(not gut); print("  %s %-9s hem at most %.2f m, at the end %.2f m, tear %.3f" % ["ok:      " if gut else "FAILED:  ", k, gipfel, ende, f.tuch.fehler()])
	print("CLOTH %s: %d failed" % [wer, schlecht]); quit()
