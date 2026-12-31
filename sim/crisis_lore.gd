class_name CrisisLore
## The words of the crises (see Crisis). {who} is whoever it is about, {sect} the sect it comes from, {n} how many go or fall ill.

## Each: omen (a day and a half before), title, text, and three answers: [label, what came of it] and, where it can go wrong,
## + [percent, what came of that]. What an answer costs stands in Crisis.fx.
const LIST := {
	"vein": {"omen": "The spring behind the hall tastes of iron since this morning.", "title": "The mountain goes quiet 灵脉将枯", "text": "The Qi below the hall has been getting thinner for days. This morning it stopped for the length of a breath, and everybody woke up.\n\n{who} has put an ear to the rock. The vein is torn, a long way down. It can rest and heal, it can be drunk while something is left, or somebody can go down to it.", "opts": [
		["Seal it, and let it heal", "The seals are on the rock. The mountain is so quiet that one can hear the lamps."],
		["Drink it while it lasts", "Nobody slept. By the third night the lamps in the hall burned without oil."],
		["{who} goes down to mend it", "{who} came up on the fourth day with white hair at the temples, and asked for soup.", 65, "The rope came up on the fourth day. It had not been cut. It had been untied."]]},
	"plague": {"omen": "Somebody coughed all through the morning bell. By evening there were three of them.", "title": "Sickness in the houses 时疫", "text": "It goes from bed to bed. Whoever has it sees people who are not there, and is polite to them. {who} has nursed the first ones for two nights, and now holds on to the door post.\n\nThere are herbs for everybody once, or for the furnace, not for both.", "opts": [
		["Close the sick houses, and wait", "The doors stayed shut for a week. One heard them talking inside, very politely."],
		["All the herbs we have", "The store smells of nothing now. In the houses people are sleeping, and it is only sleep."],
		["Ask the {sect} for their physicians", "They came the same evening, and were kind and quick. They looked into every room, and wrote things down."]]},
	"demand": {"omen": "A banner of the {sect} has been standing at the edge of the valley since dawn. It does nothing.", "title": "They want {who} 交人", "text": "The envoy of the {sect} does not sit down. Somebody with such roots, he says, was never meant for a mountain like this one, and it would be a kindness to let {who} go. Then he says what it would be if we do not.\n\n{who} is standing behind the screen, and thinks that we do not know.", "opts": [
		["Let {who} go", "{who} bowed to each of us, one after the other, and to the kitchen."],
		["No. Bar the gate", "{who} came out from behind the screen, and took up a place at the gate."],
		["{who} may give the answer, sword in hand", "It took eleven strokes. The envoy picked up his own sword, looked at it, and went home.", 50, "It took four strokes. {who} got up, and followed the envoy without being asked twice."]]},
	"split": {"omen": "Two fires burned in the yard last night, and nobody walked from one to the other.", "title": "The yard stands in two halves 分道", "text": "{who} does not shout. It would be easier if they did. They say that this is not the mountain they climbed, that they have asked for things and been told later, and that {n} people think as they do. The {n} people are standing behind them, with their bundles tied.", "opts": [
		["Go, then, with our blessing", "We opened both wings of the gate for them. Some looked back, and we waved until it was silly."],
		["Sit beside me, {who}, and do it better", "{who} sat down on the edge of the second chair as if it were hot. The bundles were carried back in."],
		["Nobody leaves. Take their swords", "They gave them up. Nobody was hurt. Since then it has been very easy to hear one's own steps."]]},
	"mouth": {"omen": "{who} has not slept for three nights, and will not say with whom they are talking.", "title": "Something speaks with their mouth 走火入魔", "text": "{who} is sitting in the middle of the yard at midnight with open eyes, and frost lies on the stones round them in a circle. The voice is friendly. It knows all our names. It asks whether one of us would come a little closer.\n\nBelow it, very faintly, one can hear {who} counting breaths.", "opts": [
		["Everybody, sit down with them, and breathe", "We sat until the frost had gone. Nobody has any Qi left to speak of. {who} is asleep, and snores."],
		["Seal their meridians", "It was over between two breaths. {who} looked at their hands for a long time, and then went to help in the kitchen."],
		["Wait. They are still counting", "At four hundred and six the counting stopped, and {who} laughed, and it was their own laugh.", 55, "At three hundred and ninety the counting stopped. It took five of us, and {who} went over the wall without touching it."]]},
	"flood": {"omen": "There is dust on the valley road, and it does not settle.", "title": "Three hundred at the gate 流民", "text": "The river has taken nine villages. They have walked for six days, because somebody told them that there are immortals up here. They do not ask for anything. They have sat down in front of the gate in rows, the children to the front, so that we can see them.\n\nIt is {who} who has gone out to count them.", "opts": [
		["Open the gate. Open the store", "The cook wept, and cooked. It took three days until the last had gone on, and some have not gone on."],
		["Take in those with roots, and close the gate", "We went along the rows with the testing stone. The rows sat very still."],
		["Bread for the road, and a guide to the plain", "{who} went ahead with a lantern. One could see it until late."]]},
}

## What comes back from an answer, some time after: [days, text, what it brings].
const ECHO := {
	"vein0": [15, "The spring tastes of snow again. Below the stone where it rises lay something that shone.", {"spirit": 12}],
	"vein1": [20, "The birch behind the hall has not come into leaf this year. The mountain remembers who drank.", {"mood": -5}],
	"plague0": [9, "The last sick house is open again. Somebody has scratched a line for every day into the door, and below it: “Nobody came.”", {"loyal": -5}],
	"plague1": [12, "Whoever was ill has been out since dawn, picking herbs. They have filled the store, and look very pleased with themselves.", {"herbs": 6}],
	"plague2": [14, "The {sect} sends us a drawing of our own mountain, very nicely done. They have marked where the roof leaks.", {"demon": 3}],
	"demand1": [12, "Three people from the villages asked at the gate whether this is where they said no.", {"fame": 8, "gain": 1}],
	"split1": [16, "The second chair has a cushion now. Things that used to take a week are done by noon.", {"yoke": [["work", 1.2, 15]]}],
	"split2": [13, "One of the bundles is still standing in the yard. Everybody walks round it.", {"demon": 5, "loyal": -4}],
	"flood0": [18, "A cart stands at the gate, and nobody with it. Rice, two hens, and a child's drawing of our cook.", {"rice": 20, "fame": 5}],
	"flood1": [15, "Somebody has laid small stones in rows in front of the gate. There are two hundred and ninety-seven.", {"demon": 6}],
	"flood2": [15, "The guide's lantern hangs at the first inn on the plain, they say, and people touch it when they set out.", {"fame": 6}],
}
