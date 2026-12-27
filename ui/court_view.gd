class_name CourtView
## The great hall 宗门大殿 (0.21.1 + 0.26.0 Ways of a Sect 道统): the sect's grandest landmark,
## outside and inside, dressed according to `Studio.way` (all 12 beliefs plus `dark` demonic sect,
## falling back to classic imperial vermilion-and-gold when `Studio.way` is empty).
## Pictures named `buildings/great...` take its place when present.

## Per-way palette: carpet, trim, lacquer, marble, plaque, lantern, flame, flame_core, sky, mtn.
const WAYS := {
	"": {
		"carpet": Color("9c2920"), "trim": Color("e6bc5a"), "lacquer": Color("76241b"),
		"marble": Color("dbd3be"), "plaque": Color("6e1914"), "lantern": Color("d9432b"),
		"flame": Color("ff9e38"), "flame_core": Color("ffe58a"), "sky": Color("243440"), "mtn": Color("3d7d74"),
	},
	"sword": {
		"carpet": Color("2c4057"), "trim": Color("d8e4ef"), "lacquer": Color("324252"),
		"marble": Color("d5dce2"), "plaque": Color("1f2c3a"), "lantern": Color("72a8d8"),
		"flame": Color("82d4ff"), "flame_core": Color("eef9ff"), "sky": Color("1b2a3c"), "mtn": Color("547594"),
	},
	"mercy": {
		"carpet": Color("2f6b56"), "trim": Color("e2c474"), "lacquer": Color("395c4d"),
		"marble": Color("dce5dc"), "plaque": Color("204d3e"), "lantern": Color("6ec295"),
		"flame": Color("7ee0a8"), "flame_core": Color("ecfff2"), "sky": Color("203c36"), "mtn": Color("56a382"),
	},
	"kin": {
		"carpet": Color("365c34"), "trim": Color("e5b85c"), "lacquer": Color("543924"),
		"marble": Color("cdc6b0"), "plaque": Color("2a4224"), "lantern": Color("d98c32"),
		"flame": Color("f0a83e"), "flame_core": Color("fff0b8"), "sky": Color("223624"), "mtn": Color("4f8a48"),
	},
	"incense": {
		"carpet": Color("b84422"), "trim": Color("f6cc56"), "lacquer": Color("8a2b1c"),
		"marble": Color("e6dec8"), "plaque": Color("8a2216"), "lantern": Color("f08a2b"),
		"flame": Color("ffbe44"), "flame_core": Color("fff6cc"), "sky": Color("3d241c"), "mtn": Color("b87e3c"),
	},
	"silence": {
		"carpet": Color("44565a"), "trim": Color("c7d4d2"), "lacquer": Color("3b4446"),
		"marble": Color("d4d9d6"), "plaque": Color("263033"), "lantern": Color("a8bfb8"),
		"flame": Color("a8d2dc"), "flame_core": Color("eef8fa"), "sky": Color("283336"), "mtn": Color("617578"),
	},
	"hearth": {
		"carpet": Color("b53a28"), "trim": Color("f2c35c"), "lacquer": Color("8c2d20"),
		"marble": Color("e3d6c0"), "plaque": Color("822218"), "lantern": Color("e84a32"),
		"flame": Color("ffa442"), "flame_core": Color("ffebb0"), "sky": Color("3b2220"), "mtn": Color("8f5542"),
	},
	"coin": {
		"carpet": Color("204d52"), "trim": Color("f5ca56"), "lacquer": Color("633b1f"),
		"marble": Color("dfd6be"), "plaque": Color("244a4c"), "lantern": Color("ebb446"),
		"flame": Color("ffd052"), "flame_core": Color("fff7cf"), "sky": Color("1c353a"), "mtn": Color("b59044"),
	},
	"cauldron": {
		"carpet": Color("6e2b30"), "trim": Color("e5a952"), "lacquer": Color("5e2824"),
		"marble": Color("d4cab8"), "plaque": Color("4d1e22"), "lantern": Color("e07b32"),
		"flame": Color("6fe6a4"), "flame_core": Color("e8ffcf"), "sky": Color("2e1d26"), "mtn": Color("8f4a3c"),
	},
	"fang": {
		"carpet": Color("6b1818"), "trim": Color("d49a48"), "lacquer": Color("3d1616"),
		"marble": Color("9a9490"), "plaque": Color("331012"), "lantern": Color("cf3422"),
		"flame": Color("ff5c28"), "flame_core": Color("ffd478"), "sky": Color("291216"), "mtn": Color("732624"),
	},
	"elders": {
		"carpet": Color("3c364d"), "trim": Color("dec078"), "lacquer": Color("4f3224"),
		"marble": Color("d6d0c2"), "plaque": Color("2c2638"), "lantern": Color("d6b87a"),
		"flame": Color("f2b866"), "flame_core": Color("fff2cf"), "sky": Color("242030"), "mtn": Color("6a6278"),
	},
	"letters": {
		"carpet": Color("26384f"), "trim": Color("d9ceb4"), "lacquer": Color("3d322a"),
		"marble": Color("ded9ca"), "plaque": Color("1f2e40"), "lantern": Color("d8cfa8"),
		"flame": Color("9cc4e8"), "flame_core": Color("eef6ff"), "sky": Color("1e2c3a"), "mtn": Color("4f6e7a"),
	},
	"road": {
		"carpet": Color("3c5e42"), "trim": Color("e2b95c"), "lacquer": Color("593b25"),
		"marble": Color("d4cbb4"), "plaque": Color("2d4732"), "lantern": Color("6cb8a8"),
		"flame": Color("f0b454"), "flame_core": Color("fff0c2"), "sky": Color("243b38"), "mtn": Color("5a8a68"),
	},
	"dark": {
		"carpet": Color("2d142c"), "trim": Color("c73854"), "lacquer": Color("261224"),
		"marble": Color("6c6370"), "plaque": Color("1e0b1f"), "lantern": Color("9c3ee0"),
		"flame": Color("b84aff"), "flame_core": Color("f2c8ff"), "sky": Color("170c1c"), "mtn": Color("4f2448"),
	},
}

static func _theme() -> Dictionary:
	var w: String = Studio.way
	return WAYS[w] if WAYS.has(w) else WAYS[""]

static func outside(ci: CanvasItem, el: String, w: float, d: float) -> void:
	var way: String = Studio.way
	var th := _theme()
	var cx := w * 0.5
	var marble: Color = th.marble
	var gold: Color = th.trim
	var crimson: Color = th.carpet
	var lacquer: Color = th.lacquer
	var flame: Color = th.flame
	var flame_core: Color = th.flame_core
	var bronze := Color("43384a") if way == "dark" else (Color("566270") if way == "sword" else Color("695538"))

	# 1. Stepped ceremonial entrance terrace & flanking ritual vessels (丹陛铜鼎)
	House.box(ci, cx - 22.0, d, 0.0, 44.0, 7.0, 2.2, marble.darkened(0.06))
	House.box(ci, cx - 15.0, d, 2.2, 30.0, 4.2, 2.0, marble.lightened(0.06))
	# Processional runner descending both steps cleanly to the ground
	House.quad(ci, House.p3(cx - 7.0, d, 4.3), House.p3(cx + 7.0, d, 4.3), House.p3(cx + 7.0, d + 4.2, 4.3), House.p3(cx - 7.0, d + 4.2, 4.3), crimson, false)
	House.quad(ci, House.p3(cx - 7.0, d + 4.2, 2.3), House.p3(cx + 7.0, d + 4.2, 2.3), House.p3(cx + 7.0, d + 7.0, 2.3), House.p3(cx - 7.0, d + 7.0, 2.3), crimson.darkened(0.08), false)
	House.quad(ci, House.p3(cx - 7.0, d + 7.0, 0.0), House.p3(cx + 7.0, d + 7.0, 0.0), House.p3(cx + 7.0, d + 7.0, 2.3), House.p3(cx - 7.0, d + 7.0, 2.3), crimson.darkened(0.22), false)
	# Symmetric carved balustrade posts (flush inside y = d + 6.8)
	for bx: float in [cx - 21.0, cx + 17.8]:
		House.box(ci, bx, d + 3.6, 2.2, 3.2, 3.2, 5.5, marble.lightened(0.08))
		var post_top := House.p3(bx + 1.6, d + 5.2, 9.2)
		if way == "dark" or way == "fang":
			Art.poly(ci, [post_top + Vector2(-2.2, 1.0), post_top + Vector2(0.0, -4.5), post_top + Vector2(2.2, 1.0)], gold, House.O, 0.9)
		else:
			ci.draw_circle(post_top, 1.8, gold)
	# Flanking terrace cauldrons / vessels
	var cauld_h := 7.2 if way == "cauldron" else 6.0
	for tx: float in [cx - 34.0, cx + 26.5]:
		House.box(ci, tx, d + 0.5, 0.0, 7.5, 7.5, 4.0, marble.darkened(0.14))
		House.box(ci, tx + 1.0, d + 1.5, 4.0, 5.5, 5.5, cauld_h, bronze)
		House.box(ci, tx + 0.4, d + 0.9, 4.0 + cauld_h, 6.7, 6.7, 1.8, bronze.lightened(0.16))
		var coal := House.p3(tx + 3.75, d + 4.25, 7.0 + cauld_h)
		ci.draw_circle(coal, 4.8 if way in ["incense", "cauldron", "dark"] else 4.2, Color(flame, 0.34))
		ci.draw_circle(coal, 2.1, flame_core)
		if way in ["incense", "cauldron", "silence"]:
			ci.draw_polyline(PackedVector2Array([coal + Vector2(0, -2), coal + Vector2(1.8, -7), coal + Vector2(-0.6, -12)]), Color(flame_core, 0.48), 1.3)
	# Way-specific exterior entrance ornaments flanking the terrace
	_outside_way_props(ci, way, cx, d, marble, gold, crimson, flame, flame_core)

	# 2. Way-dressed plaque over the main doorway (±12.5 clears flanking lanterns; no text)
	var sign_pt := House.p3(cx, d - 4.0, House.TALL - 5.0)
	var plaque_col: Color = th.plaque
	Art.poly(ci, [
		sign_pt + Vector2(-12.5, -10.5), sign_pt + Vector2(12.5, 2.0),
		sign_pt + Vector2(12.5, 10.5), sign_pt + Vector2(-12.5, -2.0),
	], plaque_col, gold, 1.7)
	_plaque_emblem(ci, way, sign_pt, gold, flame_core)

	# 3. Second-tier palatial pavilion (重檐庑殿) with unobstructed clerestory windows & cornice
	var x := w * 0.19
	var y := d * 0.19
	var uw := w - x * 2.0
	var ud := d - y * 2.0
	var z := House.TALL + 26.0
	House.box(ci, x - 3.5, y - 3.5, z - 2.5, uw + 7.0, ud + 7.0, 3.5, marble.darkened(0.05))
	var upper_wall := lacquer if way != "" else House.POST
	House.box(ci, x, y, z + 1.0, uw, ud, 24.0, upper_wall)
	House.box(ci, x - 1.2, y - 1.2, z + 17.5, uw + 2.4, ud + 2.4, 2.2, gold.darkened(0.12))
	# Living emerald vine garland wrapping the upper gallery collar for the Beast Sect (妖宗)
	if way == "kin":
		for i in 7:
			var vx := x + float(i) * (uw / 6.0)
			ci.draw_circle(House.p3(vx, d - y + 2.0, z + 0.5), 2.4, Color("3c7d42"))
			ci.draw_circle(House.p3(vx + 1.5, d - y + 2.2, z + 1.5), 1.4, Color("6cb862"))

	# Five glowing clerestory windows along the south face
	var win_col := Color("d6a8ff") if way == "dark" else (Color("c8ecff") if way == "sword" else Color("ffe094"))
	for i in 5:
		var a := x + 7.0 + float(i) * (uw - 14.0) / 5.0
		var bw := (uw - 14.0) / 5.0 - 4.0
		House.quad(ci, House.p3(a + 1.5, d - y, z + 4.0), House.p3(a + 1.5 + bw, d - y, z + 4.0), House.p3(a + 1.5 + bw, d - y, z + 15.0), House.p3(a + 1.5, d - y, z + 15.0), win_col)
		var mx := a + 1.5 + bw * 0.5
		ci.draw_line(House.p3(mx, d - y, z + 4.0), House.p3(mx, d - y, z + 15.0), upper_wall, 1.0)
		ci.draw_line(House.p3(a + 1.5, d - y, z + 9.5), House.p3(a + 1.5 + bw, d - y, z + 9.5), upper_wall, 1.0)

	# Three glowing shaded clerestory windows along the east face
	var win_east := win_col.darkened(0.24)
	for i in 3:
		var a := y + 7.0 + float(i) * (ud - 14.0) / 3.0
		var bd := (ud - 14.0) / 3.0 - 4.0
		House.quad(ci, House.p3(w - x, a + 1.5 + bd, z + 4.0), House.p3(w - x, a + 1.5, z + 4.0), House.p3(w - x, a + 1.5, z + 15.0), House.p3(w - x, a + 1.5 + bd, z + 15.0), win_east)
		var my := a + 1.5 + bd * 0.5
		ci.draw_line(House.p3(w - x, my, z + 4.0), House.p3(w - x, my, z + 15.0), upper_wall.darkened(0.28), 1.0)

	# Sweeping second-tier flying-eave roof (over = 7.5 keeps cornice & clerestory glowing below eaves)
	var roof_col: Color = Color("3a1f3d") if way == "dark" else House.ROOF.get(el, House.ROOF.earth)
	House.roof(ci, x, y, uw, ud, z + 25.0, 34.0, roof_col, 7.5)
	# Temple & Wayfarer silk streamers hanging beneath the upper south eave corners
	if way in ["incense", "road", "hearth"]:
		var str_col := Color("f2c652") if way == "incense" else (Color("5eb8a8") if way == "road" else Color("e0422e"))
		for sx: float in [x - 5.0, x + uw + 5.0]:
			var sp0 := House.p3(sx, d - y + 5.0, z + 27.0)
			ci.draw_line(sp0, sp0 + Vector2(0.0, 12.0), House.O, 3.0)
			ci.draw_line(sp0, sp0 + Vector2(0.0, 11.5), str_col, 1.6)
			ci.draw_circle(sp0 + Vector2(0.0, 12.2), 1.3, gold)
	# Way-crowned ridge spire finial (宝顶) atop the upper roof center
	var spire := House.p3(cx, d * 0.5, z + 60.0)
	_spire_finial(ci, way, spire, gold, flame_core)

static func _outside_way_props(ci: CanvasItem, way: String, cx: float, d: float, marble: Color, gold: Color, crimson: Color, flame: Color, flame_core: Color) -> void:
	# Placed symmetrically at cx ± 26, y = d + 8 so every prop clears GradeView.outside's [-88, -8] trim gap at Grades 2-3.
	var py := d + 8.0
	match way:
		"sword":
			# Twin upright ceremonial giant-sword plinths flanking the entrance approach
			for sx: float in [cx - 26.0, cx + 26.0]:
				House.box(ci, sx - 2.0, py - 2.0, 0.0, 4.0, 4.0, 3.5, marble.darkened(0.1))
				var p0 := House.p3(sx, py, 3.5)
				var p1 := House.p3(sx, py, 20.5)
				ci.draw_line(p0, p1, House.O, 3.8)
				ci.draw_line(p0, p1, Color("dce8f2"), 2.0)
				ci.draw_line(p0 + Vector2(-3.8, -3.5), p0 + Vector2(3.8, -3.5), gold, 1.8)
		"mercy":
			# Twin hanging golden-bronze medicine gourds (悬壶) suspended beside the approach
			for gx: float in [cx - 26.0, cx + 26.0]:
				House.rod(ci, Vector3(gx, py, 0.0), Vector3(gx, py, 15.0), Color("5c3d24"), 1.6)
				var gp := House.p3(gx, py, 12.0)
				ci.draw_circle(gp + Vector2(0, 2.2), 3.0, House.O)
				ci.draw_circle(gp + Vector2(0, 2.2), 2.3, Color("d4a448"))
				ci.draw_circle(gp + Vector2(0, -1.2), 2.1, House.O)
				ci.draw_circle(gp + Vector2(0, -1.2), 1.5, Color("e6bc62"))
		"kin":
			# Twin carved stone spirit-beast totem monoliths flanking the approach
			for kx: float in [cx - 26.0, cx + 26.0]:
				House.box(ci, kx - 2.75, py - 2.75, 0.0, 5.5, 5.5, 10.5, Color("7e8278"))
				var eye := House.p3(kx, py + 2.75, 8.2)
				ci.draw_circle(eye + Vector2(-1.4, 0), 1.0, Color("ffd45c"))
				ci.draw_circle(eye + Vector2(1.4, 0), 1.0, Color("ffd45c"))
		"incense":
			# Third central bronze incense tripod right before the grand steps with tall prayer smoke
			House.box(ci, cx - 3.2, d + 7.5, 0.0, 6.4, 6.4, 6.2, Color("7c6238"))
			var c_top := House.p3(cx, d + 10.7, 7.6)
			ci.draw_circle(c_top, 3.4, Color(flame, 0.35))
			ci.draw_circle(c_top, 1.6, flame_core)
			ci.draw_polyline(PackedVector2Array([c_top + Vector2(0, -2), c_top + Vector2(-1.5, -8), c_top + Vector2(1.2, -14)]), Color(flame_core, 0.55), 1.4)
		"hearth":
			# Twin festive red silk courtyard lantern posts framing the approach
			for lx: float in [cx - 26.0, cx + 26.0]:
				House.rod(ci, Vector3(lx, py, 0.0), Vector3(lx, py, 15.0), Color("6e261c"), 1.6)
				var lp := House.p3(lx, py, 14.0)
				ci.draw_circle(lp, 5.0, Color("ff9e38", 0.22))
				Art.oval(ci, lp, Vector2(3.4, 4.2), House.O)
				Art.oval(ci, lp, Vector2(2.6, 3.3), Color("e6422c"))
				Art.oval(ci, lp + Vector2(-0.5, -0.3), Vector2(1.2, 1.8), Color("ffe48a"))
		"coin":
			# Twin gilded stone coin medallions (方孔铜钱) on pedestals flanking the approach
			for mx: float in [cx - 26.0, cx + 26.0]:
				House.box(ci, mx - 2.5, py - 2.5, 0.0, 5.0, 5.0, 5.0, marble.darkened(0.1))
				var mp := House.p3(mx, py, 9.5)
				ci.draw_circle(mp, 4.2, House.O)
				ci.draw_circle(mp, 3.4, gold)
				ci.draw_rect(Rect2(mp - Vector2(1.3, 1.3), Vector2(2.6, 2.6)), House.O)
		"fang", "dark":
			# Twin tall war halberds / obsidian blood-jade spears with dark crimson pennants
			for fx: float in [cx - 26.0, cx + 26.0]:
				House.rod(ci, Vector3(fx, py, 0.0), Vector3(fx, py, 20.5), Color("28242b"), 1.8)
				var top := House.p3(fx, py, 21.0)
				Art.poly(ci, [top + Vector2(0, -4.5), top + Vector2(3.0, 1.5), top + Vector2(-3.0, 1.5)], gold, House.O, 0.9)
				Art.poly(ci, [top + Vector2(0, 2.0), top + Vector2(7.0, 5.0), top + Vector2(0, 10.0)], crimson, House.O, 0.9)
		"elders":
			# Twin carved memorial stone steles (功德碑) flanking the approach
			for ex: float in [cx - 26.0, cx + 26.0]:
				House.box(ci, ex - 3.0, py - 1.6, 0.0, 6.0, 3.2, 13.0, marble.darkened(0.08))
				ci.draw_line(House.p3(ex, py + 1.6, 3.0), House.p3(ex, py + 1.6, 10.5), gold.darkened(0.15), 1.1)
		"road":
			# Twin tall wayfarer pennant poles with turquoise silk streamers
			for rx: float in [cx - 26.0, cx + 26.0]:
				House.rod(ci, Vector3(rx, py, 0.0), Vector3(rx, py, 21.0), Color("6b492b"), 1.6)
				var rp := House.p3(rx, py, 20.0)
				Art.poly(ci, [rp, rp + Vector2(8.5, 3.0), rp + Vector2(6.5, 9.0), rp + Vector2(0.0, 7.0)], Color("4ea898"), House.O, 0.9)

static func _plaque_emblem(ci: CanvasItem, way: String, pt: Vector2, gold: Color, core: Color) -> void:
	match way:
		"sword":
			ci.draw_line(pt + Vector2(-5.5, -3.0), pt + Vector2(5.5, 3.0), gold, 1.8)
			ci.draw_line(pt + Vector2(-4.5, 2.5), pt + Vector2(4.5, -2.5), core, 1.5)
		"mercy":
			for a in 3:
				var dx := float(a - 1) * 3.0
				Art.oval(ci, pt + Vector2(dx, absf(dx) * 0.25), Vector2(2.0, 3.2), gold if a == 1 else core)
		"coin":
			ci.draw_circle(pt, 3.8, gold)
			ci.draw_rect(Rect2(pt - Vector2(1.4, 1.4), Vector2(2.8, 2.8)), House.O)
		"dark":
			ci.draw_circle(pt, 3.6, Color("d4385c"))
			ci.draw_circle(pt + Vector2(1.5, -0.8), 2.8, Color("1e0b1f"))
		"road":
			for k in 4:
				var dir := Vector2.from_angle(float(k) * PI * 0.5)
				ci.draw_line(pt, pt + dir * 4.2, gold, 1.4)
			ci.draw_circle(pt, 1.5, core)
		_:
			ci.draw_circle(pt, 2.8, gold)
			ci.draw_circle(pt, 1.3, core)

static func _spire_finial(ci: CanvasItem, way: String, spire: Vector2, gold: Color, core: Color) -> void:
	ci.draw_line(spire + Vector2(0, 2), spire + Vector2(0, -10.5), House.O, 3.6)
	ci.draw_line(spire + Vector2(0, 2), spire + Vector2(0, -10.0), gold, 1.8)
	if way == "sword":
		Art.poly(ci, [spire + Vector2(0, -15), spire + Vector2(2.8, -5), spire + Vector2(-2.8, -5)], Color("e2eef8"), House.O, 1.1)
	elif way == "dark":
		ci.draw_circle(spire + Vector2(0, -6.5), 4.6, Color("b84aff", 0.35))
		ci.draw_circle(spire + Vector2(0, -6.5), 3.0, House.O)
		ci.draw_circle(spire + Vector2(0, -6.5), 2.1, Color("e668ff"))
	else:
		ci.draw_circle(spire + Vector2(0, -5), 3.6, House.O)
		ci.draw_circle(spire + Vector2(0, -5), 2.5, gold.lightened(0.15))
		ci.draw_circle(spire + Vector2(0, -10.5), 2.2, core)

static func inside(ci: CanvasItem, w: float, d: float) -> void:
	var way: String = Studio.way
	var th := _theme()
	var cx := w * 0.5
	var carpet: Color = th.carpet
	var gold: Color = th.trim
	var marble: Color = (th.marble as Color).darkened(0.18)
	var lacquer: Color = th.lacquer
	var lacquer_hi := lacquer.lightened(0.16)
	var lantern_col: Color = th.lantern
	var flame: Color = th.flame
	var flame_core: Color = th.flame_core
	var bronze := Color("43384a") if way == "dark" else (Color("566270") if way == "sword" else Color("695638"))

	# 1. Grand processional carpet with double trim & way-themed floor medallions (y = 48..d-5)
	for c: Array in [[15.0, gold], [13.0, carpet], [11.2, gold.darkened(0.12)], [10.0, carpet.lightened(0.06)]]:
		House.quad(ci, House.p3(cx - c[0], 48.0), House.p3(cx + c[0], 48.0), House.p3(cx + c[0], d - 5.0), House.p3(cx - c[0], d - 5.0), c[1], c[0] == 15.0)
	for my: float in [64.0, 86.0, 108.0]:
		if my < d - 12.0:
			House.ring(ci, cx, my, 0.2, 5.2, Color(gold, 0.85), 1.3)
			if way == "coin":
				House.quad(ci, House.p3(cx - 2.2, my - 2.2, 0.2), House.p3(cx + 2.2, my - 2.2, 0.2), House.p3(cx + 2.2, my + 2.2, 0.2), House.p3(cx - 2.2, my + 2.2, 0.2), carpet, false)
			elif way == "road":
				for k in 4:
					var ang := float(k) * PI * 0.5
					ci.draw_line(House.p3(cx, my, 0.2), House.p3(cx + cos(ang) * 5.0, my + sin(ang) * 5.0, 0.2), flame_core, 1.0)
			else:
				House.disc(ci, cx, my, 0.2, 2.0, flame_core)

	# Six audience kneeling cushions flanking the central carpet
	var mat_rim := carpet.darkened(0.10)
	var mat_fill := Color("c7d0ce") if way == "silence" else (Color("5c2754") if way == "dark" else Color("d6b25c"))
	for ay: float in [62.0, 82.0, 102.0]:
		if ay >= d - 14.0:
			continue
		for side: float in [-1.0, 1.0]:
			var mx := cx + side * 26.0 - 6.0
			House.quad(ci, House.p3(mx, ay), House.p3(mx + 12.0, ay), House.p3(mx + 12.0, ay + 9.5), House.p3(mx, ay + 9.5), mat_rim)
			House.quad(ci, House.p3(mx + 1.5, ay + 1.4), House.p3(mx + 10.5, ay + 1.4), House.p3(mx + 10.5, ay + 8.1), House.p3(mx + 1.5, ay + 8.1), mat_fill, false)

	# 2. Three-tier carved throne dais (y = 14..48, z = 0..9; clear of north cutaway wall y > z)
	for i in 3:
		var hw := 44.0 - float(i) * 8.0
		var hd := 34.0 - float(i) * 7.0
		House.box(ci, cx - hw, 14.0, float(i) * 3.0, hw * 2.0, hd, 3.0, marble.lightened(0.08 * float(i)))
	for i in 3:
		var y_front := 48.0 - float(i) * 7.0
		var z_top := float(i + 1) * 3.0
		House.quad(ci, House.p3(cx - 10.0, y_front - 7.0, z_top + 0.1), House.p3(cx + 10.0, y_front - 7.0, z_top + 0.1), House.p3(cx + 10.0, y_front, z_top + 0.1), House.p3(cx - 10.0, y_front, z_top + 0.1), carpet, false)
		House.quad(ci, House.p3(cx - 10.0, y_front, z_top - 3.0), House.p3(cx + 10.0, y_front, z_top - 3.0), House.p3(cx + 10.0, y_front, z_top), House.p3(cx - 10.0, y_front, z_top), carpet.darkened(0.18), false)

	# 3. Five-panel gilded court screen (y = 21..23.5, z = 9..21.5 -> clear of north cutaway wall)
	var sky_col: Color = th.sky
	var mtn_col: Color = th.mtn
	House.box(ci, cx - 26.0, 22.0, 9.0, 6.5, 2.0, 9.5, lacquer)
	House.box(ci, cx - 19.0, 21.5, 9.0, 6.5, 2.2, 11.0, lacquer_hi)
	House.box(ci, cx - 12.0, 21.0, 9.0, 24.0, 2.5, 13.0, lacquer_hi)
	House.quad(ci, House.p3(cx - 10.0, 23.6, 10.8), House.p3(cx + 10.0, 23.6, 10.8), House.p3(cx + 10.0, 23.6, 20.8), House.p3(cx - 10.0, 23.6, 20.8), sky_col)
	ci.draw_polyline(PackedVector2Array([
		House.p3(cx - 10.0, 23.6, 10.8), House.p3(cx + 10.0, 23.6, 10.8),
		House.p3(cx + 10.0, 23.6, 20.8), House.p3(cx - 10.0, 23.6, 20.8), House.p3(cx - 10.0, 23.6, 10.8),
	]), gold, 1.2)
	_screen_painting(ci, way, cx, mtn_col, gold, flame, flame_core)
	House.box(ci, cx + 12.5, 21.5, 9.0, 6.5, 2.2, 11.0, lacquer_hi)
	House.box(ci, cx + 19.5, 22.0, 9.0, 6.5, 2.0, 9.5, lacquer)

	# 4. Master's carved throne on Tier 2 (y = 25..32, z = 9..17.5, strict painter's order)
	House.box(ci, cx - 10.0, 25.0, 9.0, 20.0, 7.0, 4.5, lacquer_hi)
	House.box(ci, cx - 10.2, 26.8, 13.5, 2.4, 5.2, 2.4, gold.darkened(0.12))
	House.box(ci, cx - 8.5, 25.0, 13.5, 17.0, 1.8, 4.8, lacquer)
	var seat_col := Color("a8324c") if way == "dark" else (Color("5a7a99") if way == "sword" else Color("e8b94c"))
	House.quad(ci, House.p3(cx - 7.8, 26.8, 13.6), House.p3(cx + 7.8, 26.8, 13.6), House.p3(cx + 7.8, 31.8, 13.6), House.p3(cx - 7.8, 31.8, 13.6), seat_col, false)
	House.box(ci, cx + 7.8, 26.8, 13.5, 2.4, 5.2, 2.4, gold.darkened(0.12))

	# 5. Low carved court desk cleanly on Tier 1 (y = 34.5..40.5, z = 6.0)
	House.box(ci, cx - 13.0, 34.5, 6.0, 26.0, 6.0, 6.5, lacquer)
	House.box(ci, cx - 8.5, 35.8, 12.5, 8.0, 3.6, 1.2, Color("f2e6c8"))
	House.box(ci, cx + 3.5, 35.8, 12.5, 4.0, 4.0, 2.8, Color("b844ff") if way == "dark" else Color("5eb89e"))

	# 6. Twin indoor ritual cauldrons beside the dais front corners (y = 49, z = 0)
	for ix: float in [cx - 44.0, cx + 37.0]:
		House.box(ci, ix, 49.0, 0.0, 7.0, 7.0, 9.0, bronze)
		House.box(ci, ix - 0.6, 48.4, 9.0, 8.2, 8.2, 2.0, bronze.lightened(0.18))
		var ember := House.p3(ix + 3.5, 52.5, 12.5)
		ci.draw_circle(ember, 5.5, Color(flame, 0.34))
		ci.draw_circle(ember, 2.5, flame_core)

	# 7. Back hall pillars (py = 54) drawn before mid-hall side props (y = 68..76), front pillars (d - 24) drawn after
	var pillar_col := lacquer_hi if way != "" else Color("a83224")
	_pillar_row(ci, 54.0, w, true, way, pillar_col, marble, gold, carpet, lantern_col, flame_core)
	_inside_way_props(ci, way, cx, w, gold, lacquer, marble)
	_pillar_row(ci, d - 24.0, w, false, way, pillar_col, marble, gold, carpet, lantern_col, flame_core)

static func _pillar_row(ci: CanvasItem, py: float, w: float, is_back: bool, way: String, pillar_col: Color, marble: Color, gold: Color, carpet: Color, lantern_col: Color, flame_core: Color) -> void:
	for px: float in [12.0, w - 19.0]:
		House.box(ci, px - 1.5, py - 1.5, 0.0, 10.0, 10.0, 4.0, marble.lightened(0.1))
		House.box(ci, px, py, 4.0, 7.0, 7.0, 32.5, pillar_col)
		House.box(ci, px - 0.8, py - 0.8, 36.5, 8.6, 8.6, 3.0, gold.darkened(0.1))
		var lp := House.p3(px + 3.5, py + 9.2, 28.0)
		ci.draw_line(House.p3(px + 3.5, py + 7.0, 33.5), lp + Vector2(0, -4.5), House.O, 1.3)
		Art.oval(ci, lp + Vector2(0, 1.2), Vector2(3.8, 4.8), House.O)
		Art.oval(ci, lp + Vector2(0, 1.2), Vector2(2.8, 3.8), lantern_col)
		Art.oval(ci, lp + Vector2(-0.5, 0.8), Vector2(1.4, 2.1), flame_core)
		if is_back and way in ["incense", "fang", "dark"]:
			var bp := House.p3(px + 3.5, py + 7.2, 20.0)
			ci.draw_line(bp, bp + Vector2(0.0, 11.0), House.O, 3.2)
			ci.draw_line(bp, bp + Vector2(0.0, 10.5), gold if way == "incense" else carpet.lightened(0.25), 1.8)

static func _screen_painting(ci: CanvasItem, way: String, cx: float, mtn_col: Color, gold: Color, flame: Color, core: Color) -> void:
	var sun := House.p3(cx, 23.7, 18.6)
	match way:
		"dark":
			ci.draw_circle(sun, 3.2, Color("d4385c", 0.45))
			ci.draw_circle(sun, 2.1, Color("f05478"))
			ci.draw_circle(sun + Vector2(1.0, -0.5), 1.7, Color("170c1c"))
		"incense":
			ci.draw_circle(sun, 4.5, Color(gold, 0.35))
			ci.draw_arc(sun, 3.6, 0.0, TAU, 16, gold, 1.0)
			ci.draw_circle(sun, 2.0, core)
		"sword":
			pass
		_:
			ci.draw_circle(sun, 3.0, Color(flame, 0.35))
			ci.draw_circle(sun, 1.8, core)
	if way == "letters" or way == "elders":
		# Vertical classical calligraphy strokes on scholar / ancestral screen
		for i in 5:
			var kx := cx - 7.0 + float(i) * 3.5
			ci.draw_line(House.p3(kx, 23.7, 12.0), House.p3(kx, 23.7, 17.5 + float(i % 2) * 1.2), Color(gold, 0.72), 1.0)
	elif way == "silence":
		# Minimalist twin ink bamboo stalks
		for bx: float in [cx - 5.0, cx + 4.5]:
			ci.draw_line(House.p3(bx, 23.7, 11.4), House.p3(bx + 1.0, 23.7, 19.0), mtn_col.lightened(0.2), 1.1)
	else:
		Art.poly(ci, [House.p3(cx - 8.5, 23.7, 11.4), House.p3(cx - 2.0, 23.7, 17.0), House.p3(cx + 4.0, 23.7, 11.4)], mtn_col)
		Art.poly(ci, [House.p3(cx - 2.5, 23.7, 11.4), House.p3(cx + 3.5, 23.7, 16.2), House.p3(cx + 8.5, 23.7, 11.4)], mtn_col.lightened(0.18))
	if way == "sword":
		# Upright silver sword emblem painted cleanly on top of the mountain silhouette
		ci.draw_line(House.p3(cx, 23.7, 12.2), House.p3(cx, 23.7, 19.8), Color("e4f0fa"), 1.6)
		ci.draw_line(House.p3(cx - 2.6, 23.7, 14.0), House.p3(cx + 2.6, 23.7, 14.0), gold, 1.2)

static func _inside_way_props(ci: CanvasItem, way: String, cx: float, _w: float, gold: Color, lacquer: Color, marble: Color) -> void:
	# Subtle flanking floor-level side ornaments at y=68..74 (strictly clear of cutaway walls and audience mats).
	match way:
		"sword":
			for sx: float in [cx - 48.0, cx + 42.0]:
				House.box(ci, sx, 68.0, 0.0, 6.0, 4.0, 9.5, lacquer)
				for k in 2:
					var sp := House.p3(sx + 1.8 + float(k) * 2.4, 70.0, 9.5)
					ci.draw_line(sp, sp + Vector2(0.0, -7.5), Color("dce8f2"), 1.3)
		"letters":
			for sx: float in [cx - 48.0, cx + 42.0]:
				House.box(ci, sx, 68.0, 0.0, 6.0, 8.0, 11.0, lacquer)
				ci.draw_line(House.p3(sx + 1.0, 76.0, 4.5), House.p3(sx + 5.0, 76.0, 4.5), Color("ebe0c4"), 1.6)
				ci.draw_line(House.p3(sx + 1.0, 76.0, 8.0), House.p3(sx + 5.0, 76.0, 8.0), Color("88b89a"), 1.6)
		"kin":
			for sx: float in [cx - 48.0, cx + 42.0]:
				House.box(ci, sx, 68.0, 0.0, 6.0, 6.0, 9.0, marble.darkened(0.1))
				ci.draw_circle(House.p3(sx + 3.0, 74.0, 7.2), 1.2, gold)
		"elders":
			for sx: float in [cx - 47.0, cx + 43.0]:
				House.box(ci, sx, 69.0, 0.0, 4.0, 4.0, 8.0, lacquer)
				var flame_pt := House.p3(sx + 2.0, 71.0, 10.5)
				ci.draw_circle(flame_pt, 3.0, Color("ffbe5c", 0.30))
				ci.draw_circle(flame_pt, 1.3, Color("fff4c8"))
