class_name WorkArt
## What people do, shown while they do it 劳作百态: a tool, the way the body moves with it, and whatever flies off. Drawn over the
## painted figure, with its feet at 0, 0 and its hands near 8, -24; `t` runs from 0 to 1 once for every round of the work.

const INK := Color("1d1310")
const WOOD := Color("8a5a32")
const STEEL := Color("cfdbe0")
const PAPER := Color("f1e6c8")
const GOLD := Color("e6bf64")
const SKIN := Color("f3d8bc")

## What a task looks like. Tasks that look like nothing in particular are left out.
const ACTS := {
	"build": "build", "mend": "build", "farm": "hoe", "cook": "cook", "alchemy": "brew", "forge": "smith", "forage": "pick", "study": "book", "copy": "write", "write": "write",
	"letters": "write", "record": "write", "chart": "write", "inscribe": "charm", "treat": "heal", "tend": "heal", "nurse": "soup", "play": "zither", "tell": "talk", "teach": "talk",
	"tutor": "talk", "settle": "talk", "chat": "talk", "match": "talk", "train": "sword", "spar": "sword", "meditate": "qi", "mourn": "incense", "eat": "bowl", "tea": "tea",
	"hunt": "bow", "trade": "coins", "stall": "coins", "uphold": "ring", "array": "ring", "divine": "sticks", "pet": "fond", "groom": "fond", "watch": "spear", "drill": "fist", "feast": "cheer", "linger": "tea", "read": "book", "lesson": "book", "sleep": "sleep"}
const SECONDS := {"chop": 0.9, "mine": 0.9, "gem": 1.0, "build": 0.7, "hoe": 1.2, "reap": 0.9, "smith": 0.8, "sword": 1.0, "cook": 1.4, "brew": 2.0, "qi": 2.6, "ring": 3.2, "sleep": 2.8, "bow": 1.8, "incense": 2.6, "fist": 1.8, "cheer": 2.4}
const FRAMES := 10

## The act of somebody who has arrived and is at it, or "".
static func act(g: Dictionary, d: Dictionary) -> String:
	var t: Dictionary = d.task
	if d.downed or t.is_empty() or t.path: return ""
	match t.kind:
		"make": return {"tea": "pick", "wine": "brew", "paper": "write", "incense": "incense", "tools": "smith"}.get(Brain.room(g, t.room).get("ware", ""), "build")
		"gather": return {"tree": "chop", "boulder": "mine", "crystal": "gem"}.get(Crowd.node(g, t.node).get("kind", "tree"), "chop")
		"farm": return "reap" if Brain.room(g, t.room).get("growth", -1.0) >= 1 else "hoe"
		"hand": return {"heal": "heal", "spar": "sword", "brush": "write", "tea": "bowl", "wine": "bowl"}.get(t.hand, "talk")
	# Whoever is taught does it, and the teacher stands by and talks.
	if t.kind == "teach" and not t.get("lead", true): return "sword"
	return ACTS.get(t.kind, "")

## How far beyond common work this is, from 0 to 3.
const CRAFT := {"smith": "craft", "heal": "heal", "brew": "alchemy", "cook": "cook", "sword": "combat", "fist": "combat", "hoe": "farm", "reap": "farm", "pick": "gather"}
static func level(d: Dictionary, a: String) -> int: return clampi(int((d.skills.get(CRAFT.get(a, ""), 0.0) - 4.0) / 4.0), 0, 3)

## Which of the FRAMES somebody is in now. Two people side by side are never in step.
static func frame(a: String, id: int, msec: int) -> int:
	if a == "fist": id = 0  # all of them as one
	return int(fposmod(msec / 1000.0 / SECONDS.get(a, 1.6) + id * 0.37, 1.0) * FRAMES)

## Up slowly and down fast: 0 raised, 1 struck.
static func _blow(t: float) -> float: return ease(t / 0.55, 0.4) * -1.0 + 1.0 if t < 0.55 else minf(1.0, (t - 0.55) / 0.12) if t < 0.7 else 1.0

## How the whole body goes along with it.
static func body(a: String, t: float) -> Transform2D:
	var lean := 0.0
	var by := Vector2.ZERO
	match a:
		"fist", "cheer": return LifeArt.body(a, t)
		"chop", "mine", "gem", "hoe", "smith", "build":
			var b := _blow(t)
			lean = lerpf(-0.09, 0.13, b)
			by = Vector2(0, lerpf(-1.5, 1.0, b))
		"reap": lean = 0.14 + sin(t * TAU) * 0.08
		"pick": lean = 0.08 + sin(t * TAU) * 0.05
		"sword":
			lean = sin(t * TAU) * 0.10
			by = Vector2(sin(t * TAU) * 4.0, -absf(cos(t * TAU)) * 1.5)
		"zither", "book", "write", "charm": lean = sin(t * TAU) * 0.025
		"talk": by = Vector2(0, -absf(sin(t * TAU)) * 0.9)
		"cook", "brew": lean = sin(t * TAU) * 0.04
		"qi": by = Vector2(0, -2.0 - sin(t * TAU) * 1.8)
	return Transform2D(lean, by)

static func _at(p: Vector2, angle: float, from: Vector2) -> Vector2: return from + p.rotated(angle)

## A shaft with a head and metallic bevel highlight, swung about the hands.
static func _tool(ci: CanvasItem, hand: Vector2, angle: float, long: float, head: Array, col: Color, glint := false) -> void:
	var p0 := _at(Vector2(-5.5, 0), angle, hand)
	var p1 := _at(Vector2(long, 0), angle, hand)
	ci.draw_line(p0, p1, INK, 3.6, true)
	ci.draw_line(p0, p1, WOOD, 2.0, true)
	ci.draw_line(_at(Vector2(-4.0, -0.5), angle, hand), _at(Vector2(long - 1.5, -0.5), angle, hand), WOOD.lightened(0.24), 0.7, true)
	var pts: Array = []
	for hp: Vector2 in head: pts.append(_at(hp, angle, hand))
	Art.poly(ci, pts, col, INK, 1.0)
	if glint and pts.size() >= 3:
		ci.draw_line(pts[1] as Vector2, pts[2] as Vector2, col.lightened(0.36), 1.15, true)

## Things that fly off at the blow and fall.
static func _bits(ci: CanvasItem, at: Vector2, t: float, cols: Array, n: int, far := 15.0) -> void:
	var u := fposmod(t - 0.67, 1.0) / 0.5
	if u > 1.0: return
	var alpha := 1.0 - u * 0.72
	for k in n:
		var way := Vector2.from_angle(-PI * (0.12 + 0.76 * fposmod(k * 0.618, 1.0)))
		var p := at + way * far * u * (0.6 + 0.4 * fposmod(k * 0.37, 1.0)) + Vector2(0, 16.0 * u * u)
		var c: Color = Color(cols[k % cols.size()] as Color, alpha)
		var r := 1.35 * (1.0 - u * 0.35)
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r, 0), p + Vector2(0, r), p + Vector2(-r, 0)]), c)

static func _smoke(ci: CanvasItem, at: Vector2, t: float, col: Color, n := 4, high := 22.0) -> void:
	for k in n:
		var u := fposmod(t + k / float(n), 1.0)
		ci.draw_circle(at + Vector2(sin(u * 5.0 + k) * 3.0, -u * high), 1.6 + u * 3.2, Color(col, 0.48 * (1.0 - u)))

static func _fire(ci: CanvasItem, at: Vector2, t: float, wide := 8.0) -> void:
	# Glowing ember bed beneath the dancing flames.
	Art.oval(ci, at + Vector2(0, 0.5), Vector2(wide + 2.5, 2.2), Color("7a2414", 0.72))
	for k in 4:
		var x := lerpf(-wide, wide, k / 3.0)
		var h := 5.5 + 3.0 * sin(t * TAU * 2.0 + k * 1.9)
		Art.poly(ci, [at + Vector2(x - 2.5, 0), at + Vector2(x, -h), at + Vector2(x + 2.5, 0)], Color("ef7c1f"))
		Art.poly(ci, [at + Vector2(x - 1.3, 0), at + Vector2(x, -h * 0.58), at + Vector2(x + 1.3, 0)], Color("ffe484"))

static func _bowl(ci: CanvasItem, at: Vector2, r := 5.0) -> void:
	# Blue-and-white porcelain bowl (青花瓷碗) with foot ring & cobalt band.
	ci.draw_line(at + Vector2(-r * 0.38, r * 0.85), at + Vector2(r * 0.38, r * 0.85), INK, 1.8, true)
	Art.poly(ci, [at + Vector2(-r, 0), at + Vector2(r, 0), at + Vector2(r * 0.62, r * 0.82), at + Vector2(-r * 0.62, r * 0.82)], Color("eef3ec"), INK, 0.9)
	ci.draw_line(at + Vector2(-r * 0.82, 1.5), at + Vector2(r * 0.82, 1.5), Color("3c7296"), 1.2, true)
	ci.draw_line(at + Vector2(-r * 0.65, 3.0), at + Vector2(r * 0.65, 3.0), Color("3c7296", 0.65), 0.7, true)

static func _spark4(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var h := r * 0.28
	ci.draw_colored_polygon(PackedVector2Array([
		at + Vector2(0, -r), at + Vector2(h, -h), at + Vector2(r, 0), at + Vector2(h, h),
		at + Vector2(0, r), at + Vector2(-h, h), at + Vector2(-r, 0), at + Vector2(-h, -h),
	]), col)

## tint: the colour of whatever is at stake, such as the element of a law.
static func draw(ci: CanvasItem, a: String, t: float, tint := Color("8fd3b8")) -> void:
	var b := _blow(t)
	var hand := Vector2(8, -25)
	var turn := sin(t * TAU)
	match a:
		"chop":
			_tool(ci, hand, lerpf(-1.9, 0.25, b), 19.5, [Vector2(13, -1.5), Vector2(20.5, -2.0), Vector2(22.5, 8.5), Vector2(12, 7.2)], STEEL, true)
			_bits(ci, Vector2(27, -19), t, [Color("deb276"), Color("a8713f"), Color("6f9a4a")], 7)
		"mine", "gem":
			_tool(ci, hand, lerpf(-1.9, 0.45, b), 19.5, [Vector2(15.5, -10.5), Vector2(20.2, -2.2), Vector2(20.2, 3.2), Vector2(15.0, 11.2), Vector2(16.2, 0.0)], STEEL, true)
			var cols: Array = [Color("7fe0ef"), Color("e2fdff"), Color("4aa9d8")] if a == "gem" else [Color("b5bcb4"), Color("7f8a86"), Color("ffe08a")]
			_bits(ci, Vector2(26, -12), t, cols, 8)
			if b >= 1.0 and t < 0.76:
				_spark4(ci, Vector2(26, -13), 6.2, Color("d8fbff", 0.9) if a == "gem" else Color("fff6cf", 0.9))
		"build":
			_tool(ci, hand, lerpf(-1.7, 0.3, b), 15.5, [Vector2(11, -5.2), Vector2(18.5, -5.2), Vector2(18.5, 5.2), Vector2(11, 5.2)], Color("a87646"))
			Art.poly(ci, [Vector2(14.5, -13.5), Vector2(33.5, -13.5), Vector2(33.5, -9.0), Vector2(14.5, -9.0)], Color("c99c64"), INK, 1.0)
			ci.draw_line(Vector2(16, -11.8), Vector2(32, -11.8), Color("e5c38e"), 0.85, true)
			_bits(ci, Vector2(24, -14), t, [Color("e3c18c"), Color("c8a56c")], 5, 11.0)
		"hoe":
			_tool(ci, hand, lerpf(-1.6, 0.75, b), 25.0, [Vector2(22.5, -0.5), Vector2(26.2, -0.5), Vector2(25.2, 10.2), Vector2(20.8, 9.2)], STEEL, true)
			_bits(ci, Vector2(26, -2), t, [Color("7a5434"), Color("5c3d25"), Color("86ad4e")], 6, 11.0)
		"reap":
			var h := Vector2(13 + turn * 7, -13)
			for k in 4:
				var sx := 19.0 + k * 3.0
				var top := Vector2(sx + 1.0 + turn * 1.6, -13.5)
				ci.draw_line(Vector2(sx, 0), top, Color("caa43c"), 1.4, true)
				Art.oval(ci, top + Vector2(1.4, 0.8), Vector2(2.2, 1.1), Color("f2d56e"))
			var heel := h + Vector2(7.1, 6.5)
			var grip := h + Vector2(0.5, 5.2)
			ci.draw_line(grip, heel, INK, 3.4, true)
			ci.draw_line(grip, heel, WOOD, 1.9, true)
			ci.draw_arc(h + Vector2(4.2, 0), 7.2, -1.95, 1.15, 12, INK, 3.2, true)
			ci.draw_arc(h + Vector2(4.2, 0), 7.2, -1.95, 1.15, 12, STEEL, 1.7, true)
			_bits(ci, Vector2(24, -10), t, [Color("f0d071"), Color("c9a53d")], 5, 10.0)
		"pick":
			var u := smoothstep(0.35, 0.75, t)
			var leaf := Vector2(17, -4).lerp(Vector2(-13, -10), u) + Vector2(0, -16 * sin(u * PI))
			# Woven bamboo herb basket on the ground behind the gatherer.
			Art.poly(ci, [Vector2(-19.5, -9.5), Vector2(-6.5, -9.5), Vector2(-8.8, 0), Vector2(-17.2, 0)], Color("c49a5a"), INK, 1.0)
			ci.draw_line(Vector2(-18.5, -6.2), Vector2(-7.5, -6.2), Color("855e32"), 0.85, true)
			ci.draw_line(Vector2(-17.8, -3.0), Vector2(-8.2, -3.0), Color("855e32"), 0.85, true)
			ci.draw_arc(Vector2(-13, -9.5), 6.2, PI, TAU, 10, WOOD, 1.5, true)
			for k: float in [-0.7, 0.0, 0.7]:
				Art.poly(ci, [leaf, leaf + Vector2(-2.2, -4.2).rotated(k), leaf + Vector2(0, -8.5).rotated(k), leaf + Vector2(2.2, -4.2).rotated(k)], Color("6db357"), INK, 0.65)
			ci.draw_circle(leaf + Vector2(0, -8.5), 1.9, Color("f6b9cc"))
			ci.draw_circle(leaf + Vector2(0, -8.5), 0.7, GOLD)
		"smith":
			# Horned iron anvil with sunlit top & glowing hot billet.
			Art.poly(ci, [Vector2(13.5, -13), Vector2(35.5, -13), Vector2(30, -9), Vector2(28, -4), Vector2(32.5, 0), Vector2(17.5, 0), Vector2(22, -4), Vector2(20, -9)], Color("555e66"), INK, 1.0)
			ci.draw_line(Vector2(15.5, -12.2), Vector2(33.5, -12.2), Color("8a96a0"), 1.0, true)
			var hot := 1.0 if t > 0.67 and t < 0.82 else 0.25
			if hot > 0.5:
				ci.draw_circle(Vector2(25.5, -15), 8.0, Color("ff9e3d", 0.32))
			ci.draw_line(Vector2(18, -15), Vector2(33, -15), Color("ff7b24").lerp(Color("fff2b2"), hot), 3.4, true)
			_tool(ci, hand, lerpf(-1.8, 0.35, b), 16.0, [Vector2(11.5, -5.2), Vector2(19.2, -5.2), Vector2(19.2, 5.2), Vector2(11.5, 5.2)], Color("8f9aa3"), true)
			_bits(ci, Vector2(25, -16), t, [Color("ffe482"), Color("ff9a3c"), Color("fff8d6")], 11, 23.0)
		"cook":
			var toss := maxf(0.0, turn)
			_fire(ci, Vector2(21, 0), t, 6.0)
			var pan := Vector2(21, -10.5 - toss * 3.2)
			ci.draw_line(hand + Vector2(1, 9), pan + Vector2(-6, 0.5), INK, 3.0, true)
			ci.draw_line(hand + Vector2(1, 9), pan + Vector2(-6, 0.5), WOOD, 1.5, true)
			Art.poly(ci, [pan + Vector2(-9.5, 0), pan + Vector2(9.5, 0), pan + Vector2(5.5, 5.2), pan + Vector2(-5.5, 5.2)], Color("3c4147"), INK, 1.0)
			ci.draw_line(pan + Vector2(-8.2, 0.8), pan + Vector2(8.2, 0.8), Color("6d757e"), 0.9, true)
			var foods: Array = [Color("86c054"), Color("f6edd2"), Color("e47444"), Color("f2d068")]
			for k in 4:
				ci.draw_circle(pan + Vector2(-5 + k * 3.4, -2 - toss * (9 + (k % 2) * 4)), 1.7, foods[k] as Color)
			_smoke(ci, pan + Vector2(0, -4.5), t, Color("f6f3eb"))
		"brew":
			# Three-legged bronze alchemy tripod cauldron (三足丹炉) with domed lid & orbiting spirit motes.
			_fire(ci, Vector2(22, 0), t, 6.2)
			for lx: float in [16.5, 22.0, 27.5]:
				ci.draw_line(Vector2(lx, -5), Vector2(lx + (lx - 22.0) * 0.25, 0.5), INK, 2.4, true)
			ci.draw_circle(Vector2(22, -11.5), 9.0, INK)
			ci.draw_circle(Vector2(22, -11.5), 7.8, Color("a67338"))
			ci.draw_circle(Vector2(20, -13.0), 3.6, Color("c79450", 0.55))
			ci.draw_line(Vector2(14.5, -14.5), Vector2(29.5, -14.5), GOLD, 1.8, true)
			# Domed cauldron lid bouncing gently with escaping pill mist.
			var lift := absf(turn) * 1.6
			Art.poly(ci, [Vector2(15.5, -18.5 - lift), Vector2(28.5, -18.5 - lift), Vector2(22, -24.0 - lift)], Color("c99248"), INK, 1.0)
			ci.draw_circle(Vector2(22, -24.8 - lift), 1.6, GOLD)
			_smoke(ci, Vector2(22, -24), t, tint.lightened(0.25), 5, 28.0)
			for k in 3:
				var w := t * TAU + k * TAU / 3.0
				var mp := Vector2(22, -26.5) + Vector2(cos(w) * 11.5, sin(w) * 4.0)
				ci.draw_circle(mp, 2.4, Color(tint, 0.35))
				ci.draw_circle(mp, 1.35, tint.lightened(0.55))
			# Palm-leaf furnace fan (蒲扇).
			var fan := hand + Vector2(2, 5 + turn * 3)
			Art.poly(ci, [fan, fan + Vector2(8.5, -4.2), fan + Vector2(10.5, 1.0), fan + Vector2(8.5, 5.2)], PAPER, INK, 0.9)
			ci.draw_line(fan, fan + Vector2(8.5, 0.5), WOOD, 1.0, true)
		"book":
			var p := Vector2(9, -21)
			# Thread-bound indigo-backed classic book (线装书) with flipping page.
			Art.poly(ci, [p, p + Vector2(-8.8, -2.2), p + Vector2(-8.8, 6.4), p + Vector2(0, 8.6)], Color("2e4a66"), INK, 0.95)
			Art.poly(ci, [p, p + Vector2(-8.0, -2.0), p + Vector2(-8.0, 5.8), p + Vector2(0, 7.8)], PAPER, INK, 0.8)
			Art.poly(ci, [p, p + Vector2(8.8, -2.2), p + Vector2(8.8, 6.4), p + Vector2(0, 8.6)], Color("2e4a66"), INK, 0.95)
			Art.poly(ci, [p, p + Vector2(8.0, -2.0), p + Vector2(8.0, 5.8), p + Vector2(0, 7.8)], PAPER, INK, 0.8)
			for k in 3:
				ci.draw_line(p + Vector2(-6.2, 0.2 + k * 2.0), p + Vector2(-2.0, 1.3 + k * 2.0), Color(INK, 0.52), 0.75, true)
				ci.draw_line(p + Vector2(2.0, 1.3 + k * 2.0), p + Vector2(6.2, 0.2 + k * 2.0), Color(INK, 0.45), 0.75, true)
			ci.draw_circle(p + Vector2(-6.2, 4.8), 1.0, Look.CINNABAR)
			if t > 0.7:
				var u := (t - 0.7) / 0.3
				Art.poly(ci, [p, p + Vector2(8.0 * cos(u * PI), -2.0 - 5.0 * sin(u * PI)), p + Vector2(8.0 * cos(u * PI), 5.8 - 5.0 * sin(u * PI)), p + Vector2(0, 7.8)], Color.WHITE, INK, 0.7)
		"write", "charm":
			var sheet := Rect2(7, -13, 19, 10)
			# Small black inkstone (砚台) beside the sheet.
			Art.oval(ci, Vector2(29.5, -9.5), Vector2(2.8, 2.0), INK)
			Art.oval(ci, Vector2(29.5, -9.8), Vector2(1.8, 1.1), Color("363a42") if a == "write" else Look.CINNABAR)
			ci.draw_rect(sheet.grow(1.1), INK)
			ci.draw_rect(sheet, Color("f4cf5c") if a == "charm" else PAPER)
			if a == "charm":
				ci.draw_rect(sheet.grow(-1.0), Color("b86f24", 0.55), false, 0.7)
			var lines := 4
			for k in lines:
				var done := clampf(t * lines - k, 0.0, 1.0)
				if done > 0.0:
					ci.draw_line(Vector2(24 - k * 4.6, -12), Vector2(24 - k * 4.6 + sin(k) * 0.8, -12 + 8 * done), Look.CINNABAR if a == "charm" else INK, 1.5, true)
			var row := mini(lines - 1, int(t * lines))
			var tip := Vector2(24 - row * 4.6, -12 + 8 * fposmod(t * lines, 1.0))
			ci.draw_line(tip, tip + Vector2(-5.2, -15.5), WOOD, 2.0, true)
			ci.draw_line(tip, tip + Vector2(-1.4, -4.0), Look.CINNABAR if a == "charm" else INK, 2.5, true)
			if a == "charm" and t > 0.86:
				ci.draw_circle(sheet.get_center(), 14.0, Color(1.0, 0.86, 0.42, 0.36))
				_spark4(ci, sheet.get_center(), 7.5, Color("fff3b0", 0.85))
		"heal":
			for k in 2:
				var u := fposmod(t + k * 0.5, 1.0)
				ci.draw_arc(Vector2(18, -18), 5.0 + u * 11.5, 0, TAU, 24, Color(0.55, 0.96, 0.68, 0.78 * (1.0 - u)), 1.8, true)
			ci.draw_circle(Vector2(18, -18), 6.4 + turn, Color(0.55, 0.95, 0.68, 0.36))
			ci.draw_circle(Vector2(18, -18), 4.0 + turn * 0.6, Color(0.82, 1.0, 0.86, 0.82))
			for k in 5:
				var u := fposmod(t + k * 0.2, 1.0)
				var q := Vector2(10 + k * 4.5 + sin(u * 6.0 + k) * 2.0, -8 - u * 24.0)
				_spark4(ci, q, 2.8, Color(0.68, 1.0, 0.74, 1.0 - u))
		"soup", "bowl":
			var p := Vector2(12, -21) + Vector2(0, turn)
			_bowl(ci, p)
			_smoke(ci, p, t, Color("f6f3eb"), 3, 13.0)
			if a == "bowl":
				var up := maxf(0.0, turn) * 7.0
				for k: float in [0.0, 1.9]:
					ci.draw_line(p + Vector2(k, 1.0 - up), p + Vector2(8.5 + k, -9.2 - up), Color("a83224"), 1.25, true)
		"zither":
			# Tapered rosewood guqin (古琴) with mother-of-pearl studs (徽位) and shimmering silk strings.
			Art.poly(ci, [Vector2(-3.5, -11.5), Vector2(31.5, -13.2), Vector2(32.5, -7.2), Vector2(-2.5, -5.0)], Color("6b371e"), INK, 1.0)
			ci.draw_line(Vector2(-2.0, -10.4), Vector2(30.5, -12.0), Color("a05d38", 0.7), 0.9, true)
			for k in 4:
				ci.draw_line(Vector2(-1.0, -10.0 + k * 1.3), Vector2(30.2, -12.0 + k * 1.3 + sin(t * TAU * 4.0 + k) * 0.5), Color("f4e6b8"), 0.65, true)
			for s_i in 5:
				ci.draw_circle(Vector2(3.0 + s_i * 6.2, -10.8 - s_i * 0.25), 0.65, Color("eaf6f2"))
			for k in 3:
				var u := fposmod(t + k / 3.0, 1.0)
				var q := Vector2(8 + k * 8 + sin(u * 7.0) * 3.0, -18 - u * 24.0)
				var c := Color(tint.lightened(0.42), 1.0 - u)
				ci.draw_circle(q, 2.1, c)
				ci.draw_line(q + Vector2(1.8, 0), q + Vector2(1.8, -7), c, 1.2, true)
				ci.draw_line(q + Vector2(1.8, -7), q + Vector2(5.2, -5.2), c, 1.4, true)
		"talk":
			# Clean ivory speech bubble with outlined tail and animated speaking dots.
			var bc := Vector2(18.0, -47.5)
			Art.poly(ci, [bc + Vector2(-5.2, 3.8), bc + Vector2(-8.6, 8.6), bc + Vector2(-0.4, 4.6)], Color(INK, 0.65))
			Art.oval(ci, bc, Vector2(10.5, 5.5), Color(INK, 0.65))
			Art.oval(ci, bc, Vector2(9.6, 4.7), Color("fbf3dc"))
			Art.poly(ci, [bc + Vector2(-4.6, 3.8), bc + Vector2(-7.8, 7.8), bc + Vector2(-1.1, 4.3)], Color("fbf3dc"))
			var u := t * 3.0
			for k in 3:
				if u > k: ci.draw_circle(bc + Vector2(-4.6 + k * 4.6, 0.0), 1.45, Color("5a4432"))
			ci.draw_line(Vector2(8, -28), Vector2(15.5, -31 - turn * 4.0), SKIN, 2.6, true)
		"sword":
			var w := lerpf(-2.4, 1.0, smoothstep(0.1, 0.55, t)) if t < 0.6 else lerpf(1.0, -2.4, smoothstep(0.6, 1.0, t))
			if t > 0.14 and t < 0.56:
				ci.draw_arc(hand, 25.5, w - 1.35, w, 14, Color(0.55, 0.92, 1.0, 0.42), 6.2, true)
				ci.draw_arc(hand, 25.0, w - 1.25, w, 14, Color(0.90, 0.99, 1.0, 0.85), 2.8, true)
			TravelArt.blade(ci, _at(Vector2(15, 0), w, hand), 1.0, w, 13.5)
		"qi":
			# Levitating meditation aura: soft elemental ground ring + spiraling ascending Qi orbs.
			Art.oval(ci, Vector2(0, -1.5), Vector2(18.5 + turn * 1.4, 9.2 + turn * 0.7), Color(tint, 0.16))
			var ring_pts := PackedVector2Array()
			var rr := 17.5 + turn * 1.5
			for k in 25: ring_pts.append(Vector2(cos(k * TAU / 24.0) * rr, -1.5 + sin(k * TAU / 24.0) * rr * 0.5))
			ci.draw_polyline(ring_pts, Color(tint.lightened(0.25), 0.55), 1.4, true)
			for k in 7:
				var u := fposmod(t + k / 7.0, 1.0)
				var w := u * TAU + k * 0.9
				var qp := Vector2(cos(w) * 19.0 * (1.0 - u * 0.55), -4.0 - u * 44.0 + sin(w) * 5.0)
				ci.draw_circle(qp, 3.2 * (1.0 - u * 0.45), Color(tint, 0.30 * (1.0 - u)))
				ci.draw_circle(qp, 1.9 * (1.0 - u * 0.5), Color(tint.lightened(0.5), 0.92 * (1.0 - u)))
		"incense":
			# Bronze incense rim + three glowing sandalwood sticks + graceful pale-jade smoke.
			Art.oval(ci, Vector2(12.2, -19.5), Vector2(4.2, 1.6), Color("9a6e38"))
			for k: float in [-2.0, 0.0, 2.0]:
				ci.draw_line(Vector2(12 + k * 0.4, -20), Vector2(13 + k, -32), Color("a8522d"), 1.15, true)
				ci.draw_circle(Vector2(13 + k, -32), 2.2, Color("ff9a3c", 0.32))
				ci.draw_circle(Vector2(13 + k, -32), 1.15, Color("ffbe5c"))
			_smoke(ci, Vector2(13, -33.5), t, Color("dce6e4"), 4, 24.0)
		"tea":
			# Zisha clay teapot (紫砂壶) with handle, lid knob, arched golden tea stream, and porcelain cup.
			var pot := Vector2(16.5, -29 + turn)
			ci.draw_arc(pot + Vector2(-4.2, -0.5), 3.0, PI * 0.55, PI * 1.55, 8, INK, 1.8, true)
			ci.draw_circle(pot, 5.2, INK)
			ci.draw_circle(pot, 4.2, Color("9a462e"))
			ci.draw_circle(pot + Vector2(-1.2, -1.2), 1.5, Color("c4694a", 0.7))
			ci.draw_circle(pot + Vector2(0, -4.8), 1.4, Color("7d3420"))
			ci.draw_line(pot + Vector2(3.2, -0.2), pot + Vector2(9.2, 1.6), INK, 2.5, true)
			ci.draw_line(pot + Vector2(3.2, -0.2), pot + Vector2(8.8, 1.4), Color("9a462e"), 1.2, true)
			ci.draw_line(pot + Vector2(9.2, 1.8), Vector2(26, -14), Color("d6a84c"), 1.5, true)
			_bowl(ci, Vector2(26, -14), 4.0)
			_smoke(ci, Vector2(26, -15), t, Color("f6f3eb"), 3, 12.0)
		"bow":
			# Reflex recurve bow with horn-tipped limbs, leather grip & feathered arrow.
			var pull := smoothstep(0.1, 0.6, t) if t < 0.65 else 0.0
			var c := Vector2(15, -28)
			ci.draw_arc(c - Vector2(8, 0), 15.0, -1.08, 1.08, 14, INK, 3.6, true)
			ci.draw_arc(c - Vector2(8, 0), 15.0, -1.08, 1.08, 14, WOOD, 2.1, true)
			ci.draw_line(c + Vector2(6.5, -2.5), c + Vector2(6.5, 2.5), Color("4f2a18"), 2.8, true)
			var top_tip := c + Vector2(-0.6, -13.2)
			var bot_tip := c + Vector2(-0.6, 13.2)
			ci.draw_circle(top_tip, 1.3, GOLD)
			ci.draw_circle(bot_tip, 1.3, GOLD)
			var nock := c + Vector2(-1.0 - pull * 9.0, 0.0)
			ci.draw_polyline(PackedVector2Array([top_tip, nock, bot_tip]), PAPER, 0.95, true)
			var fly := 0.0 if t < 0.65 else (t - 0.65) * 170.0
			if fly < 45.0:
				var a0 := nock + Vector2(fly, 0)
				var a1 := nock + Vector2(17.5 + fly, 0)
				ci.draw_line(a0, a1, Color("e8d9b0"), 1.5, true)
				ci.draw_line(a0, a0 + Vector2(3.5, -2.2), Look.CINNABAR, 1.2, true)
				ci.draw_line(a0, a0 + Vector2(3.5, 2.2), Look.CINNABAR, 1.2, true)
				Art.poly(ci, [a1 + Vector2(-2.2, -1.8), a1 + Vector2(2.6, 0), a1 + Vector2(-2.2, 1.8)], STEEL, INK, 0.6)
		"coins":
			for k in 3:
				var u := fposmod(t + k / 3.0, 1.0)
				var q := Vector2(11 + k * 5.2, -22 - 13.5 * sin(u * PI))
				ci.draw_circle(q, 3.2, INK)
				ci.draw_circle(q, 2.5, GOLD)
				ci.draw_circle(q + Vector2(-0.6, -0.6), 0.7, Color("fff3b8", 0.75))
				ci.draw_rect(Rect2(q - Vector2(0.85, 0.85), Vector2(1.7, 1.7)), INK)
		"ring":
			Art.oval(ci, Vector2.ZERO, Vector2(25.5, 12.8), Color(tint, 0.10))
			for r: float in [25.0, 18.0]:
				var w := t * TAU * (1.0 if r > 20.0 else -1.0) / 4.0
				var pts := PackedVector2Array()
				for k in 29: pts.append(Vector2(cos(k * TAU / 28.0) * r, sin(k * TAU / 28.0) * r * 0.5))
				ci.draw_polyline(pts, Color(tint.lightened(0.22), 0.78), 1.4, true)
				for k in 4:
					var bp := Vector2(cos(w + k * TAU / 4.0) * r, sin(w + k * TAU / 4.0) * r * 0.5)
					ci.draw_circle(bp, 3.6, Color(tint, 0.30))
					ci.draw_circle(bp, 2.0, tint.lightened(0.55))
		"sticks":
			# Cinnabar-lacquer divination tube (签筒) with golden rim & red-tipped fortune lots.
			for k in 5:
				var w := -1.57 + (k - 2) * 0.22 + turn * 0.12
				var tip := Vector2(12, -18) + Vector2.from_angle(w) * (15.5 + 3.0 * sin(t * TAU + k))
				ci.draw_line(Vector2(12, -18), tip, Color("deb870"), 1.6, true)
				ci.draw_circle(tip, 1.0, Look.CINNABAR)
			Art.poly(ci, [Vector2(7.8, -21), Vector2(16.2, -21), Vector2(15.2, -11.5), Vector2(8.8, -11.5)], Color("8f3224"), INK, 1.0)
			ci.draw_line(Vector2(8.2, -19.5), Vector2(15.8, -19.5), GOLD, 1.2, true)
			ci.draw_line(Vector2(9.0, -13.0), Vector2(15.0, -13.0), GOLD, 1.0, true)
		"fond":
			for k in 2:
				var u := fposmod(t + k * 0.5, 1.0)
				var q := Vector2(15 + k * 6.0, -22 - u * 18.0)
				var a_col := 1.0 - u
				var c := Color(0.95, 0.40, 0.46, a_col)
				ci.draw_circle(q + Vector2(-1.6, 0), 2.0, c)
				ci.draw_circle(q + Vector2(1.6, 0), 2.0, c)
				Art.poly(ci, [q + Vector2(-3.4, 0.8), q + Vector2(3.4, 0.8), q + Vector2(0, 4.8)], c)
				ci.draw_circle(q + Vector2(-1.9, -0.5), 0.65, Color(1.0, 0.86, 0.88, a_col * 0.8))
		"spear":
			# Guard's crimson-tasseled spear (红缨枪) with gleaming double-edged steel blade & gold collar.
			ci.draw_line(Vector2(13, 1), Vector2(13, -52), INK, 3.4, true)
			ci.draw_line(Vector2(13, 1), Vector2(13, -52), Color("7a4726"), 1.9, true)
			Art.poly(ci, [Vector2(10.2, -50.5), Vector2(13, -63.5), Vector2(15.8, -50.5), Vector2(13, -49.0)], STEEL, INK, 1.0)
			ci.draw_line(Vector2(13, -62.0), Vector2(13, -50.0), Color("ffffff", 0.75), 0.8, true)
			ci.draw_line(Vector2(11.2, -50.0), Vector2(14.8, -50.0), GOLD, 2.0, true)
			# Flowing crimson horsehair tassel (红缨).
			ci.draw_line(Vector2(13, -49.5), Vector2(17.5 + turn * 2.2, -42.5), Look.CINNABAR, 2.3, true)
			ci.draw_line(Vector2(13, -49.5), Vector2(15.2 + turn * 1.4, -41.5), Color("e85c3f"), 1.4, true)
		"sleep": pass
		_: LifeArt.draw(ci, a, t, tint)

const _BASKET_COLS := {
	"stone": [Color("9aa39c"), Color("7f8a86")],
	"ore": [Color("c28246"), Color("6c737b")],
	"herbs": [Color("72b458"), Color("a8d178")],
	"hide": [Color("9b6a43"), Color("c29664")],
	"spirit": [Color("7fe0ef"), Color("e2fdff")],
}

## What somebody carries home, by how many loads they have: `over` is the part in front of the body, the rest hangs behind it.
static func burden(ci: CanvasItem, res: String, n: int, over: bool) -> void:
	match res:
		"wood":
			if not over: return
			for k in n + 1:
				var a := Vector2(-19 + (k % 2) * 3, -36 - k * 4.2)
				ci.draw_line(a, a + Vector2(38, -5), INK, 6.6, true)
				ci.draw_line(a, a + Vector2(38, -5), WOOD.lightened(0.07 * k), 4.7, true)
				ci.draw_line(a + Vector2(2, -1.2), a + Vector2(34, -5.4), WOOD.lightened(0.22), 1.0, true)
				ci.draw_circle(a + Vector2(38, -5), 2.8, INK)
				ci.draw_circle(a + Vector2(38, -5), 2.0, Color("e6c690"))
				ci.draw_circle(a + Vector2(38, -5), 0.75, Color("b58a52"))
			# Hemp rope lashing binding the logs together.
			var mid_x := -1.0
			ci.draw_line(Vector2(mid_x, -35.5), Vector2(mid_x, -39.5 - n * 4.2), Color("d8c28e"), 1.6, true)
		"rice":
			# Curved bamboo shoulder carrying pole (扁担) with plump linen sacks tied in cinnabar cord.
			if not over: return
			var pole := PackedVector2Array([Vector2(-24, -33.5), Vector2(0, -36.5), Vector2(24, -34.5)])
			ci.draw_polyline(pole, INK, 3.6, true)
			ci.draw_polyline(pole, Color("9c6c3c"), 2.1, true)
			for s: float in [-1.0, 1.0]:
				var sx := s * 22.0
				ci.draw_line(Vector2(sx, -34.2), Vector2(sx, -23.5), Color("d8c08a"), 1.3, true)
				Art.poly(ci, [Vector2(sx - 3.2, -24), Vector2(sx + 3.2, -24), Vector2(sx + 8.4, -8), Vector2(sx - 8.4, -8)], Color("dec994"), INK, 1.0)
				Art.poly(ci, [Vector2(sx + 1.0, -23.2), Vector2(sx + 3.0, -23.2), Vector2(sx + 7.6, -8.8), Vector2(sx + 2.5, -8.8)], Color("bba470", 0.55), Color(0, 0, 0, 0), 0.0)
				ci.draw_line(Vector2(sx - 4.2, -22), Vector2(sx + 4.2, -22), Look.CINNABAR, 1.7, true)
		_:
			# Woven bamboo back-basket (背篓) with distinct goods peeking above the rim.
			if over: return
			var x := -15.0
			var cols: Array = _BASKET_COLS.get(res, _BASKET_COLS["stone"])
			for k in 2 + n:
				var at := Vector2(x - 7.0 + (k % 3) * 7.0, -38.5 - floori(k / 3.0) * 5.0)
				var c: Color = cols[k % 2] as Color
				if res == "spirit":
					Art.poly(ci, [at + Vector2(-3.2, 2.5), at + Vector2(0, -5.5), at + Vector2(3.2, 2.5)], c, INK, 0.9)
					ci.draw_line(at + Vector2(0, -4.5), at + Vector2(0, 1.5), Color("ffffff", 0.7), 0.8, true)
				elif res == "herbs":
					ci.draw_circle(at, 4.4, INK)
					ci.draw_circle(at, 3.5, c)
					if k % 2 == 0: ci.draw_circle(at + Vector2(0, -2.2), 1.3, Color("f6b9cc"))
				else:
					ci.draw_circle(at, 4.6, INK)
					ci.draw_circle(at, 3.7, c)
					ci.draw_circle(at + Vector2(-1.0, -1.0), 1.2, c.lightened(0.32))
			Art.poly(ci, [Vector2(x - 11.5, -37), Vector2(x + 11.5, -37), Vector2(x + 8.2, -16.5), Vector2(x - 8.2, -16.5)], Color("bd9058"), INK, 1.1)
			ci.draw_line(Vector2(x - 11.5, -37), Vector2(x + 11.5, -37), Color("7a522a"), 2.0, true)
			for k in 3:
				ci.draw_line(Vector2(x - 10.2 + k, -32 + k * 5), Vector2(x + 10.2 - k, -32 + k * 5), Color("7d5a34"), 1.0, true)
			for vx: float in [-4.5, 0.0, 4.5]:
				ci.draw_line(Vector2(x + vx, -36), Vector2(x + vx * 0.78, -17.5), Color("8a643a", 0.65), 0.85, true)

## A boulder or a crystal that comes apart; u from 0 to 1.
static func shards(ci: CanvasItem, kind: String, u: float) -> void:
	var crystal := kind == "crystal"
	var cols: Array = [Color("7fe0ef"), Color("e2fdff"), Color("4aa9d8")] if crystal else [Color("a7afa8"), Color("7f8a86"), Color("c6ccc4")]
	var fade := 1.0 - smoothstep(0.6, 1.0, u)
	if crystal and u < 0.28:
		ci.draw_circle(Vector2(0, -10), 14.0 * (1.0 - u * 2.5), Color(0.75, 0.98, 1.0, 0.45 * (1.0 - u / 0.28)))
	for k in 9:
		var way := Vector2.from_angle(-PI * (0.06 + 0.88 * fposmod(k * 0.618, 1.0)))
		var p := Vector2(0, -9) + way * (8.0 + 31.0 * u) * (0.6 + 0.5 * fposmod(k * 0.37, 1.0)) + Vector2(0, 34.0 * u * u)
		var r := (5.4 - (k % 3)) * (1.0 - u * 0.4)
		var spin := k + u * 5.2
		var c := Color(cols[k % 3] as Color, fade)
		if crystal:
			Art.poly(ci, [p + Vector2.from_angle(spin) * r * 1.25, p + Vector2.from_angle(spin + 1.57) * r * 0.55, p + Vector2.from_angle(spin + 3.14) * r * 1.25, p + Vector2.from_angle(spin + 4.71) * r * 0.55], c, Color(INK, fade), 0.85)
		else:
			Art.poly(ci, [p + Vector2.from_angle(spin) * r, p + Vector2.from_angle(spin + 2.0) * r, p + Vector2.from_angle(spin + 4.1) * r * 0.8], c, Color(INK, fade), 0.9)

## Leaves and dust along the ground where a tree has come down; u from 0 to 1.
static func dust(ci: CanvasItem, side: float, u: float) -> void:
	var leaf_cols: Array = [Color("6f9a4a"), Color("92b85c"), Color("c98a3e")]
	for k in 12:
		var x := side * (6.0 + k * 5.0)
		var p := Vector2(x + sin(k * 2.4) * 9.0 * u, -3.0 - (9.0 + (k % 4) * 6.0) * sin(u * PI * 0.8))
		ci.draw_circle(Vector2(x, -2.0 - u * 7.0), 3.2 + 5.2 * u, Color(0.86, 0.79, 0.62, 0.36 * (1.0 - u)))
		var lc := Color(leaf_cols[k % 3] as Color, 1.0 - u)
		var ang := k * 1.3 + u * 4.5
		var d := Vector2.from_angle(ang) * 2.8
		var n := d.orthogonal() * 0.5
		ci.draw_colored_polygon(PackedVector2Array([p - d, p + n, p + d, p - n]), lc)

