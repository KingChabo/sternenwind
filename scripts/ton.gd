class_name Ton extends Node
## Sounds and music from tools/ton.py
var _p3: Array[AudioStreamPlayer3D] = []; var _p2: Array[AudioStreamPlayer] = []; var _m: Array[AudioStreamPlayer] = []; var _mi := 0; var _jetzt := ""; var _s := {}; var _lang := {}; var _zuletzt := {}; var _reg := 0
func _ready() -> void:
	for b: String in ["Musik", "Klang"]: if AudioServer.get_bus_index(b) < 0: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
	for i in 20: var p := AudioStreamPlayer3D.new(); p.bus = "Klang"; p.unit_size = 7; p.max_distance = 90; p.attenuation_filter_cutoff_hz = 20500; p.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(p); _p3.append(p)
	for i in 8: var p := AudioStreamPlayer.new(); p.bus = "Klang"; add_child(p); _p2.append(p)
	for i in 2: var p := AudioStreamPlayer.new(); p.bus = "Musik"; p.volume_db = -60; add_child(p); _m.append(p); p.finished.connect(func() -> void: if p == _m[_mi]: p.play())
	laut()
func laut() -> void: AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Musik"), linear_to_db(maxf(Hud.E.musik, .0001)) - 5); AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Klang"), linear_to_db(maxf(Hud.E.klang, .0001)))
func hol(n: String) -> AudioStream:
	if not _s.has(n): var q := "res://assets/audio/%s.ogg" % n; _s[n] = load(q) if ResourceLoader.exists(q) else null
	return _s[n]
func spiele(n: String, p := Vector3.INF, ton := 1.0, db := 0.0) -> void:
	var s := hol(n); var j := Time.get_ticks_msec(); if s == null or j - int(_zuletzt.get(n, -999)) < 45: return
	_zuletzt[n] = j
	if p == Vector3.INF:
		for q in _p2: if not q.playing: q.stream = s; q.pitch_scale = ton; q.volume_db = db; q.play(); return
		return
	for o in _p3: if not o.playing: o.stream = s; o.global_position = p; o.pitch_scale = maxf(ton, .1); o.volume_db = db + 4; o.play(); return
func ui(n: String, ton := 1.0) -> void: spiele(n, Vector3.INF, ton, -4)
func halte(n: String, v: float) -> void:
	if not _lang.has(n): var q := AudioStreamPlayer.new(); q.bus = "Klang"; q.stream = hol(n + "_lang"); q.volume_db = -60; add_child(q); q.finished.connect(q.play); _lang[n] = q; if q.stream: q.play()
	(_lang[n] as AudioStreamPlayer).volume_db = linear_to_db(maxf(v, .0001)) - 4
func musik(n: String) -> void:
	if n == "welt": n = "region%d" % clampi(_reg, 0, 7)
	if n == _jetzt: return
	_jetzt = n; var s := hol("m_" + n); if s == null: return
	var alt := _m[_mi]; _mi = 1 - _mi; var neu := _m[_mi]; neu.stream = s; neu.play(); var t := create_tween().set_parallel(); t.tween_property(neu, "volume_db", 0.0, .7 if n in ["boss", "sieg", "ruf"] else 2.5); t.tween_property(alt, "volume_db", -60.0, 1.0 if n in ["boss", "sieg", "ruf"] else 3.0)
	if n == "sieg": get_tree().create_timer(9.0).timeout.connect(func() -> void: if _jetzt == "sieg": musik("welt"))
func region(r: int) -> void: _reg = r; if _jetzt.begins_with("region") or _jetzt == "": musik("welt")
