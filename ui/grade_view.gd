class_name GradeView
## A plain sign of a building's grade, until Gemini paints each one: pennants on the front corners, and for the highest
## grade a line of gold along the foot. Pictures named `<type>-g2` and `<type>-g3` take its place.

const CLOTH := ["", "", "3f9d86", "b8342a"]

static func outside(ci: CanvasItem, grade: int, w: float, d: float) -> void:
	if grade < 2: return
	if grade > 2: ci.draw_polyline(PackedVector2Array([House.p3(0, d, 5), House.p3(w, d, 5), House.p3(w, 0, 5)]), Color("e8c057"), 2.2)
	for at: Vector2 in [Vector2(2, d - 1), Vector2(w - 1, 2)]: _pennant(ci, House.p3(at.x, at.y), grade)

static func inside(ci: CanvasItem, grade: int, w: float, d: float) -> void:
	if grade < 2: return
	var edge := PackedVector2Array([House.p3(2, 2), House.p3(w - 2, 2), House.p3(w - 2, d - 2), House.p3(2, d - 2), House.p3(2, 2)])
	ci.draw_polyline(edge, Color(CLOTH[grade]), 3.0)
	if grade > 2: ci.draw_polyline(edge, Color("e8c057"), 1.2)

static func _pennant(ci: CanvasItem, foot: Vector2, grade: int) -> void:
	var top := foot - Vector2(0, 50)
	ci.draw_line(foot, top, Color("3a2418"), 3.2)
	ci.draw_line(foot - Vector2(0.5, 0), top - Vector2(0.5, 0), Color("8a5a34"), 1.4)
	var cloth := PackedVector2Array([top + Vector2(1, 3), top + Vector2(13, 5), top + Vector2(12, 28), top + Vector2(7, 23), top + Vector2(1, 27)])
	ci.draw_colored_polygon(cloth, Color(CLOTH[grade]))
	ci.draw_polyline(cloth, Color("2a1712"), 1.0)
	for i in grade - 1: ci.draw_circle(top + Vector2(7, 10 + i * 7), 2.2, Color("f3d98a"))
	ci.draw_circle(top, 2.6, Color("e8c057"))
