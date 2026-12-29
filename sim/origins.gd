class_name Origins
## What people were before the mountain 身世, the small habits they brought along 癖好, and what they like to do in company 相处.
## Everyone says something plain about themselves (PLAIN). Fourteen of them have more to tell, in three chapters that live among
## the other tales as past_KEY1 to past_KEY3, and an ending that leaves a mark on them (LIST). The rules are in Cast.

const LIST := {
	"ash": {"name": "The last of a burnt house", "sect": true, "ends": {
		"rest": {"name": "Keeper of Eleven Names", "plus": {"mood": 8, "qi": 8}, "text": "The old man who had carried the torch swept our steps for a winter, and they let him."},
		"blood": {"name": "One Sword, One Debt", "plus": {"attack": 0.12}, "text": "They paid the debt of the blue door with one stroke, and have not spoken of it since."},
		"ember": {"name": "The Unburnt", "plus": {"attack": 0.05, "insight": 0.05}, "text": "The twelfth line on the list is still empty."},
	}},
	"groom": {"name": "Ran from a wedding", "sect": false, "ends": {
		"friend": {"name": "Friend of the Sixty Tables", "plus": {"mood": 10, "insight": 0.05}, "text": "In the box was the other sleeve. The two of them write to each other every spring."},
		"free": {"name": "Owes Nobody", "plus": {"work": 0.1}, "text": "The master bought back the land, and with it the right to have climbed out of a window."},
		"sleeve": {"name": "Red Sleeve", "plus": {"qi": 5, "armor": 0.02}, "text": "They still mend everything with red silk. There is less of it every year."},
	}},
	"thief": {"name": "Used to steal", "sect": false, "ends": {
		"two": {"name": "Two Magpies", "plus": {"work": 0.08, "mood": 6}, "text": "The other Magpie keeps an inn at the foot of the pass now, and no guest has ever lost a thing there."},
		"wing": {"name": "One Wing", "plus": {"armor": 0.04, "attack": 0.04}, "text": "Some nights they lie awake and listen for a pebble."},
	}},
	"guard": {"name": "Left their post", "sect": false, "ends": {
		"lit": {"name": "The Lit Beacon", "plus": {"armor": 0.05, "health": 0.06}, "text": "There is a fire on our watchtower at the third watch every night. It is not in the orders."},
		"dark": {"name": "Third Watch", "plus": {"armor": 0.03, "insight": 0.05}, "text": "They have never missed a watch since, their own or anyone else's."},
	}},
	"healer": {"name": "Lost a patient", "sect": false, "ends": {
		"thirty": {"name": "The Thirty-Second", "plus": {"health": 0.1, "mood": 5}, "text": "The magistrate's son walked up to our gate the next spring, by himself, with a basket of radishes."},
		"shut": {"name": "The Closed Bag", "plus": {"insight": 0.08}, "text": "The bag has not been opened since. They know to the leaf what is in it."},
	}},
	"prince": {"name": "Somebody's lost heir", "sect": false, "ends": {
		"none": {"name": "Nobody in Particular", "plus": {"mood": 8, "work": 0.06}, "text": "Thirty lanterns went down the stair again without what they had come for. The flour is only flour now."},
		"seal": {"name": "Heir of the Flour Jar", "plus": {"insight": 0.08, "attack": 0.04}, "text": "They answer to two names, and are never sure which one has been called."},
	}},
	"twin": {"name": "One of two", "sect": true, "ends": {
		"whole": {"name": "The Whole Comb", "plus": {"qi": 8, "mood": 6}, "text": "Once a year a parcel comes from the other mountain. It is the comb, and it is their turn."},
		"half": {"name": "Tails", "plus": {"attack": 0.08}, "text": "They have never tossed a coin again, and let others choose first."},
	}},
	"dice": {"name": "Owes the wrong people", "sect": false, "ends": {
		"down": {"name": "Put Down the Dice", "plus": {"work": 0.1, "mood": 4}, "text": "Four chairs stand in their room. One of them is for guests."},
		"hand": {"name": "The Lucky Hand", "plus": {"attack": 0.06, "insight": 0.05}, "text": "They keep one die, and have filed all the spots off it."},
	}},
	"name": {"name": "Wears another's name", "sect": false, "ends": {
		"two": {"name": "Two Names, One Bowl", "plus": {"mood": 7, "qi": 6}, "text": "The old woman stays with us every winter now. She calls them by their own name, and the coat has been taken in."},
		"coat": {"name": "Borrowed Coat", "plus": {"health": 0.08}, "text": "They wear a coat a head too long, and send half their stones to a village they were not born in."},
	}},
	"opera": {"name": "Once sang on a stage", "sect": false, "ends": {
		"crane": {"name": "The White Crane", "plus": {"mood": 12}, "text": "They sang the White Crane once more, on our front steps, and three of the troupe had to sit down."},
		"gravel": {"name": "Voice of Gravel", "plus": {"insight": 0.08, "mood": 4}, "text": "They carried the medicine to the singer with the cold, and went to bed early."},
	}},
	"ferry": {"name": "Waits for a boat", "sect": false, "ends": {
		"home": {"name": "Finished the Notch", "plus": {"qi": 8, "health": 0.05}, "text": "They finished the last notch themselves, and after that they could sit any way round."},
		"wait": {"name": "Still by the River", "plus": {"insight": 0.05, "armor": 0.03}, "text": "Every lantern feast they go down to the landing, and come back when the lanterns have gone out."},
	}},
	"page": {"name": "Stole one page", "sect": false, "ends": {
		"back": {"name": "Page Forty", "plus": {"insight": 0.12}, "text": "Page forty was a recipe for pickled plums. The teacher laughed until it hurt, and it hurt quite soon."},
		"late": {"name": "The Missing Page", "plus": {"insight": 0.06, "qi": 4}, "text": "They never read it. It is in the library, in a book of thirty-nine pages."},
	}},
	"wolf": {"name": "Raised by wolves", "sect": false, "ends": {
		"pack": {"name": "Child of the Grey One", "plus": {"health": 0.08, "attack": 0.05}, "text": "The grey one died in our stable in the spring, on straw, with a hand on her neck."},
		"howl": {"name": "Answers the Howl", "plus": {"attack": 0.1}, "text": "On snowy nights something calls from the ridge, and one of our windows answers."},
	}},
	"star": {"name": "Knows the day of their death", "sect": false, "ends": {
		"after": {"name": "The Day After", "plus": {"qi": 8, "health": 0.08}, "text": "The next morning they came to breakfast and asked, with some interest, what people did in the winter."},
		"mark": {"name": "Two Coppers", "plus": {"armor": 0.05}, "text": "They have had the date changed by three different fortune-tellers. It costs more now."},
	}},
}

const PLAIN := ["A cooper's third child", "Kept geese by a salt road", "Copied letters for people who could not write", "Carried stones for somebody else's temple", "Sold needles from door to door", "Grew up above a noodle shop", "Rang the hours in a small town", "Dyed cloth, and has never quite got the blue off", "Followed a circus for two summers", "The youngest of nine", "Mended nets on a lake with no fish", "Swept a school, and listened at the window", "Drove an ox that knew the way better", "Tended the fire in somebody else's kitchen", "Dug wells, mostly dry ones", "Left a good trade for no good reason"]

## say: what is heard, self and near: moods, gain: what turns up in the stores.
const QUIRKS := {
	"beam": {"name": "Counts roof beams", "notice": "%s counts the roof beams of every room before sitting down in it.", "say": "Seven. It was seven yesterday too.", "self": 2, "near": 0, "gain": {}},
	"cricket": {"name": "Names the crickets", "notice": "%s gives the crickets under the wall names, and says good night to them one by one.", "say": "Good night, General. Good night, Second Aunt.", "self": 3, "near": 2, "gain": {}},
	"heel": {"name": "Saves the crust", "notice": "%s keeps the burnt crust of the rice in a sleeve, in case of a siege.", "say": "You will thank me when the pass is closed.", "self": 0, "near": 0, "gain": {"rice": 1}},
	"left": {"name": "Left foot first", "notice": "%s will go back down a whole stair to begin it with the left foot.", "say": "Wrong foot. Excuse me. I will start again.", "self": 2, "near": 1, "gain": {}},
	"hum": {"name": "Hums one tune", "notice": "%s hums the same nine notes all day, and stops one short.", "say": "Hm hm hm hm, hm hm hm hm.", "self": 3, "near": -1, "gain": {}},
	"moss": {"name": "Brings moss home", "notice": "%s cannot walk past good moss without putting some in a pocket.", "say": "Look at this one. Look how green.", "self": 1, "near": 0, "gain": {"herbs": 1}},
	"stone": {"name": "Pockets full of pebbles", "notice": "%s has a pebble from every place they have been, and can tell you which is which.", "say": "This one is from the ford. This one is from yesterday.", "self": 1, "near": 0, "gain": {"stone": 1}},
	"sock": {"name": "One sock", "notice": "%s only ever wears one sock. The other foot, they say, has to know what is going on.", "say": "The floor is cold today. The left one told me.", "self": 2, "near": 1, "gain": {}},
	"list": {"name": "Makes lists", "notice": "%s writes a list every morning, and the first line is always \"write a list\".", "say": "Done. Next: tell somebody it is done.", "self": 3, "near": 0, "gain": {}},
	"door": {"name": "Apologises to doors", "notice": "%s bumped into a door, and begged its pardon.", "say": "Oh. I am so sorry. Oh, it is you.", "self": 0, "near": 3, "gain": {}},
	"weather": {"name": "Is wrong about the weather", "notice": "%s foretells the weather every morning and is always wrong. People have begun to plan by it.", "say": "Not a drop today. You may take my word.", "self": 1, "near": 2, "gain": {}},
	"nap": {"name": "Sleeps anywhere", "notice": "%s was found asleep standing up, with a bucket in each hand, and had not spilled any.", "say": "I was only listening with my eyes shut.", "self": 3, "near": 0, "gain": {}},
	"tea": {"name": "Reads tea leaves", "notice": "%s looks into other people's cups when they have finished, and says \"ah\".", "say": "Ah. No, nothing. Mind the stairs.", "self": 0, "near": 1, "gain": {}},
	"button": {"name": "Mends what is not broken", "notice": "%s sewed a patch on a new robe, so that it should not feel left out.", "say": "Hold still. That seam is about to give up.", "self": 1, "near": 2, "gain": {}},
	"ghost": {"name": "Greets the empty stair", "notice": "%s always nods to somebody on the eleventh step. There is nobody on the eleventh step.", "say": "After you. No, please. After you.", "self": 1, "near": -1, "gain": {}},
	"fish": {"name": "Talks to the carp", "notice": "%s tells the carp everything. The carp are the best informed creatures on this mountain.", "say": "And then she said nothing. Can you imagine?", "self": 3, "near": 0, "gain": {}},
	"spice": {"name": "Too much pepper", "notice": "%s carries a bag of pepper, and believes that food without tears is only half cooked.", "say": "It wants pepper. Everything wants pepper.", "self": 2, "near": -1, "gain": {}},
	"broom": {"name": "Sweeps at night", "notice": "%s sweeps when they cannot sleep. The yard has never been so clean, nor they so tired.", "say": "Leaves. You turn your back, and leaves.", "self": 0, "near": 3, "gain": {}},
	"proverb": {"name": "Invents old sayings", "notice": "%s quotes old sayings that nobody has ever heard, the ancients least of all.", "say": "As the ancients said: never lend a duck.", "self": 2, "near": 2, "gain": {}},
	"climb": {"name": "Up a tree", "notice": "%s eats lunch in a tree, and comes down with news.", "say": "You can see the cook hiding the ham from here.", "self": 2, "near": 1, "gain": {"wood": 1}},
	"shy": {"name": "Blushes at praise", "notice": "%s was thanked for passing a spoon, and had to go outside.", "say": "It was nothing. It was already near me.", "self": 1, "near": 2, "gain": {}},
	"bet": {"name": "Bets on snails", "notice": "%s runs snail races behind the kitchen, and has never been known to win.", "say": "Come on. Come on! He is resting.", "self": 2, "near": 2, "gain": {}},
	"moon": {"name": "Bows to the moon", "notice": "%s bows to the moon whenever it is up, including at noon.", "say": "There you are. You are early.", "self": 3, "near": 0, "gain": {}},
	"spoon": {"name": "Loses spoons", "notice": "%s has lost eleven spoons this year. We have found twelve.", "say": "I had it. I had it a moment ago.", "self": 0, "near": 2, "gain": {}},
}

## What the master can do with somebody for an hour. Everybody loves one of these and is no good at another.
const TIME := {
	"tea": {"name": "Tea 品茶", "doing": "Having tea with %s", "desc": "Quiets an inner demon a little", "cost": {"herbs": 1}, "plus": {"demon": -5},
		"says": ["The second cup is for talking. The third is for not having to.", "It is good tea, master.", "Hot leaves. People walk for miles for hot leaves."]},
	"chess": {"name": "Chess 对弈", "doing": "Playing chess with %s", "desc": "They gain a little insight", "cost": {}, "plus": {"learn": 3},
		"says": ["Once more. I see what you did. Once more.", "You let me win. Did you let me win?", "Is it my move? It has been my move all along?"]},
	"wine": {"name": "Wine 小酌", "doing": "Drinking with %s", "desc": "Their mood rises more", "cost": {"rice": 2}, "plus": {"mood": 4},
		"says": ["I have never told anybody this, and tomorrow I still will not have.", "One cup. Fine, two.", "It tastes the way a cellar smells."]},
	"walk": {"name": "A walk 散步", "doing": "Walking with %s", "desc": "Rests them both", "cost": {}, "plus": {"rest": 8},
		"says": ["Shall we go round by the long way?", "The path is dry today.", "Were we going somewhere? No? Oh."]},
	"brush": {"name": "Writing 习字", "doing": "Writing characters with %s", "desc": "They gain a little insight", "cost": {}, "plus": {"learn": 3},
		"says": ["Look, this one stands up by itself.", "Mine looks like it is running away.", "I have more ink on me than on the paper."]},
}
