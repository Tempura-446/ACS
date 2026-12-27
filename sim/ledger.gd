class_name Ledger
## What a player has done and met, in any game 功绩: a file of its own, beside the saves. The rules never read it and it
## changes nothing in them, so no sect is ever stronger for having been played before.

static var path := "user://ledger.save"
static var _book := {}
static var _read := ""

## id: [name, what it takes]. Shown in this order. Those in HIDDEN keep quiet about what they are until they are done.
const DEEDS := {
	"roof": ["Smoke on the mountain", "Build a dormitory and a kitchen"],
	"stand": ["Still here", "Beat back three attacks in one game"],
	"found": ["The foundation holds", "Bring someone to Foundation"],
	"core": ["Golden Core", "Bring someone to Golden Core"],
	"fine_core": ["A core without a flaw", "Form a golden core of the third grade or better"],
	"soul": ["Nascent Soul", "Bring someone to Nascent Soul"],
	"twelve": ["A full table", "Have twelve people in the sect"],
	"cup": ["The sixth peak", "Win the contest of five peaks"],
	"land": ["Four banners", "Hold four places beyond the valley"],
	"ally": ["Friends on every road", "Be allied with three sects at once"],
	"art": ["A shelf of our own", "Have five arts written by our own people"],
	"beast": ["Raised by hand", "Bring a spirit beast to the fourth order"],
	"legend": ["Only one of its kind", "Own a legendary treasure"],
	"myth": ["It answered", "Own a mythical treasure"],
	"pill": ["A recipe with our name", "Find four recipes nobody had written down"],
	"chart": ["The great formation", "Have five formation charts"],
	"aegis": ["The light held", "Hold the mountain guarding formation through an attack"],
	"pray": ["Incense in the wind", "Answer ten prayers"],
	"wed": ["Red paper on the door", "Marry"],
	"child": ["Small shoes", "Have a child born in the sect"],
	"heir": ["Somebody else's chair", "Hand the sect to an heir"],
	"reborn": ["I know that laugh", "Find someone again who had died"],
	"house": ["Two lamps", "Found a daughter house"],
	"walk": ["Worn soles", "Walk the world yourself five times"],
	"hundred": ["A hundred days", "Lead one sect for a hundred days"],
	"end": ["The last line", "Reach an ending of the long scroll"],
	"ends": ["Every way it can go", "See all the endings of the long scroll"],
	"hard": ["Merciless", "Bring someone to Golden Core on Merciless"],
	"circle": ["The circle of five", "Have a room turned to each of the five elements"],
	"rebuilt": ["Not on the plans", "Finish a specialty room"],
	"inlaid": ["There is only one", "Set a legendary anchor in a room"],
	"third": ["Whose hand is that?", "Have a pupil of a pupil of a founder"],
	"peaks": ["Many peaks", "Have three peaks on one mountain"],
	"sworn": ["Three beams, one roof", "Hold three beliefs at once"],
	"zeal": ["To the letter", "Keep a belief until its zeal is full"],
	"voice": ["Hands up", "Vote on ten matters at the assembly of all sects"],
	"chair": ["First chair", "Be chosen to lead all sects"],
	"crown": ["Without a sword", "Lead all sects three times"],
	"wings": ["Under one wing", "Have three small sects serve you at once"],
	"realm": ["Teacher of the realm", "Be named so by the mortal court"],
	"sky": ["The first heaven", "Win under the first of the nine heavens"],
	"nine": ["Above the ninth", "Win under the ninth heaven"],
	"whole": ["Nobody left behind", "Win without losing anyone"],
	"dark": ["The other road", "Let somebody walk the demonic way, knowing it"],
	"fox": ["Certainly a person", "Meet the guest with a tail"],
	"empty": ["Quiet mountain", "Lose a sect"],
}
const HIDDEN := ["dark", "fox", "empty"]

static func book() -> Dictionary:
	if _read == path: return _book
	_read = path
	_book = {"v": 1, "deeds": {}, "met": {}}
	if FileAccess.file_exists(path):
		var f := FileAccess.open(path, FileAccess.READ)
		var whole: bool = f != null and f.get_length() >= 8 and f.get_32() + 4 == f.get_length()
		if whole: f.seek(0)
		var v: Variant = f.get_var() if whole else null
		if v is Dictionary: for k: String in _book: if v.has(k) and typeof(v[k]) == typeof(_book[k]): _book[k] = v[k]
	return _book

static func done(id: String) -> bool: return book().deeds.has(id)

static func met(id: String) -> bool: return book().met.has(id)

static func _did(g: Dictionary, id: String) -> bool:
	match id:
		"roof": return Goals._has(g, "dorm") and Goals._has(g, "kitchen")
		"stand": return g.raids >= 3
		"found": return _reached(g, 4)
		"core": return _reached(g, 7)
		"fine_core": return g.disciples.any(func(d: Dictionary) -> bool: return d.core != "" and Golden.number(d.core) <= 3)
		"soul": return g.disciples.any(func(d: Dictionary) -> bool: return Data.REALMS[Data.STAGES[d.stage].realm][1] == "元婴")
		"twelve": return Person.everyone(g).size() >= 12
		"cup": return g.cup.titles > 0
		"land": return Region.held(g).size() >= 4
		"ally": return g.sects.values().filter(func(s: Dictionary) -> bool: return s.ally).size() >= 3
		"art": return g.written >= 5
		"beast": return Beasts.all(g).any(func(b: Dictionary) -> bool: return b.tier >= 3)
		"legend": return Relics.with(g, "ours").any(func(k: String) -> bool: return not Relics.is_myth(k))
		"myth": return Relics.with(g, "ours").any(func(k: String) -> bool: return Relics.is_myth(k))
		"pill": return g.book.size() >= 4
		"chart": return g.charts.known.size() >= 5
		"aegis": return g.aegis.held > 0
		"pray": return g.faith.answered >= 10
		"wed": return g.me.hearts.any(func(h: Dictionary) -> bool: return h.state == "married")
		"child": return not g.children.is_empty()
		"heir": return not g.line.is_empty()
		"reborn": return g.reborn > 0
		"house": return g.get("housed", false)
		"walk": return g.walks >= 5
		"hundred": return g.time >= 100 * Data.DAY
		"end": return g.story.get("ending", "") != "" or not Cycle.open().is_empty()
		"ends": return Scroll.ENDS.keys().all(func(k: String) -> bool: return k in Cycle.open() or k == g.story.get("ending", ""))
		"hard": return g.hard == 2 and g.won
		"rebuilt": return g.rooms.any(func(r: Dictionary) -> bool: return r.has("spec"))
		"inlaid": return g.rooms.any(func(r: Dictionary) -> bool: return Essence.great(r))
		"sworn": return g.oath.held.size() >= 3
		"voice": return g.concord.votes >= 10
		"chair": return g.concord.chairs > 0
		"crown": return g.concord.crowned
		"wings": return Concord.serving(g).size() >= 3
		"realm": return g.throne.title
		"zeal": return g.oath.held.any(func(t: Dictionary) -> bool: return t.zeal >= 99)
		"circle": return g.anchors.ring >= 0
		"third": return g.lineage.lines.values().any(func(l: Dictionary) -> bool: return l.deep >= 3)
		"peaks": return Lineage.peaks(g).size() >= 3
		"sky": return g.won and g.heaven.step >= 1
		"nine": return g.won and g.heaven.step >= 9
		"whole": return g.won and g.fallen.is_empty()
		"dark": return Demonic.walkers(g).any(func(d: Dictionary) -> bool: return d.fell.allowed)
		"fox": return g.told.has("fox4")
		"empty": return g.lost
	return false

static func _reached(g: Dictionary, stage: int) -> bool: return g.disciples.any(func(d: Dictionary) -> bool: return d.stage >= stage)

## Writes down what is new. Returns the deeds done since the last look.
static func look(g: Dictionary) -> Array:
	var b := book()
	var out: Array = DEEDS.keys().filter(func(id: String) -> bool: return not b.deeds.has(id) and _did(g, id))
	for id: String in out: b.deeds[id] = {"sect": g.sect, "day": int(g.time / Data.DAY) + 1}
	var had: int = b.met.size()
	for id: String in Codex.around(g): b.met[id] = true
	if out or b.met.size() > had: _store()
	return out

static func _store() -> void:
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null: return
	f.store_var(_book)
	var ok := f.get_error() == OK
	f.close()
	if ok: DirAccess.rename_absolute(path + ".tmp", path)
