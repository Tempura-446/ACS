class_name Voice
extends Node
## Optional: a language model on the phone words the conversations. The simulation decides who talks, about what,
## and what comes of it; this only replaces the written lines on screen, and steps aside whenever it is slow or silly.

signal spoke(who: int, text: String, life: float)
signal changed
const PATH := "user://voice.gguf"
const PATIENCE := 14.0  ## seconds people may stand thinking before the written lines are used
const PIECE := 8 << 20
const SYSTEM := "You voice two people in a mountain sect in old China. You get who they are, what is true, and the gist of what they say. Write the two spoken lines in their own words: plain speech, dry humour, concrete details from the facts. Line 1 is the first person speaking to the second. Line 2 is the second person answering. Never describe actions. Never use a name for the speaker."
const EXAMPLES := [
	["Lin (warm, diligent) to Tao (proud, lazy). Friends.\nFacts: it is snowing. Lin has been sweeping all day.\nGist: Lin remarks on the cold. Tao teases.", "I have swept that stair four times and the snow has won four times.\nThen lose gracefully and come inside, the kettle is on."],
	["Mei (timid) to Shan (gruff). Friends.\nFacts: Mei remembers that Shan shared the last bowl of rice.\nGist: Mei brings up the memory. Shan is touched but hides it.", "You gave me your rice that night, and I never thanked you.\nI was not hungry. Eat something and stop looking at me like that."],
	["Bao (proud) to Yun (warm). They dislike each other.\nFacts: Bao lost to Yun at practice.\nGist: Bao is cold. Yun answers back.", "You won because the sun was in my eyes.\nIt was raining, but tell it however you like."],
	["Qiu (reckless) to Lin (serene). They barely know each other.\nFacts: raiders were seen in the pass.\nGist: Qiu warns that trouble is coming. Lin is calm.", "There are torches in the pass. A lot of torches.\nThen eat first. Nobody fights well on an empty stomach."],
]
const SYSTEM_ZH := "你为一座仙山宗门中的两名修士代拟对白。你会得知二人是谁、近来发生何事，以及各自要说的大意。请以仙侠小说的口吻，写出二人各一句台词：半文半白，言简意赅，略带冷幽默，用上事实中的具体细节。可用「弟子」「掌门」「师兄」「道友」「在下」「罢了」「何必」之类的说法，切勿使用现代词语。第一行是第一人对第二人所言，第二行是第二人的回答。只写简体中文。不要描写动作，不要写出说话人的名字。"
const EXAMPLES_ZH := [
	["小林（热肠、勤勉）对阿涛（孤傲、惫懒）。是知交。\n事实：正在下雪。小林扫了整日石阶。\n大意：小林抱怨天寒。阿涛打趣。", "这石阶我扫了四回，雪便赢了四回。\n那便输得体面些，进屋罢，水已烧开了。"],
	["梅儿（怯懦）对老山（粗豪）。是知交。\n事实：梅儿记得老山分过自己最后一碗饭。\n大意：梅儿提起旧事。老山感动，却不肯显露。", "那夜你将饭让与我，我至今未曾道谢。\n我本就不饿。快些用膳，莫要这般看我。"],
	["阿宝（孤傲）对云儿（热肠）。彼此厌憎。\n事实：阿宝切磋时败给了云儿。\n大意：阿宝言语冷淡。云儿反唇相讥。", "你能胜我，不过是日头晃了我的眼。\n那日分明下着雨，你爱如何说，便如何说罢。"],
	["小秋（莽撞）对林叔（沉静）。素不相熟。\n事实：有人望见来敌已至山口。\n大意：小秋提醒大敌将至。林叔神色如常。", "山口处尽是火把，来者怕是不善。\n那便先用膳，腹中空空，如何御敌？"],
]
const GIST := {
	"small": ["{a} grumbles about a small chore. {b} teases.", "{a} remarks on the day. {b} answers drily.", "{a} invites {b} to sit for tea. {b} pretends to refuse."],
	"rain": ["{a} likes the rain. {b} jokes about leaks."], "snow": ["{a} complains of the cold. {b} is unmoved."],
	"hungry": ["{a} complains about supper. {b} is practical."], "ambition": ["{a} admits what they hope for. {b} is encouraging in a blunt way.", "{a} says they got a little further. {b} is doubtful."],
	"praise": ["{a} speaks well of {x}. {b} is not so sure."], "complain": ["{a} complains about {x}. {b} takes it lightly."],
	"past": ["{a} brings up the memory. {b} remembers it differently."], "grief": ["{a} misses someone who died. {b} comforts them simply."],
	"warning": ["{a} warns that raiders are coming. {b} is calm."], "mend": ["{a} apologises badly. {b} forgives."],
	"cheer": ["{a} tries to cheer up {b}. {b} gives in a little."], "cold": ["{a} is cold to {b}. {b} answers back."],
	"post": ["{a} talks about their paid job and when wages come. {b} is dry about it.", "{a} is tired from work. {b} teases them."], "prices": ["{a} complains that rice costs too much. {b} jokes about it."],
	"journey": ["{a} speaks of the road beyond the valley. {b} wants to hear more."],
	"love": ["{a} is shy and fond. {b} teases and is fond too.", "{a} asks {b} to walk together. {b} agrees at once."], "student": ["{a} corrects {b}'s practice. {b} takes it with good humour."],
	"mission": ["{a} took a paper from the mission board. {b} jokes about the pay."], "art": ["{a} is inventing a new cultivation art. {b} is curious."],
	"treasure": ["{a} hides something found on a journey. {b} notices."], "demon": ["{a} admits a dark voice inside keeps them awake. {b} steadies them."],
	"child": ["{a} tells what their child did today. {b} laughs."], "age": ["{a} feels their years. {b} is gentle about it."],
	"relic": ["{a} speaks in awe of the treasure {m}. {b} is dry about it."], "dawn": ["{a} tries to explain a sudden enlightenment. {b} is kind and practical."],
	"beast": ["{a} complains fondly about their pet spirit beast {m}. {b} takes its side."], "restless": ["{a} wonders about leaving the sect. {b} says stay."],
	"war": ["{a} speaks of two other sects at war. {b} is glad it is far away."], "master": ["{a} wonders what the sect master thinks of them. {b} is dry about it."],
	"teach": ["{a} teaches {b} to breathe and draw in Qi. {b} is learning."], "spar": ["{a} and {b} trade words in a practice bout. {b} is enjoying it."],
}
var on := false
var model: Object
var chat: Object
var state := ""  ## what to tell the player: "", "copying", "loading", "ready", or a problem
var share := 0.0  ## of the file copied so far
var last_ms := 0
var used := 0
var refused := 0
var heard: Array = []  ## the latest conversations it wrote
var config: ConfigFile
var _job := {}
var _ready_talk := {}  ## speaker id to {with, lines}
var _taken := {}  ## speaker id to {with, wait, written}: talks whose written lines are being held back
var _queue: Array = []  ## [seconds left, who, text, life]
var _from: FileAccess
var _into: FileAccess

static func supported() -> bool: return ClassDB.class_exists(&"NobodyWhoModel")
func active() -> bool: return on and chat != null

func setup(c: ConfigFile) -> void:
	config = c
	on = config.get_value("voice", "on", false)
	if not supported() or not FileAccess.file_exists(PATH): return
	if config.get_value("voice", "loading", false):
		# The last attempt never came back, which on a phone means it ran out of memory. Do not try again unasked.
		_store("loading", false)
		on = false
		_store("on", false)
		_say_state("The game closed while loading this model. It is probably too big for this phone.")
	elif on: load_model()

func _store(key: String, v: Variant) -> void:
	config.set_value("voice", key, v)
	config.save("user://settings.cfg")

func _say_state(s: String) -> void:
	state = s
	changed.emit()

func switch(to: bool) -> void:
	on = to
	_store("on", on)
	if on: load_model()
	else:
		_drop()
		_say_state("")

func _drop() -> void:
	if chat: chat.call("stop_generation")
	chat = null
	model = null
	_job = {}
	forget()

## When another sect is opened, nothing said in the last one may carry over.
func forget() -> void:
	_ready_talk = {}
	_taken = {}
	_queue = []
	if _job: _job.stale = true

## Leaving while it is mid-sentence would pull the model out from under its own thread.
func _exit_tree() -> void: _drop()

func has_file() -> bool: return FileAccess.file_exists(PATH)

func choose_file() -> void:
	DisplayServer.file_dialog_show("Choose a model", "", "", false, DisplayServer.FILE_DIALOG_MODE_OPEN_FILE, PackedStringArray(["*.gguf"]), func(done: bool, paths: PackedStringArray, _filter: int) -> void:
		if done and paths: take_file.call_deferred(paths[0]))

## Copies the chosen file into the game's own storage, a piece per frame.
func take_file(path: String) -> void:
	_from = FileAccess.open(path, FileAccess.READ)
	if _from == null or _from.get_buffer(4).get_string_from_ascii() != "GGUF":
		_from = null
		_say_state("That is not a model file. Its name should end in .gguf.")
		return
	_from.seek(0)
	_drop()
	_into = FileAccess.open(PATH + ".part", FileAccess.WRITE)
	if _into == null:
		_from = null
		_say_state("Could not write to storage.")
		return
	share = 0
	_say_state("copying")

func _copy() -> void:
	var piece := _from.get_buffer(PIECE)
	var fine := _into.store_buffer(piece)
	var size := _from.get_length()
	share = _from.get_position() / float(maxi(1, size))
	if fine and piece.size() == PIECE and _from.get_position() < size: return
	fine = fine and _into.get_position() == size
	_from = null
	_into.close()
	_into = null
	if not fine:
		DirAccess.remove_absolute(PATH + ".part")
		_say_state("The copy did not finish. The phone may be out of storage.")
		return
	DirAccess.rename_absolute(PATH + ".part", PATH)
	switch(true)

## The language of the game has changed: the model has to be told in the new one.
func tongue() -> void:
	if not on or not has_file() or state == "loading": return
	_drop()
	load_model()

func remove_file() -> void:
	switch(false)
	DirAccess.remove_absolute(PATH)
	changed.emit()

func load_model() -> void:
	if model or state == "loading": return
	_say_state("loading")
	_store("loading", true)
	var m: Variant = await ClassDB.class_call_static(&"NobodyWhoModel", &"create", PATH, {"use_gpu": false})
	var c: Variant = null
	if m:
		var steps: Object = ClassDB.instantiate(&"NobodyWhoSamplerBuilder")
		var line := "[一-龥，、；]{5,44}[。！？]" if Zh.on else "[A-Z][A-Za-z ,'?!.;-]{10,130}[.!?]"
		steps = steps.call("regex", line + "\\n" + line).call("top_k", 40).call("top_p", 0.9, 1).call("temperature", 0.7)
		var cores := clampi(OS.get_processor_count() / 2, 2, 4)
		c = await ClassDB.class_call_static(&"NobodyWhoChat", &"create", m, {"n_ctx": 1536, "n_threads": cores, "sampler": steps.call("dist"), "template_variables": {"enable_thinking": false}, "system_prompt": SYSTEM_ZH if Zh.on else SYSTEM})
	if c and on:
		# Read the instructions once now, so the first conversation does not have to wait for it.
		var stream: Variant = await c.call("complete", _messages("小林（热心）对老陶（粗声粗气）。是朋友。\n事实：现在是早晨。\n大意：小林道早安。老陶哼了一声。" if Zh.on else "Lin (warm) to Tao (gruff). Friends.\nFacts: it is morning.\nGist: Lin says good morning. Tao grunts."), {})
		if stream: await stream.call("completed")
	_store("loading", false)
	if not on: return _say_state("")
	model = m
	chat = c
	_say_state("ready" if chat else "This model could not be loaded. Try another file.")

# --- writing ---

static func brief(g: Dictionary, d: Dictionary, o: Dictionary, t: Dictionary) -> String:
	var a: String = d.name.get_slice(" ", 1)
	var b: String = o.name.get_slice(" ", 1)
	var f := Mind.feeling(g, d, o)
	var who := func(x: Dictionary) -> String: return ", ".join(x.traits) if x.traits else "even-tempered"
	var facts := []
	match Sim.weather(g):
		"rain": facts.append("it is raining")
		"snow": facts.append("it is snowing")
		_: facts.append("it is a clear %s %s" % [Cultivation.season(g)[0].to_lower(), "morning" if Brain.hour(g) < 11 else ("evening" if Brain.hour(g) >= 17 else "afternoon")])
	for x: Array in [[d, a], [o, b]]:
		if x[0].hp < Person.max_hp(x[0]) * 0.6: facts.append("%s is hurt" % x[1])
		elif x[0].mood < 40: facts.append("%s is in low spirits" % x[1])
		elif x[0].food < 40: facts.append("%s is hungry" % x[1])
	if t.topic == "ambition": facts.append("%s hopes to %s" % [a, {"ascend": "reach the Golden Core", "alchemist": "become a great alchemist", "slayer": "become a fighter people fear", "friend": "find true friends here", "scholar": "read every scroll in the library"}.get(d.ambition, "grow stronger")])
	if t.topic in ["past", "journey", "grief"]:
		for m: Dictionary in Mind.strongest(g, d, 6):
			if (t.topic == "past" and m.with == o.id) or (t.topic == "journey" and m.kind == "journey") or (t.topic == "grief" and m.kind == "loss"):
				facts.append("%s remembers: %s" % [a, m.text])
				break
	elif t.topic in ["small", "hungry"]:
		var job: String = {"farm": "working the field", "gather": "carrying wood and stone", "build": "building", "cook": "cooking", "study": "reading", "train": "training", "meditate": "meditating", "alchemy": "minding the furnace", "forge": "at the forge", "forage": "looking for herbs in the hills", "watch": "on night watch", "write": "writing a new art", "copy": "copying texts", "hunt": "hunting in the hills", "trade": "selling at the market stall", "letters": "writing letters", "treat": "looking after the wounded", "tell": "telling stories by the stove", "record": "writing the sect annals", "divine": "reading omens", "play": "playing the zither", "groom": "looking after the beasts", "inscribe": "drawing paper charms", "settle": "settling quarrels", "tutor": "teaching the children", "chart": "drawing maps", "spy": "listening at doors in other valleys", "match": "arranging meetings", "array": "tuning the formation", "tea": "pouring tea"}.get(o.last[-1] if o.last else "", "")
		if job: facts.append("%s has been %s" % [b, job])
		facts.append("supper was rice")
	var gist: String = GIST[t.topic][absi(hash([d.id, o.id, g.time])) % GIST[t.topic].size()]
	if Zh.on:
		var told: Array = facts.map(func(x: String) -> String: return Zh.of(x))
		var meant: String = GIST[t.topic][absi(hash([d.id, o.id, g.time])) % GIST[t.topic].size()]
		return "%s（%s）对%s（%s）。%s\n事实：%s。\n大意：%s" % [Zh.of(a), Zh.of(who.call(d)), Zh.of(b), Zh.of(who.call(o)), Zh.of("Friends." if f > 25 else ("They dislike each other." if f < -20 else "They barely know each other.")), "。".join(told), Zh.of(meant).format({"a": Zh.of(a), "b": Zh.of(b), "x": Zh.of(t.get("x", "someone")), "m": Zh.of(t.get("m", "the beast"))})]
	return "%s (%s) to %s (%s). %s\nFacts: %s.\nGist: %s" % [a, who.call(d), b, who.call(o), "Friends." if f > 25 else ("They dislike each other." if f < -20 else "They barely know each other."), ". ".join(facts), gist.format({"a": a, "b": b, "x": t.get("x", "someone"), "m": t.get("m", "the beast")})]

## The two lines if they are fit to be said aloud, otherwise nothing. Small models narrate, echo and trail off.
static func clean(text: String, a: String, b: String) -> Array:
	var lines: Array = Array(text.strip_edges().split("\n", false)).map(func(l: String) -> String: return l.strip_edges())
	if lines.size() != 2 or lines[0].to_lower() == lines[1].to_lower() or lines[0].similarity(lines[1]) > 0.75: return []
	for i in 2:
		var l: String = lines[i]
		var me: String = [a, b][i]
		if Zh.on:
			if l.length() < 5 or l.length() > 48 or l[-1] not in ["。", "！", "？"] or l.contains(Zh.of(me)) or l.contains("大意") or l.contains("台词") or l.contains(Zh.of([b, a][i]) + "道") or l.contains(Zh.of([b, a][i]) + "说"): return []
			for e: Array in EXAMPLES_ZH: for said: String in e[1].split("\n"):
				if l.similarity(said) > 0.7: return []
			continue
		var low := " " + l.to_lower() + " "
		if l.length() < 10 or l.length() > 110 or l[-1] not in [".", "!", "?"]: return []
		if low.contains(" " + me.to_lower()) or l.contains("  ") or l.contains(" .") or l.contains("<"): return []
		for bad: String in [" says", " said ", " asked ", " replies", " nods", " smiles", " chuckles", "gist", "line 1", "line 2"]:
			if low.contains(bad): return []
		for e: Array in EXAMPLES: for said: String in e[1].split("\n"):
			if l.similarity(said) > 0.7: return []
	return lines

static func _messages(ask: String) -> Array:
	var msgs := []
	for e: Array in EXAMPLES_ZH if Zh.on else EXAMPLES:
		msgs.append({"role": "user", "content": e[0]})
		msgs.append({"role": "assistant", "content": e[1]})
	msgs.append({"role": "user", "content": ask})
	return msgs

func _write(g: Dictionary, d: Dictionary, o: Dictionary, t: Dictionary) -> void:
	var job := {"who": d.id, "with": o.id, "stale": false}
	_job = job
	var began := Time.get_ticks_msec()
	var a: String = d.name.get_slice(" ", 1)
	var b: String = o.name.get_slice(" ", 1)
	var stream: Variant = await chat.call("complete", _messages(brief(g, d, o, t)), {})
	var text: Variant = await stream.call("completed") if stream else null
	if _job != job and not job.stale: return
	_job = {}
	if job.stale or not active(): return
	last_ms = Time.get_ticks_msec() - began
	var lines := clean(str(text) if text else "", a, b)
	if lines.is_empty(): refused += 1
	var held: Dictionary = _taken.get(d.id, {})
	if held and held.with == o.id and held.wait > 0:
		held.wait = 0.0
		_perform(d.id, o.id, lines if lines else held.written, not lines.is_empty(), [a, b])
	elif lines: _ready_talk[d.id] = {"with": o.id, "lines": lines, "names": [a, b]}

## Puts what someone says to the master in their own words. `line` is what they mean; the callback gets the new words, if any.
func answer(d: Dictionary, asked: String, line: String, cb: Callable) -> void:
	if not active() or _job: return
	var job := {"who": -1, "with": -1, "stale": false}
	_job = job
	var a: String = d.name.get_slice(" ", 1)
	var ask := "Master (calm) to %s (%s). %s is the master's disciple.\nFacts: loyalty to the master is %s.\nGist: The master %s. %s answers: %s" % [a, ", ".join(d.traits) if d.traits else "even-tempered", a, "high" if d.loyal >= 65 else ("low" if d.loyal < 35 else "fair"), asked, a, line]
	if Zh.on: ask = "掌门（沉稳）对%s（%s）。%s是掌门的弟子。\n事实：对掌门的忠诚%s。\n大意：掌门%s。%s回答：%s" % [Zh.of(a), Zh.of(", ".join(d.traits)) if d.traits else "平和", Zh.of(a), "很高" if d.loyal >= 65 else ("很低" if d.loyal < 35 else "尚可"), Zh.of(asked), Zh.of(a), Zh.of(line)]
	var stream: Variant = await chat.call("complete", _messages(ask), {})
	var text: Variant = await stream.call("completed") if stream else null
	if _job == job: _job = {}
	if job.stale or not active(): return
	var lines := clean(str(text) if text else "", "Master", a)
	if lines: cb.call(lines[1])
	else: refused += 1

func _perform(who: int, with: int, lines: Array, own: bool, names: Array) -> void:
	var first: float = 2.4 + lines[0].length() * (0.08 if Zh.on else 0.03)
	_queue.append([0.0, who, lines[0], first + 0.6])
	_queue.append([first, with, lines[1], 3.0 + lines[1].length() * (0.08 if Zh.on else 0.03)])
	if not own: return
	used += 1
	heard.push_front("%s: %s\n%s: %s" % [names[0], lines[0], names[1], lines[1]])
	if heard.size() > 6: heard.pop_back()

## The game is about to show a written line. True if this will handle it instead.
func takes(x: Dictionary) -> bool:
	if not active() or not x.has("with"): return false
	if x.second:
		var held: Dictionary = _taken.get(x.with, {})
		return not held.is_empty() and held.with == x.who
	_taken.erase(x.who)
	var done: Dictionary = _ready_talk.get(x.who, {})
	_ready_talk.erase(x.who)
	if done and done.with == x.with:
		_taken[x.who] = {"with": x.with, "wait": 0.0, "written": []}
		_perform(x.who, x.with, done.lines, true, done.names)
		return true
	if _job and not _job.stale and _job.who == x.who and _job.with == x.with:
		_taken[x.who] = {"with": x.with, "wait": PATIENCE, "written": [x.text, x.reply]}
		spoke.emit(x.who, "…", PATIENCE + 1)
		return true
	return false

## Called every frame. Conversations are written while people are still walking towards each other.
func tick(g: Dictionary, dt: float, running: bool) -> void:
	if _from: _copy()
	if not active() or not running: return
	for q: Array in _queue: q[0] -= dt
	while _queue and _queue[0][0] <= 0:
		var q: Array = _queue.pop_front()
		spoke.emit(q[1], q[2], q[3])
	for id: int in _taken:
		var held: Dictionary = _taken[id]
		if held.wait <= 0: continue
		held.wait -= dt
		if held.wait <= 0: _perform(id, held.with, held.written, false, [])
	if _job: return
	for d: Dictionary in g.disciples:
		var t: Dictionary = d.task
		if t.get("kind", "") not in Mind.SOCIAL or t.get("met", false) or not t.has("topic"): continue
		var o := Person.find(g, t.with)
		if o.is_empty(): continue
		if _ready_talk.has(d.id) and _ready_talk[d.id].with == o.id: continue
		_write(g, d, o, t)
		return
