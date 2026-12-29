class_name DepthLore
## What can be met in the depths of a secret realm: who built it, what it gives for the length of the visit, what it asks.
## Rules are in sim/depths.gd. Every line here has a Chinese one in lang/zh.tsv.

## Who built it. own: the chamber found nowhere else, more: chambers there are more of, keep: what only its bottom holds, not: the land it never lies in.
const THEMES := {
	"palace": {"name": "The Drowned Palace", "han": "沉宫", "not": "water", "own": "throne", "more": ["seal", "heap"], "keep": "tidelamp", "rumour": "People who sleep near the gate dream of bells under water.", "text": "A palace, roof beneath roof, going down. It was built under the open sky, and the sea came to live in it."},
	"tomb": {"name": "The Sword Tomb", "han": "剑墓", "not": "metal", "own": "blade", "more": ["guard", "text"], "keep": "lastblade", "rumour": "Knives in the villages near the gate have begun to point the same way.", "text": "One grave for each sword, and none for the people. The names on the stones are all names of blades."},
	"garden": {"name": "The Burning Garden", "han": "焚园", "not": "fire", "own": "ember", "more": ["garden", "spring"], "keep": "ashrose", "rumour": "The wind from the gate smells of flowers and smoke.", "text": "Every tree is on fire, and none has burned down. Somebody pruned them not long ago."},
	"home": {"name": "The Immortal's House", "han": "遗仙居", "not": "wood", "own": "study", "more": ["ghost", "text"], "keep": "chessboard", "rumour": "At night somebody can be heard near the gate, putting down chess pieces.", "text": "A small house with far too many rooms. There is tea on the table. It is still warm, and it has been for nine hundred years."},
	"school": {"name": "The Fallen School", "han": "废宗", "not": "earth", "own": "yard", "more": ["text", "mirror"], "keep": "bronzebell", "rumour": "Before dawn a bell rings behind the gate, for a lesson nobody attends.", "text": "A gate, a stair, a training yard. It could be ours. On the wall hangs a list of duties, and every name is crossed out."},
	"fair": {"name": "The Ghost Market", "han": "鬼市", "not": "", "own": "stall", "more": ["heap", "ghost"], "keep": "brassscale", "rumour": "Traders near the gate find leaves in their purses instead of coins.", "text": "Lanterns without anybody holding them, stalls without anybody behind them, and prices called out from nowhere."},
}

## Four threads. Whoever carries three of one feels it pull tight.
const THREADS := {
	"edge": {"name": "Edge", "han": "锋", "full": "Whatever we fight starts at four fifths of its health"},
	"breath": {"name": "Inner breath", "han": "息", "full": "Every second step costs no air"},
	"shade": {"name": "Shade", "han": "影", "full": "Beaten people keep everything they carry"},
	"luck": {"name": "Fortune", "han": "缘", "full": "Every heart gives one gift more"},
}

## do: hp and atk (how much weaker foes are, in percent), big (the same health again for sworn guardians and keepers), odds (points on every chance),
## air (once), deep (air on each floor below), heal (percent after every chamber), now (percent at once), see (rows), slow (the other sect), door (the way out),
## find (how good things are), spirit (each chamber), more (things a guardian leaves), all (beaten, we lose everything).
const BOONS := {
	"whet": {"name": "A whetted edge", "han": "砺锋", "thread": "edge", "do": {"hp": 12}, "does": "Whatever we fight has 12% less health"},
	"steady": {"name": "A steady hand", "han": "稳手", "thread": "edge", "do": {"atk": 12}, "does": "Whatever we fight strikes 12% softer"},
	"first": {"name": "The first blow", "han": "先手", "thread": "edge", "do": {"hp": 7, "atk": 7}, "does": "Whatever we fight has 7% less health and strikes 7% softer"},
	"flaw": {"name": "The flaw in the armour", "han": "破绽", "thread": "edge", "do": {"big": 22}, "does": "Sworn guardians and keepers of a heart have 22% less health"},
	"long": {"name": "A long breath", "han": "长息", "thread": "breath", "do": {"air": 4}, "does": "4 more air at once"},
	"deep": {"name": "Air from below", "han": "地息", "thread": "breath", "do": {"air": 1, "deep": 3}, "does": "1 more air at once, and 3 more on every floor below"},
	"knit": {"name": "Wounds that close", "han": "生肌", "thread": "breath", "do": {"heal": 7}, "does": "Everyone recovers 7% health after every chamber"},
	"tea": {"name": "Tea in the sleeve", "han": "袖中茶", "thread": "breath", "do": {"now": 45, "heal": 3}, "does": "Everyone recovers 45% health at once, and 3% after every chamber"},
	"soft": {"name": "Soft feet", "han": "轻履", "thread": "shade", "do": {"odds": 11}, "does": "Every chance in here is 11 points better"},
	"night": {"name": "Eyes for the dark", "han": "夜眼", "thread": "shade", "do": {"see": 1, "odds": 5}, "does": "We see one row further, and every chance is 5 points better"},
	"other": {"name": "A borrowed shadow", "han": "借影", "thread": "shade", "do": {"slow": 40, "odds": 5}, "does": "The other sect is 40% slower, and every chance is 5 points better"},
	"back": {"name": "The doors remember us", "han": "识途", "thread": "shade", "do": {"door": 2, "odds": 4}, "does": "The way out costs 2 less air, and every chance is 4 points better"},
	"nose": {"name": "A good nose", "han": "识宝", "thread": "luck", "do": {"find": 9}, "does": "What we find is better"},
	"board": {"name": "Loose floorboards", "han": "暗格", "thread": "luck", "do": {"spirit": 2}, "does": "2 spirit stones in every chamber"},
	"double": {"name": "Two of everything", "han": "成双", "thread": "luck", "do": {"more": 1}, "does": "Every guardian leaves one thing more"},
	"guest": {"name": "The house likes us", "han": "宅灵", "thread": "luck", "do": {"find": 5, "odds": 5}, "does": "What we find is a little better, and every chance is 5 points better"},
	# Bargains: more of the good, and something with it.
	"drink": {"name": "The blade drinks", "han": "血刃", "thread": "edge", "pact": true, "do": {"hp": 25, "heal": -4}, "does": "Whatever we fight has 25% less health. Everyone loses 4% health after every chamber"},
	"oath": {"name": "An oath at the door", "han": "断后誓", "thread": "edge", "pact": true, "do": {"hp": 15, "atk": 15, "all": 1}, "does": "Whatever we fight has 15% less health and strikes 15% softer. If we are beaten we lose everything we carry"},
	"loan": {"name": "Borrowed air", "han": "借命", "thread": "breath", "pact": true, "do": {"air": 7, "atk": -12}, "does": "7 more air at once. Whatever we fight strikes 12% harder"},
	"slow": {"name": "Slow blood", "han": "缓血", "thread": "breath", "pact": true, "do": {"heal": 12, "odds": -8}, "does": "Everyone recovers 12% health after every chamber. Every chance is 8 points worse"},
	"face": {"name": "Nobody's face", "han": "无面", "thread": "shade", "pact": true, "do": {"odds": 20, "find": -7}, "does": "Every chance in here is 20 points better. What we find is worse"},
	"lamp": {"name": "Leave the lamp", "han": "弃灯", "thread": "shade", "pact": true, "do": {"slow": 70, "door": 3, "air": -2}, "does": "The other sect is 70% slower and the way out costs 3 less air. 2 less air at once"},
	"greed": {"name": "Greedy hands", "han": "贪手", "thread": "luck", "pact": true, "do": {"find": 20, "air": -3}, "does": "What we find is far better. 3 less air at once"},
	"debt": {"name": "The house keeps count", "han": "债契", "thread": "luck", "pact": true, "do": {"spirit": 5, "hp": -12}, "does": "5 spirit stones in every chamber. Whatever we fight has 12% more health"},
}

## What follows people out of a chamber they should have left alone. A spirit spring washes one off.
const CURSES := {
	"cold": {"name": "A cold follower", "han": "阴随", "do": {"odds": -9}, "does": "Every chance is 9 points worse"},
	"heavy": {"name": "A heavy sack", "han": "重负", "do": {"door": -1}, "does": "The way out costs 1 more air"},
	"thorn": {"name": "Thorns in the breath", "han": "息刺", "do": {"heal": -4}, "does": "Everyone loses 4% health after every chamber"},
	"noise": {"name": "Bells on the heels", "han": "足铃", "do": {"atk": -8}, "does": "Whatever we fight strikes 8% harder"},
}

## Scenes: text, and what one can do: [label, what it does, whose affair (or ""), chance to begin with (100: certain), if it goes well, what is told, if not, what is told].
## win and lose are read by Depths._apply.
const SCENES := {
	"throne": [{"text": "Courtiers of green bronze stand along the walls, up to the knees in water. On the throne sits a crown, and nobody under it. It asks what we have brought.", "opts": [
		["Let %s speak for us", "The crown grants a blessing. Otherwise something follows us out", "talk", 45, {"boon": 1}, "%s spoke for as long as it takes to drink a cup of tea. The crown bowed first.", {"curse": 1}, "%s forgot the crown's name. It has not forgotten ours."],
		["Pay tribute", "Half the spirit stones we carry. The way ahead is shown, and 3 more air", "", 100, {"tax": 1, "see": 3, "air": 3}, "The coins sank slowly. Doors opened all along the hall.", {}, ""],
		["Take the crown", "Something far better than usual. Everyone loses 25% health, and something follows us out", "", 100, {"find": 30.0, "hurt": 0.25, "curse": 1}, "The water came up at once.", {}, ""]]}],
	"blade": [{"text": "A sword stands in the bare floor, in front of an open grave. It is not rusted. It is waiting for somebody, and has begun to doubt that they will come.", "opts": [
		["Let %s take hold of it", "A weapon far better than usual comes with us. Otherwise 25% health for everyone", "will", 45, {"arm": 32.0}, "%s did not pull. The sword let go of the ground by itself.", {"hurt": 0.25}, "It was not %s it had been waiting for, and it said so."],
		["Bury it", "Virtue +4, and a blessing of the edge", "", 100, {"virtue": 4, "edge": 1}, "They filled the grave with their hands. Something went on ahead of them afterwards, and kept the edge of every blade.", {}, ""],
		["Fence with its shadow", "Everyone's Fighting +2, for 12% health", "", 100, {"train": "combat", "hurt": 0.12}, "It corrected everybody's grip, without being asked.", {}, ""]]}],
	"ember": [{"text": "The oldest tree burns from the root to the crown, and has just come into flower. One fruit hangs over the fire. It looks at us.", "opts": [
		["Let %s reach for it", "Half a stage of Qi for whoever is furthest behind. Otherwise 25% health for everyone", "farm", 48, {"qi": 0.5}, "%s asked the tree first. The branch came down by itself.", {"hurt": 0.25}, "%s has no eyebrows any more, and the fruit is still up there."],
		["Sit in its warmth", "Everyone recovers 40% health, and a curse burns away", "", 100, {"heal": 0.4, "lift": 1}, "They sat until their shadows had dried.", {}, ""],
		["Gather the ashes", "18 herbs and 5 spirit stones", "", 100, {"herbs": 18, "spirit": 5}, "The ash of a tree that does not burn down is a rare thing. They took two hats full.", {}, ""]]}],
	"study": [{"text": "Shelves to the ceiling, a brush still wet, and a page with half a sentence on it. The chair is pulled back, as if somebody would return at any moment.", "opts": [
		["Let %s finish the sentence", "Insight +25 for everyone and a manual. Otherwise inner demon +15 for them", "wit", 45, {"insight": 25, "manual": 1}, "%s wrote four characters. Somewhere in the house somebody laughed, and a drawer slid open.", {"demon": 15}, "%s wrote four characters. The page turned itself over."],
		["Drink the tea", "Everyone recovers 30% health, and 2 more air", "", 100, {"heal": 0.3, "air": 2}, "It was better than ours. They washed the cups.", {}, ""],
		["Read the letters", "The way ahead is shown, and 2 torn pages of a lost law", "", 100, {"see": 3, "pages": 2}, "Nine hundred years of letters to somebody who never wrote back. On the last one was a map.", {}, ""]]}],
	"yard": [{"text": "Wooden figures stand in rows. When our people step onto the sand, the first row raises its fists and waits politely.", "opts": [
		["Take the lesson", "Everyone's Guard and Footwork +2, for 15% health", "", 100, {"train": "guard", "train2": "step", "hurt": 0.15}, "The figures were patient teachers. They only hit where it was deserved.", {}, ""],
		["Let %s lead the exercise", "A blessing, and everyone's mood +4. Otherwise 20% health for everyone", "combat", 45, {"boon": 1, "mood": 4}, "%s went through the first form. Behind them, for the first time in centuries, a whole yard moved as one.", {"hurt": 0.2}, "%s got the third step wrong. The figures corrected it."],
		["Write our names on the list", "Virtue +3, and 3 more air. The bell will ring for us too", "", 100, {"virtue": 3, "air": 3, "luck": 0.4}, "They wrote their names under the crossed out ones. It seemed only polite.", {}, ""]]}],
	"stall": [{"text": "One stall has a light in it. Three things lie on a cloth, and a voice says: no stones, please. Something that is yours.", "opts": [
		["Pay with a breath", "3 air for something far better than usual", "", 100, {"air": -3, "find": 24.0}, "The voice breathed in, and thanked us, and sounded younger.", {}, ""],
		["Let %s haggle", "The same, for nothing. Otherwise something follows us out", "talk", 40, {"find": 24.0}, "%s praised the cloth, blamed the light, and walked away twice. That did it.", {"curse": 1}, "%s was sold something else, and did not notice until later."],
		["Sell a bad memory", "Inner demon -20 for everyone", "", 100, {"demon": -20}, "They cannot say what they sold. They walked out lighter.", {}, ""]]}],
	"odd": [
		{"text": "An old man is fishing in a puddle. He has caught a boot, a moon and a door, and offers to lend us the rod.", "opts": [
			["Let %s fish", "Something good. Otherwise something follows us out", "luck", 55, {"find": 14.0}, "%s pulled, and pulled, and it was worth it.", {"curse": 1}, "%s caught something. It is still behind us."],
			["Ask him the way", "The way ahead is shown", "", 100, {"see": 3}, "He drew it in the water, and it stayed there.", {}, ""]]},
		{"text": "A corridor where every step can be heard before it is taken.", "opts": [
			["Run ahead of the sound", "2 more air. Everyone loses 10% health", "", 100, {"air": 2, "hurt": 0.1}, "They arrived before they had left, which was unpleasant and saved time.", {}, ""],
			["Listen to it", "Insight +12 for everyone", "", 100, {"insight": 12}, "They heard a conversation they are going to have next winter.", {}, ""]]},
		{"text": "Four chairs round a fire, and four bowls. The portions are exactly right. Whoever cooked this knew who was coming.", "opts": [
			["Eat", "Everyone recovers 35% health. One time in three something follows us out", "", 67, {"heal": 0.35}, "It tasted of home. Nobody said whose.", {"heal": 0.35, "curse": 1}, "It tasted of home. The fifth bowl was empty too, when they looked back."],
			["Leave a coin and go", "Virtue +2 and a little luck for everyone", "", 100, {"virtue": 2, "luck": 0.3}, "Somebody behind the wall said: you are welcome.", {}, ""]]},
		{"text": "A wall of drawers, each with a name on it. Ours are there too.", "opts": [
			["Open our own", "A blessing, or something that follows us: one is as likely as the other", "", 50, {"boon": 1}, "The drawer was full of light.", {"curse": 1}, "The drawer was empty, and is not any more, and neither are we."],
			["Open somebody else's", "6 spirit stones, and virtue -3", "", 100, {"spirit": 6, "virtue": -3}, "Whoever they were, they saved every coin.", {}, ""]]},
		{"text": "It is snowing in this chamber, upwards. Something small and white sits in the middle and refuses to move.", "opts": [
			["Let %s carry it out", "Everyone's mood +6, and a little luck. Otherwise 10% health for them all", "beast", 60, {"mood": 6, "luck": 0.4}, "%s put it inside their coat. At the next door it was gone, and the coat was warm for hours.", {"hurt": 0.1}, "It bit %s, and then the snow, and then itself."],
			["Go round it", "Nothing happens", "", 100, {}, "It watched them go. The snow turned round and watched too.", {}, ""]]},
		{"text": "A bridge of paper over a river of ink. The ink is reading what is written on the bridge.", "opts": [
			["Let %s write something for it", "Insight +18 for everyone. Otherwise 1 less air", "lore", 55, {"insight": 18}, "%s wrote a poem. The river read it twice and let them by dry.", {"air": -1}, "%s made a mistake in the second line, and had to begin again."],
			["Wade", "Everyone loses 8% health. A torn page of a lost law", "", 100, {"hurt": 0.08, "pages": 1}, "They came out black to the knee, with a page stuck to somebody's boot.", {}, ""]]},
		{"text": "Our own voices are coming down the passage towards us. They are quarrelling about which way to go.", "opts": [
			["Wait for them", "Everyone grows closer. Inner demon +6", "", 100, {"bond": 8, "demon": 6}, "They let themselves pass, and did not look up. Afterwards everybody was very kind to everybody.", {}, ""],
			["Do the opposite of what they say", "The way ahead is shown", "", 100, {"see": 3}, "Good advice, if one turns it round.", {}, ""]]},
		{"text": "A scale as large as a cart. In one pan lies a feather. The other one is empty, and a little lower than it should be.", "opts": [
			["Let %s step onto it", "A blessing. Otherwise inner demon +12 for them", "will", 50, {"boon": 1}, "%s weighed exactly as much as the feather, and was given leave to go on.", {"demon": 12}, "%s was too heavy, and knows with what."],
			["Take the feather", "Something good, and something follows us out", "", 100, {"find": 16.0, "curse": 1}, "The other pan went down with a crash that has not stopped yet.", {}, ""]]},
	],
	"captive": [
		{"text": "Behind a wall of clear ice stands a person with one hand raised, in the clothes of a hundred years ago. Their eyes follow us.", "opts": [
			["Let %s thaw the seal", "They come home with us. Otherwise everyone loses 20% health, and the seal holds", "arts", 42, {"free": 1}, "%s found the one thread that held it all. The ice sighed, and somebody fell forward into their arms and asked what year it was.", {"hurt": 0.2}, "%s pulled the wrong thread. The hand is still raised. It looked, they say, a little lower."],
			["Break it with our own Qi", "3 air. They come home with us", "", 100, {"air": -3, "free": 1}, "All of them laid their hands on it at once, and breathed out. It took a long time, and somebody walked out of it, stiff as a board.", {}, ""],
			["Promise to come back", "Virtue -4", "", 100, {"virtue": -4}, "Nobody looked round. Everybody had seen the eyes.", {}, ""]]},
		{"text": "A cell without a door, and a voice in it, reciting the rules of a sect that has not existed for a century. It stops. It says: is somebody there?", "opts": [
			["Let %s find the door", "They come home with us. Otherwise everyone loses 20% health, and the wall holds", "sense", 45, {"free": 1}, "%s knocked along the wall until it sounded ashamed of itself.", {"hurt": 0.2}, "The wall came down on %s's side. The cell is still closed."],
			["Dig", "3 air. They come home with us", "", 100, {"air": -3, "free": 1}, "It took everything they had, and a spoon from the other side.", {}, ""],
			["Say nothing", "Virtue -4", "", 100, {"virtue": -4}, "After a while the voice went on with the rules.", {}, ""]]},
	],
}

## Asked by the stone. The first answer is the right one; they are shown in another order.
const RIDDLES := [
	["I have a bed and never sleep, a mouth and never eat.", ["A river", "A sick man", "A furnace"]],
	["The more you take away from me, the larger I grow.", ["A hole", "A debt", "A mountain"]],
	["I follow you all day, and leave you when the lamp goes out.", ["A shadow", "A pupil", "Hunger"]],
	["It has no legs and goes everywhere, no voice and is heard in every tree.", ["The wind", "A snake", "A rumour"]],
	["Thousands march in front of the house, and not one of them comes in when the roof is good.", ["Rain", "Soldiers", "Ants"]],
	["In water it is born, and it dies when it goes back to water.", ["Salt", "A frog", "A lotus"]],
	["The one who makes it does not want it. The one who buys it does not use it. The one who uses it does not know.", ["A coffin", "A sword", "A letter"]],
	["White as a robe, it weeps while it works, and grows shorter with every tear.", ["A candle", "A widow", "Snow"]],
	["Two sisters live on two sides of a hill, and have never seen each other.", ["The eyes", "The sun and the moon", "Two villages"]],
	["Give it food and it lives. Give it drink and it dies.", ["Fire", "A stone", "A plant"]],
	["It speaks every language and never says a word first.", ["An echo", "A trader", "A book"]],
	["Round on some nights, a hook on others. Everybody has seen it and nobody has hung a coat on it.", ["The moon", "A bell", "A fishing line"]],
]

## Doors that open for some people only. in: chambers. By a great power that has gathered, a past they have told us of, or a nature.
## how: the key of what is then certain to go well, or "weak" (the fight begins with the enemy at two thirds of its health), or "pass".
const DOORS := [
	{"in": ["seal", "chasm"], "might": "mountain", "how": "sure", "label": "Let %s move the wall aside", "say": "The wall got up, and went to stand somewhere else."},
	{"in": ["chasm", "seal"], "might": "road", "how": "sure", "label": "Let %s light the way", "say": "One step, and all of them were on the other side of it."},
	{"in": ["heap"], "might": "sleeve", "how": "sure", "label": "Let %s hold open a sleeve", "say": "The whole room went into the sleeve, skeleton and all. The skeleton was put back."},
	{"in": ["garden"], "might": "flowers", "how": "sure", "label": "Let %s call the spring", "say": "It flowered from wall to wall in one breath, and the old root came out to look."},
	{"in": ["captive"], "might": "return", "how": "sure", "label": "Let %s call them back", "say": "It was only a very small death, and an old one."},
	{"in": ["captive", "study"], "might": "sun", "how": "sure", "label": "Let %s turn back the hour", "say": "For a moment it was the day before all this had happened."},
	{"in": ["guard", "champion", "heart"], "might": "ice", "how": "weak", "label": "Let %s freeze it where it stands", "say": "Ice to the ceiling. It broke out of it, but not in one piece."},
	{"in": ["guard", "champion", "heart"], "might": "skyfire", "how": "weak", "label": "Let %s call down fire", "say": "There is no sky in here. The fire came anyway."},
	{"in": ["guard", "champion", "heart"], "might": "swords", "how": "weak", "label": "Let %s wake the swords", "say": "Every blade that was ever dropped in here got up."},
	{"in": ["guard", "champion", "heart"], "might": "giant", "how": "weak", "label": "Let %s stand up to their full height", "say": "The ceiling had to give way, and so did it."},
	{"in": ["seal", "heap", "stall"], "past": "thief", "how": "sure", "label": "Let %s do what they used to do", "say": "It took no longer than a yawn. Nobody asked where they had learned it."},
	{"in": ["guard"], "past": "guard", "how": "pass", "label": "Let %s wait for the change of watch", "say": "Every sentry looks away once in a night. They knew when."},
	{"in": ["guard"], "past": "wolf", "how": "pass", "label": "Let %s speak to it", "say": "They growled at each other for a while, politely. Then it moved over."},
	{"in": ["captive"], "past": "healer", "how": "sure", "label": "Let %s look after them", "say": "Two fingers on a wrist, for a long time. Then: not this one. Not this time."},
	{"in": ["throne"], "past": "prince", "how": "sure", "label": "Let %s sit down", "say": "The bronze courtiers knelt, all at once. It was a very long moment."},
	{"in": ["throne", "ghost"], "past": "opera", "how": "sure", "label": "Let %s sing", "say": "They sang the old parting song. Even the lamps leaned in."},
	{"in": ["stall", "riddle"], "past": "dice", "how": "sure", "label": "Let %s play for it", "say": "Three rolls. The stone, or whoever it was, wants a rematch."},
	{"in": ["mirror"], "past": "twin", "how": "sure", "label": "Let %s look first", "say": "They have looked into that face all their life. It was glad to see them."},
	{"in": ["riddle", "study"], "past": "page", "how": "sure", "label": "Let %s remember the page", "say": "It was on the page they once stole. They have never been so glad of it."},
	{"in": ["guard"], "trait": "beastborn", "how": "pass", "label": "Let %s go first", "say": "It put its head on one side. It knew one of its own, and let the others by for their sake."},
	{"in": ["seal"], "trait": "toolborn", "how": "sure", "label": "Let %s talk to the door", "say": "One made thing to another. The door had been bored for centuries."},
	{"in": ["mirror"], "trait": "stillwater", "how": "sure", "label": "Let %s stand before it", "say": "The mirror found nothing to show, and was the first to look down."},
]

## What lies at the bottom, one for each builder. It stays with the sect for good. do: read through Fate.sum.
const KEEPS := {
	"tidelamp": {"name": "The Tide Lamp", "han": "潮灯", "do": {"qi": 6}, "does": "Everyone gathers Qi 6% faster", "text": "It burns with water. In the evening it swells a little, and then it goes down."},
	"lastblade": {"name": "The Last Blade", "han": "末剑", "do": {"take": 4}, "does": "Our people take 4% less damage", "text": "The only sword in the tomb without a grave. It has decided to stay with whoever is still alive."},
	"ashrose": {"name": "The Ash Rose", "han": "烬蔷薇", "do": {"break": 3}, "does": "Breakthroughs are 3% more likely", "text": "It burns down every evening. In the morning it is a bud."},
	"chessboard": {"name": "The Unfinished Game", "han": "残局", "do": {"foil": 6}, "does": "6% more of the plots against us come to nothing", "text": "It is always our move. Whatever we play, the answer is there the next morning."},
	"bronzebell": {"name": "The Lesson Bell", "han": "晨钟", "do": {"ward": 8}, "does": "The heavenly lightning is 8 points softer", "text": "It rings before dawn without anybody near it. Nobody has overslept since."},
	"brassscale": {"name": "The Honest Scale", "han": "平心秤", "do": {"coin": 8}, "does": "Everything we earn is worth 8% more", "text": "It weighs what a thing is worth, and not what it says."},
}
