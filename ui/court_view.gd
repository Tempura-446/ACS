class_name CourtView
## The great hall 宗门大殿 (0.21.1): the sect's grandest landmark, outside and inside.
## Outside: double-eave palatial upper pavilion with glowing clerestory windows, stepped marble
## balustrades, imperial plaque, and twin bronze incense cauldrons.
## Inside: three-tier jade dais positioned clear of cutaway walls (y > z), five-panel gilded
## mountain-sun screen, master's dragon throne, jade seal desk, twin tripod incense cauldrons,
## four lantern-hung vermilion pillars, brocade carpet, and audience mats.
## Pictures named `buildings/great...` take its place when present.

static func outside(ci: CanvasItem, el: String, w: float, d: float) -> void:
	var cx := w * 0.5
	var marble := Color("dbd3be")
	var gold := Color("e6bc5a")
	var crimson := Color("9c2920")
	var bronze := Color("695538")

	# 1. Stepped white-jade ceremonial entrance terrace & twin tripod incense cauldrons (丹陛铜鼎)
	House.box(ci, cx - 22, d, 0, 44, 7.0, 2.2, marble.darkened(0.06))
	House.box(ci, cx - 15, d, 2.2, 30, 4.2, 2.0, marble.lightened(0.06))
	# Imperial vermilion carpet descending both marble steps cleanly to the ground
	House.quad(ci, House.p3(cx - 7, d, 4.3), House.p3(cx + 7, d, 4.3), House.p3(cx + 7, d + 4.2, 4.3), House.p3(cx - 7, d + 4.2, 4.3), crimson, false)
	House.quad(ci, House.p3(cx - 7, d + 4.2, 2.3), House.p3(cx + 7, d + 4.2, 2.3), House.p3(cx + 7, d + 7.0, 2.3), House.p3(cx - 7, d + 7.0, 2.3), crimson.darkened(0.08), false)
	House.quad(ci, House.p3(cx - 7, d + 7.0, 0.0), House.p3(cx + 7, d + 7.0, 0.0), House.p3(cx + 7, d + 7.0, 2.3), House.p3(cx - 7, d + 7.0, 2.3), crimson.darkened(0.22), false)
	# Symmetric carved marble balustrade posts (flush inside y = d + 6.8)
	for bx: float in [cx - 21.0, cx + 17.8]:
		House.box(ci, bx, d + 3.6, 2.2, 3.2, 3.2, 5.5, marble.lightened(0.08))
		ci.draw_circle(House.p3(bx + 1.6, d + 5.2, 9.2), 1.8, gold)
	# Twin glowing bronze tripod incense cauldrons flanking the terrace
	for tx: float in [cx - 34.0, cx + 26.5]:
		House.box(ci, tx, d + 0.5, 0, 7.5, 7.5, 4.0, marble.darkened(0.14))
		House.box(ci, tx + 1.0, d + 1.5, 4.0, 5.5, 5.5, 6.0, bronze)
		House.box(ci, tx + 0.4, d + 0.9, 10.0, 6.7, 6.7, 1.8, bronze.lightened(0.16))
		var coal := House.p3(tx + 3.75, d + 4.25, 13.0)
		ci.draw_circle(coal, 4.4, Color("ff9e38", 0.30))
		ci.draw_circle(coal, 2.0, Color("ffe58a"))

	# 2. Imperial vermilion-and-gold plaque over the main doorway (±12.5 clears flanking lanterns; no text)
	var sign_pt := House.p3(cx, d - 4.0, House.TALL - 5.0)
	Art.poly(ci, [
		sign_pt + Vector2(-12.5, -10.5), sign_pt + Vector2(12.5, 2.0),
		sign_pt + Vector2(12.5, 10.5), sign_pt + Vector2(-12.5, -2.0),
	], Color("6e1914"), gold, 1.7)
	ci.draw_circle(sign_pt, 2.8, gold)
	ci.draw_circle(sign_pt, 1.3, Color("fff3c4"))

	# 3. Second-tier palatial pavilion (重檐庑殿) with unobstructed clerestory windows & gilded cornice
	var x := w * 0.19
	var y := d * 0.19
	var uw := w - x * 2.0
	var ud := d - y * 2.0
	var z := House.TALL + 26.0
	# Carved white-jade upper gallery collar
	House.box(ci, x - 3.5, y - 3.5, z - 2.5, uw + 7.0, ud + 7.0, 3.5, marble.darkened(0.05))
	# Crimson lacquer upper story walls (tall enough that clerestory bays & mullions shine beneath the eaves)
	House.box(ci, x, y, z + 1.0, uw, ud, 24.0, House.POST)
	# Visible gilded cornice frieze above the clerestory windows
	House.box(ci, x - 1.2, y - 1.2, z + 17.5, uw + 2.4, ud + 2.4, 2.2, gold.darkened(0.12))

	# Five glowing golden lattice clerestory windows along the south face
	for i in 5:
		var a := x + 7.0 + float(i) * (uw - 14.0) / 5.0
		var bw := (uw - 14.0) / 5.0 - 4.0
		House.quad(ci, House.p3(a + 1.5, d - y, z + 4.0), House.p3(a + 1.5 + bw, d - y, z + 4.0), House.p3(a + 1.5 + bw, d - y, z + 15.0), House.p3(a + 1.5, d - y, z + 15.0), Color("ffe094"))
		var mx := a + 1.5 + bw * 0.5
		ci.draw_line(House.p3(mx, d - y, z + 4.0), House.p3(mx, d - y, z + 15.0), House.POST, 1.0)
		ci.draw_line(House.p3(a + 1.5, d - y, z + 9.5), House.p3(a + 1.5 + bw, d - y, z + 9.5), House.POST, 1.0)

	# Three glowing shaded clerestory windows along the east face
	for i in 3:
		var a := y + 7.0 + float(i) * (ud - 14.0) / 3.0
		var bd := (ud - 14.0) / 3.0 - 4.0
		House.quad(ci, House.p3(w - x, a + 1.5 + bd, z + 4.0), House.p3(w - x, a + 1.5, z + 4.0), House.p3(w - x, a + 1.5, z + 15.0), House.p3(w - x, a + 1.5 + bd, z + 15.0), Color("d49f52"))
		var my := a + 1.5 + bd * 0.5
		ci.draw_line(House.p3(w - x, my, z + 4.0), House.p3(w - x, my, z + 15.0), House.POST.darkened(0.28), 1.0)

	# Sweeping second-tier flying-eave roof (over = 7.5 keeps cornice & clerestory glowing below eaves; ridge z ~131, spire ~144 <= 184)
	var roof_col: Color = House.ROOF.get(el, House.ROOF.earth)
	House.roof(ci, x, y, uw, ud, z + 25.0, 34.0, roof_col, 7.5)
	# Radiant golden lotus spire finial (宝顶) crowning the upper ridge center
	var spire := House.p3(cx, d * 0.5, z + 60.0)
	ci.draw_line(spire + Vector2(0, 2), spire + Vector2(0, -10), House.O, 3.6)
	ci.draw_line(spire + Vector2(0, 2), spire + Vector2(0, -9.5), gold, 1.8)
	ci.draw_circle(spire + Vector2(0, -5), 3.6, House.O)
	ci.draw_circle(spire + Vector2(0, -5), 2.5, gold.lightened(0.15))
	ci.draw_circle(spire + Vector2(0, -10.5), 2.2, Color("fff3c4"))

static func inside(ci: CanvasItem, w: float, d: float) -> void:
	var cx := w * 0.5
	var carpet := Color("9c2920")
	var gold := Color("e4ba58")
	var marble := Color("a8a08e")
	var lacquer := Color("76241b")
	var lacquer_hi := Color("943024")
	var bronze := Color("695638")

	# 1. Grand imperial brocade processional carpet with double gold trim & lotus medallions (y = 48..d-5)
	for c: Array in [[15.0, gold], [13.0, carpet], [11.2, gold.darkened(0.12)], [10.0, carpet.lightened(0.06)]]:
		House.quad(ci, House.p3(cx - c[0], 48), House.p3(cx + c[0], 48), House.p3(cx + c[0], d - 5), House.p3(cx - c[0], d - 5), c[1], c[0] == 15.0)
	for my: float in [64.0, 86.0, 108.0]:
		if my < d - 12.0:
			House.ring(ci, cx, my, 0.2, 5.2, Color(gold, 0.85), 1.3)
			House.disc(ci, cx, my, 0.2, 2.0, Color("f6d982"))

	# Six woven saffron audience kneeling cushions flanking the central carpet
	for ay: float in [62.0, 82.0, 102.0]:
		if ay >= d - 14.0: continue
		for side: float in [-1.0, 1.0]:
			var mx := cx + side * 26.0 - 6.0
			House.quad(ci, House.p3(mx, ay), House.p3(mx + 12, ay), House.p3(mx + 12, ay + 9.5), House.p3(mx, ay + 9.5), Color("8c2720"))
			House.quad(ci, House.p3(mx + 1.5, ay + 1.4), House.p3(mx + 10.5, ay + 1.4), House.p3(mx + 10.5, ay + 8.1), House.p3(mx + 1.5, ay + 8.1), Color("d6b25c"), false)

	# 2. Three-tier carved marble throne dais (y = 14..48, z = 0..9; positioned cleanly in front of north cutaway wall y > z)
	for i in 3:
		var hw := 44.0 - float(i) * 8.0
		var hd := 34.0 - float(i) * 7.0
		House.box(ci, cx - hw, 14.0, float(i) * 3.0, hw * 2.0, hd, 3.0, marble.lightened(0.08 * float(i)))
	# Crimson stair runner climbing all three dais steps cleanly
	for i in 3:
		var y_front := 48.0 - float(i) * 7.0
		var z_top := float(i + 1) * 3.0
		House.quad(ci, House.p3(cx - 10, y_front - 7.0, z_top + 0.1), House.p3(cx + 10, y_front - 7.0, z_top + 0.1), House.p3(cx + 10, y_front, z_top + 0.1), House.p3(cx - 10, y_front, z_top + 0.1), carpet, false)
		House.quad(ci, House.p3(cx - 10, y_front, z_top - 3.0), House.p3(cx + 10, y_front, z_top - 3.0), House.p3(cx + 10, y_front, z_top), House.p3(cx - 10, y_front, z_top), carpet.darkened(0.18), false)

	# 3. Five-panel imperial gilded screen (y = 21..23.5, z = 9..21.5 -> y > z so 100% visible below north cutaway wall!)
	# Drawn in strict isometric painter's order (far-left -> mid-left -> center -> mid-right -> far-right)
	House.box(ci, cx - 26, 22.0, 9.0, 6.5, 2.0, 9.5, lacquer)
	House.box(ci, cx - 19, 21.5, 9.0, 6.5, 2.2, 11.0, lacquer_hi)
	House.box(ci, cx - 12, 21.0, 9.0, 24.0, 2.5, 13.0, lacquer_hi)
	House.quad(ci, House.p3(cx - 10.0, 23.6, 10.8), House.p3(cx + 10.0, 23.6, 10.8), House.p3(cx + 10.0, 23.6, 20.8), House.p3(cx - 10.0, 23.6, 20.8), Color("243440"))
	ci.draw_polyline(PackedVector2Array([
		House.p3(cx - 10.0, 23.6, 10.8), House.p3(cx + 10.0, 23.6, 10.8),
		House.p3(cx + 10.0, 23.6, 20.8), House.p3(cx - 10.0, 23.6, 20.8), House.p3(cx - 10.0, 23.6, 10.8),
	]), gold, 1.2)
	# Gilded sun-disc & layered jade mountain peaks on the screen (no text)
	var sun := House.p3(cx, 23.7, 18.6)
	ci.draw_circle(sun, 3.0, Color(gold, 0.35))
	ci.draw_circle(sun, 1.8, Color("ffe9a0"))
	Art.poly(ci, [House.p3(cx - 8.5, 23.7, 11.4), House.p3(cx - 2.0, 23.7, 17.0), House.p3(cx + 4.0, 23.7, 11.4)], Color("3d7d74"))
	Art.poly(ci, [House.p3(cx - 2.5, 23.7, 11.4), House.p3(cx + 3.5, 23.7, 16.2), House.p3(cx + 8.5, 23.7, 11.4)], Color("539e8c"))
	House.box(ci, cx + 12.5, 21.5, 9.0, 6.5, 2.2, 11.0, lacquer_hi)
	House.box(ci, cx + 19.5, 22.0, 9.0, 6.5, 2.0, 9.5, lacquer)

	# 4. Master's carved dragon-arm throne on Tier 2 (y = 25..32, z = 9..17.5, strict painter's order)
	House.box(ci, cx - 10.0, 25.0, 9.0, 20.0, 7.0, 4.5, lacquer_hi)
	# Left armrest drawn before backrest & cushion
	House.box(ci, cx - 10.2, 26.8, 13.5, 2.4, 5.2, 2.4, gold.darkened(0.12))
	House.box(ci, cx - 8.5, 25.0, 13.5, 17.0, 1.8, 4.8, lacquer)
	House.quad(ci, House.p3(cx - 7.8, 26.8, 13.6), House.p3(cx + 7.8, 26.8, 13.6), House.p3(cx + 7.8, 31.8, 13.6), House.p3(cx - 7.8, 31.8, 13.6), Color("e8b94c"), false)
	# Right armrest drawn last (+x foreground)
	House.box(ci, cx + 7.8, 26.8, 13.5, 2.4, 5.2, 2.4, gold.darkened(0.12))

	# 5. Low carved court desk cleanly on Tier 1 (y = 34.5..40.5, z = 6.0; zero intersection with Tier 2 ending at y = 34)
	House.box(ci, cx - 13.0, 34.5, 6.0, 26.0, 6.0, 6.5, lacquer)
	House.box(ci, cx - 8.5, 35.8, 12.5, 8.0, 3.6, 1.2, Color("f2e6c8"))
	House.box(ci, cx + 3.5, 35.8, 12.5, 4.0, 4.0, 2.8, Color("5eb89e"))

	# 6. Twin bronze tripod incense cauldrons cleanly on the main floor beside the dais front corners (y = 49, z = 0)
	for ix: float in [cx - 44.0, cx + 37.0]:
		House.box(ci, ix, 49.0, 0.0, 7.0, 7.0, 9.0, bronze)
		House.box(ci, ix - 0.6, 48.4, 9.0, 8.2, 8.2, 2.0, bronze.lightened(0.18))
		var ember := House.p3(ix + 3.5, 52.5, 12.5)
		ci.draw_circle(ember, 5.5, Color("ffab40", 0.32))
		ci.draw_circle(ember, 2.5, Color("ffe994"))

	# 7. Four monumental vermilion hall pillars (y = 54..104 -> 100% clear of cutaway wall; shaft ends cleanly under gold capital)
	for py: float in [54.0, d - 24.0]:
		for px: float in [12.0, w - 19.0]:
			House.box(ci, px - 1.5, py - 1.5, 0, 10, 10, 4.0, marble.lightened(0.1))
			House.box(ci, px, py, 4.0, 7, 7, 32.5, Color("a83224"))
			House.box(ci, px - 0.8, py - 0.8, 36.5, 8.6, 8.6, 3.0, gold.darkened(0.1))
			# Hanging palace silk lantern suspended cleanly on the visible south (+y) bracket of each pillar
			var lp := House.p3(px + 3.5, py + 9.2, 28.0)
			ci.draw_line(House.p3(px + 3.5, py + 7.0, 33.5), lp + Vector2(0, -4.5), House.O, 1.3)
			Art.oval(ci, lp + Vector2(0, 1.2), Vector2(3.8, 4.8), House.O)
			Art.oval(ci, lp + Vector2(0, 1.2), Vector2(2.8, 3.8), Color("d9432b"))
			Art.oval(ci, lp + Vector2(-0.5, 0.8), Vector2(1.4, 2.1), Color("ffe084"))
