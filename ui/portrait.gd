class_name Portrait
extends Control
## A framed painterly guofeng portrait with live elemental, realm, mood, and scar overlays.

const SHADER := preload("res://ui/portrait.gdshader")

var d: Dictionary = {}:
	set(v):
		d = v
		if is_node_ready(): sync_portrait()
var frame := Look.GOLD
var _art: TextureRect
var _overlay: Control
var _mat: ShaderMaterial
var _params := {}

static func make(who: Dictionary, px := 56.0) -> Portrait:
	var p := Portrait.new()
	p.d = who
	p.custom_minimum_size = Vector2(px, px * 1.25)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

## Computes shader uniforms and frame ornamentation tier from a disciple or leader face dict.
static func overlay_params(who: Dictionary) -> Dictionary:
	var law: String = str(who.get("law", ""))
	var has_el: bool = Data.LAWS.has(law)
	var el_col: Color = Look.EL[Data.LAWS[law].el] if has_el else Color(0.0, 0.0, 0.0)
	var stage_i: int = clampi(int(who.get("stage", 0)), 0, Data.STAGES.size() - 1)
	var realm: int = int(Data.STAGES[stage_i].realm)
	var tier := 0
	if realm >= 4: tier = 4
	elif realm == 3: tier = 3
	elif realm == 2: tier = 2
	var glow := 0.0
	var r_col := Color("f5cc66")
	match tier:
		2:
			glow = 0.22
			r_col = el_col.lerp(Color("a8e0c8"), 0.45) if has_el else Color("b4d2d8")
		3:
			glow = 0.48
			r_col = Color("f2be4c")
		4:
			glow = 0.78
			r_col = Color("f8e38c").lerp(el_col if has_el else Color("8ce8c8"), 0.25)
	var mood: float = float(who.get("mood", 60.0))
	var desat := clampf((30.0 - mood) / 30.0, 0.0, 1.0) * 0.34 if mood < 30.0 else 0.0
	var warmth := clampf((mood - 72.0) / 28.0, 0.0, 1.0) * 0.22 if mood >= 75.0 else 0.0
	var scars: Variant = who.get("scars", [])
	var scarred: bool = scars is Array and (scars as Array).size() > 0
	return {
		"el_color": el_col,
		"el_strength": 0.28 if has_el else 0.0,
		"mood_desat": desat,
		"mood_warmth": warmth,
		"realm_tier": tier,
		"realm_glow": glow,
		"realm_color": r_col,
		"scarred": scarred,
		"has_el": has_el,
	}

func _ready() -> void:
	sync_portrait()

func _ensure_children() -> void:
	if _art != null:
		return
	_art = TextureRect.new()
	_art.name = "Art"
	_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_art.offset_left = 2.0
	_art.offset_top = 2.0
	_art.offset_right = -2.0
	_art.offset_bottom = -2.0
	_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	_art.material = _mat
	add_child(_art)

	_overlay = Control.new()
	_overlay.name = "Frame"
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.draw.connect(_draw_frame)
	add_child(_overlay)

func sync_portrait() -> void:
	_ensure_children()
	_params = overlay_params(d)
	var face := Pictures.face(d)
	var entry := Portraits.pick(d)
	_art.texture = face if face else Portraits.texture(entry)
	var ec: Color = _params.el_color
	var rc: Color = _params.realm_color
	_mat.set_shader_parameter("el_color", Vector3(ec.r, ec.g, ec.b))
	_mat.set_shader_parameter("el_strength", float(_params.el_strength))
	_mat.set_shader_parameter("mood_desat", float(_params.mood_desat))
	_mat.set_shader_parameter("mood_warmth", float(_params.mood_warmth))
	_mat.set_shader_parameter("realm_glow", float(_params.realm_glow))
	_mat.set_shader_parameter("realm_color", Vector3(rc.r, rc.g, rc.b))
	queue_redraw()
	if _overlay:
		_overlay.queue_redraw()

func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Look.INK)

func _draw_frame() -> void:
	if _overlay == null:
		return
	var s := _overlay.size
	if s.x <= 0.0 or s.y <= 0.0:
		return
	if _params.is_empty():
		_params = overlay_params(d)
	# What the demonic way does to a face, once everyone knows. Until there is a picture for it, a stain rises from below.
	var stained: bool = Demonic.openly(d)
	if stained:
		var deep := Demonic.deep(d)
		var mark := Pictures.find("marks/" + ["stain", "deep", "lost"][deep], Vector2i(128, 160))
		var at := Rect2(Vector2(2, 2), s - Vector2(4, 4))
		if mark:
			_overlay.draw_texture_rect(mark, at, false)
		else:
			var up: float = at.size.y * [0.25, 0.45, 0.7][deep]
			var low: float = at.end.y - up
			_overlay.draw_polygon(
				PackedVector2Array([Vector2(at.position.x, low), Vector2(at.end.x, low), at.end, Vector2(at.position.x, at.end.y)]),
				PackedColorArray([Color(0.35, 0.0, 0.08, 0.0), Color(0.35, 0.0, 0.08, 0.0), Color(0.35, 0.0, 0.08, 0.75), Color(0.35, 0.0, 0.08, 0.75)]))
	var tier: int = int(_params.realm_tier)
	var has_el: bool = bool(_params.has_el)
	var el_col: Color = _params.el_color
	var border_col: Color = Look.LINE
	if stained:
		border_col = Look.CINNABAR
	elif tier == 2:
		border_col = Color("9abeb6") if not has_el else el_col.lerp(Color("d6dfd8"), 0.55)
	elif tier == 3:
		border_col = frame
	elif tier >= 4:
		border_col = Color("fff0a4")

	# Outer dark bevel + main border
	_overlay.draw_rect(Rect2(Vector2(0.5, 0.5), s - Vector2(1.0, 1.0)), Look.INK, false, 1.5)
	var bw := 2.0 if tier >= 3 else 1.5
	_overlay.draw_rect(Rect2(Vector2(1.5, 1.5), s - Vector2(3.0, 3.0)), border_col, false, bw)

	# Compact mode for small thumbnails (< 56px): clean border + subtle elemental pip only
	if s.x < 56.0:
		if has_el:
			_overlay.draw_circle(Vector2(s.x - 5.5, 5.5), 2.6, Look.INK)
			_overlay.draw_circle(Vector2(s.x - 5.5, 5.5), 1.8, el_col)
		if bool(_params.scarred):
			_overlay.draw_line(Vector2(s.x - 8.0, s.y - 4.0), Vector2(s.x - 4.0, s.y - 8.0), Look.CINNABAR, 1.6)
		return

	# Inner hairline for refined lacquer depth
	var inner_col := Color(border_col, 0.45) if tier >= 2 or stained else Color(Look.LINE, 0.35)
	_overlay.draw_rect(Rect2(Vector2(4.0, 4.0), s - Vector2(8.0, 8.0)), inner_col, false, 1.0)

	# Ornate corner brackets for Foundation (2), Golden Core (3), and Endless celestial (4+)
	if tier >= 2:
		var arm := clampf(s.x * 0.14, 7.0, 14.0)
		var accent: Color = Color("8ce8c8") if tier >= 4 else (el_col if has_el else border_col)
		for corner: Array in [
			[Vector2(2.0, 2.0), Vector2(1, 0), Vector2(0, 1)],
			[Vector2(s.x - 2.0, 2.0), Vector2(-1, 0), Vector2(0, 1)],
			[Vector2(2.0, s.y - 2.0), Vector2(1, 0), Vector2(0, -1)],
			[Vector2(s.x - 2.0, s.y - 2.0), Vector2(-1, 0), Vector2(0, -1)],
		]:
			var o: Vector2 = corner[0]
			var dx: Vector2 = corner[1]
			var dy: Vector2 = corner[2]
			_overlay.draw_line(o, o + dx * arm, border_col, 2.2)
			_overlay.draw_line(o, o + dy * arm, border_col, 2.2)
			if tier >= 3:
				# Cloud-scroll inner hook
				var inner_o := o + (dx + dy) * 3.5
				_overlay.draw_line(inner_o, inner_o + dx * (arm * 0.55), accent, 1.4)
				_overlay.draw_line(inner_o, inner_o + dy * (arm * 0.55), accent, 1.4)
				_overlay.draw_circle(inner_o + (dx + dy) * 1.2, 1.5, border_col)

	# Delicate gold-leaf / celestial qi motes along the outer margin for Golden Core+
	if tier >= 3:
		var mote_col := Color(0.98, 0.85, 0.45, 0.72) if tier == 3 else Color(0.88, 0.96, 0.82, 0.78)
		var seed_v := int(d.get("look", 0))
		var n_motes := 4 if tier == 3 else 6
		for i in n_motes:
			var side := -1.0 if i % 2 == 0 else 1.0
			var mx := (0.09 + ((seed_v + i * 37) % 9) * 0.008) * s.x if side < 0 else (0.91 - ((seed_v + i * 29) % 9) * 0.008) * s.x
			var my := (0.18 + (i / float(n_motes)) * 0.64) * s.y
			var r := 1.0 + float(i % 2) * 0.45
			_overlay.draw_circle(Vector2(mx, my), r + 0.9, Color(mote_col.r, mote_col.g, mote_col.b, 0.22))
			_overlay.draw_circle(Vector2(mx, my), r, mote_col)

	# Elemental corner jewel (upper-right)
	if has_el:
		var jew := Vector2(s.x - 8.5, 8.5)
		_overlay.draw_circle(jew, 4.2, Look.INK)
		_overlay.draw_circle(jew, 3.2, border_col)
		_overlay.draw_circle(jew, 2.2, el_col)
		_overlay.draw_circle(jew + Vector2(-0.6, -0.7), 0.7, Color.WHITE)

	# Cinnabar scar sigil (lower-right, clear of face)
	if bool(_params.scarred):
		var sc := Vector2(s.x - 10.0, s.y - 10.0)
		_overlay.draw_circle(sc, 5.2, Color(Look.INK, 0.82))
		_overlay.draw_line(sc + Vector2(-3.0, 3.0), sc + Vector2(3.0, -3.0), Look.CINNABAR, 1.9)
		_overlay.draw_line(sc + Vector2(-1.4, -2.4), sc + Vector2(2.4, 1.4), Look.CINNABAR.lightened(0.15), 1.3)
