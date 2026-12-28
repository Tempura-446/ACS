class_name TravelArt
## Whoever is on the road, in motion: walking, riding, rolling, flying on a sword, or carried by crane or roc.
## Drawn around (0, 0) where the shadow touches the ground; `now` is a clock in seconds.
## r: {ride, n (people), left, walk (the master's own journey), robe: [colours]}

const INK := Color("1d1310")
const SKIN := Color("f3d8bc")
const GOLD := Color("e6bf64")
const CRIMSON := Color("a82e24")

static func party(ci: CanvasItem, r: Dictionary, now: float) -> void:
	var face := -1.0 if r.get("left", false) else 1.0
	var robes: Array = r.get("robe", [Color("b83828"), Color("3c6e68"), Color("c9a04e")])
	var glow := Color(1.0, 0.84, 0.40, 0.28) if r.get("walk", false) else Color(0.95, 0.38, 0.24, 0.20)
	ci.draw_circle(Vector2(0, -5), 13.0, glow)
	var n_people: int = r.n
	match r.get("ride", "foot"):
		"horse":
			var cnt := mini(3, n_people)
			for i: int in cnt:
				horse(ci, Vector2(-face * (i * 9.5 - (cnt - 1) * 4.75), (i % 2) * 2.5), face, now + i * 0.21, robes[i % robes.size()] as Color)
		"carriage":
			carriage(ci, face, now, robes[0] as Color)
		"sword":
			var cnt := mini(3, n_people)
			for i: int in cnt:
				flier(ci, Vector2(-face * (i * 9.5 - (cnt - 1) * 4.75), -(i % 2) * 5.0), face, now + i * 0.7, [robes[i % robes.size()]])
		"pair":
			flier(ci, Vector2.ZERO, face, now, robes.slice(0, 2))
		"roc":
			carried(ci, "roc", Vector2.ZERO, face, now)
		"crane":
			for i: int in ceili(mini(4, n_people) / 2.0):
				carried(ci, "crane", Vector2(-face * i * 16.0, -i * 6.0), face, now + i * 0.4)
		_:
			var cnt := mini(3, n_people)
			for i: int in cnt:
				walker(ci, Vector2(-face * (i * 7.2 - (cnt - 1) * 3.6), (i % 2) * 2.0), face, now + i * 0.17, robes[i % robes.size()] as Color)

static func _person(ci: CanvasItem, at: Vector2, face: float, robe: Color, lean := 0.0, blow := 0.0) -> void:
	var top := at + Vector2(face * lean, -9.2)
	var trail_l := blow if face > 0.0 else 0.0
	var trail_r := blow if face < 0.0 else 0.0
	# Fluttering silk waist ribbon when moving swiftly (riding / flying).
	if blow > 0.8:
		var w0 := at + Vector2(-face * 1.4, -4.8)
		var w1 := w0 + Vector2(-face * (2.5 + blow * 1.3), -0.6 + sin(blow * 2.4) * 1.1)
		var w2 := w1 + Vector2(-face * (2.2 + blow * 0.8), 1.4 - sin(blow * 2.4) * 0.9)
		ci.draw_polyline(PackedVector2Array([w0, w1, w2]), robe.lightened(0.35), 1.3, true)
	# Layered flowing cultivator robe & bright inner cross-collar lapel.
	Art.poly(ci, [at + Vector2(-3.2 - trail_l, 0.2), at + Vector2(3.2 + trail_r, 0.2), top + Vector2(2.1, 0), top + Vector2(-2.1, 0)], robe, INK, 0.85)
	Art.poly(ci, [top + Vector2(-face * 0.8, 0.2), top + Vector2(face * 1.4, 0.2), at + Vector2(face * 0.6, -4.4)], robe.lightened(0.38), Color(0, 0, 0, 0), 0.0)
	# Waist sash with golden clasp.
	ci.draw_line(at + Vector2(-2.3, -4.5), at + Vector2(2.3, -4.5), robe.darkened(0.35), 1.7, true)
	ci.draw_line(at + Vector2(-2.1, -4.5), at + Vector2(2.1, -4.5), GOLD, 0.85, true)
	# Head, warm face, dark hair topknot & tiny jade hairpin glint.
	var head := top + Vector2(face * 0.35, -2.5)
	ci.draw_circle(head, 3.0, INK)
	ci.draw_circle(head + Vector2(face * 0.55, 0.45), 2.05, SKIN)
	ci.draw_circle(head + Vector2(-face * 0.55, -2.8), 1.25, INK)
	ci.draw_line(head + Vector2(-face * 1.6, -2.8), head + Vector2(face * 0.6, -2.8), Color("9fe3cf"), 0.8, true)

static func walker(ci: CanvasItem, at: Vector2, face: float, now: float, robe: Color) -> void:
	var s := sin(now * 9.0)
	Art.oval(ci, at + Vector2(0, 1.0), Vector2(4.8, 1.7), Color(0, 0, 0, 0.30))
	for k: float in [-1.0, 1.0]:
		ci.draw_line(at + Vector2(k * 0.8, -3.0), at + Vector2(k * s * 2.7, 0.7), INK, 1.75, true)
	_person(ci, at + Vector2(0, -2.0 - absf(s) * 1.15), face, robe, 0.35, 0.4)
	# Bamboo shoulder staff with tied cloth pack & slung golden gourd.
	var hand := at + Vector2(-face * 1.6, -9.8 - absf(s) * 1.0)
	var back_end := hand + Vector2(-face * 5.2, -2.6)
	ci.draw_line(hand + Vector2(face * 3.4, 2.8), back_end, INK, 1.9, true)
	ci.draw_line(hand + Vector2(face * 3.4, 2.8), back_end, Color("8a663b"), 1.05, true)
	var pack := back_end + Vector2(face * 0.8, 1.8)
	ci.draw_circle(pack, 2.35, INK)
	ci.draw_circle(pack, 1.75, Color("d4be92"))
	ci.draw_circle(pack + Vector2(-face * 0.4, -0.4), 0.75, Color("ece0be"))
	# Small medicine/wine gourd hanging off the end.
	var gourd := back_end + Vector2(-face * 0.4, 2.2)
	ci.draw_circle(gourd, 1.15, Color("d4983a"))

static func horse(ci: CanvasItem, at: Vector2, face: float, now: float, robe: Color, rider := true) -> void:
	var t := now * 11.0
	var up := -absf(sin(t * 0.5)) * 1.85
	var bay := int(roundf(at.y)) % 2 == 0
	var hide := Color("885130") if bay else Color("543828")
	var belly := hide.lightened(0.22)
	var mane := Color("241812")
	Art.oval(ci, at + Vector2(0, 1.0), Vector2(8.6, 2.1), Color(0, 0, 0, 0.32))
	# Layered warm dust puffs kicked up behind the hooves.
	for k in 3:
		var u := fposmod(now * 1.7 + k / 3.0, 1.0)
		ci.draw_circle(at + Vector2(-face * (6.2 + u * 9.5), -0.5 - u * 3.2), 1.3 + u * 2.0, Color(0.86, 0.77, 0.59, 0.44 * (1.0 - u)))
	# Four articulated legs (far pair shaded darker behind body, near pair bright).
	var roots: Array = [-4.8, -3.5, 3.3, 4.6]
	var phases: Array = [0.0, 0.75, 2.4, 3.15]
	for k in 4:
		var root := at + Vector2(face * (roots[k] as float), -5.0 + up)
		var a := sin(t + (phases[k] as float)) * 0.85
		var knee := root + Vector2(sin(a) * 2.7, 2.6)
		var hoof := knee + Vector2(sin(a - face * 0.6) * 2.6, 2.7)
		var lcol: Color = hide.darkened(0.22 if k % 2 == 0 else 0.0)
		ci.draw_polyline(PackedVector2Array([root, knee, hoof]), INK, 2.5, true)
		ci.draw_polyline(PackedVector2Array([root, knee, hoof]), lcol, 1.35, true)
		ci.draw_circle(hoof, 0.9, INK)
	var body := at + Vector2(0, -7.2 + up)
	var wave := sin(t * 0.85) * 1.7
	# Flowing horse tail.
	ci.draw_polyline(PackedVector2Array([body + Vector2(-face * 6.0, -1.2), body + Vector2(-face * 9.4, -1.5 + wave), body + Vector2(-face * 12.6, 1.2 + wave)]), INK, 2.5, true)
	ci.draw_polyline(PackedVector2Array([body + Vector2(-face * 6.2, -1.1), body + Vector2(-face * 9.2, -1.3 + wave), body + Vector2(-face * 12.0, 1.0 + wave)]), mane.lightened(0.14), 1.2, true)
	# Muscular barrel & highlight.
	Art.oval(ci, body, Vector2(7.5, 3.8), INK)
	Art.oval(ci, body, Vector2(6.6, 3.0), hide)
	Art.oval(ci, body + Vector2(0, -0.9), Vector2(5.0, 1.4), belly)
	# Brocade saddlecloth & gilded trim when ridden.
	if rider:
		Art.poly(ci, [body + Vector2(-face * 3.2, -3.0), body + Vector2(face * 2.6, -3.0), body + Vector2(face * 2.2, 0.4), body + Vector2(-face * 2.8, 0.4)], CRIMSON, GOLD, 0.85)
	# Arched neck, sculpted head, flowing mane, bridle & reins.
	var nod := sin(t * 0.5) * 0.9
	Art.poly(ci, [body + Vector2(face * 3.4, -2.3), body + Vector2(face * 6.6, 0.4), body + Vector2(face * 9.6, -5.8 + nod), body + Vector2(face * 7.2, -7.6 + nod)], hide, INK, 0.85)
	Art.poly(ci, [body + Vector2(face * 7.0, -8.0 + nod), body + Vector2(face * 8.8, -8.6 + nod), body + Vector2(face * 12.6, -4.6 + nod), body + Vector2(face * 11.1, -3.5 + nod)], hide, INK, 0.85)
	# Perked ear & dark mane crest.
	Art.poly(ci, [body + Vector2(face * 7.4, -8.2 + nod), body + Vector2(face * 8.2, -10.2 + nod), body + Vector2(face * 9.0, -8.3 + nod)], hide, INK, 0.7)
	ci.draw_polyline(PackedVector2Array([body + Vector2(face * 7.1, -8.4 + nod), body + Vector2(face * 4.6, -5.2), body + Vector2(face * 2.6, -2.5)]), mane, 2.0, true)
	# Gold bridle cheek & rein to rider.
	var muzzle := body + Vector2(face * 11.2, -4.6 + nod)
	ci.draw_line(muzzle, body + Vector2(face * 8.2, -7.2 + nod), GOLD, 0.8, true)
	if rider:
		ci.draw_line(muzzle, body + Vector2(face * 1.4, -6.2), Color("4f2b1c"), 0.85, true)
		_person(ci, body + Vector2(-face * 0.4, -1.8), face, robe, 1.3, 2.0)

static func carriage(ci: CanvasItem, face: float, now: float, robe: Color) -> void:
	horse(ci, Vector2(face * 10.5, 0.0), face, now, robe, false)
	var jolt := sin(now * 13.0) * 0.42
	var c := Vector2(-face * 6.2, -5.2 + jolt)
	Art.oval(ci, Vector2(-face * 6.2, 1.1), Vector2(10.2, 2.3), Color(0, 0, 0, 0.32))
	# Harness shaft linking horse to carriage chassis.
	ci.draw_line(c + Vector2(face * 6.4, -0.4), Vector2(face * 11.4, -7.2), INK, 2.2, true)
	ci.draw_line(c + Vector2(face * 6.4, -0.4), Vector2(face * 11.4, -7.2), Color("7b5230"), 1.2, true)
	# Recessed dark undercarriage beam & crimson-lacquer cabin box with gold trim.
	Art.poly(ci, [c + Vector2(-8.2, 0.6), c + Vector2(8.2, 0.6), c + Vector2(7.8, -1.2), c + Vector2(-7.8, -1.2)], Color("4b2a1a"), INK, 0.8)
	Art.poly(ci, [c + Vector2(-7.6, -0.6), c + Vector2(7.6, -0.6), c + Vector2(7.0, -9.4), c + Vector2(-7.0, -9.4)], Color("822b21"), INK, 0.95)
	ci.draw_line(c + Vector2(-7.2, -1.6), c + Vector2(7.2, -1.6), GOLD, 0.85, true)
	# Warm glowing lattice window (花格窗).
	Art.poly(ci, [c + Vector2(-3.2, -2.0), c + Vector2(3.2, -2.0), c + Vector2(3.2, -8.0), c + Vector2(-3.2, -8.0)], Color("f7d472"), INK, 0.75)
	for wx: float in [-1.1, 1.1]:
		ci.draw_line(c + Vector2(wx, -2.0), c + Vector2(wx, -8.0), Color("7a4422"), 0.7, true)
	ci.draw_line(c + Vector2(-3.2, -5.0), c + Vector2(3.2, -5.0), Color("7a4422"), 0.7, true)
	# Sweeping upturned teal-jade canopy roof with tile ribs & golden ridge finial.
	Art.poly(ci, [c + Vector2(-11.2, -9.6), c + Vector2(-8.6, -8.4), c + Vector2(8.6, -8.4), c + Vector2(11.2, -9.6), c + Vector2(5.2, -13.6), c + Vector2(-5.2, -13.6)], Color("286b6d"), INK, 0.95)
	for rx: float in [-3.4, 0.0, 3.4]:
		ci.draw_line(c + Vector2(rx * 0.85, -13.3), c + Vector2(rx * 1.45, -8.6), Color("4ea09b", 0.65), 0.75, true)
	ci.draw_line(c + Vector2(-5.4, -13.6), c + Vector2(5.4, -13.6), GOLD, 1.3, true)
	ci.draw_circle(c + Vector2(0, -14.5), 1.3, GOLD)
	ci.draw_line(c + Vector2(-9.2, -8.8), c + Vector2(9.2, -8.8), GOLD, 0.9, true)
	# Dual swaying red palace lanterns under the canopy eaves.
	for side: float in [-1.0, 1.0]:
		var swing := sin(now * 6.0 + side) * 0.75
		var lp := c + Vector2(side * 9.0 + swing, -6.4)
		ci.draw_line(c + Vector2(side * 9.2, -8.6), lp + Vector2(0, -1.2), INK, 0.8, true)
		ci.draw_circle(lp, 3.0, Color("ffbe55", 0.28))
		Art.oval(ci, lp, Vector2(1.4, 1.8), Color("d93d28"))
		ci.draw_circle(lp + Vector2(-0.2, -0.3), 0.55, Color("ffbe55"))
	# Spinning spoked wooden carriage wheels with brass hubs.
	for wx: float in [-4.8, 4.8]:
		var hub := Vector2(c.x + wx, -2.5)
		ci.draw_circle(hub, 4.2, INK)
		ci.draw_circle(hub, 3.1, Color("b88b52"))
		ci.draw_circle(hub, 2.3, Color("3c2416"))
		for k in 6:
			var ang := face * now * 9.0 + k * TAU / 6.0
			ci.draw_line(hub, hub + Vector2.from_angle(ang) * 3.1, Color("c99e63"), 0.8, true)
		ci.draw_circle(hub, 1.15, GOLD)

## One blade in the air, with one or two people on it. The shadow stays on the ground.
static func flier(ci: CanvasItem, at: Vector2, face: float, now: float, robes: Array) -> void:
	Art.oval(ci, at + Vector2(0, 2.0), Vector2(6.5, 1.9), Color(0, 0, 0, 0.22))
	var c := at + Vector2(0, -12.5 + sin(now * 2.6) * 1.6)
	var tilt := face * (0.10 + sin(now * 1.7) * 0.05)
	streaks(ci, c, face, now, 1.0)
	blade(ci, c, face, tilt, 12.5)
	var n := robes.size()
	for i in n:
		var x := -face * (i * 6.6 - (n - 1) * 3.3)
		_person(ci, c + Vector2(x, x * tan(tilt) - 0.8), face, robes[i] as Color, 1.1, 2.6 + sin(now * 8.0 + i) * 1.1)

## The luminous Qi wind and starlight motes a flying blade leaves behind.
static func streaks(ci: CanvasItem, c: Vector2, face: float, now: float, size: float) -> void:
	# Soft jade-cyan Qi wake band.
	ci.draw_line(c + Vector2(-face * 5.0, 0.0) * size, c + Vector2(-face * 24.0, 1.2) * size, Color(0.55, 0.92, 0.96, 0.22), 5.0 * size, true)
	var y_offs: Array = [-3.6, 0.5, 2.9, -6.8]
	for k in 4:
		var u := fposmod(now * 1.5 + k * 0.27, 1.0)
		var from := c + Vector2(-face * (8.0 + u * 16.0), (y_offs[k] as float) + sin(now * 4.0 + k) * 0.6) * size
		var to := from + Vector2(-face * (4.5 + 5.5 * u), 0.5) * size
		ci.draw_line(from, to, Color(0.76, 0.97, 1.0, 0.78 * (1.0 - u)), 1.25 * size, true)
		if k % 2 == 0:
			ci.draw_circle(from, 1.1 * size * (1.0 - u), Color(0.92, 1.0, 0.98, 0.8 * (1.0 - u)))

static func blade(ci: CanvasItem, c: Vector2, face: float, tilt: float, long: float) -> void:
	var on := Vector2(face, 0.0).rotated(tilt)
	var up := on.orthogonal() * face
	var k := long / 12.0
	# Dual-layer celestial Qi aura around the spirit sword.
	ci.draw_line(c - on * long * 1.05, c + on * long * 1.15, Color(0.42, 0.88, 0.96, 0.24), 8.2 * k, true)
	ci.draw_line(c - on * long * 0.85, c + on * long * 1.05, Color(0.75, 0.98, 1.0, 0.38), 4.2 * k, true)
	# Tapered silver-jade sword blade with upper bright bevel and fuller ridge.
	Art.poly(ci, [
		c - on * long * 0.55 + up * 1.8 * k,
		c + on * long * 0.74 + up * 1.45 * k,
		c + on * long * 1.15,
		c + on * long * 0.74 - up * 1.45 * k,
		c - on * long * 0.55 - up * 1.8 * k,
	], Color("dff5f8"), INK, 0.85 * k)
	Art.poly(ci, [
		c - on * long * 0.52,
		c + on * long * 1.05,
		c + on * long * 0.72 - up * 1.2 * k,
		c - on * long * 0.52 - up * 1.4 * k,
	], Color("a9d5de", 0.75), Color(0, 0, 0, 0), 0.0)
	ci.draw_line(c - on * long * 0.5, c + on * long * 1.0, Color("ffffff", 0.85), 0.75 * k, true)
	# Ornate gilded lotus crossguard (剑格), wrapped hilt, golden pommel, and twin crimson tassels (剑穗).
	ci.draw_line(c - on * long * 0.58 + up * 3.8 * k, c - on * long * 0.58 - up * 3.8 * k, INK, 3.0 * k, true)
	ci.draw_line(c - on * long * 0.58 + up * 3.6 * k, c - on * long * 0.58 - up * 3.6 * k, GOLD, 1.85 * k, true)
	ci.draw_line(c - on * long * 0.62, c - on * long * 1.00, Color("4a2818"), 2.3 * k, true)
	ci.draw_circle(c - on * long * 1.02, 1.35 * k, GOLD)
	ci.draw_line(c - on * long * 1.04, c - on * long * 1.42 - up * 1.7 * k, Look.CINNABAR, 1.35 * k, true)
	ci.draw_line(c - on * long * 1.04, c - on * long * 1.34 - up * 0.5 * k, Color("e86442"), 0.95 * k, true)

## A great bird, seen from the side: `flap` from -1 (wings down) to 1 (wings up), `long` half its length. On the ground its wings are folded.
static func bird(ci: CanvasItem, kind: String, c: Vector2, face: float, flap: float, long: float, down := false) -> void:
	var k := long / 30.0
	var roc := kind == "roc"
	var body := Color("c17f3a") if roc else Color("f6f4ec")
	var dark := Color("663a1a") if roc else Color("282e36")
	var pale := Color("f0ca7c") if roc else Color("dfe7e5")
	var at := func(x: float, y: float) -> Vector2: return c + Vector2(x * face, y) * k
	var line := maxf(0.8, 1.1 * k)
	# Legs / talons (standing perched vs tucked in flight).
	var leg_col: Color = Color("daa63e") if roc else dark
	if down:
		for s: float in [-3.2, 4.2]:
			if roc:
				Art.oval(ci, at.call(s, 9.2), Vector2(3.8, 5.8) * k, body.darkened(0.14))
			ci.draw_line(at.call(s, 6.0), at.call(s + 1.0, 20.0), INK, 2.6 * k, true)
			ci.draw_line(at.call(s, 6.0), at.call(s + 1.0, 20.0), leg_col, 1.7 * k, true)
			ci.draw_line(at.call(s + 1.0, 20.0), at.call(s + 6.4, 20.6), INK, 2.3 * k, true)
			ci.draw_line(at.call(s + 1.0, 20.0), at.call(s + 6.4, 20.6), leg_col, 1.45 * k, true)
			if roc:
				ci.draw_line(at.call(s + 1.0, 20.0), at.call(s - 2.6, 20.8), leg_col, 1.3 * k, true)
	else:
		for s: float in [1.5, 4.2]:
			ci.draw_line(at.call(-14.0, s), at.call(-33.5, s + 3.0), INK, 2.3 * k, true)
			ci.draw_line(at.call(-14.0, s), at.call(-33.5, s + 3.0), leg_col, 1.45 * k, true)
	# Far wing behind the body.
	if not down:
		_wing(ci, at, flap * 0.85, 0.82, body.darkened(0.22), dark.darkened(0.15), pale.darkened(0.22), line, roc, k)
	# Layered fanned tail feathers.
	var tail_n := 5 if roc else 4
	for i in tail_n:
		var spread := (i - (tail_n - 1) * 0.5) * 3.2
		var tlen := 30.0 + (2 - absi(i - 2)) * 3.0 if roc else 29.0 + (i % 2) * 3.5
		var tcol: Color = (Color("d9a342") if i % 2 == 1 else dark) if roc else (dark if i % 2 == 0 else body)
		Art.poly(ci, [at.call(-13.5, -2.5), at.call(-13.5, 3.0), at.call(-tlen, 1.5 - spread), at.call(-tlen - 1.5, -1.5 - spread)], tcol, INK, line * 0.68)
	# Sculpted body with belly shade & chest highlight.
	Art.oval(ci, at.call(0, 0), Vector2(18.4, 8.8) * k, INK)
	Art.oval(ci, at.call(0, 0), Vector2(17.3, 7.8) * k, body)
	Art.oval(ci, at.call(1.5, -2.8), Vector2(12.0, 3.6) * k, body.lightened(0.16))
	Art.oval(ci, at.call(1.0, 3.4), Vector2(13.2, 3.8) * k, pale)
	# Graceful curved neck & head.
	var bend: Vector2 = at.call(20.0, -9.5 if down else -4.0)
	var head: Vector2 = at.call(23.0, -21.5) if down else at.call(33.5, -8.0)
	ci.draw_polyline(PackedVector2Array([at.call(12.0, -2.0), bend, head]), INK, (9.4 if roc else 6.4) * k, true)
	ci.draw_polyline(PackedVector2Array([at.call(12.0, -2.0), bend, head]), body if roc else dark, (7.4 if roc else 4.4) * k, true)
	if not roc:
		# Snowy white neck highlight streak on the cloud crane.
		ci.draw_polyline(PackedVector2Array([at.call(13.0, -3.2), bend + Vector2(-0.8 * face, -0.8) * k, head + Vector2(-1.2 * face, 1.0) * k]), body, 2.2 * k, true)
	ci.draw_circle(head, (6.4 if roc else 4.7) * k, INK)
	ci.draw_circle(head, (5.4 if roc else 3.9) * k, body)
	if roc:
		# Hooked imperial golden beak, fierce brow & sweeping golden crown plumes.
		Art.poly(ci, [
			head + Vector2(3.0 * face, -3.5) * k,
			head + Vector2(10.5 * face, -1.6) * k,
			head + Vector2(13.0 * face, 2.2) * k,
			head + Vector2(11.6 * face, 6.2) * k,
			head + Vector2(8.6 * face, 2.6) * k,
			head + Vector2(3.0 * face, 3.0) * k,
		], Color("ebba4c"), INK, line * 0.72)
		ci.draw_line(head + Vector2(-1.2 * face, -3.3) * k, head + Vector2(4.2 * face, -1.7) * k, INK, 1.55 * k, true)
		for i in 3:
			var p0: Vector2 = head + Vector2(-2.0 * face, -4.0) * k
			var p1: Vector2 = head + Vector2((-10.0 - i * 2.4) * face, -8.5 + i * 3.5) * k
			ci.draw_line(p0, p1, INK, 2.7 * k, true)
			ci.draw_line(p0, p1, GOLD, 1.65 * k, true)
	else:
		# Sleek crane beak & iconic cinnabar red crown (丹顶).
		Art.poly(ci, [head + Vector2(3.0 * face, -1.7) * k, head + Vector2(15.6 * face, 1.3) * k, head + Vector2(3.0 * face, 2.3) * k], Color("e6b852"), INK, line * 0.7)
		Art.oval(ci, head + Vector2(0.0, -3.1) * k, Vector2(3.4, 1.9) * k, Look.CINNABAR)
		ci.draw_circle(head + Vector2(-0.5 * face, -3.4) * k, 0.8 * k, Color("ff8c66", 0.7))
	# Crisp eye with bright catchlight.
	ci.draw_circle(head + Vector2(1.7 * face, -0.8) * k, 1.1 * k, INK)
	if k >= 0.8:
		ci.draw_circle(head + Vector2(1.9 * face, -1.1) * k, 0.4 * k, Color("fff8e0"))
	_cabin(ci, at, k, roc, line)
	# Folded layered wing feathers along the flank when perched.
	if down:
		for i in 5: _feather(ci, at, Vector2(-4.0 - i * 1.5, 4.0 - i * 1.9), Vector2(-1.0, 0.10), 23.5, 2.5, dark, line, k >= 0.8)
		for i in 5: _feather(ci, at, Vector2(4.0 - i, 4.4 - i * 2.1), Vector2(-1.0, 0.14).normalized(), 17.5, 2.35, body.darkened(0.08), line * 0.8, k >= 0.8)
		for i in 4: _feather(ci, at, Vector2(9.0 - i, 3.6 - i * 2.2), Vector2(-1.0, 0.20).normalized(), 10.5, 2.2, pale, line * 0.55, false)

## Where the riders sit, out of the wind 轿厢: a flying pavilion on the roc, a curtained cloud-palanquin on the crane.
static func _cabin(ci: CanvasItem, at: Callable, k: float, roc: bool, line: float) -> void:
	var a := -16.5 if roc else -8.2
	var b := 12.5 if roc else 8.2
	var top := -23.5 if roc else -20.5
	var wall := Color("9e3426") if roc else Color("8b5632")
	# Leather & brass girth straps gripping the bird's body.
	for sx: float in [a + 4.2, b - 4.2]:
		ci.draw_line(at.call(sx, -6.0), at.call(sx, 7.2), INK, 2.5 * k, true)
		ci.draw_line(at.call(sx, -6.0), at.call(sx, 7.2), Color("68301e"), 1.5 * k, true)
		if k >= 0.7:
			ci.draw_circle(at.call(sx, 0.5), 1.0 * k, GOLD)
	# Timber platform deck & carved lower veranda skirt.
	Art.poly(ci, [at.call(a - 2.4, -8.2), at.call(b + 2.4, -8.2), at.call(b + 0.4, -4.4), at.call(a - 0.4, -4.4)], Color("6b3920"), INK, line * 0.72)
	ci.draw_line(at.call(a - 2.0, -7.8), at.call(b + 2.0, -7.8), GOLD, 0.85 * k, true)
	# Cabin walls.
	Art.poly(ci, [at.call(a, top), at.call(b, top), at.call(b, -8.2), at.call(a, -8.2)], wall, INK, line * 0.72)
	# Glowing lattice windows (roc) or parted crimson silk curtains (crane).
	var n := 4 if roc else 1
	var wide := (b - a) / float(n)
	for i in n:
		var x := a + wide * i + wide * 0.16
		var e := x + wide * 0.68
		Art.poly(ci, [at.call(x, top + 3.0), at.call(e, top + 3.0), at.call(e, -10.5), at.call(x, -10.5)], Color("ffe094") if roc else Color("c94232"), Color("5a281a"), line * 0.62)
		if roc:
			ci.draw_line(at.call((x + e) * 0.5, top + 3.0), at.call((x + e) * 0.5, -10.5), Color("8a4a26"), 0.75 * k, true)
			ci.draw_line(at.call(x, (top - 7.5) * 0.5), at.call(e, (top - 7.5) * 0.5), Color("8a4a26"), 0.75 * k, true)
		else:
			for q in 3:
				ci.draw_line(at.call(x + 2.2 + q * 2.8, top + 3.5), at.call(x + 2.0 + q * 2.8, -11.0), Color("8d261e"), 0.8 * k, true)
			# Gold silk curtain valance across the top.
			ci.draw_line(at.call(x, top + 3.5), at.call(e, top + 3.5), GOLD, 1.1 * k, true)
	# Gilded corner pillars.
	for x: float in [a, b]:
		ci.draw_line(at.call(x, top), at.call(x, -8.2), GOLD, 1.2 * k, true)
	# Upturned xianxia glazed roof with tile ribs, gilded ridge & lotus pearl finial.
	var h := 9.6 if roc else 7.4
	var tile := Color("276b64") if roc else Color("304f70")
	Art.poly(ci, [
		at.call(a - 6.6, top - 2.0),
		at.call(a - 1.2, top - 2.8),
		at.call(a + 4.0, top - h),
		at.call(b - 4.0, top - h),
		at.call(b + 1.2, top - 2.8),
		at.call(b + 6.6, top - 2.0),
		at.call(b + 1.2, top + 1.0),
		at.call(a - 1.2, top + 1.0),
	], tile, INK, line * 0.82)
	var ribs := 7 if roc else 4
	for i in ribs:
		var u := (i + 0.5) / float(ribs)
		ci.draw_line(at.call(lerpf(a + 4.0, b - 4.0, u), top - h + 0.8), at.call(lerpf(a - 1.0, b + 1.0, u), top), tile.lightened(0.24), 0.85 * k, true)
	ci.draw_line(at.call(a + 3.8, top - h), at.call(b - 3.8, top - h), GOLD, 2.0 * k, true)
	# Central gilded ridge pearl finial (宝珠).
	var pearl: Vector2 = at.call((a + b) * 0.5, top - h - 2.0)
	ci.draw_circle(pearl, 1.9 * k, INK)
	ci.draw_circle(pearl, 1.3 * k, GOLD)
	# Warm glowing hanging lanterns beneath the upturned eaves.
	var lan_xs: Array = [a - 5.4, b + 5.4] if roc else [b + 5.2]
	for lx: float in lan_xs:
		ci.draw_line(at.call(lx, top - 1.4), at.call(lx, top + 2.8), Color("5c2a1c"), 0.75 * k, true)
		var lp: Vector2 = at.call(lx, top + 5.2)
		ci.draw_circle(lp, 4.2 * k, Color("ffbe55", 0.28))
		Art.oval(ci, lp, Vector2(2.0, 2.6) * k, INK)
		Art.oval(ci, lp, Vector2(1.5, 2.1) * k, Color("e04528"))
		ci.draw_circle(lp + Vector2(0, -0.4) * k, 0.65 * k, Color("ffd275"))

## The near wing goes over the cabin's wall, so it is drawn by itself after it.
static func near_wing(ci: CanvasItem, kind: String, c: Vector2, face: float, flap: float, long: float) -> void:
	var k := long / 30.0
	var roc := kind == "roc"
	_wing(ci, func(x: float, y: float) -> Vector2: return c + Vector2(x * face, y) * k, flap, 1.0, Color("c17f3a") if roc else Color("f6f4ec"), Color("663a1a") if roc else Color("282e36"), Color("f0ca7c") if roc else Color("dfe7e5"), maxf(0.8, 1.1 * k), roc, k)

static func _wing(ci: CanvasItem, at: Callable, flap: float, size: float, body: Color, dark: Color, pale: Color, line: float, roc := false, k := 1.0) -> void:
	# The leading edge is a bow from the shoulder over the wrist to the tip; every feather hangs from it, so the wing folds like a fan.
	var root := Vector2(9, -2)
	var wrist := root + Vector2(4 - 5 * absf(flap), -24 * flap - 3) * size
	var tip := root + Vector2(-15, -47 * flap + 3 * (1 - absf(flap))) * size
	var edge := PackedVector2Array()
	for i in 13:
		var u := i / 12.0
		edge.append(root * (1 - u) * (1 - u) + wrist * 2 * u * (1 - u) + tip * u * u)
	var on := func(u: float) -> Vector2: return edge[clampi(roundi(u * 12), 0, 12)]
	var quills := k >= 0.85
	for i in range(12, -1, -1):
		var u := i / 12.0
		var way := Vector2(-1, 0.42 - 0.75 * flap * u * u).normalized()
		_feather(ci, at, on.call(u), way, lerpf(17, 27, u) * size, 3.1 * size, dark if u > 0.45 else body.darkened(0.16), line, quills)
	for i in range(11, -1, -1):
		var u := i / 12.0
		_feather(ci, at, on.call(u), Vector2(-1, 0.5 - 0.6 * flap * u).normalized(), lerpf(12, 15, u) * size, 2.9 * size, body, line * 0.8, quills)
	for i in range(10, -1, -1):
		var u := i / 12.0
		_feather(ci, at, on.call(u), Vector2(-1, 0.6 - 0.5 * flap * u).normalized(), 7.5 * size, 2.6 * size, pale, 0.0, false)
	var pts := PackedVector2Array()
	for p: Vector2 in edge: pts.append(at.call(p.x, p.y))
	ci.draw_polyline(pts, INK, line * 4.6 * size, true)
	ci.draw_polyline(pts, Color("e6b95c") if roc else body.lightened(0.12), line * 2.9 * size, true)

static func _feather(ci: CanvasItem, at: Callable, from: Vector2, way: Vector2, long: float, wide: float, col: Color, line: float, quill := false) -> void:
	var side := way.orthogonal() * wide
	var pts := []
	for q: Array in [[0.0, 0.7], [0.75, 1.0], [0.95, 0.55], [1.0, 0.0], [0.95, -0.55], [0.75, -1.0], [0.0, -0.7]]:
		var p: Vector2 = from + way * long * (q[0] as float) + side * (q[1] as float)
		pts.append(at.call(p.x, p.y))
	Art.poly(ci, pts, col, INK if line > 0 else Color(col, 0), maxf(line, 0.1) * 0.6)
	if quill:
		var q0: Vector2 = at.call(from.x, from.y)
		var q1: Vector2 = at.call((from + way * long * 0.84).x, (from + way * long * 0.84).y)
		ci.draw_line(q0, q1, col.lightened(0.24), maxf(0.5, line * 0.35), true)

## A bird with its cabin on the wide map.
static func carried(ci: CanvasItem, kind: String, at: Vector2, face: float, now: float) -> void:
	var roc := kind == "roc"
	var long := 17.5 if roc else 12.5
	Art.oval(ci, at + Vector2(0, 3.0), Vector2(long * 0.6, 2.2), Color(0, 0, 0, 0.22))
	var c := at + Vector2(0, -15.0 + sin(now * 3.0) * 1.8)
	var flap := sin(now * (5.0 if roc else 7.0))
	bird(ci, kind, c, face, flap, long)
	near_wing(ci, kind, c, face, flap, long)

## The relay station pennant beside a place on the wide map.
static func post(ci: CanvasItem, now: float) -> void:
	var at := Vector2(-15, 3)
	# Miniature stone base & lacquered mast with golden finial.
	Art.oval(ci, at + Vector2(0, 0.5), Vector2(3.0, 1.2), Color("7a766a"))
	ci.draw_line(at, at + Vector2(0, -18.0), INK, 2.5, true)
	ci.draw_line(at, at + Vector2(0, -18.0), Color("7a2c1e"), 1.4, true)
	ci.draw_circle(at + Vector2(0, -19.0), 1.5, INK)
	ci.draw_circle(at + Vector2(0, -19.0), 1.0, GOLD)
	# Fluttering swallowtail crimson silk relay pennant.
	var w := sin(now * 3.2) * 1.25
	Art.poly(ci, [at + Vector2(0, -17.5), at + Vector2(-11.0, -16.5 + w), at + Vector2(-8.2, -13.2 + w * 0.85), at + Vector2(-11.0, -9.8 + w), at + Vector2(0, -10.2)], CRIMSON, GOLD, 0.85)
	ci.draw_line(at + Vector2(-1.2, -14.0), at + Vector2(-7.8, -13.5 + w * 0.8), Color("f6d984", 0.85), 0.85, true)
	# Tiny glowing amber signal lantern tucked beneath the banner.
	var lp := at + Vector2(-2.6, -7.8)
	ci.draw_circle(lp, 3.0, Color("ffbe55", 0.30))
	ci.draw_circle(lp, 1.4, Color("e34629"))
	ci.draw_circle(lp + Vector2(-0.3, -0.3), 0.55, Color("ffe08c"))

