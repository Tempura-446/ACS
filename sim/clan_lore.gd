class_name ClanLore
## Words and numbers of the families 家族 (see Clan): how high a family stands, old blood, what a house teaches its own,
## what is laid before a child, what happens to them while they grow, and what a family wants.

## Standing from which it holds, name, what each of the family has from it, spirit stones it sends every fifth day.
const STANDING := [
	[0, "A new family", 0, 0],
	[40, "A family with a name", 1, 1],
	[110, "A respected family", 2, 2],
	[220, "A great house", 3, 4],
	[400, "A house of a thousand years", 5, 7],
]

## Families of one name are told apart by where they live.
const SAME := ["The %s family", "The western %s family", "The eastern %s family", "The southern %s family", "The northern %s family"]
## What two houses have words about.
const WORDS := ["Words with %s, over a gate left open", "Words with %s, over a goat among the cabbages", "Words with %s, over who bowed first", "Words with %s, over smoke in the washing", "Words with %s, over a place at the well"]

## Old blood. plus: what the whole of it gives; more: what an ancestor's strength adds on top.
const BLOODS := {
	"ember": {"name": "Ember Crow", "han": "炎鸦", "el": "fire", "plus": {"attack": 0.16}, "more": {"crit": 6}, "text": "Their hands are warm in winter. Moths follow them home."},
	"stone": {"name": "Dark Tortoise", "han": "玄龟", "el": "earth", "plus": {"armor": 0.09}, "more": {"thorns": 0.15}, "text": "They are heavier than they look, and nobody has ever pushed one over."},
	"tide": {"name": "River Dragon", "han": "江蛟", "el": "water", "plus": {"qi": 20}, "more": {"flow": 0.15}, "text": "When they weep it rains, though not always here."},
	"green": {"name": "Green Phoenix", "han": "青鸾", "el": "wood", "plus": {"heal": 0.6}, "more": {"years": 40}, "text": "Seeds come up where they have slept."},
	"iron": {"name": "White Tiger", "han": "白虎", "el": "metal", "plus": {"crit": 9}, "more": {"attack": 0.1}, "text": "Dogs stand up when they come into a room."},
	"moon": {"name": "Moon Hare", "han": "月兔", "el": "water", "plus": {"insight": 0.3}, "more": {"break": 5}, "text": "They need no lamp, and forget that others do."},
	"wind": {"name": "Cloud Crane", "han": "云鹤", "el": "wood", "plus": {"dodge": 8}, "more": {"qi": 10}, "text": "Snow does not keep their footprints for long."},
	"lion": {"name": "Golden Lion", "han": "金狮", "el": "metal", "plus": {"health": 0.2}, "more": {"rise": 1}, "text": "A cut closes before they have found something to swear by."},
	"maker": {"name": "Fire Ape", "han": "火猿", "el": "fire", "plus": {"work": 0.16}, "more": {"brew": 0.2}, "text": "They have never met a lid they could not get off."},
	"earthvein": {"name": "Yellow Ox", "han": "黄牛", "el": "earth", "plus": {"find": 0.35}, "more": {"hunger": 0.3}, "text": "Put one of them in a field, and next year there are two harvests."},
	# These only come of two others.
	"storm": {"name": "Thunder Roc", "han": "雷鹏", "el": "metal", "plus": {"attack": 0.14, "dodge": 6}, "more": {"trib": 12}, "text": "Lightning has been seen to go round their house.", "of": ["wind", "iron"]},
	"mist": {"name": "Mist Dragon", "han": "云龙", "el": "water", "plus": {"qi": 18, "attack": 0.1}, "more": {"trib": 10}, "text": "On cold mornings it is not their breath that hangs over the yard.", "of": ["ember", "tide"]},
	"mount": {"name": "Mountain King", "han": "山君", "el": "earth", "plus": {"health": 0.16, "armor": 0.06}, "more": {"thorns": 0.2}, "text": "The ground is quiet where they stand, as if it were listening.", "of": ["stone", "lion"]},
	"cassia": {"name": "Cassia Moon", "han": "月桂", "el": "wood", "plus": {"insight": 0.22, "heal": 0.5}, "more": {"calm": 3}, "text": "Those who sit beside them stop being afraid, and could not say when.", "of": ["moon", "green"]},
}
const GRADES := [[25, "Thin"], [55, "Pure"], [85, "Like the first of them"]]  ## of old blood, from 0 to 100

## What a family can teach its own. plus: for each of nine levels.
const ARTS := {
	"sword": {"book": "sword manual", "han": "剑", "el": "metal", "skill": "combat", "plus": {"attack": 0.012}},
	"shield": {"book": "iron shirt", "han": "体", "el": "earth", "skill": "guard", "plus": {"health": 0.014}},
	"pill": {"book": "furnace notes", "han": "丹", "el": "fire", "skill": "alchemy", "plus": {"brew": 0.03}},
	"forge": {"book": "hammer songs", "han": "器", "el": "fire", "skill": "craft", "plus": {"work": 0.012}},
	"heal": {"book": "needle book", "han": "医", "el": "wood", "skill": "heal", "plus": {"heal": 0.05}},
	"field": {"book": "planting calendar", "han": "农", "el": "wood", "skill": "farm", "plus": {"find": 0.025}},
	"book": {"book": "reading rules", "han": "文", "el": "water", "skill": "lore", "plus": {"insight": 0.02}},
	"voice": {"book": "book of conversations", "han": "言", "el": "water", "skill": "talk", "plus": {"mood": 0.8}},
}
const LEVELS := 9

## How a child spends its days. six and skill: what grows by it.
const WAYS := {
	"free": {"name": "Let them run wild", "does": "Luck and grace, and a light heart", "six": ["luck", "grace"], "skill": ["step", "gather"]},
	"book": {"name": "Among the books", "does": "Wit, lore and speech", "six": ["wit", "wit"], "skill": ["lore", "talk"]},
	"yard": {"name": "In the yard", "does": "Bone, fighting and guard", "six": ["bone", "bone"], "skill": ["combat", "guard"]},
	"mat": {"name": "On the mat", "does": "Will, sense and the feel of Qi", "six": ["will", "sense"], "skill": ["qisense", "arts"]},
	"shop": {"name": "In the workshops", "does": "Sense, forging and pills", "six": ["sense", "will"], "skill": ["craft", "alchemy"]},
	"home": {"name": "What the family does", "does": "The family's own art, and pride in the name", "six": ["will", "grace"], "skill": ["farm", "cook"]},
}

## Laid out before a child of one year 抓周. six, skill: what it says about them.
const GRAB := {
	"sword": {"name": "the wooden sword", "six": "bone", "skill": "combat", "text": "They held it the right way round. The old fighters looked at each other."},
	"brush": {"name": "the brush", "six": "wit", "skill": "lore", "text": "They put the wet end in their mouth and thought about it."},
	"lid": {"name": "the furnace lid", "six": "sense", "skill": "alchemy", "text": "They banged it on the floor and listened until it had stopped ringing."},
	"hammer": {"name": "the little hammer", "six": "bone", "skill": "craft", "text": "It had to be taken away from them after the second cup."},
	"grain": {"name": "the ear of rice", "six": "will", "skill": "farm", "text": "They counted the grains, or it looked like it."},
	"abacus": {"name": "the abacus", "six": "grace", "skill": "talk", "text": "They pushed one bead over, looked at everybody in turn, and pushed it back."},
	"flute": {"name": "the flute", "six": "grace", "skill": "music", "text": "It made a sound like a goose. They were delighted with it."},
	"needle": {"name": "the healer's pillow", "six": "sense", "skill": "heal", "text": "They laid their cheek on it and fell asleep at once."},
	"bell": {"name": "the goat bell", "six": "luck", "skill": "beast", "text": "Outside, every goat turned its head."},
	"seal": {"name": "the master's seal", "six": "will", "skill": "arts", "text": "It had not been laid out at all. It had been in somebody's sleeve."},
}

## Growing up. from: the age. opts: [what one says, what it does, what comes of it].
const MOMENTS := {
	"roof": {"from": 4, "title": "On the roof", "text": "%s is sitting on the ridge of the great hall with their legs on either side, and cannot say how they got there. They are not at all frightened. Everybody else is.",
		"opts": [["Climb up and sit beside them", {"trust": 12, "six": {"luck": 1}}, "One can see the river from there. They had wanted to show somebody."], ["Hold out a blanket and tell them to jump", {"six": {"will": 1}, "skill": {"step": 1.5}}, "They jumped three times. Twice nobody had asked."], ["Send for the parents", {"mood": 5, "six": {"wit": 1}}, "The ladder was stood against the wall afterwards, where a child can find it."]]},
	"question": {"from": 4, "title": "A question", "text": "%s has asked eleven people where the light goes when a lamp is blown out. They have had eleven answers, and have now come to you.",
		"opts": [["Blow out the lamp together, and wait", {"six": {"sense": 1}, "trust": 8}, "It was quite dark. After a while they said: oh."], ["Give them a book about it", {"six": {"wit": 1}, "skill": {"lore": 2}}, "They cannot read yet. They will be able to by the new moon."], ["Say that you do not know either", {"trust": 14}, "They patted your hand."]]},
	"thief": {"from": 5, "title": "Honey", "text": "The honey is gone. There are small sticky hands on every door between the larder and the bed of %s, and one on the ceiling.",
		"opts": [["Let them work it off in the kitchen", {"six": {"will": 1}, "skill": {"cook": 2}}, "They were sent away on the third day, because they had begun to give orders."], ["Ask how they reached the ceiling", {"six": {"bone": 1}, "skill": {"step": 1.5}}, "They showed everybody. The ceiling has several hands on it now."], ["Pretend it was you", {"trust": 16, "mood": -3}, "They looked at you for a long time. They will remember it when they are old."]]},
	"stray": {"from": 5, "title": "Three legs", "text": "%s has brought home a fox with three legs and has hidden it so well that the whole kitchen has been feeding it.",
		"opts": [["Let it stay", {"skill": {"beast": 2.5}, "six": {"grace": 1}}, "It sleeps across their feet and bites everybody else."], ["Show them how to splint it, and let it go", {"skill": {"heal": 2.5}, "six": {"will": 1}}, "It looked round once at the edge of the wood. So did they."], ["Have the parents decide", {"mood": 6}, "The parents decided that it had been their own idea."]]},
	"fight": {"from": 7, "title": "A split lip", "text": "%s has hit another child, who is a head taller. Neither will say what it was about. The other one said something about their family.",
		"opts": [["Teach them to do it properly", {"skill": {"combat": 2}, "six": {"bone": 1}}, "They learned how to fall first, and did not think much of it."], ["Make both of them carry water till evening", {"six": {"will": 1, "bone": 1}, "mood": -4}, "They came back with one yoke between them."], ["Ask what was said, and answer it", {"trust": 12, "standing": 3}, "You went to see the other parents. It was a short talk."]]},
	"master": {"from": 7, "title": "The wrong stance", "text": "%s has been copying the morning practice from behind the wood pile for a month, all of it the wrong way round, and all of it perfectly.",
		"opts": [["Let them stand in the last row", {"skill": {"arts": 1.5, "qisense": 1.5}}, "The row in front of them has improved a good deal."], ["Leave it the wrong way round", {"six": {"luck": 1, "sense": 1}}, "Nobody will ever know where the blow is coming from."], ["Correct one finger a day", {"six": {"will": 1}, "trust": 6}, "After ten days they held out the finger by themselves."]]},
	"death": {"from": 8, "title": "The old goat", "text": "The old goat has died in the night. %s has heard that people do that too, and would like to know whether you mean to.",
		"opts": [["Tell them the truth", {"six": {"will": 1}, "trust": 12}, "They nodded, and said that you had better hurry with the immortality, then."], ["Bury the goat with full honours", {"six": {"grace": 1}, "mood": 6}, "There was a procession. The other goats behaved very well."], ["Promise that you will not", {"trust": 6, "six": {"luck": 1}}, "They made you link fingers on it."]]},
	"song": {"from": 8, "title": "A song nobody taught them", "text": "%s has been humming the same eight notes since the new moon. The oldest people here have stopped what they were doing. They know it from their grandparents.",
		"opts": [["Ask them to sing it at the family altar", {"blood": 6}, "The incense leaned towards them."], ["Write the song down", {"skill": {"music": 3}, "six": {"wit": 1}}, "It does not sound the same from paper. They were very polite about it."], ["Hum along", {"trust": 12, "mood": 4}, "By supper everybody did."]]},
	"trade": {"from": 10, "title": "Business", "text": "%s has sold the peddler a stone from the river as a dragon's egg. The peddler has come back. He would like to buy the other two.",
		"opts": [["Make them give the money back", {"six": {"will": 1}, "virtue": 2}, "The peddler was the more disappointed of the two."], ["Take half", {"gain": {"spirit": 3}, "skill": {"talk": 2}}, "They insisted on a receipt."], ["Ask to see the other two", {"six": {"luck": 1, "wit": 1}}, "One of them was warm. It is on the shelf now, and nobody touches it."]]},
	"night": {"from": 10, "title": "The light in the wood", "text": "%s went out in the night after a light between the trees, and was back before dawn with wet hair. They say that somebody was very glad to see them.",
		"opts": [["Go out with them the next night", {"trust": 10, "six": {"luck": 1}}, "Nobody was there. A cup stood on a stone, and it was still warm."], ["Draw a circle round the bed", {"six": {"sense": 1, "will": 1}}, "In the morning there were footprints all round it, small ones."], ["Ask what they talked about", {"blood": 4, "six": {"sense": 1}}, "About the family, they said. About all of it."]]},
	"rival": {"from": 12, "title": "Second", "text": "%s was second in the children's footrace, for the fourth time, to the same child. They have asked for your permission to hate them.",
		"opts": [["Give it, for one day", {"six": {"grace": 1}, "skill": {"step": 1.5}}, "By evening they were seen sharing a pear, and glaring."], ["Set them to run together against the goats", {"six": {"bone": 1, "grace": 1}}, "They won. The goats are asking for a second race."], ["Say that second is where one learns", {"six": {"will": 1, "wit": 1}}, "They thought about it and said that it was a very annoying sentence."]]},
	"name": {"from": 12, "title": "What they will be", "text": "%s has lain awake over it. Everybody in the family has always been good at something, and they do not know what they are good at.",
		"opts": [["Tell them what you have seen", {"best": 2.5, "trust": 8}, "They wrote it down and keep it in a shoe."], ["Let them try everything for a week", {"six": {"luck": 1, "wit": 1}}, "The kitchen is still finding things."], ["Tell them what the family needs", {"standing": 5, "six": {"will": 1}, "mood": 4}, "They stood up straighter. It looked heavy."]]},
}

## What a family asks of the master. act: the button, or "" when it comes true by itself.
const WISHES := {
	"gift": {"name": "They would like something for the family house", "act": "Give it"},
	"seat": {"name": "They would like to see one of theirs rise in rank", "act": ""},
	"match": {"name": "They would like a wedding in the family", "act": ""},
	"rite": {"name": "They would like to lay a table for their ancestors", "act": ""},
	"tutor": {"name": "They would like you to teach one of their children for an evening", "act": "Sit down with the child"},
	"back": {"name": "They would like their heirloom back from our stores", "act": "Give it back"},
}
const CAUSES := [
	"It began with a borrowed ladder. The ladder was returned long ago.",
	"Somebody's grandmother is supposed to have said something about somebody's soup.",
	"Both families say that the plum tree by the well was planted by theirs.",
	"At the last feast two people sat down on one chair, and neither got up.",
	"A child of one house was told by a child of the other what their name really means.",
	"They remember the same battle, and each remembers the other one running.",
]
