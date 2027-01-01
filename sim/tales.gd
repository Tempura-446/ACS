class_name Tales
## Stories written as data. Each option lists what it does; the text shown to the player is made from that same list,
## so a choice can never say one thing and do another.
## then: [tale, days] calls another one later. at: "home", "early" (the first weeks at home), "after" (called by another tale), "road", "roam" (met on foot by the master), or a kind of place. sect: [lowest, highest] relations of a sect that fits. two: needs a second person.
## Effects: gain {res: n}, pill {id: n}, mood [text, n] for everyone, mine [text, n], insight / qi for those present,
## learn (one person), hurt %, bond, rel, power, scar, relic, item [slot, tier], beast tier, reveal, recruit, raid, lose_day,
## loyal for all, loyal1 for {who}, loyal2 for {who} and {other}, pair [text, n] for both, demon, foe (relations with {foe}),
## depart (goes into the world for some years), storm (a great beast), house (closeness of the daughter house), partways (it leaves us: 1 kindly, -1 not),
## wed, duel, betray, release, and chance: %, "party", "one", "heart", "alone" or "loyal", with win and fail.
## Tales marked "matter" are the ones that weigh something (see Karma), and "due" what comes back from them. There every side
## costs something, and the first is no better than the others. day and till: when it may come; omen: what the desk says while
## we wait; season: the realm of a recruit; further effects: fame, virtue, leap (one person full of Qi), yoke [[what, times, days]],
## delay (days until the next attack), wreck, gone (one person leaves).
## Tales marked "called" never come by chance: something in the rules begins them.

const LIST := {
	# --- the first weeks: once each, and what comes of them ---
	"oldstep": {"at": "early", "once": true, "title": "The forty-first step", "text": "{who} counts the stair every morning. Yesterday it had forty steps. Today there are forty-one, and the new one is worn smooth in the middle.",
		"options": [{"label": "Lift it and look", "chance": 60, "win": {"gain": {"spirit": 4}, "then": ["oldstep2", 5]}, "fail": {"hurt": 20, "then": ["oldstep2", 5]}}, {"label": "Bow to it, and step over", "insight": 3, "then": ["oldstep2", 5]}, {"label": "Use the stone for the walls", "gain": {"stone": 10}}]},
	"oldstep2": {"at": "after", "once": true, "title": "The step comes to supper", "text": "An old man none of us know is sitting where the step used to be. He says forty was always too few, and asks {who} what is for supper.",
		"options": [{"label": "Give him a full bowl", "gain": {"rice": -3}, "learn": 8, "mood": ["The old man of the stair laughed", 5]}, {"label": "Ask what he is guarding", "chance": "heart", "win": {"reveal": 2, "learn": 4}, "fail": {"mine": ["He would not say", -4]}}, {"label": "Ask him to go", "gain": {"stone": 8}, "mine": ["The stair feels longer now", -4]}]},
	"fox": {"at": "early", "once": true, "title": "Something ate the rice", "text": "Small wet footprints lead from the rice jar to the edge of the wood. They stop in the middle of open grass.",
		"options": [{"label": "Leave a bowl out tonight", "gain": {"rice": -2}, "then": ["fox2", 4]}, {"label": "{who} keeps watch", "chance": 55, "win": {"gain": {"hide": 3}, "mine": ["I caught the rice thief", 5]}, "fail": {"mine": ["Up all night for nothing", -5], "then": ["fox3", 4]}}, {"label": "Put a stone on the lid", "mood": ["We laughed about the thief", 2]}]},
	"fox2": {"at": "after", "once": true, "title": "Paid in full", "text": "The bowl by the wood has been washed. Beside it lie herbs tied with a red hair, and one of them does not grow within a hundred li.",
		"options": [{"label": "Fill the bowl again", "gain": {"herbs": 6, "rice": -2}, "then": ["fox4", 7]}, {"label": "Brew them for everyone", "qi": 14}, {"label": "Keep them, and put the bowl away", "gain": {"herbs": 9}}]},
	"fox3": {"at": "after", "once": true, "title": "The thief is offended", "text": "Every left shoe in the sect is up a tree. On the lowest branch hangs {who}'s hat, with a bite out of it.",
		"options": [{"label": "Say sorry to the wood", "gain": {"rice": -2}, "then": ["fox4", 6]}, {"label": "Climb up, all of us", "mood": ["The morning of the shoes", 7], "hurt": 10}]},
	"fox4": {"at": "after", "once": true, "title": "A guest with a tail", "text": "Someone small in a borrowed robe stands at the gate and says they are certainly a person. The robe has a tail.",
		"options": [{"label": "Let them stay with {who}", "beast": 1, "mood": ["The fox at the gate", 5]}, {"label": "Ask for a gift, and let them go", "item": ["charm", 1]}, {"label": "Agree that they are a person", "insight": 5, "mood": ["The master kept a straight face", 6]}]},
	"fieldbell": {"at": "early", "once": true, "goal": 1, "title": "A bell under the field", "text": "The hoe rang. {who} has cleared a hand's width of green bronze and says it is still humming.",
		"options": [{"label": "Dig for a day", "gain": {"rice": -3}, "then": ["fieldbell2", 3]}, {"label": "Ring it with the hoe again", "chance": 45, "win": {"qi": 16}, "fail": {"mood": ["The ringing would not stop", -4]}}, {"label": "Plant around it", "insight": 2}]},
	"fieldbell2": {"at": "after", "once": true, "title": "What the bell says", "text": "It is out of the ground and as tall as a child. Two lines are cut into it, and the second has been scratched away by someone in a hurry.",
		"options": [{"label": "Hang it, and ring it at dawn", "mood": ["Our own bell at dawn", 9]}, {"label": "Study the scratches", "chance": "heart", "win": {"item": ["manual", 1]}, "fail": {"learn": 3}}, {"label": "Melt it for ore", "gain": {"ore": 7}}]},
	"bet": {"at": "early", "once": true, "two": true, "title": "The bucket wager", "text": "{who} says a true cultivator can carry two full buckets up the stair without spilling. {other} says a true cultivator would build a well.",
		"options": [{"label": "Let them race", "chance": 50, "win": {"pair": ["The bucket race", 8], "bond": 14}, "fail": {"pair": ["Wet to the bone", -3], "bond": 8}}, {"label": "Carry a pair yourself", "mood": ["The master carried water", 6], "loyal": 2}, {"label": "Tell them to build the well", "gain": {"stone": -6}, "mood": ["Water without the stair", 8]}]},
	"lamp": {"at": "early", "once": true, "goal": 2, "title": "A light across the valley", "text": "For three nights a lamp has burned on the far slope, where nobody lives. Tonight it moved when {who} waved.",
		"options": [{"label": "Answer it with a lamp of ours", "gain": {"wood": -3}, "then": ["lamp2", 4]}, {"label": "Send {who} across", "chance": 60, "win": {"reveal": 1, "learn": 4}, "fail": {"hurt": 25}}, {"label": "Put out the fires tonight", "mood": ["A dark and quiet night", -2], "insight": 2}]},
	"lamp2": {"at": "after", "once": true, "title": "The one with the lamp", "text": "They have come over the river, thin as a reed, lamp in hand. They were waiting to see whether anybody up here was kind before they asked for anything.",
		"options": [{"label": "There is always room", "recruit": true}, {"label": "Give rice for the road", "gain": {"rice": -4}, "mood": ["We were kind to the one with the lamp", 6], "reveal": 1}, {"label": "Ask for the lamp", "item": ["charm", 1], "mood": ["We took a lamp from someone cold", -8]}]},
	"snore": {"at": "early", "once": true, "title": "The mountain snores", "text": "It is not {who}. We checked. It comes from under the floor, slow as the tide, and it stops when anyone says so.",
		"options": [{"label": "Breathe along with it", "chance": "heart", "win": {"qi": 18, "insight": 2}, "fail": {"mine": ["I fell asleep sitting up", -2]}}, {"label": "Sing it a lullaby", "mood": ["We sang to the mountain", 6]}, {"label": "Stamp on the floor", "chance": 40, "win": {"gain": {"stone": 14}}, "fail": {"mood": ["It snored louder", -3], "hurt": 8}}]},
	"letterseat": {"at": "early", "once": true, "goal": 1, "title": "A letter to the last master", "text": "The letter is addressed to the master of this mountain and is ninety years old. The carrier apologises for the delay.",
		"options": [{"label": "Read it aloud", "insight": 3, "then": ["letterseat2", 6]}, {"label": "Write an answer", "gain": {"spirit": -1}, "then": ["letterseat2", 6]}, {"label": "Burn it unread", "mine": ["Some things are finished", 4]}]},
	"letterseat2": {"at": "after", "once": true, "title": "Ninety years of interest", "text": "A clerk with ink on both sleeves lays an abacus on our table. The last master lent them something. They would like to pay it back before the sum has a name.",
		"options": [{"label": "Take it in stones", "gain": {"spirit": 9}}, {"label": "Take it in books", "item": ["manual", 1]}, {"label": "Forgive the debt", "loyal": 4, "insight": 4, "mood": ["The master let ninety years go", 7]}]},
	"cookoff": {"at": "early", "once": true, "goal": 2, "two": true, "title": "Two spoons, one pot", "text": "{who} and {other} have both salted the soup, each believing the other never would.",
		"options": [{"label": "Everyone finishes their bowl", "mood": ["The soup of two spoons", -3], "bond": 16}, {"label": "Give it to the pigs of the village", "gain": {"rice": -3, "hide": 2}}, {"label": "Name it after them both", "pair": ["A soup with our names", 9], "bond": 8}]},
	"kite": {"at": "early", "once": true, "goal": 1, "title": "Kite without a string", "text": "A paper kite has hung above the roof since noon with no wind and no string. Something is written on its belly.",
		"options": [{"label": "{who} climbs up to read it", "chance": 60, "win": {"learn": 7}, "fail": {"hurt": 22, "learn": 3}}, {"label": "Tie a string to it", "mood": ["A kite of our own", 6]}, {"label": "Send a question up beside it", "gain": {"wood": -2}, "reveal": 1}]},
	"sword": {"at": "early", "once": true, "goal": 3, "title": "A sword in the ice cellar", "text": "A sword stands in the block the river left, point down. {who} says it was not there yesterday, and that it is warm.",
		"options": [{"label": "Melt it out slowly", "gain": {"wood": -8}, "then": ["sword2", 3]}, {"label": "Break the ice", "chance": 45, "win": {"item": ["weapon", 1]}, "fail": {"hurt": 30}}, {"label": "Leave it to whoever left it", "insight": 4}]},
	"sword2": {"at": "after", "once": true, "title": "It wants a name", "text": "The ice is water now. The sword will not leave the floor for anyone except {who}, and then only to the height of a knee.",
		"options": [{"label": "Name it together", "item": ["weapon", 2], "mine": ["It let me lift it", 8]}, {"label": "Let {who} sleep beside it", "learn": 9, "demon": 4}, {"label": "Give it back to the river", "qi": 20}]},
	"tax": {"at": "early", "once": true, "goal": 3, "title": "The tax on clouds", "text": "A man in an official hat has measured our clouds and finds that we owe for eleven. The hat is a little too large.",
		"options": [{"label": "Pay for one, as a sample", "gain": {"spirit": -1}, "mood": ["The cloud tax", 6]}, {"label": "Ask to see the ruler", "chance": 65, "win": {"gain": {"spirit": 4}, "learn": 3}, "fail": {"gain": {"herbs": -2}}}, {"label": "Tax him for the stair", "chance": 50, "win": {"gain": {"spirit": 3}, "mood": ["We taxed the taxman", 7]}, "fail": {"mood": ["He wrote it all down", -3]}}]},
	"rainroof": {"at": "early", "once": true, "goal": 1, "two": true, "title": "One dry corner", "text": "The roof leaks everywhere but in one corner. {who} and {other} both got there first.",
		"options": [{"label": "Mend the roof tonight", "gain": {"wood": -6}, "mood": ["Dry beds", 7]}, {"label": "Everyone into the corner", "bond": 18, "mood": ["All of us in one corner", 3]}, {"label": "Meditate in the rain", "qi": 12, "mood": ["The master and the rain", -3]}]},
	# --- matters: a price on every side, and something that comes back ---
	"tracks": {"at": "matter", "once": true, "till": 6, "title": "Paw prints at the spring", "text": "{who} went for water at first light. There are paw prints all round the spring, broader than a hand, and they go once about the house. The wolves are counting us.",
		"options": [{"label": "Drive them off today", "chance": 50, "win": {"gain": {"hide": 4}, "hurt": 20, "yoke": [["raid", 0.4, 12]]}, "fail": {"hurt": 60, "yoke": [["raid", 0.7, 12]]}}, {"label": "Fell trees for a fence", "gain": {"wood": -20}, "yoke": [["raid", 0.55, 12]]}, {"label": "Bait them away with food", "gain": {"rice": -6}, "delay": 3, "then": ["tracks2", 3]}]},
	"tracks2": {"at": "due", "once": true, "omen": "The wolves have tasted our rice", "title": "They came back for more", "text": "The bait lasted three nights. On the fourth they sat in a row below the gate and looked up, like guests waiting for supper.",
		"options": [{"label": "Feed them again", "gain": {"rice": -8}, "delay": 2, "yoke": [["raid", 1.25, 12]]}, {"label": "Not another grain", "yoke": [["raid", 1.5, 12]], "loyal": 3}]},
	"seedrice": {"at": "matter", "once": true, "day": 1, "till": 9, "title": "The last sack of seed", "text": "At the bottom of the store stands one sack of seed rice. The cook looks at the pot. {who}, who sows, looks at the cook.",
		"options": [{"label": "Keep it, and eat thin", "mood": ["Thin soup, and seed in the store", -9], "yoke": [["work", 0.7, 6]], "then": ["seedrice2", 5]}, {"label": "Into the pot", "gain": {"meals": 10}, "yoke": [["grow", 0.35, 10]]}, {"label": "Borrow from the village", "gain": {"rice": 14}, "then": ["seedrice3", 6]}]},
	"seedrice2": {"at": "due", "once": true, "omen": "The seed we saved is in the ground", "title": "What we did not eat", "text": "The seed has come up so thick that the frogs have to queue. There is more than the store will hold for long.",
		"options": [{"label": "Bring it all in", "gain": {"rice": 26}, "yoke": [["work", 0.75, 3]]}, {"label": "Half of it to the village", "gain": {"rice": 13}, "fame": 3, "virtue": 6}]},
	"seedrice3": {"at": "due", "once": true, "omen": "We owe the village rice", "title": "The village has come for its rice", "text": "The old headman has walked up by himself. He says there is no hurry. Then he sits down on the step, and does not get up again.",
		"options": [{"label": "Pay it back, and some over", "gain": {"rice": -20}, "fame": 2}, {"label": "Work it off in their fields", "yoke": [["work", 0.55, 6]]}, {"label": "Say we have none", "virtue": -8, "fame": -3, "yoke": [["raid", 1.45, 15]]}]},
	"pursued": {"at": "matter", "once": true, "day": 2, "beds": true, "season": 2, "title": "Blood on the stair", "text": "A stranger with a broken sword has fallen over our threshold. Torches are coming up the valley behind them. “Whatever they tell you,” the stranger says, “it was only half my fault.”",
		"options": [{"label": "Hide them", "recruit": true, "then": ["pursued2", 4]}, {"label": "Hand them over", "gain": {"spirit": 9}, "mood": ["We gave up someone who asked for help", -9], "virtue": -10, "then": ["pursued3", 8]}, {"label": "Out by the back path", "gain": {"herbs": -4}, "chance": 50, "win": {"virtue": 5, "then": ["pursued4", 7]}, "fail": {"hurt": 50, "mood": ["They searched every room", -6]}}]},
	"pursued2": {"at": "due", "once": true, "omen": "Somebody is still looking for the one we hid", "title": "The torches are back", "text": "This time there are more of them, and they are polite. They would like the name of everyone who came up our stair this month.",
		"options": [{"label": "Pay them to forget it", "gain": {"spirit": -10}}, {"label": "Let them come and ask at the gate", "yoke": [["raid", 1.5, 10]], "delay": -2, "loyal": 5}, {"label": "Swear there was nobody", "chance": 45, "win": {"mood": ["They believed us", 5]}, "fail": {"wreck": true, "fame": -3}}]},
	"pursued3": {"at": "due", "once": true, "omen": "The stranger we gave up had a family", "title": "Their sister is at the gate", "text": "She has the same face and an unbroken sword. She does not want to hear what we were paid. She wants to know who opened the door.",
		"options": [{"label": "“I gave the order”", "chance": 40, "win": {"virtue": 4, "loyal": 6}, "fail": {"hurt": 70, "loyal": 3}}, {"label": "Give her the money, and more", "gain": {"spirit": -14}}, {"label": "Shut the gate", "yoke": [["raid", 1.6, 18]]}]},
	"pursued4": {"at": "due", "once": true, "omen": "Somebody left by the back path", "title": "A parcel on the back path", "text": "No name, no letter. Inside lies half a broken sword, and beneath it something that was worth breaking it for.",
		"options": [{"label": "Keep it", "item": ["weapon", 2]}, {"label": "Sell it, no questions asked", "gain": {"spirit": 12}, "virtue": -3}]},
	"onebed": {"at": "matter", "once": true, "day": 3, "beds": true, "season": 1, "title": "Two at the gate, one mat", "text": "Two have come, and there is one mat left. One lights the lamp by looking at it, has walked out of two sects, and has already told us what is wrong with our roof. The other has swept the yard while we were talking.",
		"options": [{"label": "Keep the one with the gift", "recruit": "prodigy", "loyal": -5, "then": ["onebed2", 9]}, {"label": "Keep the one with the broom", "recruit": "plain", "loyal": 5, "yoke": [["work", 1.15, 12]], "then": ["onebed3", 9]}, {"label": "Neither, we are hungry enough", "gain": {"rice": -2}, "mood": ["We sent both away", -5]}]},
	"onebed2": {"at": "due", "once": true, "omen": "The one with the broom went somewhere else", "title": "The one with the broom", "text": "We hear they sweep for the bandits on the west road now. They know where our store is, because they swept there too.",
		"options": [{"label": "Ask them back, with a gift", "gain": {"rice": -10, "spirit": -4}, "yoke": [["work", 1.15, 15]]}, {"label": "Move the store tonight", "yoke": [["work", 0.65, 4]]}, {"label": "What can a broom do?", "chance": 40, "win": {"insight": 2}, "fail": {"gain": {"rice": -16, "herbs": -6}, "yoke": [["raid", 1.35, 12]]}}]},
	"onebed3": {"at": "due", "once": true, "sect": [-100, 100], "omen": "The gifted one found another gate", "title": "The one with the gift", "text": "The {sect} took them in, and they have gone up two steps already. {leader} sends thanks for our generosity. The letter is very well written.",
		"options": [{"label": "Congratulate them", "rel": 12, "loyal": -4}, {"label": "Ask for a price", "chance": 45, "win": {"gain": {"spirit": 12}, "rel": -4}, "fail": {"rel": -14}}, {"label": "Train harder than they do", "yoke": [["qi", 1.5, 8], ["work", 0.7, 8]]}]},
	"plague": {"at": "matter", "once": true, "day": 8, "title": "Fever in the valley", "text": "There is fever in the village. By evening they are standing at our gate with the children on their arms, and {who} already has a hand on the bar.",
		"options": [{"label": "Open the gate", "gain": {"herbs": -5, "rice": -6}, "hurt": 40, "yoke": [["work", 0.65, 8]], "virtue": 12, "fame": 4, "then": ["plague2", 8]}, {"label": "Lower medicine on a rope", "gain": {"herbs": -9}, "virtue": 3}, {"label": "Keep the bar down", "mood": ["We listened to them all night", -10], "virtue": -12, "then": ["plague3", 8]}]},
	"plague2": {"at": "due", "once": true, "omen": "The village has not forgotten the open gate", "title": "They have come to pay", "text": "The whole village stands in the yard with scythes and dumplings. They have heard that we are expecting trouble.",
		"options": [{"label": "Let them stand watch with us", "yoke": [["raid", 0.5, 21]]}, {"label": "Let them help in the fields", "yoke": [["work", 1.45, 12], ["grow", 1.5, 12]]}, {"label": "Only the dumplings", "gain": {"meals": 10}, "loyal": 5, "fame": 3}]},
	"plague3": {"at": "due", "once": true, "omen": "The village has not forgotten the closed gate", "title": "Nobody greets us any more", "text": "Eleven new graves by the road. When {who} went down for salt, every shutter closed. Only the raiders were told something: which of our walls is the low one.",
		"options": [{"label": "Kneel at the graves", "gain": {"rice": -12, "spirit": -4}, "virtue": 6, "mood": ["We knelt in the rain", -4]}, {"label": "Raise the low wall", "gain": {"stone": -20, "wood": -12}}, {"label": "Let them hate us", "yoke": [["raid", 1.6, 18]], "fame": -4}]},
	"loan": {"at": "matter", "once": true, "day": 5, "goal": 3, "sect": [-60, 60], "title": "Money without a string", "text": "A clerk of the {sect} has set a chest on our table. Twenty days ago {leader} would not have known our name. “No string,” says the clerk, and smooths out the paper with the string on it.",
		"options": [{"label": "Take the chest", "gain": {"spirit": 16}, "then": ["loan2", 9]}, {"label": "Pawn our labour instead", "gain": {"spirit": 8}, "yoke": [["work", 0.65, 9]]}, {"label": "Send the chest home", "rel": -10, "loyal": 4}]},
	"loan2": {"at": "due", "once": true, "sect": [-100, 100], "omen": "The {sect} will want its money back", "title": "The string", "text": "It is the same clerk with a different face. The {sect} asks for the chest back, and for the air that was in it.",
		"options": [{"label": "Pay", "gain": {"spirit": -17}}, {"label": "Let them take a building", "wreck": true, "mood": ["They carried off our own beams", -7]}, {"label": "What chest?", "rel": -30, "fame": -4, "raid": true}]},
	"traitor": {"at": "matter", "once": true, "day": 10, "two": true, "sect": [-100, 20], "title": "Our own map", "text": "A pedlar was carrying a drawing of our mountain, with every bed and every door. The hand is {who}'s. The buyer is the {sect}.",
		"options": [{"label": "Send {who} away tonight", "gone": true, "loyal": -3, "yoke": [["raid", 0.75, 15]]}, {"label": "Burn it, and say nothing", "chance": "loyal", "win": {"loyal1": 30, "yoke": [["raid", 0.65, 15]]}, "fail": {"betray": true}}, {"label": "Sell them a false one", "chance": 50, "win": {"yoke": [["raid", 0.35, 15]], "rel": -8}, "fail": {"yoke": [["raid", 1.7, 15]], "rel": -8}}]},
	"shortcut": {"at": "matter", "once": true, "day": 6, "goal": 4, "title": "The red pill", "text": "It was sewn into the lining of a coat we bought for winter. {who} knows what it is. It makes a year's work of one night, and nobody has ever written down what it makes of the next year.",
		"options": [{"label": "Let {who} swallow it", "leap": true, "demon": 40, "then": ["shortcut2", 7]}, {"label": "Sell it", "gain": {"spirit": 11}, "virtue": -8, "then": ["shortcut3", 10]}, {"label": "Into the fire with it", "mine": ["It was mine, and it burned", -14], "virtue": 4, "insight": 3}]},
	"shortcut2": {"at": "due", "once": true, "omen": "The red pill has not finished with whoever took it", "title": "The bill for one night", "text": "{who} does not sleep any more, and speaks to somebody behind us. The Qi is still there. So is something else.",
		"options": [{"label": "Bleed it out", "hurt": 75, "demon": -45, "gain": {"herbs": -6}}, {"label": "All of us sit with {who}", "yoke": [["work", 0.65, 8]], "demon": -30, "loyal1": 12}, {"label": "It will pass", "chance": 35, "win": {"qi": 25}, "fail": {"scar": "demon", "demon": 20}}]},
	"shortcut3": {"at": "due", "once": true, "omen": "Somebody bought the red pill", "title": "Whoever bought it", "text": "It was a boy from the ford, and he wanted to surprise his teacher. The teacher is standing in our yard now, with the empty box.",
		"options": [{"label": "Give back the money, and more", "gain": {"spirit": -15}, "virtue": 4}, {"label": "Stand still for the blow", "hurt": 65, "virtue": 6}, {"label": "“He bought it, we did not feed it to him”", "virtue": -8, "fame": -6, "yoke": [["raid", 1.45, 15]]}]},
	"ward": {"at": "matter", "once": true, "day": 14, "two": true, "sect": [-90, 25], "title": "A guest who may not leave", "text": "The {sect} offers peace, and wants something to hold on to: {who}, for a few years, with good food and a guard at the door. {leader} calls it a visit.",
		"options": [{"label": "Let {who} go", "depart": true, "rel": 25, "delay": 5, "loyal": -5}, {"label": "Offer stones instead", "gain": {"spirit": -13}, "rel": 10, "delay": 2}, {"label": "Nobody of ours", "rel": -20, "loyal": 7, "yoke": [["raid", 1.45, 15]]}]},
	"vein": {"at": "matter", "once": true, "day": 9, "goal": 4, "title": "The vein lies open", "text": "The rock behind the hall has split, and Qi is running out of it like water from a jar. One can drink. One can also drink too much.",
		"options": [{"label": "Drink while it flows", "yoke": [["qi", 2.2, 9]], "then": ["vein2", 6]}, {"label": "Lead it to the fields", "yoke": [["grow", 2.2, 14], ["qi", 0.75, 14]]}, {"label": "Close it with our own hands", "gain": {"stone": -14}, "hurt": 30, "insight": 5, "loyal": 3}]},
	"vein2": {"at": "due", "once": true, "omen": "The vein behind the hall is running low", "title": "The jar is empty", "text": "It stopped in the night, with a noise like somebody swallowing. The air in the hall tastes of nothing at all.",
		"options": [{"label": "Feed it spirit stones", "gain": {"spirit": -15}}, {"label": "Wait until it fills", "yoke": [["qi", 0.35, 14]]}, {"label": "Dig deeper", "chance": 40, "win": {"yoke": [["qi", 1.5, 14]]}, "fail": {"hurt": 60, "yoke": [["qi", 0.35, 14]]}}]},
	"tomb": {"at": "matter", "once": true, "day": 11, "title": "Somebody lives below us", "text": "The new post went into the ground and did not stop. Below lies a chamber, dry and swept, and on the lid it says: “Not yet.”",
		"options": [{"label": "Open it", "item": ["weapon", 2], "demon": 20, "then": ["tomb2", 7]}, {"label": "Close it with rites", "gain": {"rice": -8, "wood": -12}, "then": ["tomb3", 8]}, {"label": "Break the slabs for our walls", "gain": {"stone": 34}, "virtue": -7, "mood": ["Our walls are made of a grave", -8]}]},
	"tomb2": {"at": "due", "once": true, "omen": "What we took from the chamber belonged to somebody", "title": "“Yet”", "text": "The lid is standing open from the inside. Somebody very old is walking round the yard, looking for something with great patience.",
		"options": [{"label": "Offer spirit stones for it", "gain": {"spirit": -14}, "insight": 4}, {"label": "Fight for it", "storm": true, "fame": 4}, {"label": "Offer them a room of their own", "wreck": true, "yoke": [["raid", 0.55, 18]]}]},
	"tomb3": {"at": "due", "once": true, "omen": "Whoever sleeps below us has heard the rites", "title": "Good manners", "text": "{who} dreamt of an old host who poured tea and asked after our roof. In the morning there was something on the lid.",
		"options": [{"label": "Accept the book", "item": ["manual", 2]}, {"label": "Ask for a watchful eye instead", "yoke": [["raid", 0.55, 21]]}]},
	"water": {"at": "matter", "once": true, "day": 7, "goal": 2, "title": "One brook, two fields", "text": "It has not rained, and the brook has become thin. It reaches our terrace first and the village second. Since this morning somebody has been sitting down there, watching it.",
		"options": [{"label": "Our field first", "yoke": [["grow", 1.5, 10]], "virtue": -7, "then": ["water2", 6]}, {"label": "Share it", "yoke": [["grow", 0.5, 10]], "fame": 3, "virtue": 7}, {"label": "Dig a well for both", "gain": {"stone": -16}, "hurt": 35, "fame": 5, "yoke": [["work", 0.7, 6]]}]},
	"water2": {"at": "due", "once": true, "omen": "The village has counted every drop", "title": "Somebody has broken the dam", "text": "It happened at night, and everybody down there slept soundly, as they all say, one after another. Our terrace is a pond.",
		"options": [{"label": "Rebuild it, and share", "gain": {"stone": -10, "wood": -10}, "virtue": 4}, {"label": "Post guards at the brook", "yoke": [["work", 0.7, 10]], "mood": ["Night watch over a brook", -4]}, {"label": "Let them bring the harvest up", "gain": {"rice": 18}, "virtue": -10, "fame": -6, "yoke": [["raid", 1.35, 15]]}]},
	"orphan": {"at": "matter", "once": true, "day": 12, "beds": true, "title": "A knife too large", "text": "In the grass behind the tower {who} has found one of the raiders. They are barely grown, and the knife in their hand is too large. They say we killed their father, and it may even be true.",
		"options": [{"label": "They stay with us", "recruit": true, "mood": ["A raider's child at our table", -4], "then": ["orphan2", 10]}, {"label": "Pay the village to raise them", "gain": {"spirit": -6, "rice": -6}, "virtue": 5}, {"label": "Let them run", "yoke": [["raid", 1.35, 12]], "then": ["orphan3", 12]}]},
	"orphan2": {"at": "due", "once": true, "omen": "The raider's child still has the knife", "title": "The knife is gone from its nail", "text": "Everybody is asleep, except one. {who} is standing in the corridor, and at its other end stands the child.",
		"options": [{"label": "Speak to them", "chance": "heart", "win": {"loyal": 6, "learn": 8, "virtue": 5}, "fail": {"hurt": 80}}, {"label": "Take the knife from them", "hurt": 25, "mood": ["We lock the knives away now", -6]}, {"label": "Lead them down the stair", "gain": {"rice": -6}, "virtue": -5, "loyal": -3}]},
	"orphan3": {"at": "due", "once": true, "omen": "The one we let run is growing up", "title": "They have grown", "text": "A letter, stuck to the gate with a knife that fits the hand by now. It thanks us for the head start and gives a day.",
		"options": [{"label": "Meet them alone", "chance": 45, "win": {"fame": 5, "virtue": 5}, "fail": {"hurt": 80}}, {"label": "Be ready", "gain": {"wood": -16, "stone": -10}, "storm": true}, {"label": "Leave stones at the gate", "gain": {"spirit": -12}, "fame": -3}]},
	"asked": {"at": "matter", "once": true, "day": 13, "two": true, "title": "Lend me one of yours", "text": "An old hermit has watched {who} chop wood for two days without a word. Now he says: “Three years with me. After that you may have them back, if you still know them.”",
		"options": [{"label": "Let {who} go", "depart": true, "item": ["manual", 2]}, {"label": "Ask him to teach here", "gain": {"rice": -12, "herbs": -6}, "learn": 14, "yoke": [["work", 0.75, 8]]}, {"label": "We need every hand", "loyal1": -18, "mine": ["I was not asked", -12], "yoke": [["work", 1.15, 8]]}]},
	"nightfire": {"at": "matter", "once": true, "day": 9, "title": "Fire, and one row of buckets", "text": "The straw has caught, and there is one row of buckets. On the left is the store. On the right are the houses. {who} is shouting for a word from you.",
		"options": [{"label": "The store", "wreck": true, "mood": ["We watched our own roof burn", -6]}, {"label": "The houses", "gain": {"rice": -16, "herbs": -6, "wood": -14}, "yoke": [["work", 0.85, 4]]}, {"label": "Two rows, and run", "chance": 40, "win": {"hurt": 20, "loyal": 5}, "fail": {"wreck": true, "gain": {"rice": -12, "wood": -10}, "hurt": 40}}]},
	"theft": {"at": "matter", "once": true, "day": 6, "two": true, "goal": 3, "title": "For somebody ill", "text": "{who} has taken herbs from the store at night, and says so before anybody asks. They were for {other}, who coughs and had forbidden it.",
		"options": [{"label": "The rule holds for everybody", "hurt": 35, "loyal1": -16, "loyal": 4}, {"label": "Forget it, this once", "loyal1": 14, "loyal": -5, "then": ["theft2", 6]}, {"label": "Pay for it yourself", "gain": {"spirit": -5}, "mood": ["The master paid", 4]}]},
	"theft2": {"at": "due", "once": true, "omen": "Everybody knows that the store was opened once", "title": "Everybody has somebody ill", "text": "Seven jars are missing, and there are seven good reasons. {who} no longer looks at anybody.",
		"options": [{"label": "Count, lock and note it down", "yoke": [["work", 0.75, 8]], "mood": ["Even the tea is under lock", -5]}, {"label": "Write the loss off", "gain": {"herbs": -9, "rice": -9}, "loyal": 3}, {"label": "One of them has to go", "gone": true, "loyal": -4, "fame": 2}]},
	# --- at home ---
	"envoy": {"at": "home", "sect": [-14, 59], "guest": "Envoy", "goal": 3, "title": "A letter with a ribbon", "text": "An envoy of the {sect} bows exactly as low as manners require. {leader} would like to know what kind of neighbours we are.",
		"options": [{"label": "Pour the good tea", "gain": {"herbs": -3}, "rel": 12}, {"label": "Offer a trade of small gifts", "gain": {"wood": -12, "spirit": 3}, "rel": 4}, {"label": "Ask about the roads", "reveal": 2}]},
	"contest": {"at": "home", "sect": [-30, 100], "guest": "Challenger", "goal": 6, "title": "A friendly bout", "text": "A young fighter of the {sect} plants a wooden sword in our yard and asks for {who} by name.",
		"options": [{"label": "Let {who} answer", "chance": "one", "win": {"rel": 8, "mood": ["We won the bout", 8], "learn": 6}, "fail": {"rel": 3, "hurt": 25, "mine": ["Lost in front of everyone", -8]}}, {"label": "Offer a game of stones instead", "rel": 3, "insight": 2}, {"label": "Send them away", "rel": -8}]},
	"stolen": {"at": "home", "sect": [-60, 20], "goal": 5, "title": "The good teapot", "text": "The good teapot is gone. In its place is a paper token of the {sect}, folded into a very smug bird.",
		"options": [{"label": "Demand it back", "chance": 50, "win": {"gain": {"spirit": 6}, "rel": -3}, "fail": {"rel": -12}}, {"label": "Laugh, and send a cup to match", "rel": 10, "mood": ["The master has a sense of humour", 4]}, {"label": "Post a guard", "mood": ["Extra night watches", -4], "bond": 6}]},
	"aid": {"at": "home", "sect": [25, 100], "guest": "Messenger", "goal": 6, "title": "Fever on the road", "text": "The {sect} has a sickness in its halls. The messenger ran all night and will not sit down.",
		"options": [{"label": "Send herbs", "gain": {"herbs": -12}, "rel": 18, "mood": ["We sent help", 6]}, {"label": "Send a mending pill", "pill": {"heal": -1}, "rel": 14}, {"label": "Close the gate until it passes", "rel": -14}]},
	"ultimatum": {"at": "home", "sect": [-100, -30], "guest": "Herald", "goal": 6, "title": "Three days", "text": "The herald of the {sect} reads from a scroll without looking up. Spirit stones, or steel.",
		"options": [{"label": "Pay", "gain": {"spirit": -10}, "rel": 14}, {"label": "Offer a duel for the matter", "chance": "one", "win": {"rel": 16, "power": -8, "mood": ["We faced them down", 10]}, "fail": {"hurt": 50, "rel": -4}}, {"label": "Tear up the scroll", "rel": -10, "raid": true, "mood": ["The master did not bow", 8]}]},
	"defector": {"at": "home", "sect": [-100, 10], "goal": 4, "beds": true, "title": "Someone in the woodpile", "text": "A runaway from the {sect} is hiding behind our timber. They have a bruise, a knife, and nowhere else to go.",
		"options": [{"label": "Hide them", "recruit": true, "rel": -14}, {"label": "Send them home with a letter", "rel": 8, "mood": ["We sent them back", -7]}, {"label": "Give food and look away", "gain": {"rice": -4}, "mood": ["We were kind", 3]}]},
	"wedding": {"at": "home", "sect": [25, 100], "goal": 5, "title": "Red paper", "text": "An invitation from the {sect}: two elders are marrying after eighty years of arguing. Guests bring rice and patience.",
		"options": [{"label": "Everyone goes", "gain": {"rice": -8}, "rel": 12, "mood": ["The wedding feast", 10]}, {"label": "Send a poem", "rel": 4}, {"label": "Send regrets", "rel": -5}]},
	"mapseller": {"at": "home", "guest": "Map seller", "goal": 3, "title": "Roads for sale", "text": "The map seller insists that every one of these places is real, and that most of them are safe.",
		"options": [{"label": "Buy the large map", "gain": {"spirit": -4}, "reveal": 4}, {"label": "Trade rice for a small one", "gain": {"rice": -6}, "reveal": 2}, {"label": "Tell them a story instead", "chance": 50, "win": {"reveal": 2}, "fail": {"mood": ["The map seller yawned", -1]}}]},
	"storyteller": {"at": "home", "guest": "Storyteller", "goal": 2, "title": "One night only", "text": "A storyteller with a drum asks for supper and a corner by the stove.",
		"options": [{"label": "Feed them well", "gain": {"rice": -4}, "mood": ["A night of stories", 9]}, {"label": "Ask for the old songs", "insight": 4}, {"label": "We rise early here", "mood": ["No stories tonight", -3]}]},
	"nightmare": {"at": "home", "goal": 4, "title": "The same dream", "text": "{who} has dreamt of the same locked door for six nights. This morning there was a key in their hand.",
		"options": [{"label": "Guard their sleep tonight", "mine": ["Someone kept watch", 8], "bond": 10}, {"label": "Let them open the door", "chance": 55, "win": {"learn": 24}, "fail": {"scar": "demon"}}, {"label": "Throw the key in the lake", "mine": ["The door is gone", -3]}]},
	"rivals": {"at": "home", "two": true, "goal": 4, "title": "A line on the training ground", "text": "{who} and {other} have drawn a line in the sand and agreed that only one of them can be right.",
		"options": [{"label": "Let them fight it out", "bond": 14, "hurt": 20}, {"label": "Send them to gather stone together", "gain": {"stone": 10}, "bond": 6}, {"label": "Rub out the line and walk off", "chance": 50, "win": {"bond": 18}, "fail": {"bond": -16}}]},
	"egg": {"at": "home", "goal": 5, "title": "Something warm", "text": "{who} found a warm speckled egg under the eaves and has not put it down since.",
		"options": [{"label": "Keep it by the stove", "chance": 60, "win": {"mood": ["A crane chick lives here now", 12]}, "fail": {"mood": ["The egg never hatched", -4]}}, {"label": "Return it to the cliffs", "qi": 12}, {"label": "Trade it", "gain": {"spirit": 5}, "mine": ["They sold my egg", -8]}]},
	"moon": {"at": "home", "goal": 4, "title": "A moon too large", "text": "Tonight the moon fills half the sky. Qi pools in the courtyards like water.",
		"options": [{"label": "Meditate until dawn", "qi": 30}, {"label": "Put out food and wine", "gain": {"rice": -6}, "mood": ["The great moon", 12]}, {"label": "Read by its light", "insight": 5}]},
	"founder": {"at": "home", "goal": 8, "once": true, "title": "Under the oldest stone", "text": "Digging a drain, {who} struck a sealed box. The name on the lid is the name of this mountain, spelled by someone who loved it.",
		"options": [{"label": "Open it together", "relic": true, "mood": ["We found the founder's box", 8]}, {"label": "Bury it again with honours", "insight": 10, "qi": 20}]},
	"smith": {"at": "home", "guest": "Wandering smith", "goal": 6, "title": "A smith without a forge", "text": "The smith has one arm, one hammer, and one very good sword left to sell. They would rather it went to someone who will use it.",
		"options": [{"label": "Buy the sword", "gain": {"spirit": -9}, "item": ["weapon", 2]}, {"label": "Trade ore for lessons", "gain": {"ore": -4}, "mood": ["The smith sang while working", 5], "insight": 3}, {"label": "Offer supper only", "gain": {"rice": -3}, "mood": ["Good company at supper", 3]}]},
	"bookseller": {"at": "home", "guest": "Book peddler", "goal": 8, "title": "Slightly burnt", "text": "The peddler's cart smells of smoke. Every book on it is, they swear, the only copy left.",
		"options": [{"label": "Buy the one tied with red string", "gain": {"spirit": -8}, "item": ["manual", 2]}, {"label": "Buy the one with no cover", "gain": {"spirit": -3}, "item": ["manual", 0]}, {"label": "Read standing up until asked to stop", "insight": 3}]},
	"cub": {"at": "home", "goal": 6, "title": "Teeth, mostly", "text": "Something small and furious has eaten a sandal and fallen asleep in {who}'s hat.",
		"options": [{"label": "Let {who} keep it", "beast": 0, "mine": ["Something small trusts me", 8]}, {"label": "Carry it back to its mother", "mood": ["We did right by a small thing", 4], "insight": 3}]},
	"prodigy": {"at": "home", "goal": 7, "beds": true, "once": true, "title": "The one who counted the steps", "text": "A young stranger has climbed the mountain, bowed, and corrected the Qi diagram over our gate. It was wrong. It has been wrong for years.",
		"options": [{"label": "Take them in at once", "recruit": "prodigy"}, {"label": "Take them in, and hide it from the others", "recruit": "prodigy", "mood": ["The new one gets special treatment", -5]}, {"label": "Fix the diagram and say goodbye", "insight": 8}]},
	"festival": {"at": "home", "goal": 5, "title": "Lantern night", "text": "Someone has hung a lantern in every tree. Nobody admits it, and three people have paper cuts.",
		"options": [{"label": "A feast", "gain": {"rice": -10}, "mood": ["Lantern night", 14], "loyal": 4}, {"label": "One hour, then bed", "mood": ["One hour of lanterns", 5]}, {"label": "Take them down before they burn something", "gain": {"wood": 6}, "mood": ["The lanterns came down", -6]}]},
	"wages": {"at": "home", "goal": 6, "title": "A question about money", "text": "{who} has been chosen by the others to ask, very politely, where all the spirit stones go.",
		"options": [{"label": "Share out six stones", "gain": {"spirit": -6}, "loyal": 9, "mood": ["The master shares", 6]}, {"label": "Show them the accounts", "chance": 60, "win": {"loyal": 5}, "fail": {"loyal": -4}}, {"label": "Into the roof over your heads", "loyal": -5}]},
	"swordgrave": {"at": "home", "goal": 9, "once": true, "title": "Where swords are buried", "text": "After the rain, forty hilts stand out of the hillside like grass. {who} says one of them is humming.",
		"options": [{"label": "Let {who} draw it", "chance": "heart", "win": {"item": ["weapon", 3]}, "fail": {"demon": 35, "hurt": 25}}, {"label": "Leave them to sleep", "insight": 6, "loyal": 2}]},
	"rumour": {"at": "home", "goal": 5, "two": true, "title": "What was said at the well", "text": "Someone has been saying that {who} sold sect secrets for a pair of boots. {other} is wearing new boots.",
		"options": [{"label": "Defend {who} in front of everyone", "bond": 6, "mine": ["The master stood up for me", 10]}, {"label": "Find out who began it", "chance": 55, "win": {"mood": ["The liar apologised", 6], "loyal": 4}, "fail": {"mood": ["Everyone suspects everyone", -7]}}, {"label": "Ignore it", "bond": -12}]},
	"oldmaster": {"at": "home", "goal": 8, "once": true, "guest": "Old cultivator", "title": "Too old to climb twice", "text": "A cultivator older than our tallest pine wants to leave something behind, and does not much mind to whom.",
		"options": [{"label": "Ask for their art", "item": ["manual", 3], "mood": ["We buried a stranger with honours", -3]}, {"label": "Ask for their stories", "insight": 14}, {"label": "Ask them to stay for tea", "qi": 40, "loyal": 3}]},
	"kneeling": {"at": "home", "goal": 4, "beds": true, "unsure": 0.45, "title": "Three days on the lowest step", "text": "{newcomer} has knelt at the gate for three days and refuses water. The guards say genius. The cook says stubborn.",
		"options": [{"label": "Bring them in out of the weather", "recruit": true}, {"label": "Ask them why, and listen", "chance": 60, "win": {"recruit": true, "insight": 4}, "fail": {"mood": ["They left without a word", -3]}}, {"label": "Send them down with a blanket", "gain": {"rice": -2}, "mood": ["We were kind", 3]}]},
	"unwanted": {"at": "home", "goal": 5, "beds": true, "sect": [-100, 100], "unsure": 0.5, "title": "Turned away twice", "text": "{newcomer} was refused by the {sect} last spring, for answering a question before it was asked. They would like to answer some of ours.",
		"options": [{"label": "Take them in", "recruit": true, "rel": -4}, {"label": "Write to the {sect} first", "rel": 6}, {"label": "Once a year means once a year", "mood": ["Rules are rules", 1]}]},
	"bought": {"at": "home", "goal": 6, "beds": true, "unsure": 0.12, "title": "A father with a heavy purse", "text": "A silk merchant wants a place on the mountain for {newcomer}, and has already put the money on the table. {newcomer} is looking at the ceiling.",
		"options": [{"label": "Take both", "recruit": true, "gain": {"spirit": 14}, "loyal": -3}, {"label": "Take {newcomer}, return the purse", "recruit": true, "mood": ["The master cannot be bought", 6]}, {"label": "Neither", "mood": ["The master cannot be bought", 4]}]},
	# --- called for by what happens between people ---
	"courting": {"at": "called", "title": "Two cups, one tray", "text": "{who} and {other} have asked to see you together. They have rehearsed this. They have both forgotten the words.",
		"options": [{"label": "Give your blessing", "wed": true}, {"label": "Ask them to wait a season", "pair": ["The master asked us to wait", -6]}, {"label": "Forbid it", "pair": ["The master forbade it", -14], "loyal2": -14}]},
	"protege": {"at": "called", "unsure": 0.75, "title": "Not alone", "text": "{who} went away with an empty bag and came back with {newcomer}, who has eaten nothing but questions for four days. {who} would like to teach them.",
		"options": [{"label": "Let {who} take them as a student", "recruit": true, "student": true, "loyal1": 10}, {"label": "Take them in, but choose their teacher later", "recruit": true, "loyal1": -4}, {"label": "We are not an inn", "loyal1": -12, "mine": ["The master sent my student away", -10]}]},
	"stray": {"at": "called", "two": true, "title": "Two shadows on the drying floor", "text": "{who} is married, and not to {other}. Half the kitchen knows. The other half is pretending very hard.",
		"options": [{"label": "Say nothing", "demon": 12, "pair": ["A secret everyone keeps", -4]}, {"label": "Tell {who} to choose", "chance": 50, "win": {"bond": -40, "mine": ["I went home", -4]}, "fail": {"part": true, "bond": 15}}, {"label": "It is a free world", "part": true, "bond": 10, "pair": ["Nobody stopped us", 8]}]},
	"demon": {"at": "called", "title": "The voice under the voice", "text": "{who} has locked the door of the meditation hall. The one speaking inside sounds like them, and is not.",
		"options": [{"label": "Break the door and sit beside them", "chance": "heart", "win": {"demon": -70, "learn": 14, "mine": ["The master came through the door", 10]}, "fail": {"demon": -30, "scar": "demon"}}, {"label": "Burn herbs until it sleeps", "gain": {"herbs": -10}, "demon": -45}, {"label": "Let {who} win this alone", "chance": "alone", "win": {"demon": -100, "learn": 30, "mine": ["I beat it myself", 14]}, "fail": {"scar": "meridian", "hurt": 60, "demon": -20}}]},
	"feudduel": {"at": "called", "two": true, "title": "Dawn, behind the kitchen", "text": "{who} has sent {other} a formal letter. It is four words long, and one of them is \"dawn\".",
		"options": [{"label": "Let them settle it", "duel": "blood"}, {"label": "Wooden swords, and you hold the towel", "duel": "wood", "bond": 26}, {"label": "Stand between them", "chance": 50, "win": {"bond": 50}, "fail": {"loyal2": -8, "bond": -8}}]},
	"race_dawn": {"at": "called", "two": true, "title": "Who was up first", "text": "{who} has been in the yard before dawn all week, because {other} was there before dawn the week before. Nobody has told either of them to. Both look dreadful, and neither has ever been better.",
		"options": [{"label": "Tell both that you have seen it", "race": 1, "pair": ["The master noticed us both", 6]}, {"label": "Hang up a board and keep count", "race": -1, "learn": 6, "pair": ["Our names on one board", 4]}, {"label": "Let them be", "race": 0}]},
	"race_strap": {"at": "called", "two": true, "title": "A strap, cut halfway", "text": "{other} fell in front of everyone when a strap gave way. It had been cut halfway through, and neatly. {who} is standing a little too far away, and has not laughed.",
		"options": [{"label": "Ask {who} to their face", "chance": "loyal", "win": {"race": 2, "loyal1": 4}, "fail": {"race": -2, "loyal1": -6}}, {"label": "Have them sew it together, one needle for two", "race": 1, "pair": ["One needle for two", -3]}, {"label": "Straps break", "race": -2, "demon": 8}]},
	"race_ahead": {"at": "called", "two": true, "title": "Ahead by a breath", "text": "{who} got there first. There was cheering. {other} cheered as well, and has not been seen since breakfast.",
		"options": [{"label": "Send {who} to look for them", "race": 2, "mine": ["I found them by the water, and stayed", 4]}, {"label": "Take {other} a bowl yourself, and say nothing", "race": 1, "gain": {"meals": -2}, "pair": ["The master sat down with us", 3]}, {"label": "Tell them that second is a place too", "race": -2, "learn": 8}]},
	"race_praise": {"at": "called", "two": true, "title": "The wrong name", "text": "A visitor praised {who} at length for something that {other} did. {who} did not correct them. {other} is waiting to see how long that goes on.",
		"options": [{"label": "Put it right, in front of everyone", "race": -1, "pair": ["It was said aloud whose work it was", 2], "fame": 1}, {"label": "Leave it to {who} to put right", "chance": "alone", "win": {"race": 3, "mine": ["I said whose work it was", 6]}, "fail": {"race": -2}}, {"label": "Praise them both for it", "race": 1}]},
	"race_bowl": {"at": "called", "two": true, "title": "One bowl, two spoons", "text": "There was one helping left, and {who} and {other} have been looking at it across the table for as long as it takes to burn a stick of incense. It is cold by now. That is no longer what it is about.",
		"options": [{"label": "Give each of them a spoon", "race": 2, "pair": ["It was cold, and very good", 4]}, {"label": "Whoever holds the plank longest gets it", "race": -1, "qi": 10}, {"label": "Eat it yourself", "race": 1, "pair": ["The master ate it", -4]}]},
	"race_last": {"at": "called", "two": true, "title": "Once and for all", "text": "{who} and {other} are at the door, washed and combed. They have agreed on something for the first time in weeks: you are to say how this ends.",
		"options": [{"label": "A bout in the yard, with wooden swords", "duel": "wood", "race": -1, "settle": true}, {"label": "Over the pass and back, tied to one rope", "chance": 62, "win": {"race": 3, "settle": true}, "fail": {"race": -3, "hurt": 25, "settle": true}}, {"label": "You are both right. Go to bed", "race": 0, "pair": ["Nobody won", -2], "settle": true}]},
	"wander": {"at": "called", "sect": [-100, 59], "title": "Shoes by the door", "text": "{who} has mended their travelling shoes three times this week. They would like to see what is on the other side of the pass, for a few years, and have been practising how to say it.",
		"options": [{"label": "Bless the road and pack them lunch", "gain": {"rice": -4}, "depart": 1}, {"label": "Give them stones for the way", "gain": {"spirit": -6}, "depart": 1, "loyal": 2}, {"label": "Tell them to stay", "chance": "loyal", "win": {"loyal1": -6, "mine": ["The master said no", -9]}, "fail": {"betray": true}}]},
	"ashes": {"at": "called", "title": "What was left over", "text": "{newcomer} is the last of the {was}, as far as anyone knows. They have the great bell's clapper in a sack, and will not say why.",
		"options": [{"label": "Give them a bed and a hook for the sack", "recruit": true, "mood": ["We took in the last of them", 4]}, {"label": "Buy the clapper and wish them well", "gain": {"spirit": -3, "ore": 9}}, {"label": "Ask what their masters knew", "insight": 7}]},
	"skyletter": {"at": "called", "title": "A letter folded out of cloud", "text": "It came down the chimney and did not burn. {above} writes that the food is dull, the company is worse, and that there is a parcel.",
		"options": [{"label": "Unwrap the manual", "item": ["manual", 3]}, {"label": "Unwrap the pills", "pill": {"renewal": 2, "thunder": 1}}, {"label": "Read the letter aloud at supper", "mood": ["A letter from above", 14], "loyal": 4}]},
	"skyrain": {"at": "called", "title": "Rain that falls upwards", "text": "For an hour the rain over our roofs has been going the wrong way. The old ones say {above} used to do that with soup.",
		"options": [{"label": "Sit under it", "qi": 45}, {"label": "Catch it in every pot", "gain": {"herbs": 18, "spirit": 8}}, {"label": "Follow where it goes", "insight": 12}]},
	"skyteacher": {"at": "called", "title": "One hour", "text": "{above} is sitting on the altar steps, slightly see-through, and has one hour before anyone up there notices.",
		"options": [{"label": "Give the hour to {who}", "learn": 40, "mine": ["An hour with an immortal", 12]}, {"label": "Give everyone a minute", "insight": 9, "mood": ["We saw them again", 8]}, {"label": "Pour tea, and ask how it is", "loyal": 7}]},
	"skyhound": {"at": "called", "title": "Something followed them down", "text": "{above} left a gate open behind them. What came through it has been sniffing at our walls since midnight, and it is the size of the kitchen.",
		"options": [{"label": "Get ready", "storm": true}, {"label": "Leave meat and stones by the pass", "gain": {"spirit": -14, "rice": -10}}, {"label": "Let {who} try to lead it away", "chance": "alone", "win": {"mine": ["I walked it to the pass", 14], "learn": 15}, "fail": {"hurt": 60, "storm": true}}]},
	"skytax": {"at": "called", "title": "An account, overdue", "text": "A clerk with no shadow unrolls a bill. {above} has been drinking on credit in a place where credit is measured in mountains.",
		"options": [{"label": "Pay it", "gain": {"spirit": -22}}, {"label": "Let {who} argue every line", "chance": "heart", "win": {"gain": {"spirit": 6}, "learn": 10}, "fail": {"gain": {"spirit": -10}, "mood": ["The clerk laughed at us", -5]}}, {"label": "Show the clerk the door", "storm": true, "mood": ["The master did not bow to heaven", 8]}]},
	"skyrival": {"at": "called", "sect": [-100, 100], "title": "Word gets about", "text": "{above} has been telling people up there that this is the finest mountain in the world. People down here have heard it too, and the {sect} takes it badly.",
		"options": [{"label": "Say it was a joke", "gain": {"spirit": -6}, "rel": -2}, {"label": "Say it is true", "rel": -16, "mood": ["The finest mountain in the world", 9]}, {"label": "Invite them to come and see", "gain": {"rice": -12}, "rel": 8}]},
	"skyfall": {"at": "called", "title": "It was not a star", "text": "There is a hole in the herb garden, and {above} is in it. They came back the short way. They remember all of us, and very little of the rest.",
		"options": [{"label": "Carry them inside", "recruit": true, "mood": ["They came back to us", 10]}, {"label": "Mend them, and send them to the capital's doctors", "gain": {"spirit": -8}, "insight": 10}]},
	"peakasks": {"at": "called", "title": "A letter from {house}", "text": "{who} writes that all is well, twice, and then that the roof is off, the rice is low and the well has a goose in it.",
		"options": [{"label": "Send what they need", "gain": {"rice": -18, "wood": -12}, "house": 16}, {"label": "Send advice about the goose", "house": 2, "insight": 2}, {"label": "Tell them to manage", "house": -14}]},
	"peakproud": {"at": "called", "title": "A letter from {house}", "text": "{who} writes that their youngest beat a travelling swordsman with a broom. There is a drawing. The swordsman looks surprised.",
		"options": [{"label": "Read it out at supper", "mood": ["News from the daughter house", 8], "house": 8}, {"label": "Ask for the broom", "gain": {"spirit": 6}, "house": -4}, {"label": "Send the youngest a better broom", "gain": {"spirit": -5}, "house": 16}]},
	"peakquarrel": {"at": "called", "title": "Whose rule is it", "text": "{house} rises an hour later than we do, and has written it on the wall. Some here call it disrespect. {who} calls it sleep.",
		"options": [{"label": "Let them keep their hour", "house": 14, "mood": ["They sleep later than we do", -4]}, {"label": "One house, one bell", "house": -16, "loyal": 3}, {"label": "Move our own bell instead", "house": 8, "mood": ["An extra hour of sleep", 7], "insight": -3}]},
	"peakwell": {"at": "called", "title": "What the well-diggers found", "text": "{who} writes that they went looking for water under {house} and found a door. It is warm to the touch, and somebody has been oiling the hinges.",
		"options": [{"label": "Open it, all of them together", "chance": "heart", "win": {"relic": true, "house": 6}, "fail": {"house": -8, "insight": 6}}, {"label": "Brick it up and dig somewhere else", "gain": {"stone": -10}, "house": 6}, {"label": "Copy what is written on it", "insight": 9}]},
	"peakguest": {"at": "called", "title": "A guest who will not leave", "text": "A stranger has been sleeping in the stable at {house} since the new moon. {who} says they mend everything they touch, and answer every question with a proverb.",
		"options": [{"label": "Let them stay", "house": 10, "gain": {"rice": -6}}, {"label": "Ask them to come to us instead", "recruit": true, "house": -8}, {"label": "Collect the proverbs", "insight": 6, "house": 3}]},
	"peakharvest": {"at": "called", "title": "Too much of everything", "text": "{house} has had the best autumn anyone remembers, at whatever time of year this is. {who} asks where to put it all.",
		"options": [{"label": "Bring it here", "gain": {"rice": 26, "herbs": 8}, "house": -6}, {"label": "Share it with the villages", "house": 12, "mood": ["We fed half the valley", 5]}, {"label": "Hold a feast there, for both houses", "mood": ["We ate at the other house", 11], "house": 14, "gain": {"spirit": -5}}]},
	"peakghost": {"at": "called", "title": "Footsteps on the upper floor", "text": "{who} would like it noted that {house} has no upper floor. They would also like somebody to come and look.",
		"options": [{"label": "Send talismans and a kind letter", "gain": {"spirit": -6}, "house": 12}, {"label": "Tell them to set out a second bowl", "chance": 60, "win": {"house": 10, "insight": 7}, "fail": {"house": -10}}, {"label": "Tell them to build the upper floor", "gain": {"wood": -20}, "house": 18}]},
	"peakcook": {"at": "called", "title": "The matter of the cook", "text": "The cook at {house} is better than ours. This has become known. Two of our people have asked to be sent there, for reasons of cultivation.",
		"options": [{"label": "Borrow the cook for a week", "mood": ["The other cook was here", 12], "house": -9}, {"label": "Send our cook to learn", "house": 8, "insight": 3}, {"label": "Forbid all discussion of dumplings", "mood": ["We may not speak of dumplings", -4], "loyal": 2}]},
	"peaksuitor": {"at": "called", "sect": [-100, 100], "title": "Someone else has written to them", "text": "The {sect} has sent {house} a banner, a very good horse, and a letter that calls {who} \"master\" three times.",
		"options": [{"label": "Send a better horse", "gain": {"spirit": -12}, "house": 18}, {"label": "Trust them to answer it", "chance": "loyal", "win": {"house": 20, "loyal": 3}, "fail": {"house": -16}}, {"label": "Answer the {sect} yourself", "rel": -12, "house": 5}]},
	"peaksplit": {"at": "called", "title": "The knot", "text": "{who} has come in person, in new robes of a colour that is not ours. They have not sat down. {house} would like to be called something else.",
		"options": [{"label": "Tie the new sash yourself", "partways": 1, "mood": ["We let them go well", 6]}, {"label": "Forbid it", "chance": "loyal", "win": {"house": 30}, "fail": {"partways": -1, "loyal": -3}}, {"label": "Ask for one more year, and send gifts", "gain": {"spirit": -15, "rice": -15}, "house": 34}]},
	# Those our scouts found (see Renown.look): the gifted can choose, and each of them wants something.
	"talent_mother": {"at": "called", "ask": true, "title": "Behind the sickroom", "text": "{newcomer} splits wood behind the house, and every log falls open before the axe touches it. Their mother coughs indoors. “I am not going anywhere,” they tell {who}, and split the next one.",
		"options": [{"label": "Heal their mother first", "gain": {"herbs": -14}, "virtue": 5, "recruit": true}, {"label": "Talk them round", "chance": "talk", "win": {"recruit": true, "mine": ["I talked somebody away from a sickbed", -6]}, "fail": {"virtue": -2}}, {"label": "Leave herbs, and say goodbye", "gain": {"herbs": -5}, "virtue": 6}]},
	"talent_price": {"at": "called", "ask": true, "title": "Three offers on the table", "text": "Two sects have been here before us. Their gifts are standing on the table, and {newcomer}'s father has put a third stool out for ours. {newcomer} makes the tea boil by looking at it.",
		"options": [{"label": "Put more on the table", "gain": {"spirit": -14}, "recruit": true}, {"label": "Ask {newcomer} what they want", "chance": "talk", "win": {"recruit": true}, "fail": {"mine": ["Shown the door by somebody's father", -6]}}, {"label": "Drink the tea and go", "insight": 3}]},
	"talent_duel": {"at": "called", "ask": true, "title": "Only somebody better", "text": "{newcomer} has beaten everybody in three villages and is bored. They throw {who} a stick. “If you win, I carry your bag. If I win, you carry mine.”",
		"options": [{"label": "Pick up the stick", "chance": "fight", "win": {"recruit": true, "fame": 2}, "fail": {"hurt": 40, "fame": -1}}, {"label": "Offer them a real sword instead", "gain": {"spirit": -8, "ore": -10}, "recruit": true}, {"label": "Carry the bag for a mile", "learn": 5}]},
	"talent_refused": {"at": "called", "ask": true, "title": "Sent home after three years", "text": "The {sect} kept {newcomer} for three years and then sent them home. Slow, says the letter, and no root worth naming. Every evening they still practise the only form they were taught. {who} has been watching for an hour, and cannot say what is wrong with it. Or right.",
		"options": [{"label": "Take them along", "recruit": true, "late": true}, {"label": "Show them where the foot goes", "mine": ["Somebody listened", 6], "learn": 3, "virtue": 2}, {"label": "The letter will be right", "mine": ["I keep thinking about that form", -3]}]},
	"talent_name": {"at": "called", "ask": true, "title": "And who are you?", "text": "{newcomer} has a list of sects, in order of fame, and reads it twice. We are not on it. “How do you spell that?”",
		"options": [{"label": "Tell them who we are", "chance": "name", "win": {"recruit": true}, "fail": {"mine": ["Not even on the list", -7]}}, {"label": "Pay for a whole year in advance", "gain": {"spirit": -16}, "recruit": true}, {"label": "Write us in at the bottom", "mine": ["We are on the list now", 4]}]},
	"talent_healer": {"at": "called", "ask": true, "title": "The only healer for miles", "text": "People stand in line in front of {newcomer}'s door, and leave upright. There is no other healer within two days of here. {newcomer} looks at the road over their heads.",
		"options": [{"label": "Take them, and leave our medicine here", "gain": {"herbs": -16}, "recruit": true, "virtue": 3}, {"label": "Take them, and do not look round", "recruit": true, "virtue": -10}, {"label": "They belong here", "virtue": 5, "fame": 2}]},
	"poach": {"at": "called", "title": "A letter that was not for you", "text": "The {sect} has written to {who}. Better rice, a private hall, and a master who remembers names.",
		"options": [{"label": "Match the offer", "gain": {"spirit": -7}, "mine": ["The master fought for me", 8], "loyal1": 16}, {"label": "Tell them what they mean to this place", "chance": "loyal", "win": {"loyal1": 26, "mine": ["The master knew my name after all", 12]}, "fail": {"betray": true}}, {"label": "Let them go with a blessing", "release": true, "rel": 14}]},
	"callarms": {"at": "called", "guest": "War messenger", "title": "Ash on the messenger's boots", "text": "The {sect} is at war with the {foe}, and asks which side of the road we are standing on.",
		"options": [{"label": "Send spirit stones and medicine", "gain": {"spirit": -6, "herbs": -6}, "rel": 20, "foe": -14, "power": 8}, {"label": "Warn the {foe} instead", "rel": -24, "foe": 18}, {"label": "The middle of it", "rel": -5}]},
	# --- on the road ---
	"peddlergrave": {"at": "road", "title": "A cart on its side", "text": "Bandits have been here, and will be back for the rest. Under the cart, something is still wrapped in good cloth.",
		"options": [{"label": "Wait for the bandits", "chance": "party", "win": {"item": ["armor", 1], "gain": {"spirit": 5}}, "fail": {"hurt": 40}}, {"label": "Take what is there and go", "gain": {"spirit": 2, "hide": 2}}, {"label": "Bury the driver", "insight": 5}]},
	"chessplayer": {"at": "road", "title": "The board in the snow", "text": "An old player sits at a stone board with all the pieces but one. They have been waiting, they say, for someone who plays badly but honestly.",
		"options": [{"label": "Let {who} play", "chance": "heart", "win": {"learn": 16, "item": ["manual", 1]}, "fail": {"learn": 6, "lose_day": 1}}, {"label": "Walk on", "qi": 10}]},
	"ford": {"at": "road", "title": "High water", "text": "The river has eaten the bridge. {who} looks at the rope, and then at the others.",
		"options": [{"label": "Cross by rope", "chance": 70, "win": {"bond": 8}, "fail": {"hurt": 25}}, {"label": "Wait for the water to drop", "lose_day": 1}]},
	"bandits": {"at": "road", "title": "A toll, apparently", "text": "Six men with one good sword between them explain that this is a private road.",
		"options": [{"label": "Teach them manners", "chance": "party", "win": {"gain": {"spirit": 3}, "learn": 4}, "fail": {"hurt": 35}}, {"label": "Go round through the bog", "lose_day": 1, "mine": ["Lost a boot in the bog", -3]}]},
	"pilgrim": {"at": "road", "title": "An old pilgrim", "text": "An old pilgrim shares the fire and most of your supper, and asks what you are looking for.",
		"options": [{"label": "The Way", "insight": 6}, {"label": "Somewhere new", "reveal": 2}, {"label": "Supper", "mine": ["The pilgrim laughed", 5], "bond": 5}]},
	"inn": {"at": "road", "title": "One room left", "text": "The inn has one room, four thin blankets and a stove with opinions. The innkeeper would trade a bed for a day of chopping.",
		"options": [{"label": "Chop the wood", "lose_day": 1, "gain": {"rice": 14}, "bond": 6}, {"label": "Pay and sleep", "gain": {"spirit": -1}, "mine": ["A real bed", 9]}, {"label": "Sleep in the stable", "learn": 3, "bond": 3}]},
	"bell": {"at": "road", "title": "A bell in the fog", "text": "Fog to the knees, then to the chin. Somewhere on the left a bell is ringing, slowly, the way one calls cattle, or people.",
		"options": [{"label": "Follow the bell", "chance": 60, "win": {"insight": 8, "gain": {"spirit": 3}}, "fail": {"hurt": 20, "lose_day": 1}}, {"label": "Sit still until it lifts", "lose_day": 1, "qi": 15}, {"label": "Sing louder than it", "mine": ["We sang all night", 5], "bond": 5}]},
	"oxcart": {"at": "road", "title": "The stubborn ox", "text": "A family stands around an ox that has sat down in the middle of the road and will not discuss it.",
		"options": [{"label": "Pull the cart yourselves", "gain": {"rice": 12}, "hurt": 8}, {"label": "Let {who} talk to the ox", "chance": "heart", "win": {"learn": 8, "gain": {"rice": 12}}, "fail": {"mine": ["The ox won", -4]}}, {"label": "Walk round", "qi": 5}]},
	"swordtree": {"at": "road", "title": "A sword in a pine", "text": "Someone drove a sword into a pine so long ago that the bark has closed round it. Only the grip shows, worn by a hundred hopeful hands.",
		"options": [{"label": "Pull", "chance": 25, "win": {"item": ["weapon", 2]}, "fail": {"mine": ["The tree kept it", -3]}}, {"label": "Study how it was thrown", "learn": 9}, {"label": "Tie a ribbon like the others", "mood": ["A wish on a pine", 3]}]},
	"funeral": {"at": "road", "title": "White flags", "text": "A funeral is coming the other way on a path wide enough for one. The drummer looks at your robes and stops drumming.",
		"options": [{"label": "Step into the field and bow", "insight": 5, "mine": ["They bowed back", 4]}, {"label": "Offer a prayer", "gain": {"herbs": -3}, "insight": 9}, {"label": "Ask who it was", "reveal": 2}]},
	"debtor": {"at": "road", "title": "A man running", "text": "A man runs past, says he was never here, and climbs into a ditch. Two collectors with sticks arrive, very polite.",
		"options": [{"label": "Pay his debt", "gain": {"spirit": -3}, "mood": ["We paid a stranger's debt", 6]}, {"label": "Send the collectors off", "chance": "party", "win": {"gain": {"spirit": 2}, "bond": 4}, "fail": {"hurt": 30}}, {"label": "Point at the ditch", "gain": {"spirit": 2}, "mine": ["I pointed at the ditch", -6]}]},
	"snowfox": {"at": "road", "title": "Tracks that stop", "text": "Small tracks run beside yours all morning, then stop in the middle of clean snow. In your pack, the dried fish is gone. A flower lies in its place.",
		"options": [{"label": "Leave more fish", "gain": {"rice": -4}, "qi": 20}, {"label": "Keep the flower", "gain": {"herbs": 6}}, {"label": "Set a watch tonight", "chance": 35, "win": {"beast": 1}, "fail": {"mine": ["Stayed up for nothing", -3]}}]},
	"milestone": {"at": "road", "title": "The wrong milestone", "text": "This is the third time today you have passed the stone that says nine li to home.",
		"options": [{"label": "Turn the stone round", "chance": 55, "win": {"insight": 7}, "fail": {"lose_day": 1}}, {"label": "Walk backwards", "mine": ["It worked, do not ask", 5]}, {"label": "Break the array", "chance": "party", "win": {"gain": {"spirit": 5}, "learn": 5}, "fail": {"hurt": 25}}]},
	"rivalcamp": {"at": "road", "two": true, "title": "Another fire", "text": "There is already a fire where you meant to camp. Two wanderers from nowhere in particular make room, and one of them has a wine jar.",
		"options": [{"label": "Trade stories", "reveal": 2, "bond": 4}, {"label": "Trade blows, kindly", "learn": 8, "hurt": 10}, {"label": "Finish the jar", "bond": 9, "mine": ["My head", -3]}]},
	# --- met on foot, when the master walks the world ---
	"w_tinker": {"at": "roam", "title": "A tinker with one pot", "text": "The tinker has mended the same pot for so long that no part of it is the first pot any more. He would like to know if it is still his.",
		"options": [{"label": "It is", "insight": 5, "mine": ["We made a tinker happy", 4]}, {"label": "It never was", "insight": 8, "mine": ["The tinker wept a little", -4]}, {"label": "Buy the pot", "gain": {"spirit": -3}, "item": ["charm", 2]}]},
	"w_bridge": {"at": "roam", "title": "The toll", "text": "Four men have put a rope across the path and call it a gate. The rope is new. The men are not very sure about it either.",
		"options": [{"label": "Pay the toll", "gain": {"spirit": -2}}, {"label": "Ask to see the permit", "chance": "heart", "win": {"gain": {"spirit": 3}, "bond": 3}, "fail": {"gain": {"spirit": -4}}}, {"label": "Cut the rope", "chance": "party", "win": {"gain": {"spirit": 5}, "learn": 4}, "fail": {"hurt": 25}}]},
	"w_painter": {"at": "roam", "title": "A painter without a mountain", "text": "She came to paint the mountain, and it has not come out of the clouds for nineteen days. She has painted the clouds.",
		"options": [{"label": "Wait with her", "lose_day": 1, "insight": 12}, {"label": "Buy the clouds", "gain": {"spirit": -4}, "mood": ["A painting of clouds", 7]}, {"label": "Tell her where the mountain is", "bond": 4, "reveal": 1}]},
	"w_wounded": {"at": "roam", "sect": [-100, 100], "title": "Grey sleeves, red sleeves", "text": "A young fighter of the {sect} sits against a rock and holds their side with both hands. They reach for the sword when they see us, and miss it.",
		"options": [{"label": "Bind the wound", "gain": {"herbs": -3}, "rel": 9, "mine": ["We helped a stranger's child", 5]}, {"label": "Carry them down to the road", "lose_day": 1, "rel": 14}, {"label": "Leave water, and go", "rel": 2}, {"label": "Take the sword", "item": ["weapon", 1], "rel": -12, "demon": 8}]},
	"w_chess": {"at": "roam", "title": "Two old men and a board", "text": "The game has been going on since before the tree was there. The one with black has fallen asleep. The one with white looks at you and moves one eyebrow.",
		"options": [{"label": "Move for black", "chance": 45, "win": {"insight": 15}, "fail": {"mine": ["Black lost because of me", -5]}}, {"label": "Watch until evening", "insight": 7, "qi": 12}, {"label": "Put a coat over the sleeper", "mine": ["He smiled in his sleep", 5], "bond": 4}]},
	"w_child": {"at": "roam", "beds": true, "unsure": 0.25, "title": "Somebody up a tree", "text": "\"I live here,\" says {newcomer} from a branch. \"You can come up, if you ask.\" Below the tree lies a bear, which has a headache.",
		"options": [{"label": "Ask", "recruit": true, "mine": ["We had tea in a tree", 5]}, {"label": "Leave some rice under the tree", "gain": {"rice": -4}, "mood": ["Somebody waved from a tree", 3]}, {"label": "Wish the bear well", "qi": 6}]},
	"w_medicine": {"at": "roam", "title": "Ten thousand year pills", "text": "\"Ten thousand years!\" says the seller. \"Or one afternoon, it is different for everybody.\" The pills are round, at least.",
		"options": [{"label": "Buy a handful", "gain": {"spirit": -3}, "chance": 50, "win": {"qi": 45}, "fail": {"hurt": 20, "mine": ["They were rabbit droppings", -6]}}, {"label": "Ask how they are made", "chance": "heart", "win": {"learn": 9}, "fail": {"mine": ["He talked for an hour", -3]}}, {"label": "Walk on", "qi": 5}]},
	"w_storm": {"at": "roam", "title": "The sky turns green", "text": "The birds stop. Then the wind stops. {who} says, quite calmly, that everyone should be somewhere else.",
		"options": [{"label": "Under the overhang", "bond": 7}, {"label": "Sit down in it", "chance": 50, "win": {"qi": 40, "insight": 5}, "fail": {"hurt": 35}}, {"label": "Run", "hurt": 8, "learn": 5}]},
	"w_echo": {"at": "roam", "title": "The echo answers early", "text": "{who} shouts across the valley. The echo comes back before the shout is finished, and corrects a word.",
		"options": [{"label": "Ask it a question", "insight": 9}, {"label": "Ask it for a place", "reveal": 2}, {"label": "Apologise for the noise", "mine": ["The echo said it was nothing", 6]}]},
	"w_graves": {"at": "roam", "two": true, "title": "Two names, one stone", "text": "Two friends share this grave. Under their names is a line: \"We argued every day. It was the best thing in the world.\" {who} and {other} read it, and do not look at each other.",
		"options": [{"label": "Say nothing", "bond": 10}, {"label": "Pour some wine", "gain": {"rice": -2}, "bond": 6, "insight": 4}]},
	"w_hunter": {"at": "roam", "title": "A hunter who has stopped", "text": "The hunter has not loosed an arrow for three years. \"It looked at me,\" she says. In the hut behind her are more hides than she will ever need.",
		"options": [{"label": "Buy hides", "gain": {"spirit": -2, "hide": 6}}, {"label": "Ask what looked at her", "chance": 40, "win": {"beast": 1}, "fail": {"insight": 5}}, {"label": "Tell her she did right", "mood": ["The hunter who stopped", 4]}]},
	"w_scholar": {"at": "roam", "title": "The ninth examination", "text": "A scholar on his way to fail his ninth examination asks {who} to hear him recite. He is very good. That is the trouble, he says.",
		"options": [{"label": "Hear him out", "learn": 10}, {"label": "Lend him a spirit stone", "gain": {"spirit": -1}, "mine": ["He will pay it back, he says", 4], "insight": 3}, {"label": "Tell him to make a mistake", "insight": 6}]},
	"w_mirror": {"at": "roam", "title": "Somebody with your face", "text": "On the other bank walks a party that is just like ours, down to {who}'s torn sleeve. They have stopped as well.",
		"options": [{"label": "Bow", "insight": 6, "qi": 10}, {"label": "Throw a stone", "chance": 50, "win": {"mine": ["Theirs fell in", 8]}, "fail": {"hurt": 12, "mine": ["Mine fell in", -4]}}, {"label": "Do not look back", "bond": 5}]},
	"w_smuggler": {"at": "roam", "title": "Under the turnips", "text": "The cart is full of turnips, says the driver. The turnips are glowing slightly.",
		"options": [{"label": "Buy a turnip", "gain": {"spirit": -5}, "chance": 60, "win": {"gain": {"ore": 9}, "learn": 3}, "fail": {"mine": ["It was a turnip", -5]}}, {"label": "Help push the cart", "hurt": 5, "gain": {"spirit": 3}}, {"label": "You have seen nothing", "mine": ["We have seen nothing", 2]}]},
	"w_well": {"at": "roam", "title": "A bucket with a note", "text": "In the bucket of the old well is a note: \"Please send down bread.\" The rope is dry, and the well is very deep.",
		"options": [{"label": "Send down bread", "gain": {"rice": -3}, "chance": 65, "win": {"item": ["manual", 1]}, "fail": {"mood": ["The bucket came back empty", 1]}}, {"label": "Send down {who}", "chance": "party", "win": {"gain": {"spirit": 8}, "learn": 6}, "fail": {"hurt": 30}}, {"label": "Write back", "insight": 5}]},
	"w_lantern": {"at": "roam", "title": "A lantern on the water", "text": "One paper lantern drifts upstream, against the current, at the pace of someone walking. There is no one.",
		"options": [{"label": "Follow it", "chance": 55, "win": {"reveal": 1, "insight": 7}, "fail": {"hurt": 12, "mine": ["Wet to the neck", -4]}}, {"label": "Light another", "bond": 5, "mine": ["Two lanterns, side by side", 5]}, {"label": "Blow it out", "demon": 12, "gain": {"spirit": 4}}]},
	# --- places ---
	"ruin_school": {"at": "ruin", "title": "A lesson still going on", "text": "{place}. Rows of stone desks, and on the wall a problem in chalk that is not quite finished. The chalk is fresh.",
		"options": [{"label": "Finish it", "chance": "heart", "win": {"item": ["manual", 2]}, "fail": {"learn": 5}}, {"label": "Write a harder one below", "learn": 12}, {"label": "Search the desks", "gain": {"spirit": 5, "ore": 3}}]},
	"lair_empty": {"at": "lair", "title": "Nobody home", "text": "{place}. The den is empty and still warm. By the size of the bed, that will not last.",
		"options": [{"label": "Take what it hoarded", "chance": 65, "win": {"gain": {"spirit": 7, "hide": 4}}, "fail": {"hurt": 45}}, {"label": "Wait in ambush", "chance": "party", "win": {"gain": {"hide": 8, "herbs": 8}, "learn": 5}, "fail": {"hurt": 50}}, {"label": "Leave quietly", "qi": 10, "bond": 3}]},
	"vale_bees": {"at": "vale", "title": "Bees the size of thumbs", "text": "{place}. The bees here carry sparks instead of pollen, and the whole slope hums a little below hearing.",
		"options": [{"label": "Take honey", "chance": 60, "win": {"gain": {"herbs": 12}, "pill": {"heal": 2}}, "fail": {"hurt": 25, "gain": {"herbs": 5}}}, {"label": "Meditate to the hum", "qi": 30}, {"label": "Move a hive downhill", "gain": {"rice": 15}, "lose_day": 1}]},
	"vein_old": {"at": "vein", "title": "Somebody else's lamp", "text": "{place}. An old gallery runs off to the left. There is a lamp in it, lit, and nobody holding it.",
		"options": [{"label": "Follow the lamp", "chance": 55, "win": {"gain": {"ore": 12, "spirit": 5}}, "fail": {"hurt": 30}}, {"label": "Shore up the gallery first", "lose_day": 1, "gain": {"ore": 10}}, {"label": "Leave it an offering", "gain": {"rice": -4}, "insight": 7}]},
	"vein_miners": {"at": "vein", "title": "A disagreement with shovels", "text": "{place}. Miners from two villages have each found the vein first, and are about to settle it.",
		"options": [{"label": "Judge between them", "chance": "heart", "win": {"gain": {"spirit": 9}, "mood": ["Two villages thanked us", 5]}, "fail": {"hurt": 15}}, {"label": "Buy both out", "gain": {"spirit": -5, "ore": 20}}, {"label": "Dig while they argue", "gain": {"spirit": 5}, "mine": ["We dug while they argued", -4]}]},
	"village_play": {"at": "village", "title": "A play about you", "text": "{place}. The travelling players are doing the story of your sect. {who} is played by a goat.",
		"options": [{"label": "Laugh the loudest", "mood": ["The goat was very good", 7]}, {"label": "Join them on stage", "chance": "heart", "win": {"learn": 6, "gain": {"spirit": 4}}, "fail": {"mine": ["Forgot my own lines", -7]}}, {"label": "Pay them for a better ending", "gain": {"spirit": -3}, "loyal": 2}]},
	"village_well": {"at": "village", "title": "The sour well", "text": "{place}. The well has gone sour, and the headman has a theory about foreigners. He is looking at your boots.",
		"options": [{"label": "Climb down and look", "chance": 65, "win": {"gain": {"rice": 18}, "insight": 4}, "fail": {"hurt": 20}}, {"label": "Treat the sick", "gain": {"herbs": -8, "rice": 10}, "mood": ["We mended a village", 7]}, {"label": "Dig a new one", "lose_day": 1, "gain": {"rice": 16}}]},
	"shrine_keeper": {"at": "shrine", "title": "A keeper of no one", "text": "{place}. A very small keeper sweeps a very large shrine and cannot remember which god it was for.",
		"options": [{"label": "Help them choose one", "insight": 7, "mine": ["We chose a god", 5]}, {"label": "Mend the roof", "gain": {"wood": -10}, "qi": 20, "bond": 6}, {"label": "Ask what is in the box", "chance": 45, "win": {"item": ["manual", 2]}, "fail": {"demon": 8}}]},
	"rift_letter": {"at": "rift", "title": "A letter, falling upward", "text": "{place}. Leaves fall up into the gap here. So does a letter, slowly, addressed in {who}'s own hand.",
		"options": [{"label": "Catch it", "chance": 55, "win": {"learn": 20, "insight": 5}, "fail": {"hurt": 30}}, {"label": "Read it aloud as it goes", "insight": 9}, {"label": "Send an answer after it", "qi": 35}]},
	"ruin_door": {"at": "ruin", "title": "The unopened hall", "text": "{place}. Dust, pillars, and a bronze door that hums when {who} stands near it.",
		"options": [{"label": "Force the door", "chance": "party", "win": {"relic": true, "gain": {"spirit": 6}}, "fail": {"hurt": 45}}, {"label": "Copy the carvings", "insight": 10}, {"label": "Pry loose the bronze", "gain": {"stone": 18, "spirit": 3}}]},
	"ruin_dead": {"at": "ruin", "title": "Someone still sweeps here", "text": "{place}. The floor is clean. A thin ghost with a broom waits politely for you to notice.",
		"options": [{"label": "Bow, and help sweep", "insight": 7, "qi": 15}, {"label": "Ask what it guards", "chance": 45, "win": {"relic": true}, "fail": {"scar": "demon"}}, {"label": "Take what you can carry", "gain": {"spirit": 9}, "mine": ["The ghost only watched", -6]}]},
	"lair_den": {"at": "lair", "title": "Bones at the entrance", "text": "{place}. Something large breathes in, and the grass leans after it.",
		"options": [{"label": "Fight it in the open", "chance": "party", "win": {"gain": {"spirit": 9, "herbs": 12}, "learn": 6}, "fail": {"hurt": 60}}, {"label": "Smoke it out and rob the nest", "chance": 60, "win": {"gain": {"herbs": 12}}, "fail": {"hurt": 30}}, {"label": "Back away slowly", "bond": 4}]},
	"lair_cub": {"at": "lair", "title": "A cub in a snare", "text": "{place}. A cub is caught in a hunter's wire. Its mother is on the ridge, deciding.",
		"options": [{"label": "Cut the wire", "chance": 70, "win": {"qi": 25, "beast": 1, "mood": ["The beasts let us pass", 6]}, "fail": {"hurt": 40}}, {"label": "Fight the mother", "chance": "party", "win": {"gain": {"spirit": 8, "herbs": 6}}, "fail": {"hurt": 60}}]},
	"vale_bloom": {"at": "vale", "title": "The flowers turn to look", "text": "{place}. Blue heads nod in no wind at all. {who} is already on their knees in the mud.",
		"options": [{"label": "Pick carefully", "gain": {"herbs": 14}}, {"label": "Go deeper for the old roots", "chance": "party", "win": {"gain": {"herbs": 30}}, "fail": {"hurt": 30, "gain": {"herbs": 6}}}, {"label": "Sleep among them", "qi": 20, "insight": 3}]},
	"vale_hermit": {"at": "vale", "title": "A door in a tree", "text": "{place}. A hermit opens a door in a tree, looks at you all, and sighs.",
		"options": [{"label": "Ask for a pill", "gain": {"herbs": -4}, "pill": {"foundation": 1}}, {"label": "Ask for a lesson", "learn": 18}, {"label": "Ask for the way home", "gain": {"herbs": 8}}]},
	"vein_song": {"at": "vein", "title": "The rock is singing", "text": "{place}. Every blow of the pick rings a clear note, and something below rings back.",
		"options": [{"label": "Dig until dusk", "gain": {"spirit": 8}}, {"label": "Follow the answering note", "chance": "party", "win": {"gain": {"spirit": 20}}, "fail": {"hurt": 40, "gain": {"spirit": 3}}}, {"label": "Sing with it", "insight": 6, "bond": 8}]},
	"village_fair": {"at": "village", "title": "Market day", "text": "{place}. Lanterns, geese, and a man selling the same sword to three people.",
		"options": [{"label": "Sell timber", "gain": {"wood": -20, "spirit": 7}}, {"label": "Buy rice", "gain": {"spirit": -3, "rice": 24}}, {"label": "Listen to the gossip", "reveal": 3}]},
	"village_child": {"at": "village", "beds": true, "title": "Someone keeps following", "text": "{place}. A young person has followed you from stall to stall, copying how you walk.",
		"options": [{"label": "Bring them home", "recruit": true}, {"label": "Teach them one breath", "mine": ["Taught someone to breathe", 8], "learn": 4}]},
	"village_beast": {"at": "village", "title": "They have been waiting", "text": "{place}. The whole village comes out when they see your robes. Something takes a goat every night.",
		"options": [{"label": "Hunt it", "chance": "party", "win": {"gain": {"rice": 20, "spirit": 4}, "mood": ["We saved a village", 8]}, "fail": {"hurt": 45}}, {"label": "Build them a fence", "gain": {"rice": 10}, "lose_day": 1}]},
	"shrine_turtle": {"at": "shrine", "title": "An old silence", "text": "{place}. The incense is lit, though there are no footprints but yours.",
		"options": [{"label": "Sit until it burns down", "insight": 9, "qi": 15}, {"label": "Pray for those at home", "mood": ["A prayer from far away", 9]}, {"label": "Look behind the altar", "chance": 40, "win": {"relic": true}, "fail": {"mine": ["Something disapproved", -10]}}]},
	"rift_mirror": {"at": "rift", "title": "The other side", "text": "{place}. Through the gap the sky is a different colour, and someone who looks like {who} is waving.",
		"options": [{"label": "Step through", "chance": "party", "win": {"relic": true, "qi": 60, "insight": 10}, "fail": {"hurt": 70, "scar": "meridian"}}, {"label": "Reach in with one hand", "chance": 60, "win": {"gain": {"spirit": 14}}, "fail": {"hurt": 35}}, {"label": "Wave back and leave", "insight": 5}]},
	# --- other sects' halls ---
	"seat_open": {"at": "seat", "sect": [0, 100], "title": "Honoured guests", "text": "{leader} receives you under the banners of the {sect}. The tea is excellent and so are the questions.",
		"options": [{"label": "Exchange teachings", "insight": 7, "rel": 8}, {"label": "Speak of friendship", "rel": 16}, {"label": "Join the contest in the yard", "chance": "party", "win": {"rel": 10, "gain": {"spirit": 8}}, "fail": {"rel": 4, "hurt": 25}}]},
	"seat_shut": {"at": "seat", "sect": [-100, -0.01], "title": "A closed gate", "text": "The guards of the {sect} know exactly who you are. {leader} will not be coming down.",
		"options": [{"label": "Ask for peace, with stones", "gain": {"spirit": -8}, "rel": 25}, {"label": "Raid the storehouse", "chance": "party", "win": {"gain": {"spirit": 16, "herbs": 14}, "power": -15, "rel": -20}, "fail": {"hurt": 65, "rel": -14}}, {"label": "Wait at the gate till dawn", "chance": 45, "win": {"rel": 14}, "fail": {"mine": ["A cold night for nothing", -6]}}]},
	# --- what somebody was before they came here, see Origins and Cast ---
	"past_ash1": {"at": "past", "sect": [-100, 100], "title": "The empty chair", "text": "{who} always leaves the chair beside them empty, and pulls it out before they sit down. Nobody here has asked. Tonight they see you looking.",
		"options": [{"label": "Set a bowl in front of it", "gain": {"rice": -1}, "close": 10}, {"label": "Ask whose it is", "close": 5, "lean": 5}, {"label": "Look away, and pass the salt", "close": 4, "mine": ["The master saw, and did not ask", 6]}]},
	"past_ash2": {"at": "past", "sect": [-100, 100], "title": "Eleven names", "text": "There was a house with a blue door, and eleven people in it. The {sect} came at night over a debt that had been paid. {who} had been sent down to the well, and heard all of it from there. They carry a list of the names. The twelfth line is empty.",
		"options": [{"label": "Write to the {sect}, and ask why", "rel": -6, "close": 6, "lean": 12}, {"label": "Train them for the day it matters", "learn": 8, "demon": 12, "lean": 8}, {"label": "Give the eleven names a place in our hall", "gain": {"herbs": -3}, "close": 10, "demon": -10}]},
	"past_ash3": {"at": "past", "sect": [-100, 100], "title": "The one who held the torch", "text": "An old man is led up the stair. He carried the torch that night. He has left the {sect}, he is nearly blind, and he has walked forty days so that {who} could find him.",
		"options": [{"label": "Hand {who} the sword", "virtue": -6, "rel": -12, "demon": 10, "end": "blood"}, {"label": "Ask {who} to hear him to the end", "chance": "trust", "win": {"demon": -30, "close": 10, "end": "rest"}, "fail": {"demon": 18, "end": "ember"}}, {"label": "Send him down before dark", "close": -12, "end": "ember"}]},
	"past_groom1": {"at": "past", "title": "Red thread", "text": "Mending day. {who} turns up with a sleeve full of holes, and every one has been sewn with red silk of the very best kind. It is the only thread they own.",
		"options": [{"label": "Admire the needlework", "close": 7, "mine": ["The master liked my sewing", 5]}, {"label": "Ask what it was cut from", "close": 5, "lean": 6}, {"label": "Give them plain thread", "gain": {"hide": -1}, "close": 9}]},
	"past_groom2": {"at": "past", "title": "The night before the wedding", "text": "Two families, sixty tables, and a match made over a debt of land. {who} had met the other one twice, and both times they talked about the weather. The night before the wedding there was an open window. The red silk was the sleeve that caught on the latch.",
		"options": [{"label": "Send a gift to the family left waiting", "gain": {"spirit": -3}, "close": 8, "lean": 14}, {"label": "Tell them a window is a kind of answer", "close": 8, "mine": ["The master did not call it running", 8]}, {"label": "Say that somebody was left standing there", "close": -3, "lean": 10, "demon": 5}]},
	"past_groom3": {"at": "past", "title": "Sixty tables", "text": "The one who was left is at our gate, in travelling clothes, with a box. They do not look angry. They ask for {who}, and whether there is any tea.",
		"options": [{"label": "Pour tea for two, and close the door", "chance": "trust", "win": {"close": 8, "mood": ["The guest with the box stayed for supper", 5], "end": "friend"}, "fail": {"demon": 12, "end": "sleeve"}}, {"label": "Pay {who}'s debt of land yourself", "gain": {"spirit": -10}, "loyal1": 10, "end": "free"}, {"label": "Say that {who} is not here", "close": -6, "virtue": -3, "end": "sleeve"}]},
	"past_thief1": {"at": "past", "title": "Nothing is missing", "text": "Every lock in the stores has been opened and closed again overnight. Nothing is missing. The hinges have been oiled. {who} yawns all through breakfast.",
		"options": [{"label": "Thank whoever oiled the hinges", "close": 9, "mine": ["The master knew, and laughed", 7]}, {"label": "Hang a better lock", "gain": {"ore": -1}, "close": 7, "lean": 5}, {"label": "Ask {who} how they slept", "close": 5, "learn": 3}]},
	"past_thief2": {"at": "past", "title": "The Magpie", "text": "For nine years there was a thief the lowlands called the Magpie, who took one thing from each house and never the best one. {who} says the Magpie was two people. The other one was caught, and did not give a name.",
		"options": [{"label": "Buy the other one out of prison", "gain": {"spirit": -6}, "close": 10, "lean": 14}, {"label": "Have {who} send back what is left", "virtue": 5, "close": 4, "lean": 8}, {"label": "Leave the Magpie down there", "close": 5, "mine": ["That bird has flown", 4]}]},
	"past_thief3": {"at": "past", "title": "One last house", "text": "A pebble hits the shutter after midnight. The other half of the Magpie is on the roof, thinner than before, with a plan of the county treasury and room on it for two.",
		"options": [{"label": "Leave it to {who}", "chance": "trust", "win": {"close": 8, "gain": {"spirit": 6}, "end": "two"}, "fail": {"fame": -4, "hurt": 35, "end": "wing"}}, {"label": "Offer the one on the roof a bed", "gain": {"rice": -6}, "virtue": 4, "end": "two"}, {"label": "Wake the whole yard", "close": -10, "end": "wing"}]},
	"past_guard1": {"at": "past", "title": "The third watch", "text": "{who} is never asleep at the third watch. They stand by the gate in their socks, facing outward, until the hour is over. Then they go back to bed.",
		"options": [{"label": "Stand there with {who}", "close": 10}, {"label": "Bring them shoes", "gain": {"hide": -1}, "close": 8}, {"label": "Ask who gave the order", "close": 4, "lean": 8}]},
	"past_guard2": {"at": "past", "title": "Grey Ford", "text": "There was a fort at Grey Ford with forty people and one beacon. {who} had the third watch. They saw how many were coming, did the sum, and walked away. The beacon was never lit.",
		"options": [{"label": "Send {who} to Grey Ford with incense", "gain": {"herbs": -2}, "close": 8, "lean": 14}, {"label": "Give {who} the third watch here", "close": 6, "lean": 8, "yoke": [["raid", 0.9, 10]]}, {"label": "Say that forty-one graves are not better", "close": 6, "demon": -8}]},
	"past_guard3": {"at": "past", "title": "The forty-first", "text": "A woman with a captain's belt has come up the stair. She was at Grey Ford, under the others, and she lived. She has been looking for the third watch for eleven years.",
		"options": [{"label": "Let {who} open the gate to her", "chance": "trust", "win": {"demon": -25, "loyal1": 10, "end": "lit"}, "fail": {"hurt": 50, "demon": 10, "end": "dark"}}, {"label": "Stand beside {who} while they talk", "fame": -3, "close": 10, "end": "lit"}, {"label": "Tell her the third watch is dead", "close": -4, "virtue": -5, "end": "dark"}]},
	"past_healer1": {"at": "past", "title": "Steady hands", "text": "{who} bandages a kitchen burn better than anyone we have ever seen, then goes behind the woodpile and shakes for as long as it takes to drink a cup of tea.",
		"options": [{"label": "Bring the cup of tea", "gain": {"herbs": -1}, "close": 10}, {"label": "Praise the bandage in front of everybody", "close": 3, "mine": ["They all looked at my hands", -4], "learn": 6}, {"label": "Ask where they learned it", "close": 6, "lean": 6}]},
	"past_healer2": {"at": "past", "title": "The magistrate's daughter", "text": "She was seven, and it was a fever {who} had cured thirty times. The thirty-first time it was something else. The town said poison, because it is easier to be angry at poison.",
		"options": [{"label": "Give {who} the herb garden to look after", "close": 8, "mine": ["Nobody dies of a radish", 6]}, {"label": "Read the old case together, line by line", "learn": 10, "demon": 6, "lean": 16}, {"label": "Pay for a stone on the child's grave", "gain": {"spirit": -3}, "close": 6, "lean": 10}]},
	"past_healer3": {"at": "past", "title": "The magistrate's son", "text": "The magistrate has sent for us, and does not know whom he is sending for. His son is nine. It is a fever. {who} has already packed the bag, and is sitting on it.",
		"options": [{"label": "Say: it is only a fever until you look", "chance": "trust", "win": {"fame": 8, "virtue": 8, "demon": -25, "end": "thirty"}, "fail": {"fame": -4, "demon": 25, "end": "shut"}}, {"label": "Go down with {who}", "gain": {"herbs": -6}, "close": 8, "virtue": 4, "end": "thirty"}, {"label": "Send somebody else", "close": -5, "end": "shut"}]},
	"past_prince1": {"at": "past", "title": "The wrong bow", "text": "At the morning greeting {who} bowed the way one bows to an emperor, stopped half-way, and pretended to look for a button.",
		"options": [{"label": "Help them look for the button", "close": 10}, {"label": "Bow back the same way", "close": 5, "mine": ["The master bowed like a chamberlain", 6], "lean": 4}, {"label": "Ask who taught them manners", "close": 4, "lean": 8}]},
	"past_prince2": {"at": "past", "title": "The seal in the flour", "text": "The cook found a jade seal in the flour, wrapped in a baby's cloth. {who} says there was a palace once, and a nurse who ran very fast. There are people who would crown whoever holds this. There are others who would do something quicker.",
		"options": [{"label": "Put it back in the flour", "close": 9, "mine": ["It is only a stone", 6]}, {"label": "Hide it with the last formation", "close": 6, "lean": 12, "learn": 4}, {"label": "Let one old minister know", "fame": 4, "lean": 8, "demon": 6}]},
	"past_prince3": {"at": "past", "title": "Thirty lanterns", "text": "Thirty lanterns are coming up the stair in two straight lines. An old man in court dress kneels on the bottom step and calls {who} by a name nobody here has ever heard.",
		"options": [{"label": "Ask {who} what they are called", "chance": "trust", "win": {"loyal1": 15, "mood": ["They gave us our own name for an answer", 6], "end": "none"}, "fail": {"demon": 15, "end": "seal"}}, {"label": "Give the old man the seal, and nothing else", "gain": {"spirit": 12}, "end": "none"}, {"label": "Receive them as a court", "fame": 12, "close": -5, "end": "seal"}]},
	"past_twin1": {"at": "past", "sect": [-100, 100], "title": "Half a comb", "text": "{who} owns half a comb. They comb the left side with it, and do the right with their fingers. It would cost two coppers to buy a whole one.",
		"options": [{"label": "Say that the right side looks well today", "close": 9, "mine": ["The master looked at the right side", 6]}, {"label": "Ask where the other half is", "close": 6, "lean": 6}, {"label": "Have our carpenter copy the missing half", "gain": {"wood": -2}, "close": 7}]},
	"past_twin2": {"at": "past", "sect": [-100, 100], "title": "Heads or tails", "text": "They were left at a fork in the road with one comb and one coin. Heads went up to the {sect}, tails went down to the river. {who} was tails. It has only lately occurred to them that the other one tossed the coin.",
		"options": [{"label": "Carry a letter to the {sect}", "gain": {"spirit": -2}, "rel": 4, "close": 7, "lean": 14}, {"label": "Toss a coin with {who}, and let them see both sides", "close": 9, "learn": 4}, {"label": "Tell them to hate the coin, not the hand", "close": 6, "demon": -6}]},
	"past_twin3": {"at": "past", "sect": [-100, 100], "title": "The same face", "text": "Somebody with {who}'s face is standing at the gate of the {sect}'s embassy, holding half a comb. There is a sword on their back, and orders in their sleeve that they have not decided about.",
		"options": [{"label": "Leave the two of them alone with the comb", "chance": "trust", "win": {"rel": 18, "demon": -15, "end": "whole"}, "fail": {"rel": -10, "hurt": 40, "end": "half"}}, {"label": "Ask the other one to supper", "gain": {"meals": -4}, "rel": 10, "end": "whole"}, {"label": "Keep the gate shut until they have gone", "rel": -4, "close": -8, "end": "half"}]},
	"past_dice1": {"at": "past", "title": "Any number but four", "text": "{who} will carry three buckets or five. Asked to bring four chairs, they brought three, went away, and came back with two.",
		"options": [{"label": "Thank them for five chairs", "close": 9}, {"label": "Sit down on the floor", "close": 6, "mine": ["The master would not take the fifth chair", 5]}, {"label": "Ask what four did to them", "close": 4, "lean": 7}]},
	"past_dice2": {"at": "past", "title": "Double fours", "text": "The last throw of {who}'s old life was two fours, in a cellar in Reed Market, with a year of somebody else's harvest on the table. They ran before the dice had stopped. The debt has not.",
		"options": [{"label": "Pay the farmer, not the cellar", "gain": {"spirit": -5}, "virtue": 5, "close": 7, "lean": 10}, {"label": "Take away {who}'s purse, and hold it for them", "close": -2, "lean": 14}, {"label": "Play one round with {who}, for beans", "close": 10, "mine": ["I lost nine beans to the master", 5]}]},
	"past_dice3": {"at": "past", "title": "The cellar comes upstairs", "text": "Three polite men have spread a cloth on our front step. The debt has grown a tail. They propose one throw: nothing owed, or twice as much and {who}'s right hand to work it off.",
		"options": [{"label": "Ask {who} not to throw", "chance": "trust", "win": {"loyal1": 12, "close": 6, "end": "down"}, "fail": {"gain": {"spirit": -8}, "demon": 12, "end": "hand"}}, {"label": "Count out what is owed", "gain": {"spirit": -12}, "end": "down"}, {"label": "Throw for {who}", "chance": 50, "win": {"gain": {"spirit": 10}, "fame": 3, "end": "hand"}, "fail": {"gain": {"spirit": -14}, "end": "hand"}}]},
	"past_name1": {"at": "past", "title": "Slow to turn round", "text": "Call {who} by name, and there is a small pause before they turn round, as if the name had to be carried down from an attic.",
		"options": [{"label": "Call them \"you there\" for a while", "close": 8, "mine": ["Nobody called me anything all day", 5]}, {"label": "Wait for the pause, every time", "close": 9}, {"label": "Ask who else has that name", "close": 3, "lean": 9}]},
	"past_name2": {"at": "past", "title": "The other one", "text": "There was a sick traveller on the ferry road, with a letter that would open any gate to them. {who} sat with them for three nights. On the fourth morning there was one traveller, and a letter, and it was raining.",
		"options": [{"label": "Find the grave, and put the right name on it", "gain": {"stone": -4}, "close": 8, "lean": 14}, {"label": "Ask what they were called before", "close": 10}, {"label": "Say that the gate opened for whoever knocked", "close": 7, "demon": -8}]},
	"past_name3": {"at": "past", "title": "A mother at the gate", "text": "She has walked a month to see her child, who has done so well on the mountain. She has brought a padded coat. It was cut for somebody a head taller than {who}.",
		"options": [{"label": "Leave {who} alone with her", "chance": "trust", "win": {"demon": -25, "virtue": 4, "end": "two"}, "fail": {"demon": 20, "mine": ["She folded the coat and went home", -12], "end": "coat"}}, {"label": "Tell her yourself, and gently", "close": 5, "gain": {"rice": -5}, "end": "two"}, {"label": "Let her believe it", "virtue": -3, "mine": ["She said I had grown shorter", -4], "end": "coat"}]},
	"past_opera1": {"at": "past", "title": "Behind the waterfall", "text": "Somebody sings behind the waterfall before dawn, where the water covers it. {who} comes to breakfast with a wet collar and a voice like gravel.",
		"options": [{"label": "Move your morning walk to the waterfall", "close": 9}, {"label": "Leave honey by the path", "gain": {"herbs": -1}, "close": 8}, {"label": "Hum the tune at table", "close": 3, "lean": 7, "mine": ["The master hummed it wrong", 4]}]},
	"past_opera2": {"at": "past", "title": "The White Crane's part", "text": "The troupe was called Small Heaven, and {who} sang the White Crane for six years. Then one winter somebody put something in the tea. Everyone knew who. The other singer got the part, and it was a very good season.",
		"options": [{"label": "Brew something for the throat, every day for a month", "gain": {"herbs": -5}, "close": 7, "lean": 15}, {"label": "Ask {who} for the White Crane without the voice", "close": 8, "learn": 6}, {"label": "Find out where the other one is singing", "lean": 6, "demon": 8, "close": 4}]},
	"past_opera3": {"at": "past", "title": "Small Heaven comes to the mountain", "text": "The troupe is on its way to the prefecture, and the White Crane has a cold. They ask whether anybody here knows the part. The one with the cold will not look at {who}.",
		"options": [{"label": "Say that somebody here does", "chance": "trust", "win": {"fame": 8, "mood": ["The White Crane sang on our steps", 9], "end": "crane"}, "fail": {"mine": ["It broke on the high note", -10], "end": "gravel"}}, {"label": "Hand {who} the medicine, and let them decide", "virtue": 5, "demon": -15, "end": "gravel"}, {"label": "Refuse them a stage", "close": 2, "fame": -2, "end": "gravel"}]},
	"past_ferry1": {"at": "past", "title": "Facing the river", "text": "Wherever {who} sits, they end up facing the river. You cannot see the river from here. They have been moved round three times in one supper and turned back like a compass.",
		"options": [{"label": "Put a bench on that side", "gain": {"wood": -3}, "close": 9}, {"label": "Sit facing the same way", "close": 9}, {"label": "Ask what is late", "close": 5, "lean": 6}]},
	"past_ferry2": {"at": "past", "title": "Back by the lanterns", "text": "The father was a ferryman, and he said he would be back by the lantern feast. That was fourteen lantern feasts ago. {who} is not stupid. They only never heard it from anybody who had seen it.",
		"options": [{"label": "Ask along the river, village by village", "gain": {"spirit": -3}, "close": 6, "lean": 15}, {"label": "Float a lantern with {who}", "gain": {"wood": -1}, "close": 10, "demon": -6}, {"label": "Tell them fourteen years is an answer", "close": -2, "lean": 6, "insight": 2}]},
	"past_ferry3": {"at": "past", "title": "Boards with a name on them", "text": "A boatman has brought up a piece of a ferry from the deep bend. There is a name cut in it, and under the name a row of notches, one for every year of a child's life. The last one is not finished.",
		"options": [{"label": "Go down to the bend with {who}", "chance": "trust", "win": {"demon": -30, "qi": 12, "end": "home"}, "fail": {"demon": 15, "mine": ["It is only a board", -10], "end": "wait"}}, {"label": "Build the board into our gate", "gain": {"wood": -6}, "mood": ["A piece of a boat in our gate", 4], "end": "home"}, {"label": "Tell the boatman to say nothing", "close": -6, "end": "wait"}]},
	"past_page1": {"at": "past", "title": "Page forty", "text": "Every book in the library that {who} has read is missing nothing. But they always check. First thing, before the title, they turn to page forty.",
		"options": [{"label": "Lend them a book with thirty pages", "close": 8, "mine": ["A book without a page forty", 6]}, {"label": "Read {who} page forty aloud", "close": 7, "learn": 4}, {"label": "Ask what was on it", "close": 4, "lean": 8}]},
	"past_page2": {"at": "past", "title": "The old teacher", "text": "{who} had a teacher before us, in a hut with one shelf. There was one book they were not to open. They did not open it. They cut out a page without looking, to prove that they could leave the rest, and could not then stay.",
		"options": [{"label": "Read the page together", "qi": 8, "demon": 10, "lean": -6}, {"label": "Seal it in a letter, and address it", "close": 8, "lean": 15}, {"label": "Keep it locked with ours", "close": 6, "learn": 5}]},
	"past_page3": {"at": "past", "title": "The one-shelf hut", "text": "Word comes that the old teacher is dying, and has asked one thing: whether page forty was any good.",
		"options": [{"label": "Send {who} with the page", "chance": "trust", "win": {"learn": 20, "demon": -20, "item": ["manual", 2], "end": "back"}, "fail": {"mine": ["The hut was already swept", -14], "end": "late"}}, {"label": "Go too, and wait outside", "gain": {"rice": -3}, "close": 10, "end": "back"}, {"label": "Answer by letter", "close": -3, "learn": 6, "end": "late"}]},
	"past_wolf1": {"at": "past", "title": "Sleeps in a ring", "text": "{who} turns round three times before lying down, and growls if anybody touches the bowl. They are very sorry about it afterwards.",
		"options": [{"label": "Give {who} a bed by the wall", "close": 8, "mine": ["My back to the wall", 7]}, {"label": "Growl back at {who}", "close": 9}, {"label": "Ask {who} to try chopsticks", "close": 3, "lean": 7}]},
	"past_wolf2": {"at": "past", "title": "The grey mother", "text": "People found {who} at about nine, with a she-wolf who would not leave and had to be driven off with fire. They taught the child to speak, and the first thing the child asked was where she had gone.",
		"options": [{"label": "Leave meat at the edge of the wood", "gain": {"meals": -3}, "close": 8, "lean": 14}, {"label": "Let {who} run at night", "close": 9, "mine": ["The whole ridge under my feet", 9]}, {"label": "Teach {who} to write her a name", "learn": 5, "close": 7}]},
	"past_wolf3": {"at": "past", "title": "Winter at the fence", "text": "The pack is at the fence, thin, in deep snow. The old grey one in front is lame and has no teeth to speak of. She is looking past all of us, at {who}.",
		"options": [{"label": "Open the fence, and let {who} go to her", "chance": "trust", "win": {"beast": 1, "demon": -20, "end": "pack"}, "fail": {"hurt": 45, "end": "howl"}}, {"label": "Feed them all until the thaw", "gain": {"rice": -14}, "virtue": 5, "end": "pack"}, {"label": "Drive them off with fire", "gain": {"hide": 4}, "close": -15, "demon": 15, "end": "howl"}]},
	"past_star1": {"at": "past", "title": "No plans for the autumn", "text": "{who} is cheerful about everything until somebody mentions the autumn. They have given away their winter coat. It was a good coat.",
		"options": [{"label": "Give them a coat for the winter after", "gain": {"hide": -2}, "close": 9}, {"label": "Ask for help with the autumn harvest", "close": 7, "lean": 5}, {"label": "Ask what happens in the autumn", "close": 5, "lean": 7}]},
	"past_star2": {"at": "past", "title": "Two coppers' worth", "text": "When {who} was six, a blind man at a fair read their hand for two coppers and wrote down a date. He was right about the flood. He was right about the brother. The date is this year.",
		"options": [{"label": "Find the blind man", "gain": {"spirit": -3}, "close": 6, "lean": 14}, {"label": "Cast the hand again, with our own art", "learn": 8, "lean": 6, "close": 4}, {"label": "Burn the paper", "close": 8, "demon": 6}]},
	"past_star3": {"at": "past", "title": "The day itself", "text": "It is the day. {who} has washed, and tidied the shelf, and is sitting on the bed with their hands on their knees like somebody waiting for a cart. Outside it is a perfectly ordinary morning.",
		"options": [{"label": "Give them the longest list of chores you can think of", "chance": "trust", "win": {"loyal1": 12, "yoke": [["work", 1.1, 5]], "end": "after"}, "fail": {"hurt": 80, "scar": "limp", "end": "mark"}}, {"label": "Sit on the bed as well", "close": 15, "end": "after"}, {"label": "Set a guard on the room", "close": -3, "mine": ["I died of boredom", -4], "end": "mark"}]},
}

static func pool(g: Dictionary, at: String, s := {}) -> Array:
	return LIST.keys().filter(func(id: String) -> bool:
		var t: Dictionary = LIST[id]
		if t.at != at or g.goal < t.get("goal", 0): return false
		if t.get("two", false) and g.disciples.size() < 2: return false
		if t.get("beds", false) and Person.everyone(g).size() >= Events.beds(g): return false
		if t.get("once", false) and g.told.has(id): return false
		if t.has("sect"): return _fits(g, t, s.sect) if s.get("sect", "") else not sects_for(g, id).is_empty()
		return true)

static func _fits(g: Dictionary, t: Dictionary, sect: String) -> bool:
	return g.sects[sect].rel >= t.sect[0] and g.sects[sect].rel <= t.sect[1]

static func sects_for(g: Dictionary, id: String) -> Array:
	return g.sects.keys().filter(func(s: String) -> bool: return _fits(g, LIST[id], s))

## Fills in who and where, then opens the story, or sends a visitor walking in to bring it.
static func begin(g: Dictionary, ids: Array, e: Dictionary) -> void:
	# A tale needs somebody at home to happen to.
	if ids.is_empty() or present(g, e).is_empty(): return
	# Whatever has been told least comes next, so nothing comes round again while something else is waiting.
	var least: int = ids.reduce(func(v: int, x: String) -> int: return mini(v, g.told.get(x, 0)), 9999)
	var fresh_ids := ids.filter(func(x: String) -> bool: return x != g.last_event and g.told.get(x, 0) <= least)
	e.id = Rng.pick(g, fresh_ids if fresh_ids else ids)
	g.last_event = e.id
	g.told[e.id] = g.told.get(e.id, 0) + 1
	var t: Dictionary = LIST[e.id]
	if t.at in ["matter", "due"]: e.k = Karma.scale(g)
	var party: Array = present(g, e)
	if e.has("trip"): party = party.duplicate()
	party.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.id < b.id)
	var who: Dictionary = _find(g, e.who) if e.has("who") else Rng.pick(g, party)
	e.who = who.id
	var rest: Array = party.filter(func(d: Dictionary) -> bool: return d.id != who.id)
	if t.get("two", false): rest.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return who.bonds.get(a.id, 0.0) < who.bonds.get(b.id, 0.0))
	if not e.has("other"): e.other = rest[0].id if rest else -1
	if t.has("sect") and not e.get("sect", ""): e.sect = Rng.pick(g, sects_for(g, e.id))
	if t.options.any(func(o: Dictionary) -> bool: return o.has("recruit")):
		if not e.has("recruit"):
			e.recruit = Person.create(g, Vector2(World.center(g)))
			if t.has("season"): Admission.season(e.recruit, t.season)
		if Rng.chance(g, t.get("unsure", 0.0)) and not e.recruit.traits.has("prodigy"): e.recruit.traits.append("prodigy")
		if t.options.any(func(o: Dictionary) -> bool: return str(o.get("recruit", "")) == "prodigy") and not e.recruit.traits.has("prodigy"): e.recruit.traits.append("prodigy")
	if e.get("auto", false): _alone(g, e, who)
	elif t.has("guest"): Guests.arrive(g, Guests.stranger(g, e.get("sect", "")), t.guest, e)
	else: g.event = e

## On their own journeys people choose for themselves, by temperament, and tell the story later.
static func _alone(g: Dictionary, e: Dictionary, who: Dictionary) -> void:
	var t: Dictionary = LIST[e.id]
	var temper := Mind.temper(who)
	var best := {}
	var top := -1.0
	for o: Dictionary in t.options:
		if not can(g, e, o) or (o.has("recruit") and Person.everyone(g).size() >= Events.beds(g)): continue
		if o.get("gain", {}).values().any(func(n: int) -> bool: return n < 0): continue
		var v := Rng.between(g, 0.3, 1.0)
		if o.has("chance"): v += temper.brave * 0.9 - (0.7 if percent(g, e, o) < 45 else 0.0)
		if o.has("insight") or o.has("learn"): v += temper.curious * 0.4
		if v > top:
			top = v
			best = o
	if best.is_empty(): return
	var trip := Region.trip(g, e.trip)
	var part := best
	if best.has("chance"):
		trip.well = Rng.chance(g, percent(g, e, best) / 100.0)
		part = best.win if trip.well else best.fail
	var did: String = _words(g, e, best.label)
	var news := _list(g, e, part)
	Sim.say(g, "A letter from %s. %s. We chose: %s%s.%s" % [Lives.short(who), _words(g, e, t.title), did.to_lower(), "" if not best.has("chance") else (", and it went well" if trip.well else ", and it went badly"), " " + news[0].to_upper() + news.substr(1) + "." if news else ""], "info", who.id)
	_apply(g, e, part)

static func present(g: Dictionary, e: Dictionary) -> Array:
	var all: Array = g.disciples if not e.has("trip") or Roam.here(g) else Region.trip(g, e.trip).get("party", [])
	var them: Array = all.filter(func(d: Dictionary) -> bool: return not Myself.is_me(d))
	return them if them else all

static func _find(g: Dictionary, id: int) -> Dictionary:
	for d: Dictionary in Person.everyone(g):
		if d.id == id: return d
	return {}

static func _words(g: Dictionary, e: Dictionary, s: String) -> String:
	var sect: String = e.get("sect", "")
	return s.format({"newcomer": e.get("recruit", {}).get("name", "A stranger"), "who": _find(g, e.who).get("name", "Someone").get_slice(" ", 1), "other": _find(g, e.get("other", -1)).get("name", "another").get_slice(" ", 1),
		"sect": Sects.ALL[sect].name if sect else "", "foe": Sects.ALL[e.foe].name if e.has("foe") else "", "leader": Sects.ALL[sect].leader if sect else "", "above": e.get("above", ""), "was": e.get("was", ""), "house": g.peak.get("name", ""), "place": Region.site(g, e.get("site", -1)).get("name", "")})

static func percent(g: Dictionary, e: Dictionary, o: Dictionary) -> int:
	if o.chance is int: return o.chance
	if o.chance == "trust": return Cast.percent(g, _find(g, e.who))
	if o.chance in ["talk", "fight", "name"]: return Renown.percent(g, o.chance, _find(g, e.who), e.recruit)
	if o.chance == "party":
		var s := Region.site(g, e.site).duplicate()
		if LIST[e.id].at == "road": return clampi(roundi(35 + Region.might(present(g, e)) * 0.7), 10, 94)
		return Region.odds(g, present(g, e), s)
	var d := _find(g, e.who)
	if o.chance in ["heart", "alone"]:
		var v: float = 25 + d.insight * 0.35 + d.mood * 0.2 + (12 if d.traits.has("serene") else 0) + (12 if d.path == "heart" else 0)
		return clampi(roundi(v + (d.loyal * 0.25 if o.chance == "heart" else -8.0)), 8, 92)
	if o.chance == "loyal": return clampi(roundi(d.loyal * 1.1 + 18), 8, 92)
	return clampi(roundi(50 + (Person.might(_find(g, e.who)) - g.sects[e.sect].power * 0.3) * 1.6) + Elements.odds([_find(g, e.who)], Sects.ALL[e.sect].el, 12), 10, 90)

## The options as they stand for this event: what a matter asks for and gives grows with the sect (see Karma.scale).
static func options(e: Dictionary) -> Array:
	var all: Array = LIST[e.id].options
	return all.map(func(o: Dictionary) -> Dictionary: return _scaled(o, e.k)) if e.has("k") else all

static func _scaled(o: Dictionary, k: float) -> Dictionary:
	var out := o.duplicate()
	if out.has("gain"):
		out.gain = {}
		for res: String in o.gain: out.gain[res] = roundi(o.gain[res] * k)
	for part: String in ["win", "fail"]: if out.has(part): out[part] = _scaled(out[part], k)
	return out

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var t: Dictionary = LIST[e.id]
	var opts := []
	for o: Dictionary in options(e): opts.append([_words(g, e, o.label), effect_text(g, e, o), can(g, e, o)])
	# Someone can always walk away, even with empty hands.
	if not opts.any(func(o: Array) -> bool: return o[2]): opts.append(["Leave it be", "Nothing changes", true])
	return {"title": _words(g, e, t.title), "text": _words(g, e, t.text), "options": opts}

static func can(g: Dictionary, e: Dictionary, o: Dictionary) -> bool:
	var bag := Roam.bag(g, Region.trip(g, e.get("trip", -1)))
	for res: String in o.get("gain", {}):
		if o.gain[res] < 0 and bag.get(res, 0) < -o.gain[res]: return false
	for p: String in o.get("pill", {}):
		if o.pill[p] < 0 and g.pills[p] < -o.pill[p]: return false
	return true

static func effect_text(g: Dictionary, e: Dictionary, o: Dictionary) -> String:
	if o.has("chance"):
		var p := percent(g, e, o)
		var first := _list(g, e, {"gain": o.gain}) if o.has("gain") else ""
		return ("%s. " % (first[0].to_upper() + first.substr(1)) if first else "") + "%d%%: %s. Otherwise: %s" % [p, _list(g, e, o.win), _list(g, e, o.fail)]
	var s := _list(g, e, o)
	return s[0].to_upper() + s.substr(1) if s else "Nothing changes"

static func _list(g: Dictionary, e: Dictionary, o: Dictionary) -> String:
	var out := []
	var who: String = _find(g, e.who).get("name", "someone").get_slice(" ", 1)
	var all := "the party's" if e.has("trip") else "everyone's"
	var up := {}
	var down := {}
	for res: String in o.get("gain", {}): (up if o.gain[res] > 0 else down)[res] = absi(o.gain[res])
	if down: out.append("lose " + Sim.cost_text(down))
	if up: out.append("gain " + Sim.cost_text(up))
	for p: String in o.get("pill", {}): out.append("%s %d %s" % ["gain" if o.pill[p] > 0 else "lose", absi(o.pill[p]), Data.PILLS[p].name.to_lower()])
	if o.has("rel"): out.append("relations with the %s %+d" % [Sects.ALL[e.sect].name, o.rel])
	if o.has("power"): out.append("they grow weaker")
	if o.has("mood"): out.append("everyone's mood %+d" % o.mood[1])
	if o.has("mine"): out.append("%s's mood %+d" % [who, o.mine[1]])
	if o.has("insight"): out.append("%s insight %+d" % [all, o.insight])
	if o.has("qi"): out.append("%s Qi %+d" % [all, o.qi])
	if o.has("learn"): out.append("%s's insight %+d" % [who, o.learn])
	if o.has("bond"): out.append("bonds %+d" % o.bond if present(g, e).size() > 1 or not e.has("trip") else "a quiet walk")
	if o.has("hurt"): out.append("%s lose%s %d%% health" % ["the party" if e.has("trip") else ("both" if LIST[e.id].get("two", false) else who), "" if LIST[e.id].get("two", false) else "s", o.hurt])
	if o.has("scar"): out.append("%s gains a %s" % [who, Data.SCARS[o.scar][0].to_lower()])
	if o.has("relic"): out.append("find a treasure")
	if o.has("item"): out.append("%s %s, %s" % ["find a" if e.has("trip") else "gain a", {"weapon": "weapon", "armor": "suit of armour", "manual": "manual", "charm": "treasure"}[o.item[0]], ("%s tier" % Data.ART_TIERS[o.item[1]][0] if o.item[0] == "manual" else Data.GEAR_TIERS[maxi(2, o.item[1]) if o.item[0] == "charm" else o.item[1]][0].to_lower())])
	if o.has("beast"): out.append("%s gains a spirit beast" % who)
	if o.has("loyal"): out.append("everyone's loyalty %+d" % o.loyal)
	if o.has("loyal1"): out.append("%s's loyalty %+d" % [who, o.loyal1])
	if o.has("pair"): out.append("both moods %+d" % o.pair[1])
	if o.has("loyal2"): out.append("both lose %d loyalty" % -o.loyal2)
	if o.has("demon"): out.append("%s's inner demon %+d" % [who, o.demon])
	if o.has("foe"): out.append("relations with the %s %+d" % [Sects.ALL[e.foe].name, o.foe])
	if o.has("wed"): out.append("they marry, and never forget who said yes")
	if o.has("duel"): out.append("the loser is badly hurt, and there is an end to it" if o.duel == "blood" else "the loser is bruised")
	if o.has("betray"): out.append("they leave in the night, and not with empty hands")
	if o.has("release"): out.append("they leave as a friend")
	if o.has("depart"): out.append("%s leaves, and will come back changed" % who)
	if o.has("reveal"): out.append("learn of %d places" % o.reveal)
	if o.has("recruit"): out.append("gain a disciple" if not o.has("late") else "gain a disciple with weak roots, and nobody knows what is asleep in them")
	if o.has("student"): out.append("%s teaches them" % who)
	if o.has("part"): out.append("a marriage ends")
	if o.has("raid"): out.append("they attack within a day")
	if o.has("storm"): out.append("a great beast attacks within a day")
	if o.has("house"): out.append("closeness %+d" % o.house)
	if o.has("partways"): out.append("they become a sect of their own, %s" % ("and a friend" if o.partways > 0 else "and no friend of ours"))
	if o.has("lose_day"): out.append("a day's delay")
	if o.has("fame"): out.append("fame %+d" % o.fame)
	if o.has("virtue"): out.append("virtue %+d" % o.virtue)
	if o.has("leap"): out.append("%s gathers all the Qi they can hold" % who)
	for y: Array in o.get("yoke", []): out.append(Karma.yoke_text(y[0], y[1], y[2]))
	if o.has("delay"): out.append("the next attack comes %d days %s" % [absi(o.delay), "later" if o.delay > 0 else "sooner"])
	if o.has("wreck"): out.append("a building is lost")
	if o.has("gone"): out.append("%s leaves us" % who)
	if o.has("close"): out.append("%s's closeness to you %+d" % [who, o.close])
	if o.has("lean"): out.append("it will %s when the day comes" % ("help" if o.lean > 0 else "weigh on them"))
	if o.has("race"): out.append("it brings them closer" if o.race > 0 else ("it drives them apart" if o.race < 0 else "it goes on as before"))
	if o.has("settle"): out.append("and that will settle it")
	if o.has("end"): out.append("and that will be the end of it")
	if o.has("then"): out.append("something may come of it")
	return ", ".join(out)

static func choose(g: Dictionary, i: int) -> void:
	var e: Dictionary = g.event
	var t: Dictionary = LIST[e.id]
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	if t.at == "matter": g.karma.n += 1
	var all := options(e)
	if i >= all.size():
		g.event = {}
		return
	var o: Dictionary = all[i]
	if t.at == "past": Cast.chose(g, e.id, _find(g, e.who), i)
	if not o.has("chance"):
		g.event = {}
		_apply(g, e, o)
		return
	var won := Rng.chance(g, percent(g, e, o) / 100.0)
	g.event = {}
	# What was paid is gone either way.
	if o.has("gain"): _apply(g, e, {"gain": o.gain})
	Sim.say(g, "%s: %s." % ["It worked" if won else "It went badly", _list(g, e, o.win if won else o.fail)], "good" if won else "bad", e.who)
	_apply(g, e, o.win if won else o.fail)

static func _apply(g: Dictionary, e: Dictionary, o: Dictionary) -> void:
	var here := present(g, e).duplicate()
	var who := _find(g, e.who)
	var other := _find(g, e.get("other", -1))
	var trip := Region.trip(g, e.get("trip", -1))
	for res: String in o.get("gain", {}):
		# What a party finds has to be carried home first.
		if o.gain[res] > 0 and trip: trip.loot[res] = trip.loot.get(res, 0) + o.gain[res]
		else:
			var bag := Roam.bag(g, trip)
			bag[res] = maxi(0, bag.get(res, 0) + o.gain[res])
	for p: String in o.get("pill", {}): g.pills[p] = maxi(0, g.pills[p] + o.pill[p])
	if o.has("rel"): Sects.change(g, e.sect, o.rel, LIST[e.id].title)
	if o.has("power"): g.sects[e.sect].power = maxf(20, g.sects[e.sect].power + o.power)
	if o.has("mood"): for d: Dictionary in Person.everyone(g): Person.feel(g, d, o.mood[0], o.mood[1], 3)
	if who:
		if o.has("mine"):
			Person.feel(g, who, o.mine[0], o.mine[1], 3)
			Mind.remember(g, who, "event", o.mine[0], o.mine[1] * 0.7)
		if o.has("learn"): who.insight = minf(100, who.insight + o.learn)
		if o.has("scar"): Person.scar(g, who, o.scar)
	for d: Dictionary in here:
		if o.has("insight"): d.insight = minf(100, d.insight + o.insight)
		if o.has("qi"): Cultivation.gain(g, d, o.qi)
	if o.has("bond"):
		if trip:
			for a: Dictionary in here: for b: Dictionary in here: if a.id < b.id: Person.change_bond(g, a, b, o.bond)
		elif who and other: Person.change_bond(g, who, other, o.bond)
	if o.has("hurt"):
		var hit: Array = here if trip else ([who, other] if LIST[e.id].get("two", false) else [who])
		for d: Dictionary in hit:
			if d: d.hp = maxf(4, d.hp * (1 - o.hurt / 100.0))
		for d: Dictionary in here:
			if trip and o.hurt >= 40: Mind.remember(g, d, "danger", "We nearly died at %s" % Region.site(g, e.site).name, -7)
	if o.has("relic"):
		_found(g, Arms.roll(g, "charm", 2 + int(Rng.chance(g, 0.3))), trip, who)
	if o.has("item"):
		var tier: int = o.item[1]
		if o.item[0] == "manual": _found(g, Items.manual(g, Arts.invent(g, "heart" if Rng.chance(g, 0.4) else "form", Rng.pick(g, Data.ELS), tier, "")), trip, who)
		else: _found(g, Arms.roll(g, o.item[0], tier), trip, who)
	if o.has("beast"): Items.receive(g, who, Arms.roll(g, "beast", o.beast))
	if o.has("loyal"): for d: Dictionary in g.disciples: Lives.loyalty(g, d, o.loyal, LIST[e.id].title)
	if o.has("loyal1"): Lives.loyalty(g, who, o.loyal1, LIST[e.id].title)
	for d: Dictionary in [who, other]:
		if d and o.has("loyal2"): Lives.loyalty(g, d, o.loyal2, LIST[e.id].title)
		if d and o.has("pair"): Person.feel(g, d, o.pair[0], o.pair[1], 4)
	if o.has("demon") and who: who.demon = clampf(who.demon + o.demon, 0, 100)
	if o.has("foe"): Sects.change(g, e.foe, o.foe, LIST[e.id].title)
	if o.has("wed") and who and other: Lives.wed(g, who, other, true)
	if o.has("duel") and who and other:
		Lives.duel(g, who, other, o.duel == "blood")
		if o.duel == "blood":
			for d: Dictionary in [who, other]: d.feud = -1
			Person.change_bond(g, who, other, maxf(0, -20 - who.bonds.get(other.id, 0.0)))
	if o.has("betray") and who: Lives.betray(g, who, e.sect)
	if o.has("release") and who:
		Sim.say(g, "%s left for the %s, and bowed at the gate." % [who.name, Sects.ALL[e.sect].name], "info")
		Saga.leave(g, who, e.sect, "friend")
		Person.remove(g, who, false)
	if o.has("depart") and who:
		Saga.leave(g, who, "", "friend" if Rng.chance(g, 0.75) else "foe")
		Sim.say(g, "%s went down the steps two at a time, and waved from the pass." % who.name, "info")
		Person.remove(g, who, false)
	if who and (o.has("close") or o.has("lean") or o.has("end")): Cast.answer(g, who, o)
	if o.has("race"): Rivalry.answer(g, e, o)
	if o.has("fame"): g.fame = maxi(0, g.fame + o.fame)
	if o.has("virtue"):
		g.virtue = clampf(g.virtue + o.virtue, -100, 100)
		if o.virtue >= 5 and who: Renown.thank(g, who, Region.site(g, e.site).name if trip else "", 0.3)
	if o.has("leap") and who: Cultivation.gain(g, who, Cultivation.need(who))
	for y: Array in o.get("yoke", []): Karma.yoke(g, y[0], y[1], y[2])
	if o.has("delay") and not g.raid_warned: g.next_raid = maxi(int(g.time) + Data.DAY, g.next_raid + o.delay * Data.DAY)
	if o.has("wreck"): Karma.wreck(g)
	if o.has("gone") and who:
		Sim.say(g, "%s went down the stair with a bundle, and did not look back." % who.name, "bad")
		Person.remove(g, who, false)
	if o.has("reveal"):
		var n := Region.reveal(g, o.reveal)
		Sim.say(g, "%d new places marked on the map." % n if n else "Every place they name is already on our map.", "good")
	if o.has("recruit") and (not trip or Person.everyone(g).size() < Events.beds(g) + 1):
		var r: Dictionary = e.recruit
		if str(o.recruit) == "plain": Person.lose(g, r, "prodigy")
		if not r.has("came"): Renown.mark(r, "tale", {}, LIST[e.id].title)
		if trip:
			r.pos = Vector2(World.center(g))
			here.append(r)
			if Roam.here(g): g.disciples.append(r)
			else: trip.party.append(r)
		else: g.disciples.append(r)
		Sim.say(g, "%s joins the sect." % r.name, "good", r.id)
	if o.has("student") and who:
		var r: Dictionary = e.recruit
		Person.change_bond(g, who, r, 30)
		Lineage.take(g, who.id, r)
		Mind.remember(g, r, "taught", "%s found me and brought me home" % Lives.short(who), 9, who.id)
	if o.has("part") and who: Lives.part(g, who)
	if o.has("raid"):
		g.raid_kind = "rival"
		g.raid_sect = e.sect
		g.next_raid = mini(g.next_raid, g.time + int(0.8 * Data.DAY))
	if o.has("storm"):
		g.raid_kind = "beast"
		g.raid_sect = ""
		g.omen = 1.4
		g.next_raid = mini(g.next_raid, g.time + int(0.8 * Data.DAY))
	if o.has("house") and g.peak: g.peak.bond = clampf(g.peak.bond + o.house, 0, 100)
	if o.has("partways") and g.peak: Peak.part(g, o.partways > 0)
	if o.has("then"): g.later.append({"id": o.then[0], "at": g.time + int(o.then[1] * Rng.between(g, 0.8, 1.3) * Data.DAY), "who": e.who, "sect": e.get("sect", "")})
	if o.has("lose_day") and trip:
		if Roam.here(g): g.time += o.lose_day * Data.DAY
		else: trip.at += o.lose_day * Data.DAY

## What turns up at home belongs to the sect. What turns up on the road belongs to whoever bent down.
static func _found(g: Dictionary, it: Dictionary, trip: Dictionary, who: Dictionary) -> void:
	if trip and who: trip.finds.append([who.id, it])
	elif it.slot == "manual":
		Arts.shelve(g, it.art)
		Sim.say(g, "A manual for our shelves: %s, %s." % [it.name, Items.tier_text(it)], "good")
	else:
		g.vault.append(it)
		Sim.say(g, "In the stores now: %s, %s." % [it.name, Items.tier_text(it)], "good")
