class_name CraftArt
## Painterly Ming/Song isometric interiors for the seven craft workshops (工坊) and the Spirit Vault (灵石庄).
## Uses House.box/disc/quad/rod/ring helpers with top-left warm light & dark-ink outlines.

const WOOD := Color("7d5336")
const WOOD_LT := Color("9e6e48")
const DARK := Color("4b3123")
const INK := Color("1c1412")
const GOLD := Color("d6ad52")
const JADE := Color("7fd6d2")

static func inside(ci: CanvasItem, ware: String, w: float, d: float) -> void:
	# Carved rosewood back display shelf with tiered finished goods + warm timber workbench
	_back_shelf(ci, ware, w)
	_workbench(ci, w, d)
	match ware:
		"tea": _tea(ci, w, d)
		"wine": _wine(ci, w, d)
		"silk": _silk(ci, w, d)
		"paper": _paper(ci, w, d)
		"incense": _incense(ci, w, d)
		"tools": _tools(ci, w, d)
		_: _china(ci, w, d)

static func _back_shelf(ci: CanvasItem, ware: String, w: float) -> void:
	var sw := w - 24.0
	House.box(ci, 12.0, 9.0, 0.0, sw, 9.5, 22.0, DARK)
	# Recessed dark alcoves on upper & lower shelf tiers
	for z: float in [4.5, 13.5]:
		House.quad(ci, House.p3(14.0, 18.6, z), House.p3(12.0 + sw - 2.0, 18.6, z),
			House.p3(12.0 + sw - 2.0, 18.6, z + 6.5), House.p3(14.0, 18.6, z + 6.5), Color("241712"), false)
		House.box(ci, 12.5, 10.0, z - 1.0, sw - 1.0, 8.8, 1.4, WOOD)
	# Finished craft pieces displayed along the top ledge
	var hue: Color = {
		"tea": Color("5f9256"), "wine": Color("9f4a2e"), "silk": Color("4a74b6"),
		"paper": Color("f0e5c8"), "incense": Color("c48a42"), "tools": Color("9aa6b2"), "china": Color("b8dce8"),
	}.get(ware, WOOD_LT)
	var count := maxi(4, int(sw / 13.0))
	for i in count:
		var gx := 18.0 + float(i) * (sw - 12.0) / float(maxi(1, count - 1))
		match ware:
			"tea":
				# Glazed celadon tea jars with red paper lids
				House.disc(ci, gx, 14.2, 22.2, 3.2, hue.darkened(0.10 * (i % 2)))
				House.disc(ci, gx, 14.2, 25.5, 2.5, hue.lightened(0.16))
				House.disc(ci, gx, 14.2, 27.6, 1.5, Color("b8382c"))
			"wine":
				# Gourd-necked wine flagons with crimson seals
				House.disc(ci, gx, 14.2, 22.2, 3.3, Color("6c3a25").lightened(0.08 * (i % 2)))
				House.disc(ci, gx, 14.2, 26.0, 2.0, Color("8a4d30"))
				House.disc(ci, gx, 14.2, 28.0, 1.4, Color("c43b2c"))
			"silk":
				# Stacked dyed silk bolts in indigo, crimson, jade, and gold
				var scol: Color = [Color("4a74b6"), Color("b8443c"), Color("4e9478"), Color("d2a246")][i % 4]
				House.rod(ci, Vector3(gx - 3.0, 13.5, 24.0), Vector3(gx + 3.0, 15.2, 24.0), scol, 3.8)
				House.rod(ci, Vector3(gx - 2.6, 13.8, 27.0), Vector3(gx + 2.6, 15.0, 27.0), scol.lightened(0.18), 3.0)
			"paper":
				# Neatly bound reams of cream xuan paper tied with red cord
				House.box(ci, gx - 4.0, 11.2, 22.0, 8.0, 6.0, 4.2, Color("f0e5c8").darkened(0.05 * (i % 2)))
				ci.draw_line(House.p3(gx, 11.2, 26.3), House.p3(gx, 17.2, 26.3), Color("b8392e"), 1.0)
			"incense":
				# Lacquer spice jars & bundled joss-stick tubes
				House.disc(ci, gx, 14.2, 22.2, 2.8, Color("6a3a22"))
				House.disc(ci, gx, 14.2, 25.4, 2.4, GOLD if i % 2 == 0 else Color("c48a42"))
				for s in 3:
					House.rod(ci, Vector3(gx - 1.2 + s * 1.2, 14.0, 25.4), Vector3(gx - 1.2 + s * 1.2, 14.0, 29.8), Color("e6c278"), 0.8)
			"tools":
				# Racked chisels, tongs, and forged iron blades
				House.rod(ci, Vector3(gx - 2.0, 13.5, 22.4), Vector3(gx + 2.0, 15.0, 28.5), Color("adb8c4"), 1.8)
				House.rod(ci, Vector3(gx - 2.0, 13.5, 22.4), Vector3(gx - 0.8, 14.0, 24.4), Color("5e3824"), 2.2)
			_:
				# Blue-and-white celadon porcelain vases
				House.disc(ci, gx, 14.2, 22.2, 3.0, Color("d8e8f0"))
				House.disc(ci, gx, 14.2, 25.2, 3.4, Color("3c6ca4"))
				House.disc(ci, gx, 14.2, 27.6, 2.2, Color("eef6fa"))

static func _workbench(ci: CanvasItem, w: float, d: float) -> void:
	var bw := w * 0.46
	var by := d - 34.0
	# Four stout legs + beveled solid wood slab top
	for lx: float in [15.0, 14.0 + bw - 4.0]:
		for ly: float in [by + 1.0, by + 10.0]:
			House.box(ci, lx, ly, 0.0, 3.2, 3.2, 8.0, DARK)
	House.box(ci, 13.5, by, 7.6, bw + 1.0, 13.5, 2.4, WOOD_LT)
	ci.draw_line(House.p3(14.5, by + 13.0, 10.0), House.p3(14.0 + bw, by + 13.0, 10.0), GOLD.darkened(0.25), 0.9)

static func _tray(ci: CanvasItem, x: float, y: float, z: float, hue: Color) -> void:
	House.disc(ci, x, y, z, 11.2, Color("b48c50"))
	House.ring(ci, x, y, z + 0.6, 11.0, Color("7d5c2e"), 1.0)
	House.disc(ci, x, y, z + 1.5, 9.4, hue)
	House.disc(ci, x - 1.5, y - 1.0, z + 2.0, 5.2, hue.lightened(0.16))

static func _tea(ci: CanvasItem, w: float, d: float) -> void:
	# Multi-tier bamboo withering rack with fragrant green & roasted tea trays
	for x: float in [w - 40.0, w - 18.0]:
		House.rod(ci, Vector3(x, 31.0, 0.0), Vector3(x, 31.0, 22.0), Color("8c7442"), 2.0)
		House.rod(ci, Vector3(x, 66.0, 0.0), Vector3(x, 66.0, 22.0), Color("8c7442"), 2.0)
	for i in 3:
		_tray(ci, w - 29.0, 34.0 + i * 16.0, 2.0 + float(i % 2) * 7.5, Color("669a50").darkened(i * 0.07))
	# Brick tea-roasting wok over gentle charcoal glow near workbench
	House.disc(ci, 24.0, d - 27.0, 10.2, 6.2, Color("3c3430"))
	House.disc(ci, 24.0, d - 27.0, 11.2, 4.8, Color("78a654"))
	# Celadon tasting teapot & cups on bench right
	House.disc(ci, 40.0, d - 27.5, 10.2, 3.6, Color("84bca2"))
	House.disc(ci, 40.0, d - 27.5, 13.0, 2.2, Color("a6d6bc"))
	House.disc(ci, 47.0, d - 25.0, 10.2, 1.8, Color("e6efe8"))

static func _wine(ci: CanvasItem, w: float, d: float) -> void:
	# Four glazed earthenware fermentation vats with red cloth & rope seals
	for i in 4:
		var vx := w - 38.0 + float(i % 2) * 19.0
		var vy := 35.0 + float(i / 2) * 23.0
		House.disc(ci, vx, vy, 0.0, 7.2, Color("5a301e"))
		House.disc(ci, vx, vy, 5.5, 8.4, Color("7b442a"))
		House.disc(ci, vx, vy, 10.5, 7.2, Color("925434"))
		House.ring(ci, vx, vy, 11.2, 6.8, Color("c4a46c"), 1.0)
		House.disc(ci, vx, vy, 12.6, 5.4, Color("b83a2c"))
		House.disc(ci, vx, vy, 13.2, 2.6, Color("e8c468"))
	# Copper distillation pot & tasting bowl on workbench
	House.disc(ci, 25.0, d - 27.0, 10.2, 5.6, Color("b67442"))
	House.disc(ci, 25.0, d - 27.0, 14.0, 3.2, Color("d4985a"))
	House.rod(ci, Vector3(25.0, d - 27.0, 15.5), Vector3(38.0, d - 26.0, 12.5), Color("8c7442"), 1.6)
	House.disc(ci, 41.0, d - 26.0, 10.2, 3.6, Color("efe3c0"))

static func _silk(ci: CanvasItem, w: float, d: float) -> void:
	# Tall timber Song draw-loom with warped indigo & gold silk threads
	var lx := w - 44.0
	House.box(ci, lx, 33.0, 0.0, 30.0, 32.0, 6.5, WOOD)
	for px: float in [lx + 1.5, lx + 28.5]:
		for py: float in [36.0, 60.0]:
			House.rod(ci, Vector3(px, py, 6.5), Vector3(px, py, 30.0), WOOD_LT, 2.2)
	House.rod(ci, Vector3(lx + 1.0, 36.0, 29.5), Vector3(lx + 29.0, 36.0, 29.5), DARK, 2.6)
	House.rod(ci, Vector3(lx + 1.0, 60.0, 29.5), Vector3(lx + 29.0, 60.0, 29.5), DARK, 2.6)
	# Woven azure brocade sheet stretched diagonally across the loom
	House.quad(ci, House.p3(lx + 2.5, 37.0, 10.0), House.p3(lx + 27.5, 37.0, 10.0),
		House.p3(lx + 27.5, 58.0, 24.0), House.p3(lx + 2.5, 58.0, 24.0), Color("3c65a6"))
	for i in 6:
		var sx := lx + 5.0 + float(i) * 4.0
		ci.draw_line(House.p3(sx, 37.0, 10.2), House.p3(sx, 58.0, 24.2), Color("e8cf8f", 0.85), 0.9)
	# Wooden shuttle bar & dyed silk bolts on workbench
	House.rod(ci, Vector3(lx + 6.0, 47.0, 17.5), Vector3(lx + 24.0, 47.0, 17.5), Color("d64838"), 2.0)
	for i in 3:
		var col: Color = [Color("c24842"), Color("4f9478"), Color("e0b854")][i]
		House.rod(ci, Vector3(17.0 + i * 11.5, d - 30.0, 11.6), Vector3(25.0 + i * 11.5, d - 24.0, 11.6), col, 4.2)

static func _paper(ci: CanvasItem, w: float, d: float) -> void:
	# Stone pulp soaking vat with bamboo deckle-screen frame
	var vx := w - 44.0
	House.box(ci, vx, 34.0, 0.0, 30.0, 24.0, 9.5, Color("666a6e"))
	House.quad(ci, House.p3(vx + 2.5, 36.5, 9.8), House.p3(vx + 27.5, 36.5, 9.8),
		House.p3(vx + 27.5, 55.5, 9.8), House.p3(vx + 2.5, 55.5, 9.8), Color("dce6e0"), false)
	# Bamboo mesh frame resting across the pulp vat
	House.quad(ci, House.p3(vx + 6.0, 40.0, 10.4), House.p3(vx + 24.0, 40.0, 10.4),
		House.p3(vx + 24.0, 52.0, 10.4), House.p3(vx + 6.0, 52.0, 10.4), Color("b89658", 0.55), true)
	# Heavy timber drying board leaning with pale xuan sheets
	House.box(ci, w - 38.0, 62.0, 0.0, 22.0, 5.0, 18.0, WOOD)
	House.quad(ci, House.p3(w - 36.0, 67.2, 2.5), House.p3(w - 18.0, 67.2, 2.5),
		House.p3(w - 18.0, 67.2, 16.0), House.p3(w - 36.0, 67.2, 16.0), Color("f5eedc"), false)
	# Stacked pressed xuan paper sheets & stone weight on workbench
	for i in 5:
		House.quad(ci, House.p3(17.0, d - 32.0, 10.2 + i * 1.1), House.p3(42.0, d - 32.0, 10.2 + i * 1.1),
			House.p3(42.0, d - 22.5, 10.2 + i * 1.1), House.p3(17.0, d - 22.5, 10.2 + i * 1.1),
			Color("f6eed8").darkened(i * 0.025), false)
	House.box(ci, 25.0, d - 29.0, 15.6, 8.0, 4.0, 2.8, Color("5a6268"))

static func _incense(ci: CanvasItem, w: float, d: float) -> void:
	# Tiered spice drying trays with golden sandalwood powder & rolled sticks
	for i in 3:
		_tray(ci, w - 30.0, 34.0 + i * 17.5, 1.0, [Color("c48a44"), Color("9e5a38"), Color("d4a854")][i])
	# Bronze tripod test-censer on workbench with glowing coal & rising incense wisps
	House.disc(ci, 26.0, d - 27.0, 10.2, 5.8, Color("6e522c"))
	House.disc(ci, 26.0, d - 27.0, 13.8, 4.8, Color("9e7a3c"))
	House.disc(ci, 26.0, d - 27.0, 15.2, 3.2, Color("d85a2e"))
	for s in 3:
		House.rod(ci, Vector3(24.5 + s * 1.5, d - 27.0, 15.2), Vector3(24.2 + s * 1.6, d - 27.0, 21.5), Color("d6a452"), 0.9)
		ci.draw_circle(House.p3(24.2 + s * 1.6, d - 27.0, 22.0), 1.0, Color("ff7a38"))
	for i in 4:
		var z := 24.0 + float(i) * 5.2
		var off := sin(float(i) * 1.4) * 2.2
		ci.draw_circle(House.p3(26.0 + off, d - 27.0, z), 2.4 + float(i) * 0.7, Color(0.95, 0.92, 0.84, 0.24 - float(i) * 0.04))
	# Stone spice mortar & pestle on right side of workbench
	House.disc(ci, 43.0, d - 26.5, 10.2, 4.0, Color("6d6a62"))
	House.disc(ci, 43.0, d - 26.5, 12.6, 2.8, Color("c89448"))
	House.rod(ci, Vector3(43.0, d - 26.5, 12.6), Vector3(46.0, d - 24.5, 17.2), Color("8f8a7c"), 1.6)

static func _tools(ci: CanvasItem, w: float, d: float) -> void:
	# Brick hearth furnace with glowing coal mouth & wooden bellows
	House.box(ci, w - 42.0, 31.0, 0.0, 28.0, 20.0, 15.0, Color("723e30"))
	House.box(ci, w - 38.0, 33.0, 15.0, 12.0, 10.0, 11.0, Color("5a3228"))
	House.quad(ci, House.p3(w - 37.0, 51.2, 2.5), House.p3(w - 19.0, 51.2, 2.5),
		House.p3(w - 19.0, 51.2, 10.0), House.p3(w - 37.0, 51.2, 10.0), Color("ff9234"), false)
	House.quad(ci, House.p3(w - 34.0, 51.3, 4.0), House.p3(w - 22.0, 51.3, 4.0),
		House.p3(w - 22.0, 51.3, 8.2), House.p3(w - 34.0, 51.3, 8.2), Color("ffe484"), false)
	# Horned iron anvil on stout oak stump + water quenching trough
	House.disc(ci, w - 28.0, 63.0, 0.0, 6.2, Color("543824"))
	House.box(ci, w - 35.0, 59.5, 5.5, 15.0, 7.5, 5.8, Color("4c525a"))
	House.box(ci, w - 36.5, 60.5, 9.5, 18.0, 5.5, 2.2, Color("6c7580"))
	House.box(ci, w - 46.0, 56.0, 0.0, 9.0, 14.0, 6.5, DARK)
	House.quad(ci, House.p3(w - 44.5, 57.5, 6.7), House.p3(w - 38.5, 57.5, 6.7),
		House.p3(w - 38.5, 68.5, 6.7), House.p3(w - 44.5, 68.5, 6.7), Color("428898"), false)
	# Forged blades, hammers & tongs laid out on workbench
	for i in 3:
		House.rod(ci, Vector3(18.0 + i * 11.0, d - 31.0, 10.4), Vector3(23.0 + i * 11.0, d - 22.5, 10.4), Color("c8d2da"), 2.3)
		House.rod(ci, Vector3(18.0 + i * 11.0, d - 31.0, 10.4), Vector3(19.5 + i * 11.0, d - 28.4, 10.4), Color("6a3a22"), 2.8)

static func _china(ci: CanvasItem, w: float, d: float) -> void:
	# Domed terracotta dragon-kiln with glowing firing port & chimney
	House.disc(ci, w - 28.0, 44.0, 0.0, 16.5, Color("8a4d34"))
	House.disc(ci, w - 28.0, 44.0, 8.5, 14.2, Color("a35e3e"))
	House.disc(ci, w - 28.0, 44.0, 15.5, 9.5, Color("8c4d32"))
	House.disc(ci, w - 28.0, 44.0, 21.0, 4.8, Color("663826"))
	# Glowing kiln firebox arch on front face
	House.quad(ci, House.p3(w - 33.0, 58.0, 2.0), House.p3(w - 23.0, 58.0, 2.0),
		House.p3(w - 23.0, 58.0, 9.5), House.p3(w - 33.0, 58.0, 9.5), Color("ff9a3c"), false)
	House.quad(ci, House.p3(w - 31.0, 58.2, 3.2), House.p3(w - 25.0, 58.2, 3.2),
		House.p3(w - 25.0, 58.2, 7.6), House.p3(w - 31.0, 58.2, 7.6), Color("ffe68e"), false)
	# Potter's wooden wheel with wet celadon vase being shaped on workbench
	House.disc(ci, 27.0, d - 27.0, 10.2, 6.8, Color("7f766a"))
	House.ring(ci, 27.0, d - 27.0, 10.8, 6.4, WOOD_LT, 1.0)
	House.disc(ci, 27.0, d - 27.0, 11.4, 4.0, Color("c4d8e0"))
	House.disc(ci, 27.0, d - 27.0, 14.8, 3.2, Color("dceef4"))
	House.disc(ci, 27.0, d - 27.0, 17.4, 2.0, Color("3c6ca4"))
	# Glaze bowl & painting brush beside the wheel
	House.disc(ci, 44.0, d - 26.0, 10.2, 3.0, Color("3c6ca4"))

## The Spirit Vault (灵石庄): glowing octagonal Bagua containment array, twin spirit-crystal racks,
## gilded bullion chests, and ledger counter with imperial spirit notes (灵票) & brass scales.
static func vault(ci: CanvasItem, w: float, d: float) -> void:
	var cx := w * 0.50
	var cy := d * 0.55
	# 1. Luminous inlaid octagonal jade-gold Spirit Containment Array on the vault floor
	House.disc(ci, cx, cy, 0.2, 23.0, Color(JADE, 0.14))
	House.disc(ci, cx, cy, 0.3, 15.0, Color(JADE, 0.18))
	House.ring(ci, cx, cy, 0.4, 22.5, Color(GOLD, 0.58), 1.3)
	House.ring(ci, cx, cy, 0.45, 14.5, Color(JADE, 0.72), 1.1)
	for k in 8:
		var ang := float(k) * TAU / 8.0
		ci.draw_line(
			House.p3(cx + cos(ang) * 14.5, cy + sin(ang) * 14.5, 0.5),
			House.p3(cx + cos(ang) * 22.5, cy + sin(ang) * 22.5, 0.5),
			Color(GOLD, 0.55), 1.0, true
		)
	# 2. Twin heavy ironbound rosewood vault racks stacked with glowing faceted spirit stones
	for x: float in [11.0, w * 0.53]:
		var rw := w * 0.38
		House.box(ci, x, 9.5, 0.0, rw, 10.0, 26.0, DARK)
		House.box(ci, x - 0.5, 9.0, 25.5, rw + 1.0, 11.0, 2.0, Color("664428"))
		for tier in 2:
			var tz := 5.0 + float(tier) * 11.5
			House.quad(ci, House.p3(x + 2.0, 19.6, tz - 1.0), House.p3(x + rw - 2.0, 19.6, tz - 1.0),
				House.p3(x + rw - 2.0, 19.6, tz + 8.5), House.p3(x + 2.0, 19.6, tz + 8.5), Color("1e1412"), false)
			for i in 4:
				var sx := x + 6.5 + float(i) * (rw - 13.0) / 3.0
				var at := House.p3(sx, 19.2, tz + 1.2)
				var col := Color("7ce0e8").lightened(0.14 * ((i + tier) % 3))
				ci.draw_circle(at + Vector2(0, -3.2), 4.6, Color(col, 0.22))
				ci.draw_colored_polygon(PackedVector2Array([
					at + Vector2(-2.9, 0.0), at + Vector2(-1.4, -6.2), at + Vector2(0.0, -7.6),
					at + Vector2(1.8, -5.6), at + Vector2(2.9, 0.0), at + Vector2(0.0, 1.8),
				]), col)
				ci.draw_line(at + Vector2(-0.6, -6.4), at + Vector2(-0.6, 0.2), Color("e6ffff"), 0.8)
	# 3. Ironbound gilded spirit-bullion chest flanking the vault east side
	House.box(ci, w - 28.0, d - 44.0, 0.0, 15.0, 11.0, 9.5, Color("643222"))
	House.box(ci, w - 28.5, d - 44.5, 9.0, 16.0, 12.0, 2.2, Color("7e402a"))
	ci.draw_line(House.p3(w - 20.5, d - 33.0, 1.0), House.p3(w - 20.5, d - 33.0, 11.0), GOLD, 2.0)
	# 4. Carved rosewood vault teller counter with imperial spirit notes (灵票), vermilion seal & brass scales
	House.box(ci, 13.0, d - 31.0, 0.0, w - 48.0, 12.0, 11.5, WOOD)
	House.box(ci, 12.5, d - 31.5, 11.0, w - 47.0, 13.0, 1.8, WOOD_LT)
	# Unrolled spirit-note ledger & cinnabar seal pad
	House.quad(ci, House.p3(19.0, d - 28.5, 13.0), House.p3(38.0, d - 28.5, 13.0),
		House.p3(38.0, d - 20.5, 13.0), House.p3(19.0, d - 20.5, 13.0), Color("f4e2a8"), false)
	House.quad(ci, House.p3(23.0, d - 26.5, 13.2), House.p3(28.5, d - 26.5, 13.2),
		House.p3(28.5, d - 22.5, 13.2), House.p3(23.0, d - 22.5, 13.2), Color("bc382c"), false)
	# Brass spirit-stone weighing scale & cut crystal sample on counter right
	House.disc(ci, 52.0, d - 25.0, 13.0, 4.0, Color("6b5632"))
	House.rod(ci, Vector3(52.0, d - 25.0, 13.0), Vector3(52.0, d - 25.0, 21.0), GOLD, 1.4)
	House.rod(ci, Vector3(47.0, d - 25.0, 20.2), Vector3(57.0, d - 25.0, 20.2), GOLD, 1.1)
	House.disc(ci, 47.0, d - 25.0, 15.8, 2.2, GOLD.darkened(0.15))
	House.disc(ci, 57.0, d - 25.0, 15.8, 2.2, JADE)
