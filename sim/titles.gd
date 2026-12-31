class_name Titles
## Names people earn. A title comes from deeds, is worn one at a time, and gives a little to whoever wears it.

## need: how much of `count` it takes. plus: the same keys as gear. From the plainest to the greatest.
const LIST := {
	"friend": {"name": "Everyone's Friend", "han": "众友", "count": "friends", "need": 5, "plus": {"mood": 6}, "text": "%d close friends"},
	"walker": {"name": "Cloud Walker", "han": "云游", "count": "road", "need": 8, "plus": {"insight": 0.08}, "text": "%d journeys finished"},
	"cook": {"name": "Keeper of the Pot", "han": "灶君", "count": "cook", "need": 60, "plus": {"work": 0.06, "mood": 3}, "text": "%d pots cooked"},
	"tongue": {"name": "Silver Tongue", "han": "妙舌", "count": "tell", "need": 15, "plus": {"mood": 5, "insight": 0.04}, "text": "%d stories told"},
	"strings": {"name": "Autumn Strings", "han": "秋弦", "count": "play", "need": 15, "plus": {"mood": 6}, "text": "%d evenings of music"},
	"realm": {"name": "Walker Between Worlds", "han": "秘境客", "count": "realm", "need": 3, "plus": {"insight": 0.08, "health": 0.05}, "text": "%d secret realms walked"},
	"hands": {"name": "Kind Hands", "han": "仁心", "count": "treat", "need": 12, "plus": {"health": 0.05, "mood": 4}, "text": "%d wounds dressed unasked"},
	"yard": {"name": "Pride of the Yard", "han": "小魁", "count": "contest", "need": 2, "plus": {"attack": 0.03, "work": 0.03}, "text": "%d small contests won"},
	"scales": {"name": "Level Scales", "han": "公正", "count": "settle", "need": 15, "plus": {"armor": 0.03, "mood": 3}, "text": "%d quarrels sat through"},
	"brush": {"name": "Brush of the Mountain", "han": "史笔", "count": "record", "need": 12, "plus": {"insight": 0.12}, "text": "%d chapters written"},
	"pine": {"name": "Old Pine", "han": "古松", "count": "age", "need": 80, "plus": {"qi": 6, "mood": 4}, "text": "%d years of age"},
	"cauldron": {"name": "Hand of the Cauldron", "han": "丹手", "count": "brewed", "need": 15, "plus": {"work": 0.08}, "text": "%d pills refined"},
	"anvil": {"name": "Voice of the Anvil", "han": "匠心", "count": "forge", "need": 12, "plus": {"work": 0.08}, "text": "%d pieces forged"},
	"gate": {"name": "Wall of the Gate", "han": "门神", "count": "raid", "need": 8, "plus": {"armor": 0.04}, "text": "%d raids fought off"},
	"breaker": {"name": "Line Breaker", "han": "破阵", "count": "kills", "need": 12, "plus": {"attack": 0.05}, "text": "%d attackers beaten"},
	"unbroken": {"name": "Unbroken", "han": "不折", "count": "scars", "need": 3, "plus": {"health": 0.12}, "text": "%d lasting scars"},
	"author": {"name": "Founder of Arts", "han": "开宗", "count": "wrote", "need": 3, "plus": {"insight": 0.1, "qi": 5}, "text": "%d arts of their own"},
	"sage": {"name": "Pill Sage", "han": "丹圣", "count": "brewed", "need": 50, "plus": {"work": 0.14}, "text": "%d pills refined"},
	"peerless": {"name": "Peerless", "han": "无双", "count": "best", "need": 20, "plus": {"attack": 0.05, "work": 0.1}, "text": "a skill at %d"},
	"red": {"name": "Red Sleeves", "han": "血衣", "count": "kills", "need": 40, "plus": {"attack": 0.1}, "text": "%d attackers beaten"},
	"washed": {"name": "Storm-Washed", "han": "渡劫", "count": "stage", "need": 7, "plus": {"qi": 8, "armor": 0.03}, "text": "a Golden Core", "plain": true},
	"first": {"name": "First of Five Peaks", "han": "魁首", "count": "cup", "need": 1, "plus": {"attack": 0.06, "health": 0.06, "mood": 5}, "text": "the Contest won", "plain": true},
}

static func did(d: Dictionary, what: String) -> void:
	if not d.has("deeds"): d.deeds = {}
	d.deeds[what] = d.deeds.get(what, 0) + 1

static func count(g: Dictionary, d: Dictionary, what: String) -> int:
	match what:
		"friends": return Person.friends(d)
		"age": return Lives.age(g, d)
		"brewed", "kills", "stage": return d[what]
		"wrote": return d.get("wrote", 0)
		"scars": return d.scars.size()
		"best": return int(d.skills.values().max())
	return d.get("deeds", {}).get(what, 0)

static func need_text(k: String) -> String:
	return LIST[k].text if LIST[k].get("plain", false) else LIST[k].text % LIST[k].need

static func full(d: Dictionary) -> String:
	return LIST[d.title].name if d.get("title", "") else ""

## At most one new name a day. The newest is worn, unless the master has chosen one for them.
static func daily(g: Dictionary) -> void:
	for d: Dictionary in g.disciples:
		for k: String in LIST:
			if k in d.titles or count(g, d, LIST[k].count) < LIST[k].need: continue
			d.titles.append(k)
			if not d.get("title_kept", false): d.title = k
			Person.feel(g, d, "They have a name for me now", 8, 3)
			Sim.say(g, "People have begun to call %s \"%s\" %s." % [d.name, LIST[k].name, LIST[k].han], "small", d.id)
			break

static func wear(d: Dictionary, k: String) -> void:
	d.title = k
	d.title_kept = k != ""
	d.hp = minf(d.hp, Person.max_hp(d))
