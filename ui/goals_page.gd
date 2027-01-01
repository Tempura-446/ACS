class_name GoalsPage
extends RefCounted
## The long road 长路: what is open to the sect, as pictures; what it has set its heart on; what it has behind it; and the burden it
## carries, which stands in the valley and is opened there (see ScenePlay).

const PICS := ["room/dorm", "room/field", "room/kitchen", "room/hall", "tenets/incense", "room/alchemy", "room/yard", "banners/sword", "room/library", "heavens/steady", "room/altar", "room/forge",
	"room/outer", "banners/field", "items/page", "items/sword-plain", "heavens/9", "items/compass", "tenets/letters", "story/foe-mask", "tenets/kin", "tenets/road", "items/lantern", "relics/banner"]

var h: Hud
var g: Dictionary:
	get: return h.g

static func open(land: Dictionary) -> bool: return land.goal >= Goals.FREE

static func picture(i: int, px := Vector2(84, 66)) -> Control:
	var p: String = PICS[i]
	return Tile.room(p.get_slice("/", 1), "timber", px) if p.begins_with("room/") else Tile.pic(func() -> Texture2D: return Tile.picture(p), px)

func show() -> void:
	h.close_modal()
	h._open_sheet("goals", "The long road 长路", func() -> String: return str([g.goal, g.paths, g.burden.now.get("k", ""), g.burden.past.size(), int(g.time / Data.HOUR / 4)]), _body)

func _body() -> void:
	h.hint("goals", "From here on there is no single path. Whatever you reach counts, in any order. Set your heart on one of them: a day later its gift is doubled.")
	if Burden.on(g):
		h.body.add_child(h._card(_head(), func() -> void:
			h.close_sheet()
			h.main.scenes.go_burden(true)
			burden()))
	var all := Goals.all_open(g)
	if all:
		h.body.add_child(h.section("Open to us"))
		h.body.add_child(h.grid(all.map(_goal)))
	var done := range(Goals.FREE, Goals.LIST.size()).filter(func(i: int) -> bool: return Goals.reached(g, i))
	if done:
		h.body.add_child(h.section("Behind us"))
		h.body.add_child(h.grid(done.map(func(i: int) -> Control: return h.tile(picture(i, Vector2(56, 40)), Goals.LIST[i][0], _look.bind(i), {"soft": true})), 4))
	var past: Array = g.burden.past
	if past:
		h.body.add_child(h.section("Carried"))
		var tiles := []
		for p: Array in past.slice(-8):
			var x: Dictionary = Burden.LIST[p[0]]
			tiles.append(h.tile(Tile.pic(func() -> Texture2D: return Tile.picture(x.pic), Vector2(56, 40)), x.name if not Zh.on else x.han, func() -> void:
				h.toast(x.fail if p[1] == "-1" else x.ends[int(p[1])], "bad" if p[1] == "-1" else "good"), {"soft": true, "rim": Look.tone("bad" if p[1] == "-1" else "good")}))
		h.body.add_child(h.grid(tiles, 4))

func _goal(i: int) -> Control:
	var far := Goals.so_far(g, i)
	var how := {"call": g.paths.eye == i}
	if far[1] > 1: how.under = h.bar(func() -> float:
		var now := Goals.so_far(g, i)
		return now[0] / float(now[1]), Look.GOLD, 6)
	if g.paths.eye == i: how.sign = "tenets/hearth"
	return h.tile(picture(i), Goals.LIST[i][0], _look.bind(i), how)

func _look(i: int) -> void:
	var x: Array = Goals.LIST[i]
	var v := h._modal(x[0], x[1], true)
	v.add_child(picture(i, Vector2(200, 120)))
	if Goals.reached(g, i):
		v.add_child(h.lab("This is behind us.", 17, Look.GOLD))
		v.add_child(h.btn("Close", h.close_modal, true))
		return
	var step := Goals.way(g, i)
	if step.get("text", ""): v.add_child(h.lab(step.text, 17, Look.GOLD))
	v.add_child(h.lab("Gift: %s." % Sim.cost_text(Goals.gift(g, i)), 16, Look.MUTED))
	var eye: bool = g.paths.eye == i
	var set_ := h.btn("Our hearts are set on it" if eye else "Set our hearts on it", func() -> void:
		Goals.point(g, i)
		h.main.sfx.play("good" if not eye else "tap")
		h.close_modal()
		h._build_top()
		show(), not eye)
	var line := [set_]
	if step.get("to", ""): line.append(h.btn("Show me", func() -> void:
		h.close_modal()
		h._to(step.to)))
	line.append(h.btn("Close", h.close_modal))
	v.add_child(h.flow(line))

# --- the burden ---

func _head() -> Control:
	var x := Burden.what(g)
	var words := h.col([h.lab(x.name if not Zh.on else x.han, 19, Look.tone("bad"), true), h.lab(x.cost + ".", 16, Look.MUTED), h.bar(func() -> float: return Burden.left(g), Look.CINNABAR)], 3)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var pic := Tile.pic(func() -> Texture2D: return Tile.picture(x.pic), Vector2(64, 64))
	pic.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return h.row([pic, words], 10)

## The board under it: two deeds and a price. The valley stays as it is above.
func burden() -> void:
	if not Burden.on(g): return
	var x := Burden.what(g)
	var v := h._scene("%s %s" % [Zh.of(x.name), x.han] if not Zh.on else x.han, x.omen)
	(h.modal.get_child(0) as ColorRect).color = Color(0.05, 0.02, 0.02, 0.08)
	h.modal.set_meta("valley", true)
	h.main.sfx.play("bad", 0.7)
	var days := Burden.days(g)
	v.add_child(h.lab("%s%s%s" % [Zh.of(x.cost), "，" if Zh.on else ". ", Zh.of("It will weigh on us for %d more days." % days if days > 1 else "It will be over tomorrow, one way or the other.")], 16, Look.tone("bad")))
	v.add_child(h.bar(func() -> float: return Burden.left(g), Look.CINNABAR))
	var all := []
	for i in 2:
		var k: String = x.ways[i][0]
		var n: int = g.burden.now.n[k]
		var under := h.lab("%d / %d" % [Burden.have(g, i), n], 15, Look.GOLD, true)
		under.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		all.append(h.tile(_way_pic(k), Burden.way(g, i), func() -> void:
			h.close_modal()
			h._to(Burden.where(k)), {"lines": 4, "under": under}))
	var p := Burden.price(g)
	var rich := Burden.can_pay(g)
	var cost := h.lab("%d %s" % [p[1], Zh.of(Data.RES_NAME[p[0]])], 15, Look.GOLD if rich else Look.tone("bad"), true)
	cost.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	all.append(h.tile(Tile.pic(func() -> Texture2D: return Tile.picture("icons/" + p[0]), Vector2(64, 58)), x.pay[2], func() -> void:
		if not Burden.pay(g):
			h.main.sfx.play("bad")
			return
		h.main.sfx.play("coin")
		h.close_modal()
		h.main.save(), {"soft": not rich, "lines": 4, "under": cost}))
	v.add_child(h.grid(all, 3))
	v.add_child(h.btn("Not now", h.close_modal))

static func _way_pic(k: String) -> Control:
	var p: String = {"people": "tenets/kin", "trips": "items/compass", "raids": "banners/sword", "watch": "room/tower", "courts": "room/guest", "tasks": "room/outer", "posts": "items/seal", "craft": "room/forge", "cup": "items/sword-plain",
		"land": "banners/field", "brew": "room/alchemy", "allies": "tenets/letters"}[k]
	return Tile.room(p.get_slice("/", 1), "timber", Vector2(64, 58)) if p.begins_with("room/") else Tile.pic(func() -> Texture2D: return Tile.picture(p), Vector2(64, 58))
