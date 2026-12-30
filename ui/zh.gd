class_name Zh
## Simplified Chinese. The rules of the game compose their sentences in English and know nothing of this. Whatever is
## about to be shown passes through `of`, which finds the sentence the text was made from, translates what was put into
## it the same way, and sets it together in Chinese order. So old saves, old chronicles and both languages all work.
##
## lang/zh.tsv holds one text a line: English, a tab, Chinese. %s, %d and {name} stand where they stand in the game.
## ①②③ in the Chinese take the first, second, third thing put in, for when the order changes or something is left out.

const FILE := "res://lang/zh.tsv"
const MARKS := "①②③④⑤⑥⑦⑧⑨"
const ENDS := {". ": "。", "! ": "！", "? ": "？"}
static var on := false
static var missed := {}  ## what could not be translated completely, for the tests
static var _exact := {}
static var _low := {}
static var _forms: Array = []
static var _by_word := {}  ## rarest word of a form to the forms it belongs to
static var _seen := {}
static var _own := {}
static var _parts := {}  ## what the pieces of the text at hand came to, as many ways of reading it share them
static var _tongue: Translation
static var _latin: RegEx
static var _twice: RegEx
static var _words: RegEx
static var _hours: RegEx

## Every text of every control passes the engine's own translation on its way to the screen.
class Tongue extends Translation:
	func _get_message(text: StringName, _context: StringName) -> StringName: return Zh.of(text)

static func turn(to: bool) -> void:
	on = to
	if not _tongue:
		_tongue = Tongue.new()
		_tongue.locale = "zh_CN"
		TranslationServer.add_translation(_tongue)
	TranslationServer.set_locale("zh_CN" if on else "en")

## What the button that changes the language says.
static func other() -> String: return "English" if on else "中文"

## Guard the skill and guard the duty are one word in English and two in Chinese.
static func skill(k: String) -> String: return Stats.SKILLS[k].han if on else Stats.SKILLS[k].name

## The one character a family is known by, whichever language is on.
static func han(name: String) -> String:
	if not _latin: _load()
	return (_exact.get(name, name) as String).left(1)

## Names the player typed are nobody's to translate, unless they are ones we offered.
static func leave(names: Array) -> void:
	if not _latin: _load()
	_own = {}
	for n: String in names: if not _exact.has(n) and _find(n, 0)[1] != 0: _own[n] = true
	_seen = {}
	_parts = {}

## A text cut where a line may end.
static func words(text: String) -> PackedStringArray:
	var out := PackedStringArray()
	for c: String in text:
		if out and (c in "，。、！？：；…」）》” " or (not _han(c) and not _han(out[-1][-1])) or out[-1][-1] in "「（《“"): out[-1] += c
		else: out.append(c)
	return out

const WAY := " (on the way)"
const PATIENCE := 30000  ## forms held against one text before it is let go; the longest we wrote take a third of that
static var _work := 0
static var _runs := {}  ## several sentences or clauses together, as far as they were tried for this text

static func of(text: String) -> String:
	if not on or text == "": return text
	if _seen.has(text): return _seen[text]
	if not _latin: _load()
	var out := text
	if _latin.search(text):
		_parts = {}
		_work = 0
		_runs = {}
		var r := _find(text, 0)
		# "1 day" where the sentence was written down with "%d days".
		var many := Sim.plural(text) if r[1] else text
		if many != text:
			_parts = {}
			_work = 0
			_runs = {}
			var again := _find(many, 0)
			if again[1] < r[1]: r = again
		out = neat(_twice.sub(_watches(r[0]), "$1", true))
		if r[1]: missed[text] = out
	if _seen.size() > 6000: _seen = {}
	_seen[text] = out
	return out

## The game counts in hours, the mountain in 时辰 of two hours each.
static func _watches(s: String) -> String:
	if s.length() > 4 and s.substr(2, 3) == ":00" and s.left(2).is_valid_int(): s = "子丑寅卯辰巳午未申酉戌亥"[(int(s.left(2)) + 1) / 2 % 12] + "时" + s.substr(5)
	if not s.contains("小时"): return s
	for m: RegExMatch in _hours.search_all(s):
		var n := int(m.get_string(2))
		var said := "%d %s" % [n / 2, "个半时辰" if n % 2 else "个时辰"] if n > 1 else "半个时辰" if n else "片刻"
		if m.get_string(1): said = "%s/%s 个时辰" % [String.num(int(m.get_string(1)) / 2.0), String.num(n / 2.0)]
		s = s.replace(m.get_string(), said)
	return s

## What is counted, and the word it is counted by. What is told comes with its measure word, 三十块灵石; an effect does without: 灵石+30.
const COUNTED := {"灵石": "块", "灵米": "斗", "木材": "根", "石料": "块", "矿石": "块", "兽皮": "张", "灵草": "株", "饭食": "份", "丹药": "枚", "兵器": "件", "护甲": "件", "符箓": "张", "灵晶": "枚"}
const UNITS := "枚斗根块张株份件个日天年月次名人位场议章重阶层票处座级步里岁载时小颗只卷页句道片面席笔套种条顶双柄把口盏炉方格成分点倍元宿站桩间家派匹头卦刻秒秋度半"
static var _digit: RegEx
static var _said: RegEx  ## signs that a bit is more than a name
static var _before: RegEx  ## 3 灵石
static var _bare: RegEx  ## 灵石 3
static var _gap: RegEx
static var _again: RegEx
static var _whose: RegEx
static var _comma: RegEx
static var _pack: RegEx
static var _herd: RegEx

## Amounts, their measure words and the space around figures, in one place for every sentence there is.
static func neat(s: String) -> String:
	if _digit.search(s):
		s = _turned(_before, s, func(m: RegExMatch) -> String: return _much(m.get_string(1), m.get_string(2), m.get_string(3)))
		s = _turned(_bare, s, func(m: RegExMatch) -> String: return _much(m.get_string(2), m.get_string(3), m.get_string(1), m.get_string(0) == s))
		s = _herd.sub(_pack.sub(s, "$1只$2", true), "$1头$2", true)
		s = _gap.sub(s, "", true)
		s = _whose.sub(s, "$1", true)
	s = _comma.sub(s, "，", true)
	return _again.sub(s, "$1", true)

static func _much(sign_: String, n: String, what: String, alone := false) -> String:
	return what + sign_ + n if sign_ or alone else n + (COUNTED.get(what, "枚") as String) + what

static func _turned(rx: RegEx, s: String, how: Callable) -> String:
	var out := ""
	var at := 0
	for m: RegExMatch in rx.search_all(s):
		out += s.substr(at, m.get_start() - at) + how.call(m)
		at = m.get_end()
	return out + s.substr(at)

static func _load() -> void:
	var what := "(" + "|".join(COUNTED.keys()) + "|[\\x{4e00}-\\x{9fff}]{2,3}丹(?![\\x{4e00}-\\x{9fff}]))"
	_said = RegEx.create_from_string("[+\\-%：；。！？（了是\\d]|器$|客$|谪仙$|^(得|失|获得|全宗|全队|这|人人|成|没|会|还|再|不|也)")
	_comma = RegEx.create_from_string(", ?(?=[\\x{4e00}-\\x{9fff}])")
	_pack = RegEx.create_from_string("(\\d) ?个(灰狼|雾猞)")
	_herd = RegEx.create_from_string("(\\d) ?个(石野猪)")
	_digit = RegEx.create_from_string("\\d")
	_before = RegEx.create_from_string("(?:(?<=[\\x{4e00}-\\x{9fff}]) )?(?<![\\d./第+-])([+-]?)(\\d+(?:\\.\\d+)?) ?" + what)
	_bare = RegEx.create_from_string("(?:(?<=[\\x{4e00}-\\x{9fff}]) )?" + what + " ?([+-]?)(\\d+(?:\\.\\d+)?)(?![\\d./%:]| ?[" + UNITS + "])")
	_gap = RegEx.create_from_string("(?<=[\\x{4e00}-\\x{9fff}]) (?=[+-]?\\d)|(?<=\\d) (?=[" + UNITS + "])")
	_whose = RegEx.create_from_string("的(心情|悟性|灵气|忠诚|心魔|气血)(?=[+-]\\d)")
	_again = RegEx.create_from_string("([\\x{4e00}-\\x{9fff}]{2,})（\\1）")
	_hours = RegEx.create_from_string("(?:(\\d+)/)?(\\d+) ?小时")
	_latin = RegEx.create_from_string("[A-Za-z]{2}|\\b[A-Za-z]\\b")
	_twice = RegEx.create_from_string("(?|([\\x{4e00}-\\x{9fff}]{2,}) \\1|([\\x{4e00}-\\x{9fff}]{4,})\\1)(?![\\x{4e00}-\\x{9fff}])")
	_words = RegEx.create_from_string("[A-Za-z]+")
	var hole := RegEx.create_from_string("%([-+0-9.]*)([sdf%])|\\{\\w+\\}")
	var count := {}
	for line: String in FileAccess.get_file_as_string(FILE).split("\n", false):
		var cut := line.find("\t")
		var en := line.left(cut).c_unescape().strip_edges()  # the end of a sentence is looked up without the space before it
		var zh := line.substr(cut + 1).c_unescape()
		var holes := hole.search_all(en)
		if not holes.any(func(m: RegExMatch) -> bool: return m.get_string() != "%%"):
			if not holes.is_empty(): _add(en.replace("%%", "%"), zh.replace("%%", "%"))
			_add(en, zh)
			continue
		var rx := "(?si)^"
		var names: Array = []
		var at := 0
		var plain := ""
		for m: RegExMatch in holes:
			var lit := en.substr(at, m.get_start() - at)
			rx += _quote(lit)
			plain += lit + " "
			at = m.get_end()
			if m.get_string() == "%%":
				rx += "%"
				continue
			names.append(m.get_string())
			rx += {"d": "([+-]\\d+)" if m.get_string(1).contains("+") else "(-?\\d+)", "f": "(-?\\d+\\.\\d+)", "s": "(.*?)"}.get(m.get_string(2), "(.+?)")
		rx += _quote(en.substr(at)) + "$"
		plain += en.substr(at)
		var words: Array = _words.search_all(plain.to_lower()).map(func(m: RegExMatch) -> String: return m.get_string())
		for w: String in words: count[w] = count.get(w, 0) + 1
		_forms.append({"rx": rx, "zh": zh, "names": names, "words": words, "size": plain.strip_edges().length(), "figures": en.count("%d"), "tight": en.contains("%s %+d") or names.size() == 2 and en.ends_with(" %+d"), "lines": en.contains("\n"), "open": en[-1] != "." and rx.ends_with(")$")})
	for f: Dictionary in _forms:
		var key := ""
		for w: String in f.words: if key == "" or count[w] < count[key]: key = w
		if not _by_word.has(key): _by_word[key] = []
		_by_word[key].append(f)

static func _add(en: String, zh: String) -> void:
	_exact[en] = zh
	var low := en.to_lower()
	if not _low.has(low): _low[low] = zh
	# Many of a thing are called the same as one.
	if low.length() > 3 and low[-1] not in "s.!?,: " and not _low.has(low + "s"): _low[low + "s"] = zh

static func _quote(s: String) -> String:
	var out := ""
	for c: String in s: out += "\\" + c if c in ".^$*+?()[]{}|\\/-" else c
	return out

## The Chinese for a text, and how many words of it are still not.
static func _find(s: String, depth: int) -> Array:
	if _parts.has(s): return _parts[s]
	if _parts.size() > 400 or _work > PATIENCE: return [s, 1]  # nothing we wrote takes this many tries, so no answer is coming
	var r := _look(s, depth)
	_parts[s] = r
	return r

static func _look(s: String, depth: int) -> Array:
	if not _latin.search(s) or _own.has(s): return [s, 0]
	if _exact.has(s): return [_exact[s], 0]
	if _low.has(s.to_lower()): return [_low[s.to_lower()], 0]
	if _exact.has(s + "."): return [_exact[s + "."].trim_suffix("。"), 0]  # a last sentence whose full stop was the form's
	if s.ends_with(WAY):
		var there := _find(s.trim_suffix(WAY), depth)
		if there[1] == 0: return [there[0] + "（途中）", 0]
	var t := s.strip_edges()
	if t != s and t != "":
		# A space that parted two English words parts nothing in Chinese, but one beside a number stays.
		return _find(t, depth)
	if s.ends_with(".") and _low.has(s.left(-1).to_lower()): return [_low[s.left(-1).to_lower()] + "。", 0]
	if depth > 9: return [s, 1]
	# "Nine Returns 九归衣": the thing has its Chinese name with it already.
	var tail := s.substr(s.rfind(" ") + 1)
	if tail != s and _han(tail[0]) and _han(tail[-1]) and not _latin.search(tail):
		var head := _find(s.left(-tail.length() - 1), depth + 1)
		# "Praise someone 嘉奖" would say it twice. A pet's name and what it is are two things.
		var named := s.left(-tail.length() - 1)
		if depth == 0 and tail.length() > 1 and head[0].length() < 6 and _low.has(named.to_lower()) and named not in PETS: return [tail, 0]
		if head[1] == 0 and head[0] != "": return [head[0] if head[0].contains(tail) else tail if head[0][0] == tail[0] else head[0] + " " + tail, 0]
	# The same at the end of a sentence.
	if s.length() > 2 and s.ends_with(".") and _han(s[-2]):
		var head := _find(s.left(-1), depth + 1)
		if head[1] == 0: return [head[0] + "。", 0]
	# A long row of plain things is read thing by thing, before every form there is gets held against all of it.
	if s.count(", ") > 3 and not s.contains(": ") and not s.contains(". "):
		var row := _run(Array(s.trim_suffix(".").split(", ")), ", ", depth, "，")
		var things: bool = Array((row[0] as String).replace("、", "，").split("，")).all(func(b: String) -> bool: return b.length() < 14 and b and not b[0] in "得人还没" and not b.begins_with("失去") and not b.contains("+") and not b.contains("%"))
		if row[1] == 0: return [(row[0].replace("，", "、") if things else row[0]) + ("。" if s.ends_with(".") else ""), 0]
	var best: Array = _fit(s, depth, true)
	if best[1] == 0: return best
	if s.ends_with("."):
		var bare := _fit(s.left(-1), depth)
		if bare[1] == 0: return [bare[0] + "。", 0]
		best = _fit(s, depth)
		if best[1] == 0: return best
	for how: Callable in [_lines, _sentences, _clauses, _pieces]:
		var r: Array = how.call(s, depth)
		if r[1] < best[1]: best = r
		if best[1] == 0: break
	return best

## The form this text was made from. The one that says most of it in its own words comes first.
static func _fit(s: String, depth: int, whole := false) -> Array:
	var best: Array = [s, 99]
	var some: Array = _by_word.get("", []).duplicate()
	var had := {}
	for m: RegExMatch in _words.search_all(s.to_lower()):
		var w := m.get_string()
		if had.has(w): continue
		had[w] = true
		some.append_array(_by_word.get(w, []))
	# A form of one line does not reach over the end of it.
	var lines := s.contains("\n")
	some = some.filter(func(f: Dictionary) -> bool: return (f.lines or not lines) and f.size <= s.length() and f.words.all(func(w: String) -> bool: return had.has(w)))
	some.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.size > b.size or a.size == b.size and a.figures > b.figures)
	var tries := 0
	for f: Dictionary in some:
		if _work > PATIENCE: break
		_work += 1
		if f.rx is String: f.rx = _readings(f.rx, f.names.size())
		if f.rx[0].search(s) == null: continue
		for rx: RegEx in f.rx:
			var m := rx.search(s) if best[1] else null
			if m == null: continue
			if whole and f.open and m.get_string(f.names.size()).ends_with("."): continue  # its last hole would swallow the full stop
			var parts: Array = []
			var bad := 0
			if _stretched(f, m): continue
			for i in f.names.size():
				var r := _find(m.get_string(i + 1), depth + 1)
				parts.append(r[0])
				if m.get_string(i + 1) != "s": bad += r[1]  # the ending of an English plural
			if bad < best[1]: best = [_fill(f, parts), bad]
			if f.zh == "%s，%s" and _listed(best[0]): best[0] = best[0].replace("，", "、")
		tries += 1
		if best[1] == 0 or tries > 9: break
	return best

## Whether a hole has taken in more than one thing: whose mood it is never reads "3 rice, the party". Nor does a
## form of small words and holes reach over what stands before a colon or inside a bracket.
const PETS := ["Cinnabar", "Lady Persimmon", "Thimble"]
const SMALL := ["of", "the", "and", "a", "an", "to", "in", "on", "at", "by", "for", "from", "with", "s"]
static func _stretched(f: Dictionary, m: RegExMatch) -> bool:
	var little: bool = f.names.size() > 1 and f.words.all(func(w: String) -> bool: return w in SMALL)
	if not f.tight and not little: return false
	for i in f.names.size():
		var part := m.get_string(i + 1)
		if (f.tight or f.words == ["s"]) and (part.contains(", ") or part.contains(". ")): return true
		if little and (part.contains(": ") or (part.contains(" (") and (f.words == ["of", "the"] or not part.ends_with(")")))): return true
	return false

## Where one hole ends and the next begins can be read three ways: as early as possible, as late, or as late as the
## sentence goes.
static func _readings(rx: String, holes: int) -> Array:
	var out: Array = [RegEx.create_from_string(rx)]
	if holes > 1:
		var last := rx.rfind("(.*?)")
		out.append(RegEx.create_from_string(rx.replace("*?", "*")))
		if last > 0: out.append(RegEx.create_from_string(rx.left(last).replace("(.*?)", "((?:(?!\\. ).)*)") + rx.substr(last)))
	return out

static func _fill(f: Dictionary, parts: Array) -> String:
	var zh: String = f.zh
	var marked := false
	for c: String in MARKS: marked = marked or zh.contains(c)
	var out := ""
	var next := 0
	var i := 0
	while i < zh.length():
		var c := zh[i]
		if marked and MARKS.contains(c): out += parts[MARKS.find(c)]
		elif c == "%" and i + 1 < zh.length():
			var j := i + 1
			while zh[j] in "+-0123456789.": j += 1
			if zh[j] == "%": out += "%"
			else:
				out += parts[next]
				next += 1
			i = j
		elif c == "{":
			var j := zh.find("}", i)
			out += parts[f.names.find(zh.substr(i, j - i + 1))]
			i = j
		else: out += c
		i += 1
	return out

static func _lines(s: String, depth: int) -> Array:
	if not s.contains("\n"): return [s, 99]
	var out: Array = []
	var bad := 0
	for l: String in s.split("\n"):
		var r := _find(l, depth + 1)
		out.append(r[0])
		bad += r[1]
	return ["\n".join(out), bad]

## Takes as many sentences at a time as make one known text.
static func _sentences(s: String, depth: int) -> Array:
	var bits: Array = []
	var from := 0
	for i in s.length() - 1:
		if ENDS.has(s.substr(i, 2)) or (s[i] in "。！？”」" and i > from):
			bits.append(s.substr(from, i + 1 - from))
			from = i + 1
	bits.append(s.substr(from))
	return _run(bits, "", depth)

static func _clauses(s: String, depth: int) -> Array:
	var best: Array = [s, 99]
	for by: Array in [[": ", "："], [", ", "，"], [" and ", "和"], ["; ", "；"], [" (", "（"], [". ", "。"], [" | ", " | "]]:
		if not s.contains(by[0]): continue
		var bits: Array = Array(s.split(by[0]))
		var r := _run(bits, by[0], depth, by[1])
		if by[0] == ", " and _listed(r[0]): r[0] = r[0].replace("，", "、")
		if r[1] < best[1]: best = r
		if best[1] == 0: break
	return best

## A row of names or things is parted by 、 and not by the comma of a sentence.
static func _listed(s: String) -> bool:
	return Array(s.replace("、", "，").split("，")).all(func(b: String) -> bool: return b.length() < 9 and not _said.search(b))

static func _run(bits: Array, glue: String, depth: int, zh_glue := "") -> Array:
	if bits.size() < 2: return ["", 99]
	var out: Array = []
	var bad := 0
	var i := 0
	while i < bits.size():
		var found: Array = []
		for j in range(mini(bits.size(), i + 5), i, -1):
			if j - i == bits.size(): continue
			var part: String = glue.join(bits.slice(i, j))
			var r := _known(part.strip_edges(), depth) if j - i > 1 else _find(part.strip_edges(), depth + 1)
			if r[1] == 0 or j - i == 1:
				found = [r[0], r[1], j]
				break
		out.append(found[0])
		bad += found[1]
		i = found[2]
	return [zh_glue.join(out), bad]

static func _known(s: String, depth: int) -> Array:
	if not _latin.search(s): return [s, 0]
	if _exact.has(s): return [_exact[s], 0]
	if _low.has(s.to_lower()): return [_low[s.to_lower()], 0]
	if s.ends_with(".") and _low.has(s.left(-1).to_lower()): return [_low[s.left(-1).to_lower()] + "。", 0]
	if not _runs.has(s): _runs[s] = _fit(s, depth + 1)
	return _runs[s]

## Names and things made of several known words. If one word is not known, it is a name somebody typed, and stays.
static func _pieces(s: String, _depth: int) -> Array:
	var words := s.split(" ", false)
	var out := ""
	var bad := 0
	var i := 0
	var after_word := false
	while i < words.size():
		var hit := false
		for j in range(mini(words.size(), i + 6), i, -1):
			var part := " ".join(words.slice(i, j))
			var tail := ""
			while part.length() > 1 and part[-1] in ".,:;!?)": 
				tail = {".": "。", ",": "，", ":": "：", ";": "；", "!": "！", "?": "？", ")": "）"}[part[-1]] + tail
				part = part.left(-1)
			var zh: Variant = _exact.get(part, _low.get(part.to_lower()))
			if zh == null and not _latin.search(part): zh = part
			if zh == null: continue
			if out and zh and not _han(out[-1]) != not _han(zh[0]) and not out[-1] in "，。：；（+-" : out += " "
			out += zh + tail
			i = j
			hit = true
			break
		if not hit:
			out += (" " if out else "") + words[i]
			bad += 1
			i += 1
	return [out, 0] if bad == 0 else [s, bad]

static func _han(c: String) -> bool: return c >= "\u3000"
