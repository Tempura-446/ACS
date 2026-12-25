extends SceneTree
## Lists every picture the game can take from art/pictures and checks the ones that are there.
## Run: godot --headless -s tools/slots.gd          names, sizes, and whether a picture exists
func _initialize() -> void:
	var known := Pictures.slots()
	for n: String in known: print("%-34s %4d x %-4d %s" % [n, known[n].x, known[n].y, "picture" if ResourceLoader.exists(Pictures.DIR + n + ".png") else "drawn by code"])
	var wrong := Pictures.problems()
	for p: String in wrong: printerr(p)
	quit(1 if wrong else 0)
