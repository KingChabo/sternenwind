class_name Daten
## Tables and saved game
const FARBE := {"wind": Color(.36, .93, .78), "glut": Color(1, .50, .22), "frost": Color(.50, .84, 1), "blitz": Color(.76, .52, 1), "": Color(1, .97, .90)}
const ENAME := {"wind": "Wind", "glut": "Ember", "frost": "Frost", "blitz": "Lightning"}
const SELTEN := {3: Color(.45, .68, 1), 4: Color(.74, .50, 1), 5: Color(1, .78, .32)}
# name, element, weapon class, stars, health, attack, first weapon, skill, star power, cooldown E, Q, energy, quote
const HELD := {
	"kaya": {n = "Kaya", e = "wind", w = "schwert", s = 5, lp = 1000, an = 22, wa = "reiseklinge", f = "Gust Cut", ft = "A gust pulls enemies in and tosses them into the air.", q = "Star Whirl", qt = "A whirlwind moves ahead and drags everything along.", cd = 5.0, qcd = 14.0, en = 60, t = "The wind knows the way. I'm just tagging along."},
	"riku": {n = "Riku", e = "glut", w = "gross", s = 4, lp = 1200, an = 25, wa = "eisenbrecher", f = "Ember Cleaver", ft = "Slams a wave of fire into the ground.", q = "Sunfall", qt = "Leaps up and crashes down as a ball of fire.", cd = 7.0, qcd = 15.0, en = 60, t = "Hit first. Then hit again."},
	"yuna": {n = "Yuna", e = "frost", w = "bogen", s = 4, lp = 850, an = 21, wa = "jagdbogen", f = "Ice Blossom", ft = "A blossom of ice freezes enemies.", q = "Star Hail", qt = "Ice arrows rain down on a wide area.", cd = 8.0, qcd = 16.0, en = 60, t = "Quiet. The snow is listening."},
	"shin": {n = "Shin", e = "blitz", w = "speer", s = 5, lp = 1000, an = 26, wa = "wachspeer", f = "Lightning Step", ft = "Flashes through every enemy ahead as a bolt of lightning.", q = "Thunder Ring", qt = "A ring of lightning strikes again and again.", cd = 6.0, qcd = 16.0, en = 70, t = "Don't blink. You'll miss everything."},
	"mira": {n = "Mira", e = "frost", w = "schwert", s = 4, lp = 1050, an = 21, wa = "reiseklinge", f = "Ice Dance", ft = "A frosty spin hits all around and heals a little.", q = "Glacier Crown", qt = "A ring of ice spears bursts from the ground.", cd = 6.0, qcd = 15.0, en = 60, t = "Keep your composure. Even on thin ice."},
	"taro": {n = "Taro", e = "glut", w = "speer", s = 4, lp = 1100, an = 22, wa = "wachspeer", f = "Spark Run", ft = "Charges ahead and leaves a trail of flames.", q = "Dragonfire", qt = "Three fire dragons circle the team.", cd = 6.0, qcd = 15.0, en = 60, t = "Are you hungry too? I'm always hungry."},
	"selene": {n = "Selene", e = "blitz", w = "bogen", s = 5, lp = 900, an = 27, wa = "jagdbogen", f = "Star Chain", ft = "A bolt jumps from enemy to enemy.", q = "Sky Rift", qt = "The sky tears open and stars come crashing down.", cd = 7.0, qcd = 17.0, en = 70, t = "Every star up there still owes me something."},
	"arion": {n = "Arion", e = "wind", w = "gross", s = 5, lp = 1300, an = 28, wa = "eisenbrecher", f = "Storm Wall", ft = "A wall of wind pushes enemies back and protects you.", q = "Verdict of the Winds", qt = "A giant sword of wind falls from the sky.", cd = 9.0, qcd = 18.0, en = 70, t = "Aeris won't fall while I stand."},
	"luna": {n = "Luna", e = "blitz", w = "schwert", s = 5, lp = 980, an = 26, wa = "mondsichel", f = "Moon Shards", ft = "A ring of crescent moons cuts all around and holds enemies in place.", q = "Moonfall", qt = "Calls the moon from the sky and drops it on your enemies.", cd = 6.0, qcd = 16.0, en = 70, t = "The moon listens to everyone. So do I, mostly."},
	"emi": {n = "Emi", e = "wind", w = "speer", s = 5, lp = 1100, an = 24, wa = "wachspeer", f = "Clean Sweep", ft = "Sweeps in a wide arc and pushes everything ahead.", q = "Spring Cleaning", qt = "Whirls through the ranks, tidies up and then heals the team.", cd = 6.0, qcd = 15.0, en = 60, t = "Feet up, please. It's cleaning time."},
	# Animals: their own mode, stil = fighting style (movement in heldtier.gd, Kiro in anim.gd)
	"fenja": {n = "Fenja", tier = 1, stil = "pfote", e = "wind", w = "kralle", s = 5, lp = 1000, an = 23, wa = "reisekralle", f = "Storm Leap", ft = "Leaps paws first and sweeps enemies into a whirl of wind.", q = "Dance of Three Tails", qt = "Three whirlwinds break from the tails and circle through the enemies.", cd = 5.0, qcd = 14.0, en = 60, t = "Three tails, one path. Always follow the wind."},
	"borok": {n = "Borok", tier = 1, stil = "pranke", e = "glut", w = "kralle", s = 4, lp = 1350, an = 26, wa = "reisekralle", f = "Ember Paw", ft = "Tears three burning furrows into the ground.", q = "Volcano Roar", qt = "Rears up, roars and makes the ground erupt all around.", cd = 7.0, qcd = 15.0, en = 60, t = "I'm not angry. It's just my back."},
	"nival": {n = "Nival", tier = 1, stil = "sprung", e = "frost", w = "kralle", s = 5, lp = 1000, an = 27, wa = "reisekralle", f = "Snow Pounce", ft = "A long leap that freezes everything around the landing spot.", q = "Avalanche", qt = "A roar sets off a wave of ice that rolls over everything ahead.", cd = 6.0, qcd = 16.0, en = 70, t = "By the time you hear me, it's too late."},
	"kiro": {n = "Kiro", tier = 1, e = "blitz", w = "dolch", s = 4, lp = 950, an = 24, wa = "schnitzmesser", f = "Knife Fan", ft = "Throws five charged knives that fly right through enemies.", q = "Blade Storm", qt = "Flashes from enemy to enemy as lightning and slashes each one with both knives.", cd = 6.0, qcd = 15.0, en = 60, t = "Hands! Do you know how much you can do with hands?"}}
# Looks per hero (fuer = only this hero; without fuer every human can wear it, pictures are then v_<id>_<weapon class>)
const SKIN := {"fenja_rot": {n = "Autumn Fox", fuer = "fenja"}, "fenja_nacht": {n = "Star Fox", fuer = "fenja"}, "borok_eis": {n = "Polar Bear", fuer = "borok"}, "borok_bambus": {n = "Bamboo Bear", fuer = "borok"},
	"nival_panther": {n = "Night Panther", fuer = "nival"}, "nival_tiger": {n = "Tiger", fuer = "nival"}, "kiro_wasch": {n = "Raccoon", fuer = "kiro"}, "kiro_nebel": {n = "Mistpaw", fuer = "kiro"}}
const KLASSE := {"schwert": "Sword", "gross": "Greatsword", "bogen": "Bow", "speer": "Spear", "kralle": "Claws", "dolch": "Twin Knives"}
const RUFHELD := {5: ["shin", "selene", "arion", "luna", "emi"], 4: ["yuna", "mira", "taro"]}
const RUFTIER := {5: ["nival"], 4: ["kiro"]}
const TAUSCH := {"riku": "borok", "luna": "nival", "emi": "kiro", "sternenwind": "sternkralle"}      # main quest rewards in animal mode
# Enemies: figure, name, health, attack, speed, radius, height, sight, experience, coins, scale
const FEIND := {
	"tropf": {n = "Dripling", lp = 130, an = 26, v = 2.6, r = .42, h = .85, xp = 12, ta = 18}, "wurzling": {n = "Rootling", lp = 190, an = 34, v = 3.6, r = .36, h = 1.2, xp = 18, ta = 26}, "wurfling": {n = "Slinger", lp = 140, an = 32, v = 3.0, r = .36, h = 1.2, xp = 18, ta = 28},
	"dornwolf": {n = "Thornwolf", lp = 260, an = 42, v = 6.4, r = .55, h = 1.2, xp = 28, ta = 34}, "waechter": {n = "Stone Sentinel", lp = 1150, an = 78, v = 2.4, r = .95, h = 2.9, xp = 90, ta = 110}, "magier": {n = "Wisp Mage", lp = 420, an = 48, v = 2.6, r = .42, h = 1.6, xp = 50, ta = 70},
	"titan": {n = "Elder Titan", lp = 5200, an = 96, v = 2.6, r = 2.3, h = 7.4, xp = 600, ta = 900, boss = "Keeper of the Old Ruin"}, "wolf": {n = "Shadow Pack", lp = 3600, an = 74, v = 7.4, r = 1.1, h = 2.4, xp = 600, ta = 900, boss = "Mistress of Wolf Gorge"}, "erzmagier": {n = "Moon Mage Velor", lp = 4200, an = 80, v = 3.2, r = .8, h = 3.0, xp = 700, ta = 1000, boss = "Thief of the Rose Shard"},
	"koloss": {n = "Ice Colossus", lp = 6600, an = 92, v = 5.0, r = 1.6, h = 4.2, xp = 900, ta = 1200, boss = "Breath of the Glacier"}, "glutritter": {n = "Ember Knight", lp = 6000, an = 98, v = 4.4, r = .8, h = 2.9, xp = 1000, ta = 1400, boss = "Guardian of the Crater"}, "nyxar": {n = "Nyxar", lp = 11000, an = 112, v = 7.0, r = 2.6, h = 6.0, xp = 3000, ta = 5000, boss = "The Night Dragon"},
	"mondriese": {n = "Moon Giant Ilun", lp = 5600, an = 90, v = 2.7, r = 2.3, h = 7.4, xp = 900, ta = 1200, boss = "Guardian of Silence"}, "sonnenkoloss": {n = "Sun Colossus", lp = 7000, an = 96, v = 5.2, r = 1.6, h = 4.2, xp = 1100, ta = 1500, boss = "Keeper of the Eternal Evening"}}
const BOSSORT := {"titan": "titan", "rosenarena": "erzmagier", "goldarena": "wolf", "frostarena": "koloss", "krater": "glutritter", "aeris": "nyxar"}
const STUFE := [2, 7, 11, 16, 20]      # Linden Valley, Rose Grove, Golden Cliffs, Frost Ridge, Ember Waste
const REGION := ["Linden Valley", "Rose Grove", "Golden Cliffs", "Frost Ridge", "Ember Waste"]
const BOSS := {"titan": ["", 5], "erzmagier": ["blitz", 10], "wolf": ["blitz", 13], "koloss": ["frost", 17], "glutritter": ["glut", 21], "nyxar": ["blitz", 25], "mondriese": ["frost", 12], "sonnenkoloss": ["glut", 18]}      # element, level
# Worlds: regions are listed by their slot in welt.json (0 to 4), empty ones do not exist there
const WELTEN := {
	"haupt": {n = "Valley of Aeris", u = "", region = REGION, stufe = STUFE, boss = BOSSORT, farbe = Color(.45, .95, .80), musik = 0},
	"selun": {n = "Selun", u = "The Realm Behind the Moon", region = ["Silver Meadow", "Dream Grove", "", "Crystal Field", ""], stufe = [8, 9, 0, 11, 0], boss = {"mondarena": "mondriese"}, farbe = Color(.56, .60, 1), musik = 6},
	"solmar": {n = "Solmar", u = "Land of Eternal Evening", region = ["Oasis Grove", "", "Saffron Steppe", "", "Ember Canyon"], stufe = [15, 0, 14, 0, 16], boss = {"sonnenarena": "sonnenkoloss"}, farbe = Color(1, .62, .34), musik = 7}}
const SIEGEL := {1: "titan", 2: "erzmagier", 3: "wolf", 4: "koloss"}      # region: who has to fall before it opens
const DER := {"titan": "the Elder Titan", "erzmagier": "Moon Mage Velor", "wolf": "the Shadow Pack", "koloss": "the Ice Colossus"}
const TOR := {"selun": "titan", "solmar": "wolf"}
static func hier() -> Dictionary: return WELTEN[S.get("welt", "haupt")]
static func offen(g: int) -> bool: return S.get("welt", "haupt") != "haupt" or not SIEGEL.has(g) or SIEGEL[g] in S.bosse
static func tor_offen(w: String) -> bool: return not TOR.has(w) or TOR[w] in S.bosse
static func boss_welt(b: String) -> String:
	for w: String in WELTEN: if b in WELTEN[w].boss.values(): return w
	return "haupt"

# Quests: steps [kind, target, count, text]
const AUFTRAG := {
	"haupt": [
		{t = "The Fallen Star", s = [["gehe", Vector2(-120, 560), 22, "Go down to the village of Windheim"], ["rede", "bram", 1, "Talk to Bram at the well"]], l = {licht = 80, taler = 150}},
		{t = "Trouble by the Road", s = [["lager", "", 2, "Clear two Rootling camps"], ["rede", "bram", 1, "Tell Bram about it"]], l = {licht = 120, taler = 300, held = "riku"}},
		{t = "The Sleeping Giant", s = [["boss", "titan", 1, "Defeat the Elder Titan in his ruin"]], l = {licht = 200, taler = 600}},
		{t = "Four Shards", s = [["bosse", "", 4, "Collect the four star shards, one after another"]], l = {licht = 480, taler = 2000}},
		{t = "The Pillar of the Wind", s = [["gehe", Vector2(40, -240), 14, "Open the updraft at the Pillar of the Wind"], ["hoch", "", 1, "Ride the updraft to Aeris"]], l = {licht = 160}},
		{t = "Night over Aeris", s = [["boss", "nyxar", 1, "Face Nyxar, the Night Dragon"]], l = {licht = 1200, taler = 8000, waffe = "sternenwind"}},
		{t = "Open Sky", s = [["frei", "", 1, "Aeris floats again. The world is yours."]], l = {}}],
	"mei": [{t = "Berries for Mei", s = [["beeren", "", 6, "Collect glowing berries"], ["rede", "mei", 1, "Bring them to Mei"]], l = {licht = 100, taler = 250}}, {t = "Mei's Puzzle Book", s = [["raetsel", "", 3, "Solve three puzzles out in the world"], ["rede", "mei", 1, "Tell Mei about it"]], l = {licht = 140, taler = 400}}, {t = "Treasure Map", s = [["truhen", "", 12, "Open twelve star buds"], ["rede", "mei", 1, "Show Mei the treasures"]], l = {licht = 200, taler = 900, held = "emi"}}],
	"jagd": [{t = "Dripling Plague", s = [["besiege", "tropf", 8, "Defeat Driplings"]], l = {licht = 60, taler = 300}}, {t = "Howling in the Night", s = [["besiege", "dornwolf", 6, "Defeat Thornwolves"]], l = {licht = 90, taler = 500}}, {t = "Hearts of Stone", s = [["besiege", "waechter", 3, "Defeat Stone Sentinels"]], l = {licht = 120, taler = 900}}, {t = "Lights Out", s = [["besiege", "magier", 4, "Defeat Wisp Mages"]], l = {licht = 120, taler = 900}}, {t = "Dousing the Campfires", s = [["lager", "", 6, "Clear Rootling camps"]], l = {licht = 200, taler = 1500}}],
	"tor": [{t = "The Realm Behind the Moon", s = [["welt", "selun", 1, "Go through the Moon Gate east of Windheim"], ["lager", "selun", 2, "Clear two camps in Selun"], ["boss", "mondriese", 1, "Defeat the Moon Giant at the Throne of Silence"]], l = {licht = 240, taler = 900, held = "luna"}},
		{t = "Where the Sun Never Sets", s = [["boss", "wolf", 1, "Defeat the Shadow Pack to open the Evening Gate"], ["welt", "solmar", 1, "Go through the Evening Gate west of Windheim"], ["lager", "solmar", 3, "Clear three camps in Solmar"], ["boss", "sonnenkoloss", 1, "Defeat the Sun Colossus at the Sun Throne"]], l = {licht = 400, taler = 2400}}]}

static var S := {}
static var stamm := "user://spielstand"
static var modus := "mensch"         # mensch (human) or tier (animal); each mode has its own saved game
static func pfad(m := "") -> String: return stamm + ("_tier" if (m if m != "" else modus) == "tier" else "") + ".json"
static func waehle(m: String) -> void: modus = m; neu()
static func ist_tier(h: String) -> bool: return HELD.has(h) and HELD[h].has("tier")
static func stil(h: String) -> String: return HELD[h].get("stil", HELD[h].w)
## heroes, weapons and skins that exist in the chosen mode
static func liste() -> Array: return HELD.keys().filter(func(h: String) -> bool: return ist_tier(h) == (modus == "tier"))
static func waffen() -> Array: return Waffe.D.keys().filter(func(w: String) -> bool: return (Waffe.D[w][1] in ["kralle", "dolch"]) == (modus == "tier"))
static func skins(h: String) -> Array: return SKIN.keys().filter(func(k: String) -> bool: return SKIN[k].get("fuer", "") == h if ist_tier(h) else not SKIN[k].has("fuer"))
static func rufheld(s: int) -> Array: return RUFTIER[s] if modus == "tier" else RUFHELD[s]
static func tausch(n: String) -> String: return TAUSCH.get(n, n) if modus == "tier" else n
## level of a saved game, 0 = none
static func stand(m: String) -> int:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(pfad(m))) if FileAccess.file_exists(pfad(m)) else null; return int(d.get("rang", 1)) if d is Dictionary and d.has("helden") else 0
static func neu() -> void:
	S = {version = 2, welt = "haupt", fern = {}, tore = [], helden = {"kaya": {wa = "reiseklinge", st = 0}}, team = ["kaya", "", "", ""], aktiv = 0, waffen = {"reiseklinge": {st = 1, lv = 1}, "eisenbrecher": {st = 1, lv = 1}, "jagdbogen": {st = 1, lv = 1}, "wachspeer": {st = 1, lv = 1}},
		rang = 1, xp = 0, taler = 0, licht = 160, funken = [], truhen = [], raetsel = [], lager = [], saeulen = [], bosse = [], beeren = 0, essen = 5, zug = 0, ohne4 = 0, ohne5 = 0, quest = {haupt = [0, 0, 0], mei = [-1, 0, 0], jagd = [-1, 0, 0], tor = [-1, 0, 0]}, pos = [54.0, 0.0, 322.0], stunde = 8.5, lp = {}, zeit = 0.0, intro = false, ende = false}
	if modus == "tier": S.helden = {"fenja": {wa = "reisekralle", st = 0}}; S.team = ["fenja", "", "", ""]; S.waffen = {"reisekralle": {st = 1, lv = 1}, "schnitzmesser": {st = 1, lv = 1}}
	S.modus = modus
## separate lists per world; the current one lies open in S, the others in S.fern
const JEWELT := ["funken", "truhen", "raetsel", "lager", "saeulen"]
static var sofort := false           # after reloading, continue right away instead of showing the title screen
static func reise(w: String) -> void:
	var a := {}; var z: Dictionary = S.fern.get(w, {})
	for k: String in JEWELT: a[k] = S[k]; S[k] = z.get(k, [])
	S.fern[S.welt] = a; S.fern.erase(w); S.ankunft = "tor_" + String(S.welt); S.welt = w; S.pos = []
static func gesamt(k: String) -> int:
	var n: int = S[k].size(); for w: String in S.fern: n += S.fern[w].get(k, []).size()
	return n
static func speichern() -> void:
	var f := FileAccess.open(pfad() + ".neu", FileAccess.WRITE)
	if not f: return
	f.store_string(JSON.stringify(S)); f.close(); var a := ProjectSettings.globalize_path(pfad() + ".neu"); var b := ProjectSettings.globalize_path(pfad())
	if DirAccess.rename_absolute(a, b) != OK: DirAccess.remove_absolute(b); DirAccess.rename_absolute(a, b)      # some systems do not replace an existing file
static func gibt_es() -> bool: return FileAccess.file_exists(pfad())
static func laden() -> bool:
	if not gibt_es(): return false
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(pfad()))
	if not d is Dictionary or not d.has("helden"): return false
	neu()
	var q0: Dictionary = S.quest; for k: String in d: S[k] = d[k]
	for k: String in q0: if not S.quest.has(k): S.quest[k] = q0[k]
	if int(d.get("version", 1)) < 2: _alt()
	for L: Dictionary in [S] + S.fern.values(): for k: String in JEWELT: L[k] = L.get(k, []).map(func(x: Variant) -> int: return int(x))
	return true
## saved games from before the larger map: move the position, add the world gates
static func _alt() -> void:
	S.version = 2; var p: Array = S.pos; var q := Vector2(p[0], p[2]).length()
	if float(p[1]) < 380: var u := clampf((q - 620) / 630, 0, 1); var f := 1 + .25 * u * u * (3 - 2 * u); S.pos = [p[0] * f, 0.0, p[2] * f]
	if "titan" in S.bosse: S.quest.tor = [0, 0, 0]
## the figure a hero is wearing right now
static func skin(h: String) -> String: var k: String = S.helden[h].get("skin", "") if S.helden.has(h) else ""; return k if k in skins(h) else ""
static func figur(h: String) -> String: var k := skin(h); return k if k != "" else h
static func kopfbild(h: String) -> String: return "p_" + figur(h)
static func vollbild(h: String) -> String: var k := skin(h); return "v_" + h if k == "" else ("v_" + k if ist_tier(h) else "v_%s_%s" % [k, HELD[h].w])
static func xp_bis(r: int) -> int: return int(80 + 72 * pow(r, 1.62))
static func waffe(h: String) -> Dictionary:
	var n: String = S.helden[h].wa; var d: Array = Waffe.D[n]; var z: Dictionary = S.waffen.get(n, {st = 1, lv = 1}); return {n = n, an = d[3] * (1.0 + .11 * (z.lv - 1)), art = d[4], wert = d[5] * (1.0 + .25 * (z.st - 1)), name = d[0], s = d[2], lv = z.lv, st = z.st}
static func werte(h: String) -> Dictionary:
	var d: Dictionary = HELD[h]; var r: int = S.rang; var w := waffe(h); var st: int = S.helden[h].st; var f := 1.0 + .095 * (r - 1); var o := {lp = d.lp * (1.0 + .085 * (r - 1)), an = (d.an + w.an) * f * (1.0 + .06 * st), krit = .08 + .02 * st, kritx = 1.6, tempo = 1.0, element = 1.0, wucht = 1.0}
	match String(w.art):
		"krit": o.krit += w.wert
		"tempo": o.tempo += w.wert
		"element": o.element += w.wert
		"wucht": o.wucht += w.wert; o.an *= 1.0 + w.wert * .3
		"leben": o.lp *= 1.0 + w.wert
	return o
static func ausdauer() -> float: return 100.0 + 2.5 * gesamt("funken")
