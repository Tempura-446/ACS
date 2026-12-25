extends SceneTree
## Hears what a model makes of real conversations: godot --headless -s tests/voice.gd -- /path/model.gguf [how many]
func _initialize() -> void: go()

func go() -> void:
	Zh.turn(OS.has_environment("ZH"))
	var a := OS.get_cmdline_user_args()
	var v := Voice.new()
	v.config = ConfigFile.new()
	root.add_child(v)
	DirAccess.remove_absolute(Voice.PATH)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://"))
	OS.execute("ln", ["-sf", a[0], ProjectSettings.globalize_path(Voice.PATH)])
	v.on = true
	await v.load_model()
	var g := Sim.new_game(7, "Nine Pines")
	var want := int(a[1]) if a.size() > 1 else 10
	var seen := {}
	var slow := 0
	while v.used + v.refused < want:
		Sim.step(g)
		if g.event: Events.choose(g, 0)
		g.fx.clear()
		if g.time < Data.DAY * 3: continue
		for d: Dictionary in g.disciples:
			if d.task.get("kind", "") not in Mind.SOCIAL or d.task.get("met", false) or seen.get(d.task.topic, 0) > 1: continue
			seen[d.task.topic] = seen.get(d.task.topic, 0) + 1
			var o := Person.find(g, d.task.with)
			await v._write(g, d, o, d.task)
			slow += v.last_ms
			var got: Dictionary = v._ready_talk.get(d.id, {})
			v._ready_talk = {}
			if got: v.used += 1
			print("\n%s\n  %s" % [Voice.brief(g, d, o, d.task), " // ".join(got.lines) if got else "(refused)"])
			d.task = {}
			break
		if g.time > Data.DAY * 60: break
	print("\n%d kept, %d refused, %.1f s each" % [v.used, v.refused, slow / 1000.0 / maxi(1, v.used + v.refused)])
	DirAccess.remove_absolute(Voice.PATH)
	quit()
