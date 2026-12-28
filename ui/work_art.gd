class_name WorkArt
## What people do, shown while they do it 劳作百态: a tool, the way the body moves with it, and whatever flies off. Drawn over the
## painted figure, with its feet at 0, 0 and its hands near 8, -24; `t` runs from 0 to 1 once for every round of the work.
## Drawn plainly, for Gemini to paint over: `body` moves the picture, `draw` puts the tool in its hands.

const INK := Color("1d1310")
const WOOD := Color("8a5a32")
const STEEL := Color("cfdbe0")
const PAPER := Color("f1e6c8")

## What a task looks like. Tasks that look like nothing in particular are left out.
const ACTS := {
	"build": "build", "farm": "hoe", "cook": "cook", "alchemy": "brew", "forge": "smith", "forage": "pick", "study": "book", "copy": "write", "write": "write",
	"letters": "write", "record": "write", "chart": "write", "inscribe": "charm", "treat": "heal", "tend": "heal", "nurse": "soup", "play": "zither", "tell": "talk", "teach": "talk",
	"tutor": "talk", "settle": "talk", "chat": "talk", "match": "talk", "train": "sword", "spar": "sword", "meditate": "qi", "mourn": "incense", "eat": "bowl", "tea": "tea",
	"hunt": "bow", "trade": "coins", "stall": "coins", "uphold": "ring", "array": "ring", "divine": "sticks", "pet": "fond", "groom": "fond", "watch": "spear", "read": "book", "lesson": "book", "sleep": "sleep"}
const SECONDS := {"chop": 0.9, "mine": 0.9, "gem": 1.0, "build": 0.7, "hoe": 1.2, "reap": 0.9, "smith": 0.8, "sword": 1.0, "cook": 1.4, "brew": 2.0, "qi": 2.6, "ring": 3.2, "sleep": 2.8, "bow": 1.8, "incense": 2.6}
const FRAMES := 10

## The act of somebody who has arrived and is at it, or "".
static func act(g: Dictionary, d: Dictionary) -> String:
	var t: Dictionary = d.task
	if d.downed or t.is_empty() or t.path: return ""
	match t.kind:
		"gather": return {"tree": "chop", "boulder": "mine", "crystal": "gem"}.get(Crowd.node(g, t.node).get("kind", "tree"), "chop")
		"farm": return "reap" if Brain.room(g, t.room).get("growth", -1.0) >= 1 else "hoe"
		"hand": return {"heal": "heal", "spar": "sword"}.get(t.hand, "talk")
	return ACTS.get(t.kind, "")

## Which of the FRAMES somebody is in now. Two people side by side are never in step.
static func frame(a: String, id: int, msec: int) -> int:
	return int(fposmod(msec / 1000.0 / SECONDS.get(a, 1.6) + id * 0.37, 1.0) * FRAMES)

## Up slowly and down fast: 0 raised, 1 struck.
static func _blow(t: float) -> float: return ease(t / 0.55, 0.4) * -1.0 + 1.0 if t < 0.55 else minf(1.0, (t - 0.55) / 0.12) if t < 0.7 else 1.0

## How the whole body goes along with it.
static func body(a: String, t: float) -> Transform2D:
	var lean := 0.0
	var by := Vector2.ZERO
	match a:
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

## A shaft with a head, swung about the hands.
static func _tool(ci: CanvasItem, hand: Vector2, angle: float, long: float, head: Array, col: Color) -> void:
	ci.draw_line(_at(Vector2(-5, 0), angle, hand), _at(Vector2(long, 0), angle, hand), INK, 3.4, true)
	ci.draw_line(_at(Vector2(-5, 0), angle, hand), _at(Vector2(long, 0), angle, hand), WOOD, 1.9, true)
	Art.poly(ci, head.map(func(p: Vector2) -> Vector2: return _at(p, angle, hand)), col, INK, 1.0)

## Things that fly off at the blow and fall.
static func _bits(ci: CanvasItem, at: Vector2, t: float, cols: Array, n: int, far := 15.0) -> void:
	var u := fposmod(t - 0.67, 1.0) / 0.5
	if u > 1.0: return
	for k in n:
		var way := Vector2.from_angle(-PI * (0.12 + 0.76 * fposmod(k * 0.618, 1.0)))
		var p := at + way * far * u * (0.6 + 0.4 * fposmod(k * 0.37, 1.0)) + Vector2(0, 16 * u * u)
		ci.draw_rect(Rect2(p - Vector2(1.2, 1.2), Vector2(2.4, 2.4)), Color(cols[k % cols.size()], 1.0 - u * 0.7))

static func _smoke(ci: CanvasItem, at: Vector2, t: float, col: Color, n := 4, high := 22.0) -> void:
	for k in n:
		var u := fposmod(t + k / float(n), 1.0)
		ci.draw_circle(at + Vector2(sin(u * 5.0 + k) * 3.0, -u * high), 1.6 + u * 3.2, Color(col, 0.5 * (1 - u)))

static func _fire(ci: CanvasItem, at: Vector2, t: float, wide := 8.0) -> void:
	for k in 4:
		var x := lerpf(-wide, wide, k / 3.0)
		var h := 5.0 + 3.0 * sin(t * TAU * 2.0 + k * 1.9)
		Art.poly(ci, [at + Vector2(x - 2.4, 0), at + Vector2(x, -h), at + Vector2(x + 2.4, 0)], Color("f08a24"))
		Art.poly(ci, [at + Vector2(x - 1.2, 0), at + Vector2(x, -h * 0.55), at + Vector2(x + 1.2, 0)], Color("ffe07a"))

static func _bowl(ci: CanvasItem, at: Vector2, r := 5.0) -> void:
	Art.poly(ci, [at + Vector2(-r, 0), at + Vector2(r, 0), at + Vector2(r * 0.5, r * 0.8), at + Vector2(-r * 0.5, r * 0.8)], Color("e9f0ea"), INK, 0.9)
	ci.draw_line(at + Vector2(-r * 0.8, 1.4), at + Vector2(r * 0.8, 1.4), Color("4f86a0"), 1.0, true)

## tint: the colour of whatever is at stake, such as the element of a law.
static func draw(ci: CanvasItem, a: String, t: float, tint := Color("8fd3b8")) -> void:
	var b := _blow(t)
	var hand := Vector2(8, -25)
	var turn := sin(t * TAU)
	match a:
		"chop":
			_tool(ci, hand, lerpf(-1.9, 0.25, b), 19, [Vector2(13, -1), Vector2(20, -1), Vector2(22, 8), Vector2(12, 7)], STEEL)
			_bits(ci, Vector2(27, -19), t, [Color("d9ad72"), Color("a8713f"), Color("6f9a4a")], 7)
		"mine", "gem":
			_tool(ci, hand, lerpf(-1.9, 0.45, b), 19, [Vector2(16, -10), Vector2(20, -2), Vector2(20, 3), Vector2(15, 11), Vector2(16, 0)], STEEL)
			_bits(ci, Vector2(26, -12), t, [Color("7fe0ef"), Color("d8fbff"), Color("4aa9d8")] if a == "gem" else [Color("b5bcb4"), Color("7f8a86"), Color("ffe08a")], 8)
			if b >= 1.0 and t < 0.76: ci.draw_circle(Vector2(26, -13), 5.0, Color(1, 0.95, 0.7, 0.8))
		"build":
			_tool(ci, hand, lerpf(-1.7, 0.3, b), 15, [Vector2(11, -5), Vector2(18, -5), Vector2(18, 5), Vector2(11, 5)], Color("a87646"))
			Art.poly(ci, [Vector2(15, -13), Vector2(33, -13), Vector2(33, -9), Vector2(15, -9)], Color("c79a63"), INK, 1.0)
			_bits(ci, Vector2(24, -14), t, [Color("e3c18c"), Color("c8a56c")], 5, 11.0)
		"hoe":
			_tool(ci, hand, lerpf(-1.6, 0.75, b), 25, [Vector2(23, 0), Vector2(26, 0), Vector2(25, 10), Vector2(21, 9)], STEEL)
			_bits(ci, Vector2(26, -2), t, [Color("7a5434"), Color("5c3d25"), Color("86ad4e")], 6, 11.0)
		"reap":
			var h := Vector2(13 + turn * 7, -13)
			for k in 4: ci.draw_line(Vector2(19 + k * 3, 0), Vector2(20 + k * 3 + turn * 1.5, -13), Color("d9b64a"), 1.4, true)
			ci.draw_arc(h + Vector2(4, 0), 7, -1.9, 1.1, 10, INK, 3.0, true)
			ci.draw_arc(h + Vector2(4, 0), 7, -1.9, 1.1, 10, STEEL, 1.6, true)
			_bits(ci, Vector2(24, -10), t, [Color("f0d071"), Color("c9a53d")], 5, 10.0)
		"pick":
			var u := smoothstep(0.35, 0.75, t)
			var leaf := Vector2(17, -4).lerp(Vector2(-13, -10), u) + Vector2(0, -16 * sin(u * PI))
			Art.poly(ci, [Vector2(-19, -9), Vector2(-7, -9), Vector2(-9, 0), Vector2(-17, 0)], Color("c49a5a"), INK, 1.0)
			ci.draw_arc(Vector2(-13, -9), 6, PI, TAU, 10, WOOD, 1.4, true)
			for k: float in [-0.7, 0.0, 0.7]: Art.poly(ci, [leaf, leaf + Vector2(-2, -4).rotated(k), leaf + Vector2(0, -8).rotated(k), leaf + Vector2(2, -4).rotated(k)], Color("76b45c"), INK, 0.6)
			ci.draw_circle(leaf + Vector2(0, -8), 1.6, Color("f3b7c8"))
		"smith":
			Art.poly(ci, [Vector2(15, -13), Vector2(35, -13), Vector2(30, -9), Vector2(28, -4), Vector2(32, 0), Vector2(18, 0), Vector2(22, -4), Vector2(20, -9)], Color("5a626a"), INK, 1.0)
			ci.draw_line(Vector2(18, -15), Vector2(33, -15), Color("ff8a2e").lerp(Color("ffe9a0"), 1.0 if t > 0.67 and t < 0.82 else 0.2), 3.2, true)
			_tool(ci, hand, lerpf(-1.8, 0.35, b), 16, [Vector2(12, -5), Vector2(19, -5), Vector2(19, 5), Vector2(12, 5)], Color("8f9aa3"))
			_bits(ci, Vector2(25, -16), t, [Color("ffe07a"), Color("ff9a3c"), Color("fff6cf")], 12, 23.0)
		"cook":
			var toss := maxf(0.0, turn)
			_fire(ci, Vector2(21, 0), t, 6)
			var pan := Vector2(21, -10 - toss * 3)
			ci.draw_line(hand + Vector2(1, 9), pan, INK, 2.6, true)
			Art.poly(ci, [pan + Vector2(-9, 0), pan + Vector2(9, 0), pan + Vector2(5, 5), pan + Vector2(-5, 5)], Color("3f4449"), INK, 1.0)
			for k in 4: ci.draw_circle(pan + Vector2(-5 + k * 3.4, -2 - toss * (9 + k % 2 * 4)), 1.6, [Color("8fc25a"), Color("f3ead0"), Color("e07a4a"), Color("f0d071")][k])
			_smoke(ci, pan + Vector2(0, -4), t, Color("f4f1ea"))
		"brew":
			_fire(ci, Vector2(22, 0), t, 6)
			ci.draw_circle(Vector2(22, -11), 8.6, INK)
			ci.draw_circle(Vector2(22, -11), 7.5, Color("a8783c"))
			ci.draw_line(Vector2(15, -14), Vector2(29, -14), Color("e3bd6b"), 1.6, true)
			Art.poly(ci, [Vector2(16, -18), Vector2(28, -18), Vector2(22, -23 - absf(turn) * 1.5)], Color("c9944c"), INK, 1.0)
			_smoke(ci, Vector2(22, -23), t, tint.lightened(0.25), 5, 28.0)
			for k in 3:
				var w := t * TAU + k * TAU / 3
				ci.draw_circle(Vector2(22, -26) + Vector2(cos(w) * 11, sin(w) * 4), 1.5, tint.lightened(0.5))
			# A fan for the fire.
			var fan := hand + Vector2(2, 5 + turn * 3)
			Art.poly(ci, [fan, fan + Vector2(8, -4), fan + Vector2(10, 1), fan + Vector2(8, 5)], PAPER, INK, 0.9)
		"book":
			var p := Vector2(9, -21)
			Art.poly(ci, [p, p + Vector2(-8, -2), p + Vector2(-8, 6), p + Vector2(0, 8)], PAPER, INK, 0.9)
			Art.poly(ci, [p, p + Vector2(8, -2), p + Vector2(8, 6), p + Vector2(0, 8)], PAPER, INK, 0.9)
			for k in 3: ci.draw_line(p + Vector2(-6, 0.4 + k * 2), p + Vector2(-2, 1.4 + k * 2), Color(INK, 0.5), 0.7, true)
			if t > 0.7:
				var u := (t - 0.7) / 0.3
				Art.poly(ci, [p, p + Vector2(8 * cos(u * PI), -2 - 5 * sin(u * PI)), p + Vector2(8 * cos(u * PI), 6 - 5 * sin(u * PI)), p + Vector2(0, 8)], Color.WHITE, INK, 0.7)
		"write", "charm":
			var sheet := Rect2(7, -13, 19, 10)
			ci.draw_rect(sheet.grow(1), INK)
			ci.draw_rect(sheet, Color("f0cf62") if a == "charm" else PAPER)
			var lines := 4
			for k in lines:
				var done := clampf(t * lines - k, 0, 1)
				if done > 0: ci.draw_line(Vector2(24 - k * 4.6, -12), Vector2(24 - k * 4.6 + sin(k) * 0.8, -12 + 8 * done), Look.CINNABAR if a == "charm" else INK, 1.5, true)
			var row := mini(lines - 1, int(t * lines))
			var tip := Vector2(24 - row * 4.6, -12 + 8 * fposmod(t * lines, 1.0))
			ci.draw_line(tip, tip + Vector2(-5, -15), WOOD, 2.0, true)
			ci.draw_line(tip, tip + Vector2(-1.2, -3.6), INK, 2.4, true)
			if a == "charm" and t > 0.88: ci.draw_circle(sheet.get_center(), 13, Color(1, 0.85, 0.4, 0.4))
		"heal":
			for k in 2: ci.draw_arc(Vector2(18, -18), 5.0 + fposmod(t + k * 0.5, 1.0) * 11, 0, TAU, 24, Color(0.55, 0.95, 0.65, 0.8 * (1 - fposmod(t + k * 0.5, 1.0))), 1.8, true)
			ci.draw_circle(Vector2(18, -18), 5.2 + turn, Color(0.7, 1.0, 0.75, 0.75))
			for k in 5:
				var u := fposmod(t + k * 0.2, 1.0)
				var q := Vector2(10 + k * 4.5 + sin(u * 6 + k) * 2, -8 - u * 24)
				var c := Color(0.62, 0.98, 0.66, 1 - u)
				ci.draw_line(q - Vector2(2.2, 0), q + Vector2(2.2, 0), c, 1.5, true)
				ci.draw_line(q - Vector2(0, 2.2), q + Vector2(0, 2.2), c, 1.5, true)
		"soup", "bowl":
			var p := Vector2(12, -21) + Vector2(0, turn)
			_bowl(ci, p)
			_smoke(ci, p, t, Color("f4f1ea"), 3, 13.0)
			if a == "bowl":
				var up := maxf(0, turn) * 7
				for k: float in [0.0, 1.8]: ci.draw_line(p + Vector2(k, 1 - up), p + Vector2(8 + k, -9 - up), Color("a03a28"), 1.2, true)
		"zither":
			Art.poly(ci, [Vector2(-3, -11), Vector2(31, -13), Vector2(32, -7), Vector2(-2, -5)], Color("7c4526"), INK, 1.0)
			for k in 4: ci.draw_line(Vector2(-1, -10 + k * 1.3), Vector2(30, -12 + k * 1.3 + sin(t * TAU * 4 + k) * 0.5), Color("f0e2b4"), 0.6, true)
			for k in 3:
				var u := fposmod(t + k / 3.0, 1.0)
				var q := Vector2(8 + k * 8 + sin(u * 7) * 3, -18 - u * 24)
				var c := Color(tint.lightened(0.4), 1 - u)
				ci.draw_circle(q, 2.1, c)
				ci.draw_line(q + Vector2(1.8, 0), q + Vector2(1.8, -7), c, 1.2, true)
				ci.draw_line(q + Vector2(1.8, -7), q + Vector2(5, -5), c, 1.4, true)
		"talk":
			var u := t * 3.0
			for k in 3: if u > k: ci.draw_circle(Vector2(12 + k * 5.5, -46 - k * 1.5), 2.2, Color("fff6dc"))
			ci.draw_line(Vector2(8, -28), Vector2(15, -31 - turn * 4), SKIN, 2.6, true)
		"sword":
			var w := lerpf(-2.4, 1.0, smoothstep(0.1, 0.55, t)) if t < 0.6 else lerpf(1.0, -2.4, smoothstep(0.6, 1.0, t))
			if t > 0.15 and t < 0.55: ci.draw_arc(hand, 25, w - 1.3, w, 14, Color(0.85, 0.97, 1.0, 0.75), 3.4, true)
			TravelArt.blade(ci, _at(Vector2(15, 0), w, hand), 1.0, w, 13.0)
		"qi":
			for k in 7:
				var u := fposmod(t + k / 7.0, 1.0)
				var w := u * TAU + k * 0.9
				ci.draw_circle(Vector2(cos(w) * 19 * (1 - u * 0.55), -4 - u * 44 + sin(w) * 5), 2.1 * (1 - u * 0.5), Color(tint.lightened(0.35), 0.9 * (1 - u)))
			ci.draw_arc(Vector2(0, -2), 17 + turn * 1.5, 0, TAU, 28, Color(tint, 0.35), 1.3, true)
		"incense":
			for k: float in [-2.0, 0.0, 2.0]:
				ci.draw_line(Vector2(12 + k * 0.4, -20), Vector2(13 + k, -32), Color("a5522f"), 1.1, true)
				ci.draw_circle(Vector2(13 + k, -32), 1.2, Color("ff9a3c"))
			_smoke(ci, Vector2(13, -33), t, Color("dfe3e4"), 4, 24.0)
		"tea":
			var pot := Vector2(17, -29 + turn)
			ci.draw_circle(pot, 5.0, INK)
			ci.draw_circle(pot, 4.0, Color("9a4a32"))
			ci.draw_line(pot + Vector2(3, 0), pot + Vector2(9, 1.5), INK, 2.4, true)
			ci.draw_line(pot + Vector2(9, 2), Vector2(26, -14), Color("c9a04e"), 1.4, true)
			_bowl(ci, Vector2(26, -14), 4.0)
			_smoke(ci, Vector2(26, -15), t, Color("f4f1ea"), 3, 12.0)
		"bow":
			var pull := smoothstep(0.1, 0.6, t) if t < 0.65 else 0.0
			var c := Vector2(15, -28)
			ci.draw_arc(c - Vector2(8, 0), 15, -1.05, 1.05, 14, INK, 3.4, true)
			ci.draw_arc(c - Vector2(8, 0), 15, -1.05, 1.05, 14, WOOD, 2.0, true)
			var nock := c + Vector2(-1 - pull * 9, 0)
			ci.draw_polyline([c + Vector2(-0.6, -13), nock, c + Vector2(-0.6, 13)], PAPER, 0.9, true)
			var fly := 0.0 if t < 0.65 else (t - 0.65) * 170
			if fly < 45: ci.draw_line(nock + Vector2(fly, 0), nock + Vector2(17 + fly, 0), Color("e8d9b0"), 1.5, true)
		"coins":
			for k in 3:
				var u := fposmod(t + k / 3.0, 1.0)
				var q := Vector2(11 + k * 5, -22 - 13 * sin(u * PI))
				ci.draw_circle(q, 3.1, INK)
				ci.draw_circle(q, 2.4, Look.GOLD)
				ci.draw_rect(Rect2(q - Vector2(0.8, 0.8), Vector2(1.6, 1.6)), INK)
		"ring":
			for r: float in [25.0, 18.0]:
				var w := t * TAU * (1 if r > 20 else -1) / 4
				var pts := PackedVector2Array()
				for k in 33: pts.append(Vector2(cos(k * TAU / 32) * r, sin(k * TAU / 32) * r * 0.5))
				ci.draw_polyline(pts, Color(tint.lightened(0.2), 0.75), 1.3, true)
				for k in 4: ci.draw_circle(Vector2(cos(w + k * TAU / 4) * r, sin(w + k * TAU / 4) * r * 0.5), 2.2, tint.lightened(0.5))
		"sticks":
			for k in 5:
				var w := -1.57 + (k - 2) * 0.22 + turn * 0.12
				ci.draw_line(Vector2(12, -18), Vector2(12, -18) + Vector2.from_angle(w) * (15 + 3 * sin(t * TAU + k)), Color("d8b878"), 1.5, true)
			Art.poly(ci, [Vector2(8, -21), Vector2(16, -21), Vector2(15, -12), Vector2(9, -12)], Color("8b3b2a"), INK, 1.0)
		"fond":
			for k in 2:
				var u := fposmod(t + k * 0.5, 1.0)
				var q := Vector2(15 + k * 6, -22 - u * 18)
				var c := Color(0.94, 0.42, 0.45, 1 - u)
				ci.draw_circle(q + Vector2(-1.5, 0), 1.9, c)
				ci.draw_circle(q + Vector2(1.5, 0), 1.9, c)
				Art.poly(ci, [q + Vector2(-3.2, 0.8), q + Vector2(3.2, 0.8), q + Vector2(0, 4.6)], c)
		"spear":
			ci.draw_line(Vector2(13, 1), Vector2(13, -52), INK, 3.2, true)
			ci.draw_line(Vector2(13, 1), Vector2(13, -52), WOOD, 1.8, true)
			Art.poly(ci, [Vector2(10.5, -51), Vector2(13, -62), Vector2(15.5, -51)], STEEL, INK, 1.0)
			ci.draw_line(Vector2(13, -50), Vector2(17 + turn * 2, -43), Look.CINNABAR, 2.2, true)
		"sleep": pass

const SKIN := Color("f3d8bc")

## What somebody carries home, by how many loads they have: `over` is the part in front of the body, the rest hangs behind it.
static func burden(ci: CanvasItem, res: String, n: int, over: bool) -> void:
	match res:
		"wood":
			if not over: return
			for k in n + 1:
				var a := Vector2(-19 + k % 2 * 3, -36 - k * 4)
				ci.draw_line(a, a + Vector2(38, -5), INK, 6.4, true)
				ci.draw_line(a, a + Vector2(38, -5), WOOD.lightened(0.07 * k), 4.6, true)
				ci.draw_circle(a + Vector2(38, -5), 2.7, INK)
				ci.draw_circle(a + Vector2(38, -5), 2.0, Color("e3c18c"))
		"rice":
			# A pole over the shoulder with a sack at either end.
			if not over: return
			ci.draw_line(Vector2(-24, -34), Vector2(24, -36), INK, 3.4, true)
			ci.draw_line(Vector2(-24, -34), Vector2(24, -36), WOOD, 2.0, true)
			for s: float in [-1.0, 1.0]:
				ci.draw_line(Vector2(s * 22, -35), Vector2(s * 22, -24), Color("d8c08a"), 1.2, true)
				Art.poly(ci, [Vector2(s * 22 - 3, -24), Vector2(s * 22 + 3, -24), Vector2(s * 22 + 8, -8), Vector2(s * 22 - 8, -8)], Color("d9c38d"), INK, 1.0)
				ci.draw_line(Vector2(s * 22 - 4, -22), Vector2(s * 22 + 4, -22), Look.CINNABAR, 1.6, true)
		_:
			# A basket on the back, with what is in it looking over the rim.
			if over: return
			var x := -15.0
			var cols: Array = {"stone": [Color("9aa39c"), Color("7f8a86")], "ore": [Color("b07a4a"), Color("6c737b")], "herbs": [Color("76b45c"), Color("a7cf7a")], "hide": [Color("9b6a43"), Color("c09566")], "spirit": [Color("7fe0ef"), Color("d8fbff")]}.get(res, [Color("9aa39c"), Color("7f8a86")])
			for k in 2 + n:
				var at := Vector2(x - 7 + k % 3 * 7, -38 - k / 3 * 5)
				ci.draw_circle(at, 4.6, INK)
				ci.draw_circle(at, 3.7, cols[k % 2])
			Art.poly(ci, [Vector2(x - 11, -37), Vector2(x + 11, -37), Vector2(x + 8, -17), Vector2(x - 8, -17)], Color("b98d56"), INK, 1.1)
			for k in 3: ci.draw_line(Vector2(x - 10 + k, -32 + k * 5), Vector2(x + 10 - k, -32 + k * 5), Color("7d5a34"), 1.0, true)

## A boulder or a crystal that comes apart; u from 0 to 1.
static func shards(ci: CanvasItem, kind: String, u: float) -> void:
	var cols := [Color("7fe0ef"), Color("d8fbff"), Color("4aa9d8")] if kind == "crystal" else [Color("a7afa8"), Color("7f8a86"), Color("c3c9c1")]
	for k in 9:
		var way := Vector2.from_angle(-PI * (0.06 + 0.88 * fposmod(k * 0.618, 1.0)))
		var p := Vector2(0, -9) + way * (8 + 30 * u) * (0.6 + 0.5 * fposmod(k * 0.37, 1.0)) + Vector2(0, 34 * u * u)
		var r := (5.2 - k % 3) * (1.0 - u * 0.4)
		var spin := k + u * 5.0
		Art.poly(ci, [p + Vector2.from_angle(spin) * r, p + Vector2.from_angle(spin + 2.0) * r, p + Vector2.from_angle(spin + 4.1) * r * 0.8], Color(cols[k % 3], 1.0 - smoothstep(0.6, 1.0, u)), Color(INK, 1.0 - smoothstep(0.6, 1.0, u)), 0.9)

## Leaves and dust along the ground where a tree has come down; u from 0 to 1.
static func dust(ci: CanvasItem, side: float, u: float) -> void:
	for k in 12:
		var x := side * (6 + k * 5.0)
		var p := Vector2(x + sin(k * 2.4) * 9 * u, -3 - (9 + k % 4 * 6) * sin(u * PI * 0.8))
		ci.draw_circle(Vector2(x, -2 - u * 7), 3.0 + 5.0 * u, Color(0.85, 0.78, 0.6, 0.35 * (1 - u)))
		Art.oval(ci, p, Vector2(2.6, 1.4), Color([Color("6f9a4a"), Color("8fb35c"), Color("c98a3e")][k % 3], 1 - u))
