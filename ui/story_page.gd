class_name StoryPage
extends RefCounted
## The long scroll 长卷: the chapter we are in, what we know of the one behind it, what to keep watch over, and the cards of
## fate we hold. Afterwards, how it ended.

var h: Hud
var g: Dictionary:
	get: return h.g

const OPENS := {"fight": "sword", "friend": "good", "seal": "gong", "ascend": "great", "fall": "bad"}

func show() -> void:
	h.close_modal()
	h._tall = true
	h._open_sheet("story", "The long scroll 长卷", func() -> String:
		var s: Dictionary = g.story
		if not s.on: return "off"
		return str([s.chapter, s.beats, s.clues.size(), s.known, s.tried, s.watch, s.acts.size(), s.fates.size(), s.ending, s.heart, s.seal, int(s.foe_might / 5), Story.name_problem(g)]), _body)

func _body() -> void:
	var s: Dictionary = g.story
	if not s.on:
		h.body.add_child(h.lab("This sect has no story of its own: it goes where you take it. One can still begin here, with an enemy drawn by chance and five chapters.", 17))
		var b := h.btn("Let the story begin", func() -> void:
			Story.begin(g, "plain", Cycle.open(), Cycle.book().last)
			h.main.sfx.play("gong", 1.0, -6)
			h.main.save(), true)
		h.body.add_child(b)
		_wheel()
		return
	h.hint("story", "Somebody means this sect harm. Clues come from what happens and from whatever they do behind your back. Each clue is one of their four marks: name them early and you have the better of them.")
	if s.ending: h.body.add_child(h.col([h.lab("It ended so: %s" % Scroll.ENDS[s.ending].name, 20, Look.GOLD, true), h.lab(Story.foe(g)[s.ending], 17)], 4))
	else:
		h.body.add_child(StoryArt.make(maxi(1, s.chapter)))
		if s.chapter == 0: h.body.add_child(h.lab("The scroll is still rolled up. The first chapter opens once the first thread of Qi is near.", 17))
		else:
			h.body.add_child(h.row([h.lab(Story.heading(g), 20, Look.GOLD, true), _han(Scroll.CHAPTERS[s.chapter].han, 18, Look.MUTED, true, false)]))
			h.body.add_child(h.lab(Scroll.CHAPTERS[s.chapter].text, 16, Look.MUTED))
	_foe()
	if not s.ending: _watch()
	if s.fates:
		h.body.add_child(h.section("Our fate 天命"))
		for c: Dictionary in s.fates: h.body.add_child(h.col([h.row([h.lab(Fate.name(c), 17, Look.GOLD if c.great else Look.TEXT, true), _han(Scroll.FATES[c.id].han, 17, Look.MUTED, true, false)]), h.lab(Fate.text(c) + ".", 16, Look.MUTED)], 0))
	if s.acts:
		h.body.add_child(h.section("What they have done"))
		for a: Dictionary in s.acts: h.body.add_child(h.col([h.row([h.lab(Scroll.ACTS[a.kind].name, 16, Look.tone("good" if a.foiled else "bad"), true), h.lab("Day %d" % (int(a.at / Data.DAY) + 1), 16, Look.MUTED, false, false)]), h.lab(a.text, 16, Look.MUTED)], 0))
	_wheel()

## The Chinese name beside the English one. In Chinese there is only one name.
func _han(t: String, px: int, c: Color, bold: bool, wrap: bool) -> Label: return h.lab(("×" + t.get_slice("×", 1) if t.contains("×") else "") if Zh.on else t, px, c, bold, wrap)

func _foe() -> void:
	var s: Dictionary = g.story
	h.body.add_child(h.section("The one behind it"))
	var side := [h.lab(s.name if s.known else "Nobody knows", 19, Look.TEXT, true)]
	if s.known: side.append_array([h.lab("%s %s" % [Story.foe(g).name, Story.foe(g).han], 17, Look.GOLD), h.lab(Story.foe(g).who, 16, Look.MUTED)])
	if not s.ending:
		side.append(h.lab("Their strength", 16, Look.MUTED))
		side.append(h.bar(func() -> float: return g.story.foe_might / 100.0, Look.CINNABAR, 12))
		side.append(h.lab("We understand them: %d of %d" % [s.heart, Story.NEED], 16, Look.tone("good") if s.heart >= Story.NEED else Look.MUTED))
		side.append(h.lab("The old seal: %d of %d" % [s.seal, Story.NEED], 16, Look.tone("good") if s.seal >= Story.NEED else Look.MUTED))
	h.body.add_child(h.row([StoryArt.foe(g, "", 104), h.col(side, 3)], 12))
	if s.known: return
	for c: Dictionary in s.clues:
		h.body.add_child(h.col([h.row([h.lab(Scroll.MARKS[c.mark].name, 17, Look.TEXT, true), h.lab("Certain" if c.sure else "Hearsay", 16, Look.tone("good") if c.sure else Look.MUTED, false, false)]), h.lab(Story.clue_text(c), 16, Look.MUTED)], 0))
	if s.clues.is_empty(): h.body.add_child(h.lab("No clues yet.", 16, Look.MUTED))
	h.body.add_child(h.section("Who it might be"))
	var no := Story.name_problem(g)
	h.body.add_child(h.lab(no + "." if no else "A right name now weakens them by %d. A wrong one makes them stronger, and nobody listens for four days." % Story.edge(g), 16, Look.MUTED))
	for k: String in Story.suspects(g):
		var f: Dictionary = Scroll.FOES[k]
		var out := Story.cleared(g, k)
		var marks := h.flow(f.marks.map(func(m: String) -> Label:
			var c: Array = s.clues.filter(func(x: Dictionary) -> bool: return x.mark == m)
			return h.lab(Scroll.MARKS[m].name, 15, Look.MUTED if c.is_empty() else (Look.tone("good") if c[0].sure else Look.GOLD), false, false)))
		var card := h.col([h.row([h.lab(f.name, 17, Look.MUTED if out else Look.TEXT, true), _han(f.han, 16, Look.MUTED, true, false)]), marks], 2)
		if out:
			card.modulate.a = 0.45
			h.body.add_child(card)
			continue
		h.body.add_child(h._card(card, func() -> void:
			if no: return
			h._confirm("Name %s?" % f.name, "%s You will say it before everyone, and it cannot be taken back." % f.who, "It is them", func() -> void:
				h.main.sfx.play("gong" if Story.accuse(g, k) else "bad", 1.0, -6)
				h.main.save(), "Not yet")))

func _watch() -> void:
	var s: Dictionary = g.story
	h.body.add_child(h.section("Keep watch over"))
	h.body.add_child(h.lab("Whatever they try there is caught, and leaves a certain clue.", 16, Look.MUTED))
	var guess := Story.hunch(g)
	for k: String in Scroll.WATCH:
		var w: Dictionary = Scroll.WATCH[k]
		var mine: bool = s.watch == k
		h.body.add_child(h._card(h.col([h.row([h.lab(w.name + (" ✓" if mine else ""), 17, Look.GOLD if mine else Look.TEXT, true), h.lab("%d%% likely" % guess.get(k, 0), 16, Look.MUTED, false, false)]), h.lab(w.text, 16, Look.MUTED)], 0), func() -> void:
			Story.watch(g, k)
			h.main.sfx.play("tap")))

## What earlier games have opened.
func _wheel() -> void:
	var b := Cycle.book()
	h.body.add_child(h.section("The turning wheel 轮回"))
	h.body.add_child(h.lab("Every ending, a lost one too, opens something for the sects that come after.", 16, Look.MUTED))
	for k: String in Scroll.ENDS:
		var e: Dictionary = Scroll.ENDS[k]
		var n: int = b.ends.get(k, 0)
		h.body.add_child(h.col([h.row([h.lab(e.name, 17, Look.GOLD if n else Look.TEXT, true), _han(e.han if not n else "%s ×%d" % [e.han, n], 16, Look.MUTED, true, false)]), h.lab(e.gift + "." if n else e.how + ".", 16, Look.MUTED)], 0))

# --- the last page ---

## Shown once, when the scroll ends.
func ending() -> void:
	var s: Dictionary = g.story
	s.told = true
	var first := Cycle.record(g)
	Cycle.keep(g)
	var e: Dictionary = Scroll.ENDS[s.ending]
	var v := h._modal("%s %s" % [e.name, e.han], "")
	h.modal.set_meta("mood", ["end-" + s.ending, {"friend": "wedding", "fall": "mourn", "fight": "title", "seal": "night", "ascend": "title"}[s.ending]])
	v.add_child(StoryArt.make(5 if s.ending != "fall" else 4))
	v.add_child(StoryArt.foe(g, s.foe, 104))
	v.add_child(h.lab(Story.foe(g)[s.ending], 18))
	v.add_child(h.lab("%s, day %d. %d fell on the way." % [g.sect, int(g.time / Data.DAY) + 1, g.fallen.size()], 16, Look.MUTED))
	if first: v.add_child(h.col([h.lab("Opened for the sects to come", 16, Look.GOLD, true), h.lab(e.gift + ".", 16)], 2))
	h.main.sfx.play("good" if s.ending != "fall" else "bad")
	if g.lost:
		v.add_child(h.btn("Found a new sect", func() -> void: h._new_sect(false), true))
		h.main.save()
		return
	v.add_child(h.btn("Pick up what is left" if s.ending == "fall" else "Continue", h.close_modal, true))
	if s.ending == "fall": v.add_child(h.btn("Found a new sect", func() -> void: h._new_sect(true)))
	h.main.save()
