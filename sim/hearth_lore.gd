class_name HearthLore
## The words of the townspeople (see Hearth). {who} is the head of a family, {fam} its name, {kid} a child of theirs, {town} where they
## live, {one} one of ours, {other} the head of another family, {new} the name of a new village.

## What people do for a living. of: said of the head. shop: what they would open in our street if they had the money. wants: shops they come for.
## lives: the good of the town their work hangs on.
const WORK := {
	"farmer": {"name": "Rice farmer", "shop": "grain", "wants": ["yard", "herb", "beast"], "lives": "rice"},
	"weaver": {"name": "Weaver", "shop": "cloth", "wants": ["tea", "curio", "herb"], "lives": "hide"},
	"hunter": {"name": "Hunter", "shop": "beast", "wants": ["smith", "herb", "inn"], "lives": "hide"},
	"healer": {"name": "Village physician", "shop": "herb", "wants": ["herb", "book", "pill"], "lives": "herbs"},
	"carpenter": {"name": "Carpenter", "shop": "yard", "wants": ["yard", "smith", "inn"], "lives": "wood"},
	"smith": {"name": "Blacksmith", "shop": "smith", "wants": ["yard", "tea", "pawn"], "lives": "ore"},
	"teacher": {"name": "Schoolteacher", "shop": "book", "wants": ["book", "tea", "paper"], "lives": ""},
	"tofu": {"name": "Tofu maker", "shop": "tea", "wants": ["grain", "cloth", "herb"], "lives": "rice"},
	"ferry": {"name": "Ferryman", "shop": "inn", "wants": ["yard", "tea", "paper"], "lives": ""},
	"pedlar": {"name": "Pedlar", "shop": "curio", "wants": ["curio", "cloth", "pawn", "inn"], "lives": ""},
	"seer": {"name": "Fortune teller", "shop": "paper", "wants": ["paper", "book", "tea"], "lives": ""},
}
const KIN := {"wife": "Wife", "husband": "Husband", "child": "Child", "parent": "Elder of the house"}

## How a family lives, by its purse.
const LIVES := [[78, "They have more than they need"], [50, "They live well"], [22, "They get by"], [9, "They count every grain"], [-99, "They have nothing left"]]
const REGARD := [[60, "They would walk through fire for us"], [25, "They speak well of us"], [-10, "They know who we are"], [-40, "They cross the road when we come"], [-101, "They will not forget it"]]

## People in a town, by what sort of place it is.
const SOULS := {"city": 3200, "ferry": 900, "seat": 1300, "lodge": 320, "": 480}
const GROWS := [[2.0, "Twice the place it was"], [1.35, "It is growing fast"], [1.1, "It is growing"], [0.92, "It is as it was"], [0.7, "People are leaving"], [0.0, "Half the houses are empty"]]
const VILLAGES := ["Hen's Rest", "Halfway Well", "Pear Bend", "Lantern Ford", "Quiet Ditch", "Seven Chimneys"]

## What they say in the street, by what they think of us.
const SAID := {
	"new": ["So this is the mountain.", "They said there would be more stairs.", "Is it all right to stand here?", "I only came to look. Everybody says that."],
	"good": ["Tell the kitchen that {fam} says hello!", "I brought pears. Somebody here always looks hungry.", "My mother asks after you. Every single day.", "I could buy it at home. But then I would be at home."],
	"fair": ["Is that the price, or are you joking?", "My feet hurt. Your stairs are proud stairs.", "Last time it was cheaper. Last time I was younger, too.", "At {town} it has rained since Tuesday."],
	"bad": ["I am buying salt. That is all I am doing.", "We remember.", "Do not smile at me.", "If there were another shop, I would be in it."],
	"poor": ["I am only looking today.", "Do you sell half of one?", "It is for the little one. Not for me."],
	"rich": ["Wrap up both.", "Keep the change. I used to need it.", "My father came here with holes in his shoes."],
	"kin": ["Have you seen our {kid}? Is {kid} eating?", "These buns are for {kid}. Do not let the others see."],
}

## What stays with a family, by key: [what they remember, how much they think of us for it].
const MEM := {
	"found": "We found there what we were looking for", "vain": "We went all that way, and nobody sold what we needed", "sent": "Something came down from the mountain when we needed it",
	"shop": "They gave us a plot in their street", "shut": "Our shop in their street had to close", "hunger": "There was nothing to eat at home",
	"child": "%s was born", "elder": "%s died, very old", "heir": "%s took over the house", "up": "The good years began", "down": "The bad years began", "grown": "%s is grown up now", "own": "%s has a house of their own now", "came": "%s went up to the mountain",
	"built": "They helped us build our village", "alone": "We built our village by ourselves",
}

## Matters that reach the master. `opts`: [label, effects, what came of it, what the family remembers, echo or ""] and, where luck has a word in it,
## + [percent, effects otherwise, what came of it then, what they remember then].
## Effects: rice, herbs, spirit, wood, meals (ours); purse, regard (theirs), regard2 (the other family); fame, virtue, mood; and what Hearth._do knows.
const LIST := {
	"trust": {"title": "On trust 赊账", "text": "{who} from {town} has put a packet of medicine on the counter, and then nothing beside it. They turn a button in their fingers. \"By the autumn market,\" they say. \"I have never owed anybody.\"\n\nThe whole shop is suddenly very busy with other things.",
		"opts": [["The sect pays", {"spirit": -4, "purse": 10, "regard": 22}, "{who} left the button on the counter. We could not make them take it back.", "The master paid for our medicine", "button"],
			["Write it down, no interest", {"spirit": -2, "purse": 8, "regard": 12}, "{who} read the paper twice, and signed it very slowly.", "They trusted us with a paper", "paper"],
			["We are not an almshouse", {"regard": -20, "purse": -6}, "{who} put the packet back exactly where it had stood.", "They let me put the medicine back", "cold"]]},
	"fever": {"title": "The little one has a fever 小儿高热", "text": "{who} has run up from {town} without a coat. {kid} has been hot for three days and talks to the ceiling. The physician at home says to wait. {who} has stopped listening to the word.",
		"opts": [["Send herbs, all that it takes", {"herbs": -6, "regard": 26, "kid": "well"}, "{kid} slept, woke up, and asked for noodles. We were sent the bowl.", "They saved {kid}", ""],
			["Send {one} down tonight", {"out": 1, "regard": 32, "fame": 2, "kid": "well"}, "{one} sat there until morning. {kid} has decided to become {one} when grown up.", "{one} sat with {kid} all night", "", 72, {"out": 1, "regard": 10, "kid": "dead"}, "{one} did everything that can be done. Afterwards {who} brought them tea, and that was the worst of it.", "{one} stayed until the end"],
			["The gate is closed at night", {"regard": -40, "virtue": -4, "kid": "maybe"}, "One could see the lantern going down the stair for a long time.", "The gate was closed that night", ""]]},
	"gift": {"title": "{kid} can hear the stones 灵童", "text": "{who} has walked up from {town} with {kid} by the hand. The testing stone rang before anybody had touched it. {kid} is still a child, and has brought a cricket in a box.\n\n{who} does not ask for anything. They look at the roofs, and count them.",
		"opts": [["Take {kid} in today", {"take": 1, "regard": 10, "purse": 6}, "{who} went down the stair without turning round, because they had promised not to.", "They took {kid} up to the mountain", ""],
			["Let {kid} grow up at home first", {"regard": 24, "wait": 1, "virtue": 2}, "{kid} asked whether the cricket may come too, when it is time. We said yes.", "They told {kid} to finish being a child", ""],
			["Tell them what the {sect} would pay", {"spirit": 18, "regard": -30, "virtue": -8, "sold": 1}, "An envoy came with a sealed box. {kid} left us the cricket.", "They sold {kid} on", ""]]},
	"harvest": {"title": "Nothing in the jar 青黄不接", "text": "At {town} they are cooking the seed rice. {who} says it looking past us, the way one mentions the weather. The {fam} family has not eaten yesterday, and has come to ask whether we need somebody to carry stones.",
		"opts": [["Give them a sack, and no stones", {"rice": -12, "purse": 16, "regard": 24, "virtue": 3}, "{who} carried the sack down on one shoulder, and three stones up on the other, so that it was even.", "A sack of rice, and no questions", "seed"],
			["Pay them for real work", {"rice": -8, "wood": 25, "purse": 12, "regard": 16}, "The new woodpile is straighter than anything we have ever built.", "They gave us work, not alms", ""],
			["Everybody is hungry this year", {"regard": -22, "purse": -10}, "{who} said that this was true, and thanked us for our time.", "Everybody was hungry, they said", "cold"]]},
	"wedding": {"title": "You are invited 喜帖", "text": "{kid} of the {fam} family is getting married at {town}. The card is red, and the ink has run where somebody was laughing. At the bottom stands: \"Please come. If you do not come, my mother will believe that I made you up.\"",
		"opts": [["Go down, with everything that can play an instrument", {"meals": -6, "regard": 26, "mood": 6, "fame": 3, "wed": 1}, "Nobody at {town} will ever be able to say again that immortals do not dance. They will say how.", "The whole mountain came to the wedding", ""],
			["Send a good present", {"spirit": -5, "regard": 14, "purse": 8, "wed": 1}, "They have hung it above the bed, although it was meant for the table.", "A present came from the mountain", ""],
			["We are not guests, we are a sect", {"regard": -8, "wed": 1}, "The chair stayed empty. They had put a cushion on it.", "We kept a chair for them", ""]]},
	"feud": {"title": "The wall between two houses 一墙之争", "text": "{who} and {other} of {town} have a wall between them, and each has moved it. It has by now been moved so often that it is mostly holes. Both have come up to hear what is right. They took separate stairs.",
		"opts": [["{who} is right", {"regard": 16, "regard2": -18}, "{who} went home whistling. {other} went home by way of {who}'s cabbages.", "The master said that we were right", ""],
			["{other} is right", {"regard": -18, "regard2": 16}, "{other} bowed deeply. {who} counted the bow, and found it too long.", "The master said that they were right", ""],
			["Build it together, and one gate in it", {"wood": -10, "regard": 14, "regard2": 14, "virtue": 2}, "They argued about the gate until it was finished. Now they argue through it, every evening, with tea.", "There is a gate in the wall now", "", 66, {"wood": -10, "regard": -8, "regard2": -8}, "The gate has two locks, one on each side.", "Even the master could not settle it"]]},
	"gambler": {"title": "Somebody is hiding in the woodshed 躲债", "text": "It is {kid} of the {fam} family. Two gentlemen from the Lamp and Scale are having tea in the street, and are in no hurry. {kid} owes them eight stones, a mule, and a mule that does not exist. {who} knows nothing about it yet.",
		"opts": [["Pay the gentlemen", {"spirit": -8, "regard": 18, "purse": 4}, "{kid} has sworn never to touch dice again. The dice are in our stove.", "They paid what {kid} owed", "", 55, {"spirit": -8, "regard": 6, "purse": -14}, "{kid} has sworn never to touch dice again. It was a very good evening for the oath, until about ten.", "They paid, and it did not help"],
			["A season in our outer court, and no dice", {"hands": 1, "regard": 12, "house": -4}, "{kid} hauls water, and bets against the bucket. The bucket has no money.", "They gave {kid} work instead of a beating", ""],
			["Point to the woodshed", {"regard": -24, "purse": -18, "house": 10}, "The gentlemen thanked us, finished their tea, and paid for it.", "They gave {kid} away for a cup of tea", "cold"]]},
	"ruin": {"title": "The {fam} family has lost the house 家破", "text": "They are sitting by the gate on what is left: a pot, a door, and {who}'s mother's chair, on which nobody sits. At {town} somebody else is already sweeping their yard.",
		"opts": [["Here are fifteen stones. Begin again", {"spirit": -15, "purse": 46, "regard": 40, "fame": 2}, "They took the door with them. It will fit something, {who} says.", "We began again with their silver", ""],
			["Stay. There is always work in the outer court", {"hands": 2, "gone": 1, "virtue": 3, "fame": 1}, "The chair stands in the kitchen now. The cook dusts it.", "", ""],
			["A bowl of soup, and a good road", {"meals": -2, "gone": 1}, "They washed the bowls before they went.", "", "thief"]]},
	"patron": {"title": "{who} has done well 衣锦还山", "text": "{who} comes from {town} in a chair with two carriers, gets out a long way before the gate, and walks the rest. \"I came up here once with nothing,\" they say. \"Do you know what one does with too much? One lies awake.\"",
		"opts": [["We take it, with thanks", {"spirit": 20, "purse": -22, "regard": 4}, "It was a heavy box. {who} went down the stair like somebody ten years younger.", "The mountain took our gift", ""],
			["Build the school at {town} with it", {"purse": -22, "regard": 14, "fame": 8, "virtue": 6, "souls": 1.12}, "Forty children are learning to write our name there, and most of them get it wrong in the same place.", "The school at {town} is ours, and yours", ""],
			["Let us have you as our agent there", {"purse": -4, "regard": 10, "name": 18}, "Whoever sells anything of ours at {town} now gets a cup of tea with it.", "They made us their people in town", ""]]},
	"last": {"title": "One time up the stair 登山", "text": "{elder} of the {fam} family is very old, and has looked at our mountain from the same window for a whole life. Now they would like to see the window from the mountain. {who} is embarrassed to ask. There are a lot of stairs.",
		"opts": [["{one} carries them up", {"out": 1, "regard": 30, "own": 12, "mood": 4}, "{elder} found the window, waved to it, and slept all the way down. {one} has been very quiet since, and very clear.", "{one} carried {elder} up all the stairs", ""],
			["Send the chair with four carriers", {"spirit": -3, "regard": 16}, "{elder} complained about every step, and has not talked about anything else since.", "{elder} saw the window from above", ""],
			["It would be too much for them", {"regard": -12}, "{who} said that this was what they had thought. The window has been shut since.", "It would have been too much, they said", ""]]},
	"tablet": {"title": "Your nose 生祠", "text": "The {fam} family has put up a small shrine at {town}, with your picture in it. {who} would be glad to know whether it is a good likeness. It has a splendid nose. It is not your nose.",
		"opts": [["It is an excellent nose", {"regard": 14, "faith": 6}, "Since then children at {town} have been pulling at their noses, to be like you.", "The master liked the shrine", ""],
			["Sit for the painter properly", {"spirit": -2, "regard": 20, "faith": 4, "mood": 3}, "It took all afternoon. The new nose is worse, but now it is yours by right.", "The master sat for our painter", ""],
			["Burn it for your own dead, not for me", {"regard": 8, "virtue": 5}, "The shrine now holds {who}'s grandparents. They all have that nose.", "The master would not be prayed to", ""]]},
	"settle": {"title": "Eleven families and a hen 新村", "text": "They have come from {town} with everything on their backs. Our road is quiet, they say, and one can sleep next to it. Halfway there is water and nobody. They have stood there for a whole day and listened, and they would like to stay. {who} speaks for them. The hen has already begun.",
		"opts": [["Give them timber and rice", {"wood": -30, "rice": -20, "village": 2, "regard": 30, "fame": 4}, "The first roof was on by evening. They want to call the place {new}.", "They helped us build", ""],
			["Let them stay. They will manage", {"village": 1, "regard": 10}, "They have dug a well with three spades and a pan. They want to call the place {new}.", "They let us stay", ""],
			["Nobody settles on our road", {"regard": -16, "virtue": -3}, "They stood for another hour, and listened. Then they went on.", "They would not have us on their road", ""]]},
	"child_comes": {"title": "{kid} is at the gate 故人之子", "text": "\"You said I should finish being a child first,\" says {kid}. \"I have finished.\" They are a head taller, and have a small box under one arm. Something chirps in it. It cannot be the same one.\n\n{who} is standing on the road below, pretending to have business there.",
		"opts": [["Come in, both of you", {"take": 2, "regard": 16}, "The cricket has been given a place by the kitchen window. {kid} has been given a broom, and is delighted.", "{kid} kept their word, and so did the mountain", ""],
			["Is this what you want yourself?", {"take": 2, "regard": 20, "virtue": 2}, "{kid} thought about it for so long that the soup got cold, and then said yes as if it had been their own idea all along. It had.", "They asked {kid} first", "", 80, {"regard": 24, "virtue": 3}, "{kid} thought about it for so long that the soup got cold, and then said: no. They want to be a cook. The cook had to go out for a moment.", "They asked {kid}, and listened"],
			["We have no place any more", {"regard": -34, "virtue": -4}, "{kid} nodded, several times. They left the box on the step.", "We waited all those years for nothing", ""]]},
}

## What comes back from an answer: [days at the least, text, effects]. It only comes if the family is still there, and "patron" only if they are well off.
const ECHO := {
	"button": [9, "{who} from {town} has paid for the medicine after all, in eggs. There are a great many eggs.", {"meals": 10, "regard": 6}],
	"paper": [10, "The paper has been paid. {who} laid the stones on the counter one by one, and then asked to have the paper, to hang it up.", {"spirit": 5, "regard": 8, "purse": -4}],
	"cold": [8, "People from {town} walk past our street now to buy elsewhere. {who} has told them something.", {"custom": -10, "name": -6}],
	"seed": [12, "{who} has brought us the first basket of the new rice, and stood there until somebody had tasted it.", {"rice": 14, "regard": 8}],
	"thief": [7, "The store was broken into last night. Whoever it was took only food, and knew which bowls are ours: they had washed them.", {"rice": -10, "meals": -4}],
}
