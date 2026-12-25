extends SceneTree
## Teaches the enemy captain. Whole battles are fought in the real rules, with nothing drawn, against commanders of several kinds.
##   godot --headless -s tests/train.gd -- log SEED BATTLES WILD               lines for tools/train-captain.py
##   godot --headless -s tests/train.gd -- matrix SEED BATTLES                 every order against every answer; lower is better for us
##   godot --headless -s tests/train.gd -- table SEED BATTLES                  how the shipped mind does against each commander

const FOES := ["steady", "restless", "reader", "stubborn", "hunter"]
var habits := {}  ## how each kind of commander has been seen to act, carried from raid to raid

func _init() -> void:
	if OS.has_environment("TRUST"): Captain.trust = float(OS.get_environment("TRUST"))
	if OS.has_environment("MIND"): CaptainMind.W = PackedFloat32Array(JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("MIND"))))
	var a := OS.get_cmdline_user_args()
	if a[0] == "log":
		# Fights with orders tried at random (WILD percent of the time) and writes down what was seen, done and gained.
		for i in int(a[2]): battle(int(a[1]) + i, FOES[i % FOES.size()], CaptainMind.W, "", int(a[3]))
	elif a[0] == "matrix":
		for o: String in Captain.OUR:
			var line := "%-8s" % o
			for x: String in Captain.THEIR:
				var v := 0.0
				for i in int(a[2]): v += battle(int(a[1]) + i, "=" + o, CaptainMind.W, x)[0]
				line += "  %s %+.3f" % [x, v / int(a[2])]
			print("M ", line)
	else:
		for mind: String in ([a[3]] if a.size() > 3 else ["shipped", "rule", "chance"]):
			habits.clear()
			if mind == "chance": Captain.trust = 0.0
			for f: String in FOES:
				var v := 0.0
				var lost := 0
				var used := {}
				for i in int(a[2]):
					var r := battle(int(a[1]) + i, f, CaptainMind.W if mind != "chance" else PackedFloat32Array(Array(CaptainMind.W).map(func(_x: float) -> float: return 0.0)), "rule" if mind == "rule" else "")
					v += r[0]
					lost += int(r[1])
					for k: String in r[2]: used[k] = used.get(k, 0) + r[2][k]
				print("%s against %s: %.3f, we fell %d of %s, %s" % [mind, f, v / int(a[2]), lost, a[2], used])
	quit()

## One raid. Higher is better for them: what they cost us, less what it cost them. Returns [score, everyone down, orders].
func battle(s: int, who: String, w: PackedFloat32Array, force := "", wild := -1) -> Array:
	var g := Sim.new_game(s, "Arena", 2)
	var n := 4 + s % 5
	while g.disciples.size() < n: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	for i in g.disciples.size():
		var d: Dictionary = g.disciples[i]
		d.stage = 2 + (s + i) % 4
		d.law = Data.LAWS.keys()[(s / 5 + i * 3) % 5]
		d.skills.combat = 5.0 + (s * 7 + i * 5) % 9
		d.skills.guard = 3.0 + (s + i) % 6
		d.prio.guard = 3
		d.hp = Person.max_hp(d)
		d.pos = Vector2(World.center(g)) + Vector2(i % 3 - 1, i / 3)
	for k: String in Battle.FORMS: g.battle.known[k] = 40.0
	g.rooms.append({"id": 90000, "type": "kitchen", "mat": "timber", "x": World.center(g).x + 3, "y": World.center(g).y - 4, "done": true, "progress": 1.0, "cool": 0, "harm": 0.0})
	g.stock.spirit = 120
	g.raid_kind = "rival"
	g.raid_sect = Sects.ALL.keys()[s % 5]
	g.raids = 3
	var sect: String = g.raid_sect
	g.battle.auto = who == "steady"
	g.battle.mind = w
	Battle.prepare(g)
	# Even sides: as many of them as would make a fair fight of it.
	var size := clampi(n + s % 3 - 1, 3, 8)
	var hit: float = g.disciples.reduce(func(v: float, d: Dictionary) -> float: return v + Person.attack(d), 0.0)
	var hp: float = g.disciples.reduce(func(v: float, d: Dictionary) -> float: return v + d.hp / (1 - Person.armor(d)), 0.0)
	g.band = {"kind": "rival", "seen": true, "next": 0, "waves": 0}
	Battle.begin(g)
	if not g.battle.auto: g.battle.form = ["tortoise", "sword", "crane"][s / 3 % 3]
	Combat._spawn(g, "rival")
	while g.enemies.size() < size:
		var twin: Dictionary = g.enemies[0].duplicate(true)
		twin.id = 80000 + g.enemies.size()
		g.enemies.append(twin)
	Battle.captain(g)
	if force == "rule": g.battle.rule = true
	elif force: g.battle.force = force
	if habits.has(who): g.sects[sect].ways = habits[who].duplicate(true)
	var rows := []
	var at := Vector2(World.center(g)) + Vector2.from_angle(s) * 6
	for i in g.enemies.size():
		var e: Dictionary = g.enemies[i]
		e.max_hp = hp / size * (1.15 if e.get("captain", false) else 1.0)
		e.hp = e.max_hp
		e.atk = hit / size * 1.15
		var p := Vector2i((at + Vector2(i % 3, i / 3)).round())
		e.pos = Vector2(p if World.reachable(g, p.x, p.y) else World.center(g) + Vector2i(4, 2))
	g.battle.strength = hp
	var full: float = g.disciples.reduce(func(v: float, d: Dictionary) -> float: return v + Person.max_hp(d), 0.0)
	var team: Array = g.disciples.duplicate()
	var purse: int = g.stock.spirit
	var used := {}
	var last := ""
	for t in 420:
		if g.enemies.is_empty() or not g.raiding: break
		if t % 12 == 0 and who != "steady": _lead(g, who, t, s)
		g.time += 1
		if wild >= 0:
			g.battle.force = ""
			var head := Battle.chief(g)
			if head and g.time >= g.battle.foe.next and not g.battle.foe.fled and not g.battle.foe.won:
				var ours: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and d.task.get("kind", "") == "fight")
				if (s * 31 + t * 17) % 100 < wild: g.battle.force = Captain.THEIR[absi(hash([s, t])) % 5]
				else: g.battle.force = Captain.choose(g, head, ours)
				rows.append([Captain.sees(g, head, ours), Captain.THEIR.find(g.battle.force), _margin(g, team, full, hp, purse)])
		for d: Dictionary in g.disciples.duplicate(): Brain.step(g, d)
		Combat.step(g)
		var o: String = g.battle.foe.get("order", "")
		if o != last and o: used[o] = used.get(o, 0) + 1
		last = o
		if OS.has_environment("SHOW") and t % 15 == 0: print(t, " ", g.battle.now, " ", g.battle.order, "/", o, " us ", g.disciples.map(func(d: Dictionary) -> int: return int(d.hp)), " them ", g.enemies.map(func(e: Dictionary) -> String: return "%d %s %d" % [e.hp, e.aim, e.pos.distance_to(g.disciples[0].pos)]))
		g.fx.clear()
	var left: float = team.reduce(func(v: float, d: Dictionary) -> float: return v + (d.hp if g.disciples.has(d) else 0.0), 0.0) / full
	var theirs: float = g.enemies.reduce(func(v: float, e: Dictionary) -> float: return v + maxf(0, e.hp), 0.0) / hp
	habits[who] = g.sects[sect].get("ways", {}).duplicate(true)
	if wild >= 0:
		rows.append([[], -1, _margin(g, team, full, hp, purse)])
		for i in rows.size() - 1: print("R ", s, " ", " ".join(rows[i][0].map(func(v: float) -> String: return "%.3f" % v)), " ", rows[i][1], " ", " ".join(rows.slice(i + 1).map(func(r: Array) -> String: return "%.4f" % (r[2] - rows[i][2]))))
	return [(1 - left) - (1 - theirs) * 0.6 + clampf((purse - g.stock.spirit) / 60.0, 0, 0.3) + (0.2 if Battle.line(g).is_empty() else 0.0), Battle.line(g).is_empty(), used]

func _lead(g: Dictionary, who: String, t: int, s: int) -> void:
	var head := Battle.chief(g)
	if who[0] == "=": _tell(g, who.substr(1))
	match who:
		"restless": if t % 60 == 0: _tell(g, Captain.OUR[(s * 13 + t / 60 * 7) % 6])
		"stubborn": if t == 0: _tell(g, ["hold", "charge", "free"][s % 3])
		"hunter": _tell(g, "captain" if head else "charge")
		"reader": _tell(g, {"lure": "charge", "brace": "hold", "screen": "charge", "press": "captain", "hunt": "protect"}.get(g.battle.foe.get("order", ""), "captain"))

func _tell(g: Dictionary, k: String) -> void:
	var up: Array = Battle.line(g)
	if up.is_empty(): return
	Battle.order(g, k, g.battle.foe.get("mark", -1) if k == "protect" and Person.find(g, g.battle.foe.get("mark", -1)) else (up[0].id if k == "protect" else -1))

## How the raid stands for them.
func _margin(g: Dictionary, team: Array, full: float, hp: float, purse: int) -> float:
	var left: float = team.reduce(func(v: float, d: Dictionary) -> float: return v + (d.hp if g.disciples.has(d) else 0.0), 0.0) / full
	var theirs: float = g.enemies.reduce(func(v: float, e: Dictionary) -> float: return v + maxf(0, e.hp), 0.0) / hp
	return (1 - left) - (1 - theirs) * 0.6 + clampf((purse - g.stock.spirit) / 60.0, 0, 0.3) + (0.2 if Battle.line(g).is_empty() else 0.0)
