class_name DaoLore
## Every word and number of "wealth into the Dao" 以财入道.

## The spirit form of each of our crafts. in: what one round uses up instead of the usual. out: pieces. by: what it gives, by quality.
const LING := {
	"tea": {"name": "Dawn tea", "in": {"spirit": 1, "herbs": 3, "wood": 2}, "out": 2, "by": [3, 5, 8, 12, 18], "does": "Insight +%d, and some pill poison is washed away", "how": "One cup a day for whoever stands nearest to understanding"},
	"wine": {"name": "Flame wine", "in": {"spirit": 1, "rice": 12}, "out": 2, "by": [2, 3, 4, 6, 9], "does": "%d%% of the Qi a stage takes, and wounds close. The inner demon likes it too", "how": "One bowl a day for whoever is hurt or far behind"},
	"silk": {"name": "Ice silk robe", "in": {"spirit": 2, "herbs": 4, "hide": 2}, "out": 1, "by": [5, 7, 10, 13, 17], "does": "Every strike of a tribulation lands %d%% softer. The robe burns in the last one", "how": "For whoever comes near a tribulation"},
	"paper": {"name": "Talisman paper", "in": {"spirit": 1, "wood": 8, "hide": 1}, "out": 2, "by": [4, 7, 10, 14, 20], "does": "%d points more for a talisman that is drawn on it", "how": "Taken whenever somebody draws a talisman"},
	"incense": {"name": "Soul calming incense", "in": {"spirit": 1, "herbs": 5, "wood": 3}, "out": 2, "by": [4, 6, 9, 12, 16], "does": "A breakthrough succeeds %d%% more often. In a tribulation half of that softens the strikes", "how": "Burnt at the next breakthrough or tribulation"},
	"tools": {"name": "Spirit iron", "in": {"spirit": 2, "ore": 5, "wood": 3}, "out": 1, "by": [30, 45, 60, 80, 100], "does": "%d%% that a piece from the forge comes out one tier higher", "how": "Goes into the next piece that is forged"},
	"china": {"name": "Jade bottles", "in": {"spirit": 2, "stone": 10, "wood": 6}, "out": 2, "by": [25, 40, 55, 75, 100], "does": "%d%% that a new pill keeps its strength, and is one grade finer", "how": "The next pills are kept in it"},
}

## Stones laid on the altar before a tribulation: how many, and how much softer every strike lands.
const OFFER := [[0, 0], [40, 5], [120, 10], [300, 16]]

const PEOPLE := {
	"virtue": ["The merit of our sect 功德", "Old wrongs weigh on us 业障"],
}

## How deep somebody stands in the dust of the world.
const DUST := [[75, "Dreams in spirit stones"], [50, "Hears the abacus while meditating"], [25, "Knows the price of most things"], [8, "Has been to market"], [-1, "Untouched by the world"]]

## The steps on the Way of trade: name, how much trade it takes, and what one has understood by then.
const WAY := [["Weighs coins 识利", 0, "What a thing costs is not what it is worth."], ["Weighs goods 知物", 15, "Every thing has come from somewhere, and is on its way."], ["Weighs people 知人", 45, "Whoever sells also gives something away."], ["Weighs nothing 忘秤", 110, "The scale was in the hand all along. The hand is open."]]

## title, text (one %s is the person), and three answers: [answer, what it does, words] or [answer, if it goes well, words, chance, if not, words].
## silver, fame, virtue, hunger (what is remembered of it). insight, demon, mood: for everybody. dust, own (insight), scar: for the one it is about.
const MOMENTS := {
	"breaker": {"title": "The third breath", "text": "%s once swore us a heart oath, and broke it. Last night they tried to break through. On the third breath the oath was sitting opposite, and it had their own face. They are still alive. The line on their hand has stopped just before the heart.", "opts": [
		["Let them go free", {"virtue": 6, "back": 150}, "They broke through at sunrise. In the evening there was a purse at our gate, and nobody beside it.", 60, {"virtue": 6}, "They bowed for a long time. We have not heard from them since."],
		["What was sworn was sworn", {"back": 70, "virtue": -5, "demon": 3}, "The line took one more step. What they owned was brought to us in a small bag, and nobody wanted to count it."],
		["Offer them a place here", {"join": 1, "virtue": 2}, "They asked where the broom was.", 45, {"virtue": 2}, "They could not live, they said, where everybody has seen their hand."]]},
	"abacus": {"title": "Two sounds", "text": "%s came in from the counter and sat down to meditate. There was breath, and under it, quite softly, there was an abacus. They say that it is no longer two sounds.", "opts": [
		["Then trade is your Way 以商入道", {"way": 1}, "From now on every fair bargain is a breath. The dust does not have to be washed off any more. It has to be weighed."],
		["Put the abacus down, and sit", {"dust": -100, "own": 12}, "On the first day it was very loud. On the ninth it was only rain."],
		["Go on as before", {}, "They nodded, and went back to the counter."]]},
	"ledger": {"title": "The other ledger", "text": "In a small temple below the pass somebody keeps an account of us 功过簿. On the left is what we gave, on the right what we took. The priest does not know who writes in it. The ink is always dry.", "opts": [
		["Read the right hand page aloud", {"virtue": 5, "fame": -2, "insight": 3}, "It took until evening. Some people came to correct it, and mostly in our favour."],
		["Lay stones on the left hand page", {"silver": -30, "virtue": 4}, "In the morning they were gone, and there was a new line: thirty stones, without being asked.", 65, {"silver": -30, "virtue": -1}, "In the morning they were gone, and the new line stood on the right."],
		["It is only a book", {"demon": 2}, "Everybody agreed. Nobody slept well."]]},
	"copper": {"title": "One copper", "text": "A traveller in straw shoes would like a pot of our best tea, and has one copper. The lamps lean towards them a little when they sit down.", "opts": [
		["Take the copper, and serve the tea", {"insight": 6, "virtue": 2}, "They drank three cups and looked at the hill. Whoever poured has understood something since, and cannot say what."],
		["It is on the house", {"virtue": 3, "insight": 2}, "The copper lay under the cup all the same. It will not leave the table."],
		["The tea costs three stones", {"silver": 3, "insight": -2}, "They paid. Nobody saw where the stones came from, and afterwards the kettle would not boil for a week."]]},
	"bones": {"title": "Somebody who sat down", "text": "Our people found bones beside the road, sitting very straight. There is a full purse, and a page: for my teacher, on the Mountain of Two Wells, whom I could not repay.", "opts": [
		["Carry it to the Mountain of Two Wells", {"virtue": 6, "insight": 3}, "An old man counted the stones, counted them again, and asked whether the road had been dry."],
		["Bury the bones, and keep the purse", {"silver": 34, "virtue": -3}, "It was a good grave."],
		["Leave everything as it is", {"demon": 1}, "On the way home nobody talked."]]},
	"cloud": {"title": "A small cloud", "text": "For three days a small, dark cloud has been hanging above our stores, and nowhere else. It is counting, says our oldest cultivator. Heaven does not like it when so much lies still.", "opts": [
		["Give stones to every village below", {"silver": -60, "virtue": 9, "fame": 3}, "By the second village it had begun to rain, quite ordinarily."],
		["Sit down under it", {"insight": 9, "demon": -4}, "Seven strikes, none of them larger than a hand. They hurt exactly where they should.", 55, {"demon": 7, "insight": 3}, "It had counted very carefully."],
		["Carry the stores somewhere else", {"mood": -3}, "The cloud went along."]]},
	"scale": {"title": "It weighs too much", "text": "Something is wrong with the scale at our counter. An honest load weighs what it weighs. But whatever was taken from somebody poor weighs twice as much, and now there is a queue.", "opts": [
		["Leave it standing there", {"virtue": 5, "silver": -12, "fame": 3}, "The line became shorter, and the people in it a little taller."],
		["Lock it away", {"demon": 2}, "At night one hears it settle."],
		["Weigh ourselves", {"insight": 7}, "It said the right thing, and that was worse than a joke would have been.", 60, {"demon": 5}, "It said a number, and somebody laughed too loudly."]]},
}
