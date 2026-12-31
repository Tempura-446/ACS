class_name Pictures
## Finished pictures that take the place of what the code draws. A PNG in art/pictures with the name of a slot is used
## the next time the game starts; a slot without one is painted by the code as before. See docs/ART.md.

const DIR := "res://art/pictures/"
const ICONS := ["wood", "stone", "rice", "meals", "herbs", "spirit", "ore", "hide"]
const SITES := ["home", "seat", "village", "ruin", "lair", "vale", "vein", "shrine", "rift", "mist"]
const FACES := 12  ## how many different faces one way of wearing the hair can have
static var _kept := {}

## Every name a picture can have, with its size in the game's own pixels. A file may be larger, in the same proportions.
static func slots() -> Dictionary:
	var out := {}
	for n: String in Art.cells(): out["sprites/" + n] = Art.CELL
	for n: String in Woods.cells(): out["woods/" + n] = Woods.CELL
	for n: String in Giants.LIST:
		for x: String in ["", "-snow"]: out["trees/" + n + x] = Woods.GREAT
		out["trees/%s-ground" % n] = Woods.CARPET
	for style in 6: for i in FACES: out["people/hair%d-%d" % [style, i + 1]] = Vector2i(128, 160)
	for n: String in RelicArt.GLOW:
		if n in RelicArt.FORMS.values(): for step in Relics.GROW.size() + 1: out["relics/%s-%d" % [n, step]] = Vector2i(112, 112)
		else: out["relics/" + n] = Vector2i(112, 112)
	for n: String in RelicArt.FORMS: for step in Relics.GROW.size() + 1: out["beasts/%s-%d" % [n, step]] = Vector2i(128, 96)
	for n: String in Data.ROOMS:
		for x: String in ["", "-g2", "-g3"]: out["buildings/%s-inside%s" % [n, x]] = Studio.room_size({"type": n})
		if n in Data.OPEN_AIR: continue
		for x: String in ["-g2", "-g3"]: out["buildings/%s%s" % [n, x]] = Studio.room_size({"type": n})
		out["buildings/" + n] = Studio.room_size({"type": n})
		for m: String in Art.MAT: out["buildings/%s-%s" % [n, m]] = Studio.room_size({"type": n})
	for n: String in Medal.SKY: out["medals/" + n] = Vector2i(52, 52)
	for n: String in ICONS: out["icons/" + n] = Vector2i(24, 24)
	for n: String in SITES: out["sites/" + n] = Vector2i(44, 44)
	for n: String in Nine.SORTS.keys() + ["lodge"]: out["sites/" + n] = Vector2i(44, 44)
	for n: String in Sects.FOUNDING.keys() + Far.SECTS.keys() + ["demonic"]: out["sites/seat-" + n] = Vector2i(44, 44)
	for i in 5: out["story/chapter-%d" % (i + 1)] = StoryArt.SIZE
	for n: String in Scroll.FOES: out["story/foe-" + n] = Vector2i(128, 160)
	out["region/land"] = Vector2i(RegionMap.SIZE)
	for n: String in ["party", "walk", "cart", "envoy", "army", "tide"]: out["region/" + n] = Vector2i(32, 32)
	for n: String in Skies.KINDS: out["region/sky-" + n] = Vector2i(128, 128)
	for n: String in Lands.BIOMES: out["lands/" + n] = Vector2i(72, 56)
	out["banners/demonic"] = Vector2i(24, 18)
	for n: String in ["stain", "deep", "lost"]: out["marks/" + n] = Vector2i(128, 160)
	for n: String in Realm.LIST.keys() + DepthLore.THEMES.keys(): out["realms/" + n] = Vector2i(RealmMap.SIZE)
	for n: String in DepthLore.KEEPS: out["keeps/" + n] = Vector2i(64, 64)
	for n: String in Realm.KINDS.keys() + ["gate", "dark"]: out["chambers/" + n] = Vector2i(44, 44)
	for n: String in ["pill", "forge"]: out["furnace/" + n] = Vector2i(176, 184)
	for n: String in Furnace.FLAMES: out["flames/" + n] = Vector2i(32, 32)
	for n: String in Furnace.SIMPLES.keys() + Data.ELS.map(func(e: String) -> String: return "core_" + e) + ["star"]: out["simples/" + n] = Vector2i(32, 32)
	for n: String in Data.GEAR.beast.keys() + Beasts.FORMS.keys(): out["beasts/" + n] = BeastView.PX
	for e: String in Data.ELS:
		out["eggs/" + e] = Vector2i(32, 32)
		out["flags/" + e] = BeastView.FLAG
	for n: String in Zodiac.ORDER: out["signs/" + n] = Vector2i(80, 80)
	for n: String in Tenets.LIST: out["tenets/" + n] = Vector2i(96, 96)
	for n: String in Data.ELS:
		out["essences/" + n] = Vector2i(80, 80)
		out["veins/" + n] = Vector2i(96, 96)
	for n: String in Concord.SMALL.keys() + ["throne"]: out["seals/" + n] = Vector2i(96, 96)
	for n: String in Essence.LEGENDS: out["anchors/" + n] = Vector2i(112, 112)
	for n: String in Refit.LIST:
		out["buildings/spec-%s-inside" % n] = Studio.room_size({"type": Refit.LIST[n].type})
		if Refit.LIST[n].type not in Data.OPEN_AIR: out["buildings/spec-" + n] = Studio.room_size({"type": Refit.LIST[n].type})
	for n: String in Tenets.LIST.keys() + ["dark"]: for x: String in ["", "-inside"]: out["buildings/great-of-%s%s" % [n, x]] = Studio.room_size({"type": "great"})
	for n: String in Lineage.BENTS: out["banners/" + n] = Vector2i(80, 120)
	for n: String in Heaven.WAYS.keys() + range(1, 10).map(func(i: int) -> String: return str(i)): out["heavens/" + n] = Vector2i(80, 80)
	for n: String in Four.LIST.keys() + ["qilin"]: out["guards/" + n] = Vector2i(388, 236)
	for n: String in Fabao.THINGS: out["things/" + n] = Vector2i(64, 64)
	for n: String in Stars.SIGNS: out["sky/" + n] = Vector2i(64, 64)
	for i in Stature.FORMS.size(): out["stature/%d" % (i + 1)] = StatureArt.SCENE
	out["sky/chart"] = Vector2i(388, 250)
	for n: String in RoamView.SPRITE.keys() + ["chest"]: out["finds/" + n] = Vector2i(96, 128)
	for i in 9: out["cores/%d" % (i + 1)] = Vector2i(96, 96)
	out["body/figure"] = Vector2i(140, 240)
	out["hall/altar"] = Vector2i(388, 236)
	out["talismans/paper"] = Vector2i(320, 480)
	for n: String in ItemArt.names(): out["items/" + n] = ItemArt.PX
	for slot: String in ["weapon"] + Arms.BODY: for k: String in Data.GEAR[slot]: out["relics/made-" + k] = Vector2i(112, 112)
	for k: String in Arms.STUFF: out["stuff/" + k] = Vector2i(64, 64)
	return out

## The picture for a slot, shown at that slot's size however large the file is. Null if nobody has made one.
static func find(name: String, px: Vector2i) -> Texture2D:
	if _kept.has(name): return _kept[name]
	var tex: ImageTexture = null
	if ResourceLoader.exists(DIR + name + ".png"):
		var img: Image = (load(DIR + name + ".png") as Texture2D).get_image()
		if img.is_compressed(): img.decompress()
		img.generate_mipmaps()
		tex = ImageTexture.create_from_image(img)
		tex.set_size_override(px)
	_kept[name] = tex
	return tex

## A face for someone, from those made for the way they wear their hair, so the portrait and the figure in the yard agree.
## They keep it for life as long as no faces are added.
static func face(d: Dictionary) -> Texture2D:
	var style: int = Painter.traits(d).style
	var have := range(1, FACES + 1).filter(func(i: int) -> bool: return ResourceLoader.exists(DIR + "people/hair%d-%d.png" % [style, i]))
	if have.is_empty(): return null
	return find("people/hair%d-%d" % [style, have[int(d.look) / 120 % have.size()]], Vector2i(128, 160))

## What is wrong with the files that are there, in words the person who made them can act on.
static func problems(dir := "") -> Array[String]:
	var out: Array[String] = []
	var known := slots()
	for sub: String in DirAccess.get_directories_at(DIR + dir): out.append_array(problems(dir + sub + "/"))
	for f: String in DirAccess.get_files_at(DIR + dir):
		if f.get_extension() == "import": continue
		var name := dir + f.get_basename()
		if f.get_extension() != "png":
			out.append("%s: only .png files are used" % (dir + f))
			continue
		if not known.has(name):
			out.append("%s.png: no such picture in the game; see docs/ART.md for the names" % name)
			continue
		var img := Image.load_from_file(ProjectSettings.globalize_path(DIR + name + ".png"))
		var px: Vector2i = known[name]
		if img.get_width() * px.y != img.get_height() * px.x: out.append("%s.png is %d x %d; it has to be %d x %d or a multiple" % [name, img.get_width(), img.get_height(), px.x, px.y])
		elif (img.get_width() > 1024 or img.get_height() > 1280) and name != "region/land": out.append("%s.png is larger than a phone needs" % name)
		elif img.get_width() > 1568: out.append("%s.png is larger than 1568 x 1720" % name)
		elif not FileAccess.file_exists(DIR + name + ".png.import"): out.append("%s.png: run godot --headless --import and commit the .import file too" % name)
	return out
