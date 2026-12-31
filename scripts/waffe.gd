class_name Waffe
## Weapon meshes from tools/waffen.py and their values. Rarity 1-5, attack at level 1, bonus
const D := {
	"reiseklinge": ["Traveler's Blade", "schwert", 3, 38, "krit", .06, "Loyal, light and never in the way."], "falkenfeder": ["Falcon Feather", "schwert", 4, 44, "tempo", .10, "After every sprint it cuts the very air."], "mondsichel": ["Moon Sickle", "schwert", 4, 46, "krit", .12, "Its edge glows at night."], "sternenwind": ["Starwind", "schwert", 5, 56, "element", .24, "Two blades, one breath."],
	"eisenbrecher": ["Ironbreaker", "gross", 3, 46, "wucht", .15, "Heavy. Very heavy."], "glutzahn": ["Ember Fang", "gross", 4, 54, "element", .16, "From the jaw of a lava worm."], "bergherz": ["Mountain Heart", "gross", 4, 52, "leben", .16, "The stone inside is still beating."], "sonnenrichter": ["Sun Judge", "gross", 5, 66, "krit", .16, "It passes judgment at noon."],
	"jagdbogen": ["Hunting Bow", "bogen", 3, 34, "krit", .06, "Made for rabbits, used on giants."], "eibenlied": ["Yew Song", "bogen", 4, 41, "tempo", .10, "The string hums before every shot."], "frostschwinge": ["Frostwing", "bogen", 4, 42, "element", .16, "Cold as a clear morning."], "himmelstraene": ["Sky Tear", "bogen", 5, 52, "element", .24, "Every arrow falls like a star."],
	"wachspeer": ["Watch Spear", "speer", 3, 37, "leben", .10, "Stood at the gate for a hundred years."], "libellenstich": ["Dragonfly Sting", "speer", 4, 43, "tempo", .12, "Too fast for the eye."], "donnerkeil": ["Thunder Wedge", "speer", 4, 45, "element", .16, "It smells like rain."], "drachenzunge": ["Dragon Tongue", "speer", 5, 55, "krit", .16, "It remembers the fire."],
	"reisekralle": ["Traveler's Claws", "kralle", 3, 37, "krit", .06, "From the village smith. He had a lot of questions."], "sturmkralle": ["Storm Claws", "kralle", 4, 44, "tempo", .10, "The wind whistles with every swipe."], "glutkralle": ["Ember Claws", "kralle", 4, 46, "element", .16, "They never quite cool down."], "sternkralle": ["Star Claws", "kralle", 5, 56, "element", .24, "Three stars, one paw."],
	"schnitzmesser": ["Carving Knives", "dolch", 3, 35, "krit", .06, "Meant for bamboo, really."], "mondsplitter": ["Moon Splinters", "dolch", 4, 43, "krit", .12, "Two halves of the same night."], "donnerzahn": ["Thunder Fangs", "dolch", 4, 44, "element", .16, "Tingles just from looking at them."], "sternensplitter": ["Star Splinters", "dolch", 5, 54, "krit", .16, "Fell from the sky, stayed sharp."]}
static var _c := {}
static func netz(n: String) -> ArrayMesh:
	if _c.is_empty():
		var f := FileAccess.open("res://assets/gen/waffen.bin", FileAccess.READ); var k: Dictionary = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8())
		for q: String in k:
			var nv: int = k[q][0]; var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = f.get_buffer(nv * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(nv * 12).to_vector3_array(); a[Mesh.ARRAY_TANGENT] = f.get_buffer(nv * 16).to_float32_array(); a[Mesh.ARRAY_COLOR] = f.get_buffer(nv * 16).to_color_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(nv * 8).to_vector2_array(); a[Mesh.ARRAY_TEX_UV2] = f.get_buffer(nv * 8).to_vector2_array(); a[Mesh.ARRAY_INDEX] = f.get_buffer(int(k[q][1]) * 12).to_int32_array()
			var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); _c[q] = m
	return _c[n]
static func knoten(n: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = netz(n); var m := ShaderMaterial.new(); m.shader = load("res://shaders/figur.gdshader"); var l := ShaderMaterial.new(); l.shader = load("res://shaders/umriss.gdshader"); m.next_pass = l; mi.material_override = m; return mi
