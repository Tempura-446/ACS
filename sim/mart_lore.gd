class_name MartLore
## Every word and number of the market street 坊市.

## How the street is known: name, custom it takes, plots for shops.
const GRADES := [
	["A few mats by the gate 路边摊", 0, 3],
	["A lane of shops 小集", 50, 5],
	["A market street 坊市", 130, 7],
	["A town inside the gate 大坊", 260, 9],
	["Known down to the sea 万宝坊", 450, 12],
]
const RENT := [["Low rent", 0.25, 1.12], ["Usual rent", 0.5, 1.0], ["High rent", 0.9, 0.85]]  ## name, stones a day for each size of a shop, how gladly people come

## res: what it buys and sells by the lot. near: neighbours that bring each other custom. far: neighbours that drive it away. does: what it is good for.
## mood, skill, heal, rest, food: what one of ours takes home from a visit.
const TRADES := {
	"grain": {"name": "Rice shop", "han": "粮", "el": "earth", "res": ["rice"], "near": ["inn", "beast"], "far": ["paper"], "does": "Buys and sells rice by the sack", "food": 25, "mood": 3, "said": "A hot bun from the rice shop"},
	"herb": {"name": "Herb shop", "han": "药", "el": "wood", "res": ["herbs"], "near": ["pill", "tea"], "far": ["smith"], "does": "Buys and sells herbs, and has rare ones now and then", "heal": 20, "mood": 3, "said": "The herb seller looked at my tongue"},
	"yard": {"name": "Timber yard", "han": "木", "el": "wood", "res": ["wood", "stone"], "near": ["smith", "cloth"], "far": ["tea"], "does": "Buys and sells wood and stone", "skill": ["craft", 0.4], "mood": 2, "said": "Watched them saw at the timber yard"},
	"smith": {"name": "Weapon shop", "han": "兵", "el": "metal", "res": ["ore"], "near": ["yard", "pawn"], "far": ["herb"], "does": "Sells arms and ore. All gear we sell fetches more", "skill": ["craft", 0.6], "mood": 4, "said": "Swung a sword I cannot pay for"},
	"cloth": {"name": "Cloth shop", "han": "布", "el": "fire", "res": ["hide"], "near": ["curio", "yard"], "far": ["beast"], "does": "Buys and sells hides, and has robes", "mood": 6, "said": "A new sash from the cloth shop"},
	"pill": {"name": "Pill shop", "han": "丹", "el": "fire", "res": [], "near": ["herb", "paper"], "far": ["grain"], "does": "Sells pills, and takes ours at a good price", "heal": 30, "mood": 3, "said": "The pill seller gave me a taste"},
	"tea": {"name": "Tea house", "han": "茶", "el": "water", "res": [], "near": ["book", "herb"], "far": ["yard"], "does": "Everything said in the province is said here first", "mood": 7, "rest": 10, "said": "An hour in the tea house"},
	"book": {"name": "Bookshop", "han": "书", "el": "water", "res": [], "near": ["tea", "paper"], "far": ["inn"], "does": "Sells manuals and loose pages", "skill": ["lore", 0.8], "mood": 3, "said": "Read half a book standing up"},
	"curio": {"name": "Curio shop", "han": "玩", "el": "metal", "res": [], "near": ["cloth", "pawn"], "far": ["grain"], "does": "Sells charms and things nobody can name", "skill": ["qisense", 0.5], "mood": 5, "said": "Held something very old at the curio shop"},
	"inn": {"name": "Inn", "han": "栈", "el": "earth", "res": [], "near": ["grain", "tea"], "far": ["book"], "does": "Travellers stay the night, and spend more", "rest": 20, "mood": 5, "said": "Sat with travellers at the inn", "crowd": 5},
	"beast": {"name": "Beast seller", "han": "兽", "el": "wood", "res": [], "near": ["grain", "curio"], "far": ["cloth"], "does": "Sells eggs, and everything that has once been one", "skill": ["beast", 0.8], "mood": 6, "said": "Was allowed to stroke something at the beast seller's"},
	"paper": {"name": "Talisman shop", "han": "符", "el": "fire", "res": [], "near": ["book", "pill"], "far": ["grain"], "does": "Sells talismans and torn pages", "skill": ["qisense", 0.7], "mood": 3, "said": "Learned one stroke at the talisman shop"},
	"pawn": {"name": "Pawnshop", "han": "当", "el": "metal", "res": [], "near": ["smith", "curio"], "far": ["tea"], "does": "Has what others had to part with. All gear we sell fetches more", "mood": 1, "said": "Looked at other people's things in the pawnshop"},
}

## The people behind the counter. pull: custom, dear: their prices, order: what they do to the peace of the street, talk: how much they hear.
const TEMPERS := {
	"honest": {"name": "Honest", "text": "Weighs twice and rounds down", "pull": 1.05, "dear": 1.0, "order": 2, "talk": 0},
	"sharp": {"name": "Sharp", "text": "Has a thumb on the scale, and it is a heavy thumb", "pull": 1.15, "dear": 1.12, "order": -5, "talk": 5},
	"kind": {"name": "Open-handed", "text": "Gives away more than is good for the shop", "pull": 1.1, "dear": 0.88, "order": 1, "talk": 0},
	"loud": {"name": "Loud", "text": "Can be heard in the kitchen", "pull": 1.25, "dear": 1.0, "order": -3, "talk": 5},
	"quiet": {"name": "Of few words", "text": "Says nothing, and has the better things under the counter", "pull": 0.85, "dear": 1.0, "order": 1, "talk": -5, "fine": 1},
	"nosy": {"name": "All ears", "text": "Knows who came, with whom, and why", "pull": 1.0, "dear": 1.0, "order": 0, "talk": 20},
}

## The great houses. res: what they deal in. foe: the house that does not like to see them prosper. brings: the shops they would open here.
const HOUSES := {
	"ox": {"name": "The Grey Ox carters", "han": "青牛行", "el": "earth", "res": ["rice", "wood", "stone"], "foe": "sail", "brings": ["grain", "yard", "inn"], "text": "Forty carts, slow as winter, and never yet a day late."},
	"bell": {"name": "The Nine Bells", "han": "九铃商会", "el": "wood", "res": ["herbs", "hide"], "foe": "lamp", "brings": ["herb", "pill", "beast"], "text": "One bell for each road they own. They would like a tenth."},
	"lamp": {"name": "Lamp and Scale", "han": "灯秤号", "el": "metal", "res": ["ore", "stone"], "foe": "bell", "brings": ["smith", "pawn", "curio"], "text": "They count by lamplight, and they count again."},
	"sail": {"name": "The White Sail", "han": "白帆商号", "el": "water", "res": ["hide", "rice", "herbs"], "foe": "ox", "brings": ["cloth", "tea", "book"], "text": "What the river brings, they had ordered."},
}

const REGARD := [[50, "Close partners"], [20, "Glad of us"], [-8, "Polite"], [-30, "Wary"], [-101, "They want nothing to do with us"]]

## What the lamps of the night market show. good: how often there is something in it.
const LAMPS := [
	{"name": "The lamp with a cracked shade", "price": 4, "good": 45, "tier": 0, "text": "Something wrapped in a child's shirt"},
	{"name": "The red lamp", "price": 9, "good": 55, "tier": 1, "text": "It is warm, and nobody has lit a fire"},
	{"name": "The lamp that gives no light", "price": 18, "good": 60, "tier": 2, "text": "Whoever sells it does not look at it"},
]

## What happens in the street. needs: a shop that has to be there. temper: one of those tempers. opts: [what one says, what it does, what comes of it], and where luck
## has a word in it also [chance in percent, what it does otherwise, what comes of it then].
## fx: gain, lose, custom, order, fame, virtue, regard (of that keeper), purse (of that shop), mood (of everybody), house (all four), tip, shut, guest, piece
const MOMENTS := {
	"scale": {"temper": ["sharp"], "title": "The heavy thumb", "text": "An old farmer has put a sack down in front of the great hall. According to %s it weighs nine measures. According to the kitchen, eleven.",
		"opts": [["Break the scale in front of everybody", {"order": 15, "custom": 6, "regard": -25}, "The pieces were gone by evening. People like to own a piece of justice."], ["Have the farmer paid, quietly", {"regard": -5, "virtue": 2, "order": 4}, "The farmer counted it twice, out of habit, and bowed."], ["Say that a scale is a scale", {"regard": 12, "custom": -10, "order": -8}, "The farmer took the sack to another town, and the story with it."]]},
	"thief": {"title": "A small hand", "text": "The peace of the street has been broken by a child of about eight with three purses up one sleeve. One of them belongs to %s, who is standing there with a broom.",
		"opts": [["Ask who the purses are for", {"virtue": 4, "mood": 2, "lose": {"rice": 10}}, "There were four smaller ones, in a boat shed. They have eaten now."], ["Give the child work in the street", {"order": 12, "custom": 4}, "Nobody has stolen anything since. Somebody seems to know all the ways of doing it."], ["Let the broom decide", {"order": 6, "virtue": -4, "regard": 5}, "It was over quickly. Nobody bought much for the rest of the day."]]},
	"fire": {"title": "Smoke over the street", "text": "A lamp has fallen over at the shop of %s. The roofs stand close together here, and there is wind.",
		"opts": [["Everybody to the well", {"order": 5, "custom": 8, "mood": 3}, "They passed two hundred buckets. The last forty were not really needed.", 75, {"purse": -5, "custom": -10}, "They were quick, and the wind was quicker."], ["Tear down the awnings on both sides", {"purse": -2, "regard": -4}, "It stopped where it had nothing left to eat."], ["Pay for the damage", {"lose": {"spirit": 5}, "regard": 25, "custom": 5}, "The new shutters have been painted red. For luck, they say."]]},
	"feud": {"title": "The shadow of a sign", "text": "%s has hung out a sign so large that the shop next door lies in its shade until noon. Next door they have begun to polish a bronze mirror.",
		"opts": [["Measure all the signs", {"order": 10, "regard": -6}, "There is now a stick for it. It hangs in the great hall and is much feared."], ["Let them get on with it", {"custom": 10, "order": -8}, "People come from two villages away to watch the mirror."], ["Give both of them a sign of the same size", {"lose": {"wood": 10}, "regard": 10, "order": 4}, "Both say that the other one's is bigger."]]},
	"singer": {"needs": ["tea", "inn"], "title": "A blind singer", "text": "A blind singer has sat down outside the shop of %s. The songs are about sects that were great once. Ours is not in them yet.",
		"opts": [["Tell the singer our story", {"fame": 3, "custom": 6}, "By the third evening people were humming it."], ["Pay for a song about somebody else", {"lose": {"spirit": 2}, "mood": 5}, "It was very sad. Everybody felt much better."], ["Ask what the road has been saying", {"tip": 85}, "The singer laughed. It costs nothing, if one asks."]]},
	"debtor": {"needs": ["pawn"], "title": "On the last day", "text": "Somebody has come to %s with a sword that has been in their family for six generations. The time ran out this morning. It was their mother's illness.",
		"opts": [["Buy it, and give it back", {"lose": {"spirit": 8}, "virtue": 8, "fame": 3, "custom": 5}, "They walked backwards all the way to the gate."], ["Ask the shop for ten more days", {"regard": -10, "virtue": 3}, "The shop gave eight, and called it ten."], ["Buy it, and keep it", {"lose": {"spirit": 8}, "piece": 2, "virtue": -5}, "It is a very good sword. Nobody here has asked where it came from."]]},
	"scholar": {"needs": ["book", "paper"], "title": "Somebody who only reads", "text": "Every day for a month somebody in a patched robe has stood in the shop of %s and read. Nothing has been bought. The shelf is nearly finished.",
		"opts": [["Bring them a stool", {"mood": 3, "tip": 75, "regard": -4}, "They thanked us with something they had read between two lines."], ["Offer them a place here", {"guest": true}, "They asked how many books there were. Then they said yes.", 60, {"fame": 1}, "They said that they had one shelf left, and would think about it there."], ["Ask them to buy something", {"regard": 10, "purse": 2}, "They bought the thinnest one."]]},
	"egg": {"needs": ["beast"], "title": "One egg too few", "text": "One of the eggs at the shop of %s has hatched in the night, eaten the lock, and is somewhere in the street. It is said to be small. The lock was not.",
		"opts": [["Lay a trail of dried fish", {"lose": {"rice": 5}, "regard": 12, "custom": 4}, "It came at dusk, in no hurry at all, behind eleven cats."], ["Have everybody look for it", {"order": 6, "mood": 4}, "Someone found it asleep in a drum. The drum was being played."], ["Shut the street until it is found", {"custom": -8, "order": 10}, "It took two days. The cats have not been the same since."]]},
	"smuggler": {"title": "A cart without a lamp", "text": "The cart that stands behind the shop of %s has come over the hills at night, and pays rather well not to be asked about it. The magistrate would ask.",
		"opts": [["Look the other way", {"gain": {"spirit": 9}, "virtue": -4, "order": -10}, "It was gone before the birds were awake.", 70, {"lose": {"spirit": 6}, "fame": -3}, "The magistrate's man had been sitting on the cart in front of it."], ["Send it back over the hills", {"order": 8, "regard": -8}, "The ox did not mind. It was the only one who did not."], ["Call the magistrate", {"fame": 3, "virtue": 4, "order": 10, "regard": -20}, "A very polite letter came, with a seal as large as a plate."]]},
	"festival": {"title": "Lanterns", "text": "The keepers want to hang lanterns over the whole street and stay open for three nights. %s has been chosen to ask you, because nobody can say no to that face.",
		"opts": [["Pay for the oil", {"lose": {"spirit": 6}, "custom": 28, "mood": 6, "regard": 8}, "One could see it from the river. Boats stopped."], ["Let them pay for it themselves", {"custom": 14, "purse": -1}, "It was a small feast, and a good one."], ["Not this year", {"order": 6, "regard": -8, "mood": -2}, "They hung up one lantern all the same. Nobody will say whose it was."]]},
	"fake": {"needs": ["pill", "herb", "curio"], "title": "What is in the jar", "text": "A customer of %s has turned blue. It does not hurt, and it suits them, but they had asked for something else.",
		"opts": [["Have our healers look at every jar", {"order": 12, "custom": 5, "regard": -6}, "Two jars were poured into the river. The fish are a fine colour now."], ["Pay the customer, and say nothing", {"lose": {"spirit": 4}, "regard": 10}, "They have asked whether they can have the same again next year."], ["Close the shop", {"shut": true, "order": 15, "fame": 2}, "The shutters came down at noon. By evening somebody had drawn a blue face on them."]]},
	"tax": {"title": "A man with a list", "text": "The magistrate has sent a man with a list. He says that a street this long owes something to the province. %s says that he said the same thing in the next valley, wearing another hat.",
		"opts": [["Pay what the list says", {"lose": {"spirit": 7}, "order": 5}, "He wrote it down very neatly."], ["Ask to see the hat", {"custom": 6, "mood": 4}, "He ran. The list turned out to be a recipe for duck.", 60, {"fame": -2, "lose": {"spirit": 10}}, "It was his only hat, and he really was the magistrate's man."], ["Invite him to tea first", {"tip": 70, "lose": {"spirit": 2}}, "He talked until evening. The list was not mentioned again."]]},
	"widow": {"title": "The empty stool", "text": "%s has not opened for three days. There has been a letter from home, a short one. The other keepers have been sweeping in front of the door.",
		"opts": [["Send somebody to sit with them", {"regard": 25, "mood": 2}, "Nothing much was said. On the fourth day the shutters went up."], ["Let the rent go for now", {"lose": {"spirit": 2}, "purse": 4, "regard": 15}, "They paid it back later, although nobody had asked."], ["Give the shop to somebody who opens it", {"shut": true, "custom": -6, "virtue": -5}, "They left early in the morning. Somebody had swept in front of the door."]]},
	"price": {"title": "All of one mind", "text": "Since yesterday everything in the street costs a third more, in every shop, to the last coin. %s calls it a coincidence. All of them call it a coincidence, in the same words.",
		"opts": [["Bring in a cart of cheap goods", {"lose": {"spirit": 4}, "custom": 14, "regard": -10, "order": 6}, "By noon the coincidence was over."], ["Ask for our share", {"gain": {"spirit": 8}, "custom": -14, "virtue": -3}, "They had put it aside already. That was perhaps the worst of it."], ["Talk to them one after the other", {"custom": 5, "order": 6}, "The third one gave in, and then it was a question of who had been first.", 65, {"custom": -8}, "They have all become much better friends."]]},
}

## What one hears about the street, by how it goes.
const TALK := {
	"up": ["\"You cannot get through there at noon.\"", "\"My cousin sold out in one morning.\"", "\"They have a tea house now. We have a tree stump.\""],
	"down": ["\"It is very quiet there. One hears the signs creak.\"", "\"I bought a comb. I was the customer.\""],
	"wild": ["\"Hold on to your purse, and to your hat.\"", "\"I went there with two shoes.\""],
}
