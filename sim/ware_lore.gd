class_name WareLore
## Every word and number of the hundred crafts 百工.

## in: what one round of work uses up. out: pieces it makes. work: how long it takes. base: what an ordinary piece is worth.
## at: the shops of the street that take it. use: what it does for us when we keep it for ourselves.
const LIST := {
	"tea": {"name": "Tea", "han": "茶", "el": "wood", "skill": "farm", "in": {"herbs": 3, "wood": 2}, "out": 4, "work": 100, "base": 0.95, "at": ["tea", "inn"], "use": "Everybody is a little more awake", "said": "A cup of our own tea"},
	"wine": {"name": "Wine", "han": "酒", "el": "water", "skill": "cook", "in": {"rice": 12}, "out": 4, "work": 100, "base": 1.05, "at": ["inn", "grain"], "use": "Evenings are better", "said": "Our own wine, and somebody sang"},
	"silk": {"name": "Silk", "han": "绸", "el": "fire", "skill": "craft", "in": {"herbs": 4, "hide": 1}, "out": 2, "work": 130, "base": 2.6, "at": ["cloth", "curio"], "use": "People turn round to look at us, and our name grows", "said": "Wore the new silk"},
	"paper": {"name": "Paper", "han": "纸", "el": "wood", "skill": "arts", "in": {"wood": 10}, "out": 4, "work": 100, "base": 0.85, "at": ["book", "paper"], "use": "Everybody writes, and learns by it", "said": "Wrote until the page was full"},
	"incense": {"name": "Incense sticks", "han": "香", "el": "fire", "skill": "alchemy", "in": {"herbs": 4, "wood": 3}, "out": 3, "work": 110, "base": 1.35, "at": ["herb", "curio"], "use": "Heart demons grow quieter", "said": "The whole hall smelled of our incense"},
	"tools": {"name": "Ironware", "han": "铁", "el": "metal", "skill": "craft", "in": {"ore": 3, "wood": 3}, "out": 2, "work": 120, "base": 2.3, "at": ["yard", "smith"], "use": "All work goes faster", "said": "An axe that fits the hand"},
	"china": {"name": "Porcelain", "han": "瓷", "el": "earth", "skill": "craft", "in": {"stone": 10, "wood": 8}, "out": 3, "work": 130, "base": 1.75, "at": ["curio", "pawn"], "use": "Food tastes better from it", "said": "Ate from a bowl as thin as a leaf"},
}
const QUALITY := [["Coarse 粗品", 0.5], ["Common 常品", 1.0], ["Fine 良品", 1.8], ["Superb 精品", 3.4], ["Peerless 绝品", 7.0]]

## How far a hand has come in one craft: name, rounds of work it takes, what it adds to the quality.
const HANDS := [["Beginner 生手", 0, 0.0], ["Apprentice 学徒", 4, 0.6], ["Journeyman 匠人", 14, 1.2], ["Master 师傅", 36, 1.9], ["Grandmaster 宗师", 85, 2.5]]
const WAYS := [["In haste", 0.65, -0.55, "Many pieces, and nobody looks too closely"], ["As usual", 1.0, 0.0, "One thing after another"], ["With care", 1.6, 0.5, "Whatever does not please is thrown away"]]

## Things only one house knows. add: to the quality, sell: to the price.
const SECRETS := {
	"tea": [["Picked under snow", 0.0, 0.2, "One basket a year, before the birds are up."], ["Dried over pine", 0.25, 0.1, "It smells of a house somebody once lived in."]],
	"wine": [["Buried for a daughter", 0.0, 0.25, "Put into the ground at a birth, and dug up at the wedding."], ["Water from the ninth spring", 0.25, 0.1, "The other eight were tried."]],
	"silk": [["The colour after rain", 0.0, 0.25, "Nobody else gets this blue, and many have tried."], ["Woven by night", 0.3, 0.0, "The thread is damp then, and does not break."]],
	"paper": [["Paper that insects hate", 0.0, 0.2, "A thousand years, says the maker, and who will complain?"], ["Forty beatings", 0.25, 0.1, "Thirty nine are not enough."]],
	"incense": [["The scent of nobody there", 0.0, 0.25, "It smells like a room somebody has just left."], ["A year in the jar", 0.3, 0.0, "Whoever opens it earlier starts again."]],
	"tools": [["Clay on the back of the blade", 0.3, 0.0, "Hard where it cuts, and soft where it is hit."], ["Handles of thunder wood", 0.0, 0.2, "From trees that were struck and went on growing."]],
	"china": [["Glaze like cracked ice", 0.0, 0.3, "It began as a mistake."], ["Three days of pine fire", 0.3, 0.0, "Nobody sleeps, and nobody opens the door."]],
}

## How well a seal is known.
const FAME := [[80, "Asked for by name at court"], [55, "Known in every province"], [30, "People look for our seal"], [10, "One has heard of it"], [-1, "Nobody knows our seal"]]

## Why somebody orders something. The town is put in.
const ORDERS := ["A wedding at %s, with four hundred guests", "A new temple at %s", "The magistrate of %s is expecting his superior", "Somebody at %s wants to impress a neighbour", "A funeral at %s, and no expense is to be spared", "The school at %s has a new roof, and nothing under it"]

## What can happen in a workshop: title, text (one %s is the maker), who it needs, and three answers:
## [answer, what it does] or [answer, if it goes well, words, chance, if not, words].
## seal: how well our seal is known. part: percent of the store of this ware. hand: rounds of practice. silver, fame, virtue, mood. secret: one more of them.
const MOMENTS := {
	"fake": {"title": "Our seal on somebody else's work", "text": "Pieces with our seal are being sold in three towns. They are not ours. The seal is better cut than our own.", "seal": 15, "opts": [
		["Buy them all, and break them in the square", {"silver": -12, "seal": 9, "fame": 2}, "It was loud, and people remembered the noise."],
		["Find whoever cut that seal", {"hand": 8, "seal": 4}, "It was a boy of fifteen with excellent hands. He showed ours how.", 60, {"seal": -7}, "They had moved on, and taken their seal with them."],
		["Say nothing", {"seal": -5}, "After a month nobody was sure which were ours."]]},
	"batch": {"title": "Not under my name", "text": "%s has been standing in front of the new pieces for an hour. They are not bad. That is what is wrong with them.", "opts": [
		["Break them", {"part": -40, "seal": 6, "mood": 5}, "The heap behind the workshop is the best part of our name."],
		["Sell them without a seal", {"silver": 4, "mood": -2}, "Somebody was very happy with them."],
		["Sell them with it", {"silver": 9, "seal": -7, "mood": -6}, "Nobody said anything. They only bought less."]]},
	"accident": {"title": "It was not meant to look like that", "text": "Something went wrong during the night. %s has laid the pieces out in the sun. They look like nothing anybody has made before, for better or worse.", "opts": [
		["Throw them away", {"part": -20, "hand": 3}, "One learns more from the heap than from the shelf."],
		["Sell them as something rare", {"silver": 14, "seal": 8}, "Three towns want to know when we will have an accident again.", 50, {"seal": -6}, "Rare, said the first buyer, is not the word."],
		["Find out how it happened", {"secret": 1, "hand": 4}, "It can be done again. Nobody else needs to know how.", 35, {"part": -20, "hand": 4}, "It could not be done again, and it was tried often."]]},
	"stranger": {"title": "A pair of old hands", "text": "An old craftsman stands at the door of the workshop. He watches %s for a while and then says one word: no.", "opts": [
		["Ask him to stay a few days", {"silver": -8, "hand": 14}, "He said no forty more times, and then once nothing at all."],
		["Ask him what he would do", {"hand": 5}, "He did it once, quickly, and left."],
		["Show him the gate", {"mood": 2}, "Everybody felt better, and worked exactly as before."]]},
	"copy": {"title": "A page in a shoe", "text": "In the shoe of an apprentice there was a page. On it stands, quite neatly, how we do it. Lamp and Scale had promised ten stones for it.", "opts": [
		["Forgive it, and keep the page", {"virtue": 2, "mood": 3}, "Nobody in that workshop will ever leave us."],
		["Let them sell it, with one line changed", {"silver": 10, "seal": 3}, "Lamp and Scale lost a whole winter.", 65, {"silver": 10, "seal": -6}, "They noticed the line, and put it right."],
		["Send the apprentice away", {"virtue": -1, "mood": -4, "seal": 2}, "The workshop was very quiet for a week."]]},
	"patron": {"title": "It should be a duck", "text": "A rich customer wants a large order, and has opinions. There should be a duck on it. %s has put down the tools.", "opts": [
		["The customer gets the duck", {"silver": 16, "mood": -4, "seal": -3}, "It is a very good duck."],
		["Talk the customer into something better", {"silver": 16, "seal": 5}, "There is still a duck. One has to look for it.", 55, {"mood": 2}, "The customer went to somebody who likes ducks."],
		["Our craft is not for sale", {"seal": 4, "mood": 5, "fame": 1}, "It was said in front of witnesses, and got about."]]},
	"widow": {"title": "What he never wrote down", "text": "A woman has brought a chest. Her husband made such things for fifty years, and nobody else ever learned how. She knows, because she did half of it.", "opts": [
		["Buy the chest, and listen", {"silver": -15, "secret": 1}, "It took her one afternoon, and she corrected him twice."],
		["Offer her a place at the bench", {"hand": 9, "virtue": 2}, "She comes on every second day, and nobody sits in her seat."],
		["We know our craft", {}, "She closed the chest very gently."]]},
	"cup": {"title": "The crooked one", "text": "The first piece an apprentice ever finished stands crooked on the shelf. A poet has been looking at it since noon, and has begun to cry.", "opts": [
		["Give it to the poet", {"fame": 3, "virtue": 1}, "There are eleven poems about it now."],
		["Name a price", {"silver": 8, "fame": 1}, "He paid in coins of nine countries."],
		["It is not for sale. The maker keeps it", {"mood": 7, "hand": 3}, "It is still on the shelf, and still crooked."]]},
	"fire": {"title": "Smoke from the workshop", "text": "It began in the drying room. %s is already inside. There is time to carry out one thing.", "opts": [
		["The finished pieces", {"hp": -15, "hand": -3}, "Most of them were still warm."],
		["The old tools", {"part": -35, "hand": 6}, "One can make pieces again. One cannot make a grandfather's hammer again."],
		["Everybody out. Let it burn", {"part": -50, "mood": 6, "virtue": 2}, "Nobody was hurt, and that was said aloud."]]},
	"spring": {"title": "Down to the last jar", "text": "This year's best material is nearly gone, and The White Sail is offering us theirs. It is not ours, but it looks like ours.", "opts": [
		["Buy it, and say whose it is", {"silver": -5, "seal": 5}, "People were surprised to be told, and told others."],
		["Buy it, and say nothing", {"silver": 8}, "It is still not known.", 60, {"silver": 8, "seal": -12}, "The White Sail told everybody, over dinner."],
		["Sell out, and close until spring", {"seal": 7, "silver": -3}, "There is nothing people want more than what they cannot have."]]},
}
## The fair of a hundred crafts: how one shows a piece. [answer, plus to the chance, plus to the prize]
const SHOW := [["Put it on a plain table and say nothing", 0, 1.0], ["Let the maker work in front of everybody", -12, 1.7]]
