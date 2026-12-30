class_name TradeLore
## What is written about the trade between towns, see Trade: how large they are, what troubles do to them, and what happens on the road.

const SIZE := {"city": 16.0, "ferry": 11.0, "seat": 12.0, "lodge": 7.0, "": 9.0}  ## lots of one good that a town uses up in a while
## What a trouble in a place leaves of what it usually has.
const TROUBLE := {
	"flood": {"rice": 0.35, "herbs": 0.6}, "drought": {"rice": 0.3, "herbs": 0.45}, "plague": {"herbs": 0.3, "rice": 0.8},
	"bandits": {"rice": 0.6, "ore": 0.6, "hide": 0.6, "wood": 0.7}, "wedding": {"rice": 0.6, "hide": 0.45},
}
const NAME := [[60, "One of their own"], [30, "Welcome guests"], [10, "Known by name"], [-10, "One of many"], [-101, "Not wanted"]]
const PURSES := [0, 10, 20, 40, 80]

## What happens on the road. `opts`: [label, effects, how it went, chance in percent, effects if not, how it went if not].
## Effects: purse, hours, hp (percent), load (percent of the goods), name (in the next town), fame, virtue, mood (of the party), house.
const MOMENTS := {
	"wheel": {"title": "A broken wheel", "text": "The back wheel has come off in the middle of a ford. %s is standing in the water, holding up the cart and looking calm.",
		"opts": [["Mend it here", {"hours": 5}, "It took until evening. Everybody knows a lot about wheels now."],
			["Throw off what is heavy", {"load": -25}, "The fish will wonder about it for years."],
			["Pay the farmer for his wheel", {"purse": -4}, "He had it ready before we asked. It seems that this ford is a business."]]},
	"toll": {"title": "A new toll", "text": "Across the road lies a pole that was not there last month. Four people in nearly matching coats ask for a tenth. The seal on their paper is still wet.",
		"opts": [["Pay, and ask for a receipt", {"purse": -6}, "They had to ask how one writes one."],
			["Tell them who we are", {"fame": 1}, "They lifted the pole. One of them held it like a flag.", 60, {"hp": -20, "purse": -4}, "They had heard of us. That was the trouble."],
			["Take the path over the hill", {"hours": 8}, "It was steep, and there was another pole on it, but nobody at home."]]},
	"widow": {"title": "A seat on the cart", "text": "An old woman asks whether she may ride along as far as the next town. She has a hen, a bundle, and an opinion on how %s ties knots.",
		"opts": [["Let her ride", {"name": 6, "virtue": 2}, "She was somebody's grandmother in the next town. As it turned out, everybody's."],
			["Let her ride, and ask about the road", {"hours": -3, "name": 2}, "She knew a way through the mulberry fields that is on no map."],
			["There is no room", {"mood": -3}, "The hen looked back at us for a very long time."]]},
	"rival": {"title": "Two carts, one bridge", "text": "A cart of a great house stands on the other end of a bridge for one. Its driver has unpacked his lunch.",
		"opts": [["Let them pass", {"hours": 3, "house": 4}, "He raised his bowl to us. One remembers such things."],
			["Unpack ours too", {"hours": 6, "mood": 5}, "By the third song somebody had the idea of building a wider bridge."],
			["Drive on", {"hours": -1}, "They backed off, and the lunch fell into the river.", 55, {"load": -20, "house": -6}, "Neither of us backed off. The river is richer now."]]},
	"rain": {"title": "Three days of rain", "text": "The road has become a river, and the river has become a lake. The goods are dry so far. There is a temple with half a roof.",
		"opts": [["Wait under the half that is left", {"hours": 12, "mood": 3}, "They mended the other half, out of boredom."],
			["Go on under oilcloth", {"hours": 3}, "It held.", 60, {"load": -30, "hours": 3}, "It held on one side."],
			["Sell here what cannot stand the wet", {"load": -20, "purse": 5}, "The monks paid half of what it was worth, and prayed for the rest."]]},
	"stranger": {"title": "A bargain at dusk", "text": "A man with a lantern offers a whole sack of star anise for next to nothing. He would rather not be seen by the next cart.",
		"opts": [["Buy it", {"purse": 9}, "It was his own field, and he only did not want his brother to know.", 45, {"purse": -7, "name": -4}, "It was the magistrate's star anise."],
			["Ask what he is afraid of", {"virtue": 1, "hours": 2}, "His brother. We let the two talk it over. It took two hours and one pot."],
			["Wish him a good night", {}, "The lantern went on alone."]]},
	"song": {"title": "People who walk in our tracks", "text": "Since yesterday eleven people have been walking behind the cart. They have nothing anybody could rob, and think that near us nobody will rob them.",
		"opts": [["Share the rice", {"load": -10, "virtue": 4, "name": 6}, "They told it in the next town, and it grew on the way."],
			["Let them walk along", {"virtue": 1}, "In the evenings one of them played the flute, quite badly."],
			["Drive faster", {"hours": -2, "mood": -4}, "At night their fires were small, and very far behind."]]},
	"tracks": {"title": "Tracks beside the road", "text": "Something has been walking beside us in the forest since noon. %s has counted the toes, and then counted again.",
		"opts": [["Leave it something to eat", {"load": -10}, "In the morning it was gone, and it had left us a hare."],
			["Go and look for it", {"purse": 8}, "It was small, and lost, and somebody in the next town cried when we brought it back.", 50, {"hp": -30}, "It was large, and not lost."],
			["Drive through the night", {"hours": -2, "hp": -8}, "Nobody slept. Neither did it."]]},
}
