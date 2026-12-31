class_name BelowLore
## The words of the town at our feet (see Below). The placeholders are those of HearthLore; {who} always speaks for the town.

## What a town needs. cover: how many houses each grade is enough for is in Below.COVER.
const NEEDS := {
	"well": {"name": "Well 水井", "cost": {"stone": 18}, "keep": 0.0, "good": 10, "bad": -14, "text": "Water nobody has to carry up from the brook. Without it nobody stays for long.", "seal": "井"},
	"clinic": {"name": "Clinic 医馆", "cost": {"wood": 26, "herbs": 5}, "keep": 0.3, "good": 7, "bad": -5, "text": "Families with old people and small children ask about it first.", "seal": "医"},
	"school": {"name": "School 学堂", "cost": {"wood": 30, "spirit": 3}, "keep": 0.3, "good": 7, "bad": -5, "text": "Families with children ask about it first. A teacher sees which child can hear the stones.", "seal": "学"},
	"watch": {"name": "Night watch 更楼", "cost": {"wood": 20, "stone": 14}, "keep": 0.4, "good": 7, "bad": -5, "text": "Somebody who is awake when the others sleep. Raiders burn fewer houses.", "seal": "更"},
	"temple": {"name": "Town temple 镇庙", "cost": {"wood": 34, "stone": 22, "spirit": 4}, "keep": 0.0, "good": 6, "bad": -3, "text": "Incense in the morning, gossip in the evening, and once a year a temple fair.", "seal": "庙"},
}
const HOUSES := ["A hut", "A house", "A house with a courtyard", "A grand house"]
const SIZES := [[24, "A town with a name of its own"], [14, "A small town"], [7, "A village"], [3, "A row of houses"], [1, "A few people and their pots"], [0, "Nobody lives here yet"]]
const GLAD := [[75, "They would not live anywhere else"], [55, "They are content"], [40, "They grumble"], [25, "They look down the road a good deal"], [-1, "They are packing"]]
const RENT := [["No rent", 0.0, 8], ["Fair rent", 1.0, 0], ["High rent", 1.8, -14]]
const GATE := {"all": "Anybody who asks", "known": "Only people we know", "none": "Nobody new"}
const STANCE := {"ask": "Ask me every time", "in": "Bring them inside", "hold": "Fight at their doors", "shut": "Keep the gate shut"}
const NAMES := ["Stairfoot", "Lantern Row", "Bellfoot", "Quiet Steps", "Morning Smoke", "Lower Gate"]

## What somebody of a trade asks about before they move.
const FIRST := {"teacher": "school", "healer": "clinic", "pedlar": "watch", "smith": "watch", "seer": "temple", "weaver": "clinic", "carpenter": "school"}
## What each trade brings up the stair in a day: [what, how much].
const BRINGS := {"farmer": ["rice", 0.7], "tofu": ["meals", 0.7], "carpenter": ["wood", 0.8], "smith": ["ore", 0.25], "hunter": ["hide", 0.35], "healer": ["herbs", 0.3], "weaver": ["hide", 0.2]}

const SAID := {
	"day": ["Mind the step. Everybody says that, and everybody trips.", "The bell up there means soup. Down here it means get up.", "They fly over at noon. My washing has never been the same.", "I can see the mountain from my bed. The mountain cannot see me.",
		"My neighbour says his hens are holier than mine.", "The stair has nine hundred steps. My boy counts them out loud."],
	"glad": ["We were going to stay one winter.", "I have planted a pear tree. One does not plant a pear tree and leave.", "The little one wants to be an immortal. Or a baker."],
	"sour": ["Rent again. The moon is not even full.", "It was drier where we came from.", "Somebody ought to tell them up there. Not me."],
	"night": ["Who is there? Oh. Good evening.", "All is well! Go to sleep!", "Third watch. The dog agrees."],
	"ash": ["That was the kitchen.", "The pear tree is still standing.", "Hand me that beam. No, the one that is not burnt."],
}

const MEM := {
	"moved": "We moved to the foot of the mountain", "burnt": "Our house was burnt down", "raised": "We built our house again", "in": "They opened the gate and let us all in", "hold": "They stood in front of our doors",
	"shut": "They shut the gate while our houses burnt", "died": "%s did not get out in time", "left": "We went away again", "noticed": "The teacher says that %s hears the stones", "hand": "%s went up to work in the outer court", "house": "We built a proper house", "court": "We have a courtyard now, with a pear tree in it", "great": "Ours is the largest house in town",
}

const LIST := {
	"cart": {"title": "A cart at the gate 山下来车", "text": "{who} from {town} has stopped in front of the gate with a cart. On it are a bed, a pot, a hen and most of the {fam} family. They are not here to buy anything.\n\n\"There is flat ground down there,\" {who} says, \"and nobody on it. We thought we might live where one can hear your bell.\" The hen has already got down.",
		"opts": [["Show them where they may build", {"regard": 18, "b_found": 1}, "They have unloaded the bed first and are sitting on it. Now somebody has to say where the houses go.", "They let us live at the foot of the mountain", ""],
			["This mountain wants to be alone", {"regard": -4}, "{who} nodded, and looked at the flat ground for a while longer. It took some time to catch the hen.", "They wanted to be alone up there", ""]]},
	"below_raid": {"title": "They will reach the town first 山雨欲来", "text": "The scouts have come back running. Whoever is coming will be at the houses before they are at our gate.\n\nThe whole town is standing in the lane, and nobody says anything. {who} has come up to ask what they should do. Behind them somebody is already tying up a cow.",
		"opts": [["Open the gate and bring everybody in", {"b_raid": "in", "regard": 6}, "They slept in the halls, on the stairs and in the library, and {who} would not let go of the pot. The houses stand empty.", "", ""],
			["We will stand in front of their doors", {"b_raid": "hold", "regard": 8}, "Our people went down the stair with their weapons. The town looked at them for a long time, and then somebody brought soup.", "", ""],
			["Shut the gate", {"b_raid": "shut", "regard": -14}, "One could hear the bar fall into its sockets all the way down to the well.", "", ""]]},
	"fair": {"title": "The temple fair 庙会", "text": "The town wants to hold a temple fair, with lanterns, dumplings, and an opera about an immortal who falls into a pond. {who} assures us that it is not about anybody in particular.\n\nThe actors want to be paid before they fall in.",
		"opts": [["Pay for the opera, and for the pond", {"spirit": -5, "mood": 7, "regard": 12, "fame": 3, "custom": 10, "b_glad": 14}, "He fell in four times, because the children asked for it. Half the mountain knew the songs by midnight.", "The mountain paid for the opera", ""],
			["Come down as guests", {"mood": 4, "regard": 5, "b_glad": 6}, "Everybody up here has eaten too many dumplings. In the opera the immortal did look a little familiar.", "They came to our fair", ""],
			["No drums below our gate", {"regard": -12, "b_glad": -10}, "They held it anyway, very quietly. A quiet opera is a sad thing.", "We were told to be quiet", ""]]},
	"bill": {"title": "The wine was not paid for 仗势赊酒", "text": "{who} has come up with a broken wine jar in a basket. {one} drank from it yesterday, said that immortals do not carry money, and flew off. The jar fell when they took off.\n\n{who} would like it to be known that they have not come to complain. They have come to bring the jar.",
		"opts": [["{one} will pay, and sweep the lane for a month", {"regard": 24, "fame": 2, "out": 1, "b_glad": 8}, "{one} swept for a month. By the end of it they were given soup at every third door.", "{one} swept our lane, and it was only a jar", ""],
			["Send the money down, and say nothing", {"spirit": -2, "regard": 4}, "{who} counted it, and gave one stone back. It had been a small jar.", "They paid for the jar", ""],
			["A disciple does not answer to a wine shop", {"regard": -26, "virtue": -3, "b_glad": -12}, "The shop hangs its jars higher now, and its keeper looks at the sky a good deal.", "They drink here and do not pay", ""]]},
	"flock": {"title": "People on the road 流民", "text": "There are eleven people sitting at the end of the lane, and none of them has asked for anything. They come from a place where there has been fighting. One of the children has a door key round the neck.\n\n{who} says that the town could move together a little. {who} also says that the town will do what the mountain says.",
		"opts": [["Let them stay, and send rice down", {"rice": -14, "virtue": 4, "fame": 2, "regard": 6, "b_flock": 2}, "They have built two huts out of what was left over from the others. The key hangs on a nail beside the door.", "The mountain fed them, and we moved together", ""],
			["Feed them, and show them the road", {"rice": -7, "virtue": 1}, "They ate, thanked us, and folded up the paper the buns had been wrapped in, to keep it.", "", ""],
			["Close the lane", {"virtue": -5, "b_glad": -6}, "In the morning they were gone. They had swept the place where they had been sitting.", "We closed the lane, because we were told to", ""]]},
	"head": {"title": "Who speaks for the town? 推选镇长", "text": "The town has grown too large for everybody to talk at once, although they have tried. It needs a head. There are two who would do it.\n\n{who} knows every child by name and would rather mend a roof than collect a debt. {other} can add up a column of figures upside down, and thinks that rent should come in on time.",
		"opts": [["{who} shall speak for them", {"regard": 14, "regard2": -4, "b_head": "kind"}, "The first thing {who} did was to mend the roof of {other}.", "They made us head of the town", ""],
			["{other} shall speak for them", {"regard": -4, "regard2": 14, "b_head": "keen"}, "{other} has hung a board in the lane with everybody's name on it, and what they owe. {who} has drawn a hen on it.", "They made somebody else head of the town", ""]]},
	"sick": {"title": "Chalk on the doors 时疫", "text": "There is a chalk mark on seven doors in the town, and in the morning there will be more. It starts with a cough. {who} has come only as far as the gate and is calling up from there, with a cloth in front of the mouth.",
		"opts": [["Every herb we have is theirs", {"herbs": -9, "regard": 14, "virtue": 3, "b_glad": 10}, "For five days the whole town smelt of boiled roots. Then somebody washed the chalk off the doors, all of it, also where there had been none.", "They sent all their herbs", ""],
			["Send {one} down", {"out": 1, "regard": 16, "fame": 2, "b_glad": 8}, "{one} went from door to door, and slept on a bench in between. When it was over, the bench had a cushion on it.", "{one} went from door to door", "", 66, {"out": 1, "regard": 4, "b_sick": 2}, "{one} went from door to door. Behind two of them there was nothing left to be done.", "{one} did what could be done"],
			["Close the lane until it is over", {"regard": -24, "virtue": -5, "b_glad": -14, "b_sick": 4}, "It was over after two weeks. The town is quieter now, and not because it is content.", "They closed the lane, and we buried our dead alone", ""]]},
	"thief": {"title": "Caught with a sack of rice 更夫捉贼", "text": "The night watch has caught somebody with a sack of rice from the common store. It is a boy of about sixteen, not from here, and so thin that the watchman took him for a ladder.\n\nThe town is standing round him, and nobody knows what comes next. {who} says that the mountain should say it.",
		"opts": [["Give him the sack, and a bowl of soup", {"rice": -4, "virtue": 3, "regard": 3}, "He ate the soup and left the sack. A year later somebody hung a pair of new boots on the watchman's door.", "They let the boy go", ""],
			["He can work it off up here", {"hands": 1, "regard": 6}, "He carries wood now. He still takes the sacks on his shoulder as if he had to run with them.", "They took the boy in", ""],
			["Theft is theft", {"virtue": -4, "b_glad": 4, "regard": 2}, "The town was satisfied, and went home rather quickly.", "The boy was beaten in the lane", ""]]},
	"ash": {"title": "Where the houses stood 焦土", "text": "It has rained on the ashes, and now one can walk there again. The {fam} family has put up a table where the kitchen was, and is eating at it, as if there were walls.\n\n{who} says that they will manage. They only wanted to ask whether anybody needs the beams lying about up there.",
		"opts": [["Send beams, and people to put them up", {"wood": -24, "regard": 22, "virtue": 2, "b_raise": 1}, "By the third evening there was a roof over the table. Nobody had moved it.", "The mountain rebuilt our houses", ""],
			["No rent until the roofs are on", {"regard": 10, "b_free": 12, "b_glad": 6}, "{who} asked twice whether that was really what had been said, and then had it written down.", "They let us off the rent", ""],
			["They will manage", {"regard": -12, "b_glad": -8}, "They did manage. It took until the frost.", "We built our houses again by ourselves", ""]]},
}
