class_name BankLore
## Every word and number of silver and paper 灵石庄: spirit notes, heart oaths, shares in spirit veins, hoards, and the ebb.

## How far a note with our qi in it is trusted.
const TRUST := [[80, "As good as the stone itself"], [60, "Taken in every town"], [40, "Taken by most"], [22, "Looked at twice"], [-1, "Nobody wants to hold one overnight"]]
const CREDIT := [[75, "Our word is enough"], [50, "We are known to pay"], [28, "They ask who else we owe"], [-1, "They have heard about us"]]

## name, what is added, how much likelier it comes back, virtue, what it says
const TERMS := [["As a kindness", 0.05, 8, 1, "5% on top. People remember it"], ["As usual", 0.18, 0, 0, "18% on top"], ["Hard terms", 0.35, -13, -1, "35% on top. Some will break under it"]]
## What we promise those who leave their stones with us: name, share in ten days, how gladly they come
const PAYS := [["Nothing", 0.0, 0.7], ["A little", 0.02, 1.0], ["Much", 0.05, 1.5]]

## sum: least, most. sure: how likely it comes back, before anything else. days: how long.
const ASKS := {
	"rogue": {"sum": [10, 26], "sure": 66, "days": [8, 12], "why": ["is half a step from the next realm, and has run out of stones", "has found a cave with good qi, and somebody else's door on it", "wants to buy back a sword that was pawned in a bad year"]},
	"town": {"sum": [18, 44], "sure": 80, "days": [10, 16], "why": ["needs an array against the beasts before winter", "wants to dig a well down to the spirit water", "has a child with a heavenly root, and no money for a teacher"]},
	"shop": {"sum": [8, 20], "sure": 76, "days": [7, 12], "why": ["could buy a whole cart cheaply, if it were today", "wants to put a second floor on it", "has been robbed, and would rather not say so"]},
	"sect": {"sum": [36, 80], "sure": 72, "days": [12, 18], "why": ["has an elder who faces the lightning, and too few arrays", "is mending its mountain gate, and does not say who broke it", "wants to feed its spirit spring before it dries"]},
}
## What a borrower leaves with us. An oath cannot be sold, but few dare to break one.
const PLEDGES := {"rogue": ["oath", "hide", "herbs"], "town": ["wood", "rice", "stone"], "shop": ["herbs", "hide", "ore"], "sect": ["ore", "herbs", "oath"]}
const OATH := 13

## Each of the four houses lives on a spirit vein, and sells shares in it.
const VEINS := {
	"ox": {"name": "The Buried Plough", "text": "Shallow, broad and dull. It has never surprised anybody."},
	"bell": {"name": "The Root Below", "text": "A living root as thick as a tower. The stones grow on it like fruit."},
	"lamp": {"name": "The Ninth Shaft", "text": "Eight shafts were empty. Lamp and Scale does not like to talk about them."},
	"sail": {"name": "The Drowned Stair", "text": "It lies under the river, and is dug between two floods."},
}
const LUCK := [
	["A new chamber has been opened in the vein of %s", 1.16], ["The vein of %s sang for a whole night", 1.09], ["Water has broken into the vein of %s", 0.86],
	["Something is asleep in the vein of %s, and nobody digs there now", 0.84], ["The miners of %s have found a door", 1.05], ["The stones of %s come up dull", 0.92],
]
const SEATS := [[50, "The first chair", "We sit in the first chair: they are fond of us, pay us half as much again, and fight whom we want"], [20, "A chair at the table", "Their clerk tells us what things cost, and when the tide will turn"], [1, "A name in the book", "We get our part of what is dug every ten days"], [0, "Nothing", "We own nothing here"]]

## Before the ebb. One of these every day.
const OMENS := ["The water in our well stands a hand lower than yesterday", "Spirit lamps burn low, and nobody has touched them", "The cranes are flying inland", "Fresh spirit stones feel like ordinary ones, in the morning", "Lamp and Scale has begun to call in what it is owed", "At night one hears the veins under the mountain breathe out"]

const MOMENTS := {
	"forger": {"title": "Somebody else's breath", "text": "There is our note, our paper and our seal. But the thread of qi inside belongs to somebody else. Whoever made it is good.", "opts": [
		["The master feels every note by hand", {"silver": -6, "trust": 7}, "It took two nights. People were impressed that somebody bothered."],
		["Follow the thread to its owner", {"trust": 9, "fame": 2}, "The thread led to an inn, a brush, and a very surprised man.", 60, {"trust": -6}, "The thread ended in the middle of a bridge."],
		["Pay it out, and say nothing", {"silver": -9, "trust": 1}, "Somewhere, somebody is laughing."]]},
	"queue": {"title": "A queue before sunrise", "text": "Somebody said something in an inn. Now there are people at the gate with our notes in their hands, and they all want stones.", "opts": [
		["Pay every one of them, slowly and loudly", {"run": 35, "trust": 16}, "By noon the first of them were asking to bring it back."],
		["Open the vault, and let them feel it", {"trust": 12}, "They stood there and felt all that qi on their faces. Then they went home.", 62, {"trust": -9, "run": 30}, "One of them had a very good sense of qi, and said a number aloud."],
		["Close the gate for three days", {"trust": -18, "credit": -8}, "It was quiet for three days. It was not a good quiet."]]},
	"tooth": {"title": "Nine stones and a tooth", "text": "An old woman wants to leave nine spirit stones with us, and a tooth. The tooth belonged to her husband, who went into seclusion eighty years ago. He may want it back.", "opts": [
		["Take both, and write a note for the tooth", {"silver": 9, "paper": 9, "trust": 5}, "The tooth lies in the vault in a box of its own."],
		["Take the stones only", {"silver": 9, "paper": 9}, "She put the tooth back into her sleeve, and patted it."],
		["Give her a cup of tea instead", {"virtue": 2}, "She stayed until evening. The stones stayed in her sleeve."]]},
	"step": {"title": "Half a step", "text": "A wandering cultivator is sitting before the gate, in a sweat. It is tonight or never, and fifteen stones are missing. There is no pledge. There is no time for one.", "opts": [
		["Fifteen stones, now", {"silver": 12, "fame": 4, "virtue": 2}, "There was light over the east wood that night. They came back with twenty seven.", 58, {"silver": -15, "virtue": 3}, "There was light over the east wood that night, and then there was none."],
		["Let them sit in our hall tonight", {"fame": 2, "virtue": 2}, "They did not break through. But they did not break, either."],
		["We do not lend by moonlight", {}, "In the morning there was a dry place on the stones where they had sat."]]},
	"vault": {"title": "Somebody has been breathing", "text": "The stones on the lowest shelf have gone grey. Somebody has sat in the vault at night and cultivated with what other people gave us to keep.", "opts": [
		["Put back what is missing, and tell everybody", {"silver": -11, "trust": 8}, "Nobody has ever heard of a vault that admits to such a thing."],
		["Put the grey ones at the bottom", {"trust": 1}, "They are still at the bottom.", 55, {"trust": -13}, "Somebody asked for theirs from the bottom."],
		["Set an array round the shelves", {"silver": -7, "trust": 4}, "Whoever breathes in there now hears a bell."]]},
	"nephew": {"title": "He has a crane", "text": "The nephew of an elder of The White Sail would like forty stones. He has a crane, a very good robe and three other lenders.", "opts": [
		["Lend it to his uncle's name", {"silver": 16, "credit": 4}, "The uncle paid, and asked us never to mention it.", 48, {"silver": -24}, "The uncle had never heard of him. The crane was hired."],
		["Buy the crane", {"silver": -12, "fame": 4}, "People look up when it comes home in the evening."],
		["Tell the three others about each other", {"credit": 7}, "They were very grateful. He was not."]]},
	"bowl": {"title": "An empty bowl", "text": "An old man from a village below has walked up here with an empty bowl. He does not ask for anything. He only puts it down before our full stores.", "opts": [
		["Fill it, and the bowls of his village", {"hoard": -2, "virtue": 7, "fame": 3}, "He wanted to kneel. Nobody let him."],
		["Sell to his village at the old price", {"hoard": -1, "silver": 6, "virtue": 2}, "They paid in small coins, and to the last one."],
		["Leave the bowl where it is", {"virtue": -8, "fame": -3}, "It is still standing there. Nobody wants to be the one who takes it away."]]},
	"mark": {"title": "The mark on his hand", "text": "Somebody who broke a heart oath to us stands at the gate. The black line has reached the elbow. When it reaches the heart, heaven will collect.", "opts": [
		["Let him off", {"virtue": 6, "trust": -3}, "The line went pale while we watched. He looked at his hand for a long time."],
		["Let him work for it", {"silver": 10, "virtue": 1}, "He carried stones for a month, and the line went back a finger a day."],
		["He swore to heaven, not to us", {"virtue": -5, "credit": 5}, "There was thunder that week, out of a blue sky, and only once."]]},
	"ghost": {"title": "It kept something out", "text": "In a village somebody has pasted one of our notes on a door, and since then nothing knocks there at night. Now everybody wants one for the door.", "opts": [
		["Draw them real talismans", {"silver": -5, "virtue": 4, "trust": 4}, "Nothing knocks there any more, on any door."],
		["Sell them notes for their doors", {"silver": 8, "trust": 5}, "Notes on doors do not come back for stones."],
		["Go and see what knocks", {"fame": 5, "virtue": 2}, "It was very old, and only wanted to be let in out of the rain.", 65, {"trust": -4, "hurt": 25}, "It could read, and it had come for the bearer."]]},
}
const WAR := {"title": "Two houses, one road", "text": "%s and %s sell below what it costs them, each to ruin the other. Everything they carry is cheap. Both want to know where we stand."}
