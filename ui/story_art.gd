class_name StoryArt
extends Control
## The paintings of the long scroll. art/pictures/story/chapter-1.png to -5.png (388 x 200) and foe-<id>.png (128 x 160)
## are used when they are there; until then a chapter is a few washes of ink, and an enemy is a borrowed face.

const SIZE := Vector2i(388, 200)
## sky above, sky below, hills, and where the sun or moon stands with its colour
const WASH := [
	[Color("c9c4b4"), Color("8f9a94"), Color("4c5a58"), Vector2(0.76, 0.3), Color("efe6cf")],
	[Color("6d86a0"), Color("b9b39a"), Color("2f4452"), Vector2(0.2, 0.34), Color("d8dfe6")],
	[Color("8a4a34"), Color("d99a5b"), Color("4a2620"), Vector2(0.6, 0.5), Color("ffd48a")],
	[Color("241f33"), Color("6b3b45"), Color("151222"), Vector2(0.3, 0.26), Color("e9b0a0")],
	[Color("3a2a16"), Color("e6b75c"), Color("22160c"), Vector2(0.5, 0.36), Color("fff1c4")],
]
var chapter := 1

static func make(n: int) -> Control:
	var tex := Pictures.find("story/chapter-%d" % n, SIZE)
	if tex:
		var t := TextureRect.new()
		t.texture = tex
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.custom_minimum_size = Vector2(0, 176)
		return t
	var a := StoryArt.new()
	a.chapter = clampi(n, 1, 5)
	a.custom_minimum_size = Vector2(0, 176)
	a.clip_contents = true
	return a

## The enemy: a shape in the mist until we know who they are.
static func foe(g: Dictionary, id := "", px := 128.0) -> Control:
	var known: bool = id != "" or g.story.known
	var tex := Pictures.find("story/foe-%s" % (id if id else g.story.foe), Vector2i(128, 160)) if known or g.has("story") and g.story.on else null
	var out: Control
	if tex:
		var t := TextureRect.new()
		t.texture = tex
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.custom_minimum_size = Vector2(px, px * 1.25)
		out = t
	else: out = Portrait.make(Story.face(g), px)
	out.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if not known: out.modulate = Color(0.06, 0.05, 0.08)
	return out

func _draw() -> void:
	var w: Array = WASH[chapter - 1]
	for i in 22: draw_rect(Rect2(0, size.y * i / 22.0, size.x, size.y / 22.0 + 1), w[0].lerp(w[1], i / 21.0))
	var sun: Vector2 = w[3] * size
	for i in 5: draw_circle(sun, 46.0 - i * 6, Color(w[4], 0.1 + 0.06 * i))
	draw_circle(sun, 20, w[4])
	for layer in 4:
		var c: Color = (w[1] as Color).lerp(w[2], 0.25 + 0.25 * layer)
		var pts := PackedVector2Array()
		var base: float = size.y * (0.52 + 0.13 * layer)
		for k in 41:
			var x := k / 40.0
			var up := sin(x * (5.0 + layer * 2.3) + chapter * 1.7 + layer * 2.1) * 20.0 + sin(x * (13.0 + layer * 3.0) + chapter * 0.9) * 8.0
			if layer == 2: up += maxf(0.0, 1.0 - absf(x - w[3].x) * 5.0) * -46.0 * (1.0 if chapter in [1, 5] else -0.4)
			pts.append(Vector2(x * size.x, base + up))
		pts.append(Vector2(size.x, size.y))
		pts.append(Vector2(0, size.y))
		draw_colored_polygon(pts, c)
		# Mist lies between the ridges.
		if layer < 3: for i in 6: draw_rect(Rect2(0, base + 22 + i * 4, size.x, 4), Color(w[1], 0.10 - 0.015 * i))
	draw_rect(Rect2(Vector2.ZERO, size), Look.GOLD, false, 2.0)
