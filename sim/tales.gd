class_name Tales
## Stories written as data. Each option lists what it does; the text shown to the player is made from that same list,
## so a choice can never say one thing and do another.
## at: "home", "road", or a kind of place. sect: [lowest, highest] relations of a sect that fits. two: needs a second person.
## Effects: gain {res: n}, pill {id: n}, mood [text, n] for everyone, mine [text, n], insight / qi for those present,
## learn (one person), hurt %, bond, rel, power, scar, relic, item [slot, tier], beast tier, reveal, recruit, raid, lose_day,
## loyal for all, loyal1 for {who}, loyal2 for {who} and {other}, pair [text, n] for both, demon, foe (relations with {foe}),
## wed, duel, betray, release, and chance: %, "party", "one", "heart", "alone" or "loyal", with win and fail.
## Tales marked "called" never come by chance: something in the rules begins them.

const LIST := {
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
	# --- places ---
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
	if ids.is_empty(): return
	var fresh_ids := ids.filter(func(x: String) -> bool: return x != g.last_event)
	e.id = Rng.pick(g, fresh_ids if fresh_ids else ids)
	g.last_event = e.id
	g.told[e.id] = g.told.get(e.id, 0) + 1
	var t: Dictionary = LIST[e.id]
	var party: Array = present(g, e)
	if party.is_empty(): return
	if e.has("trip"): party = party.duplicate()
	party.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.id < b.id)
	var who: Dictionary = _find(g, e.who) if e.has("who") else Rng.pick(g, party)
	e.who = who.id
	var rest: Array = party.filter(func(d: Dictionary) -> bool: return d.id != who.id)
	if t.get("two", false): rest.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return who.bonds.get(a.id, 0.0) < who.bonds.get(b.id, 0.0))
	if not e.has("other"): e.other = rest[0].id if rest else -1
	if t.has("sect") and not e.get("sect", ""): e.sect = Rng.pick(g, sects_for(g, e.id))
	if t.options.any(func(o: Dictionary) -> bool: return o.has("recruit")):
		e.recruit = Person.create(g, Vector2(World.center(g)))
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
	return Region.trip(g, e.trip).get("party", []) if e.has("trip") else g.disciples

static func _find(g: Dictionary, id: int) -> Dictionary:
	for d: Dictionary in Person.everyone(g):
		if d.id == id: return d
	return {}

static func _words(g: Dictionary, e: Dictionary, s: String) -> String:
	var sect: String = e.get("sect", "")
	return s.format({"newcomer": e.get("recruit", {}).get("name", "A stranger"), "who": _find(g, e.who).get("name", "Someone").get_slice(" ", 1), "other": _find(g, e.get("other", -1)).get("name", "another").get_slice(" ", 1),
		"sect": Sects.ALL[sect].name if sect else "", "foe": Sects.ALL[e.foe].name if e.has("foe") else "", "leader": Sects.ALL[sect].leader if sect else "", "place": Region.site(g, e.get("site", -1)).get("name", "")})

static func percent(g: Dictionary, e: Dictionary, o: Dictionary) -> int:
	if o.chance is int: return o.chance
	if o.chance == "party":
		var s := Region.site(g, e.site).duplicate()
		if LIST[e.id].at == "road": return clampi(roundi(35 + Region.might(present(g, e)) * 0.7), 10, 94)
		return Region.odds(g, present(g, e), s)
	var d := _find(g, e.who)
	if o.chance in ["heart", "alone"]:
		var v: float = 25 + d.insight * 0.35 + d.mood * 0.2 + (12 if d.traits.has("serene") else 0) + (12 if d.path == "heart" else 0)
		return clampi(roundi(v + (d.loyal * 0.25 if o.chance == "heart" else -8.0)), 8, 92)
	if o.chance == "loyal": return clampi(roundi(d.loyal * 1.1 + 18), 8, 92)
	return clampi(roundi(50 + (Person.might(_find(g, e.who)) - g.sects[e.sect].power * 0.3) * 1.6), 10, 90)

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var t: Dictionary = LIST[e.id]
	var opts := []
	for o: Dictionary in t.options: opts.append([_words(g, e, o.label), effect_text(g, e, o), can(g, e, o)])
	# Someone can always walk away, even with empty hands.
	if not opts.any(func(o: Array) -> bool: return o[2]): opts.append(["Leave it be", "Nothing changes", true])
	return {"title": _words(g, e, t.title), "text": _words(g, e, t.text), "options": opts}

static func can(g: Dictionary, e: Dictionary, o: Dictionary) -> bool:
	for res: String in o.get("gain", {}):
		if o.gain[res] < 0 and g.stock[res] < -o.gain[res]: return false
	for p: String in o.get("pill", {}):
		if o.pill[p] < 0 and g.pills[p] < -o.pill[p]: return false
	return true

static func effect_text(g: Dictionary, e: Dictionary, o: Dictionary) -> String:
	if o.has("chance"):
		var p := percent(g, e, o)
		return "%d%%: %s. Otherwise: %s" % [p, _list(g, e, o.win), _list(g, e, o.fail)]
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
	if o.has("item"): out.append("%s %s, %s tier" % ["find a" if e.has("trip") else "gain a", {"weapon": "weapon", "armor": "suit of armour", "manual": "manual", "charm": "treasure"}[o.item[0]], Data.TIERS[o.item[1]][0]])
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
	if o.has("reveal"): out.append("learn of %d places" % o.reveal)
	if o.has("recruit"): out.append("gain a disciple")
	if o.has("student"): out.append("%s teaches them" % who)
	if o.has("part"): out.append("a marriage ends")
	if o.has("raid"): out.append("they attack within a day")
	if o.has("lose_day"): out.append("a day's delay")
	return ", ".join(out)

static func choose(g: Dictionary, i: int) -> void:
	var e: Dictionary = g.event
	var t: Dictionary = LIST[e.id]
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	if i >= t.options.size():
		g.event = {}
		return
	var o: Dictionary = t.options[i]
	if not o.has("chance"):
		g.event = {}
		_apply(g, e, o)
		return
	var won := Rng.chance(g, percent(g, e, o) / 100.0)
	g.event = {}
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
		else: g.stock[res] = maxi(0, g.stock[res] + o.gain[res])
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
		_found(g, Items.make(g, "charm", Rng.pick(g, Data.GEAR.charm.keys()), 2 + int(Rng.chance(g, 0.3))), trip, who)
	if o.has("item"):
		var tier: int = o.item[1]
		if o.item[0] == "manual": _found(g, Items.manual(g, Arts.invent(g, "heart" if Rng.chance(g, 0.4) else "form", Rng.pick(g, Data.ELS), tier, "")), trip, who)
		else: _found(g, Items.make(g, o.item[0], Rng.pick(g, Data.GEAR[o.item[0]].keys()), tier), trip, who)
	if o.has("beast"): Items.receive(g, who, Items.make(g, "beast", Rng.pick(g, Data.GEAR.beast.keys()), o.beast))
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
		Person.remove(g, who, false)
	if o.has("reveal"):
		var n := Region.reveal(g, o.reveal)
		Sim.say(g, "%d new places marked on the map." % n if n else "Every place they name is already on our map.", "good")
	if o.has("recruit") and (not trip or Person.everyone(g).size() < Events.beds(g) + 1):
		var r: Dictionary = e.recruit
		if trip:
			r.pos = Vector2(World.center(g))
			trip.party.append(r)
		else: g.disciples.append(r)
		Sim.say(g, "%s joins the sect." % r.name, "good", r.id)
	if o.has("student") and who:
		var r: Dictionary = e.recruit
		r.master = who.id
		who.student = r.id
		Person.change_bond(g, who, r, 40)
		Mind.remember(g, r, "taught", "%s found me and brought me home" % Lives.short(who), 9, who.id)
	if o.has("part") and who: Lives.part(g, who)
	if o.has("raid"):
		g.raid_kind = "rival"
		g.raid_sect = e.sect
		g.next_raid = mini(g.next_raid, g.time + int(0.8 * Data.DAY))
	if o.has("lose_day") and trip: trip.at += o.lose_day * Data.DAY

## What turns up at home belongs to the sect. What turns up on the road belongs to whoever bent down.
static func _found(g: Dictionary, it: Dictionary, trip: Dictionary, who: Dictionary) -> void:
	if trip and who: trip.finds.append([who.id, it])
	elif it.slot == "manual":
		Arts.shelve(g, it.art)
		Sim.say(g, "A manual for our shelves: %s, %s tier." % [it.name, Data.TIERS[it.tier][0]], "good")
	else:
		g.vault.append(it)
		Sim.say(g, "In the stores now: %s, %s tier." % [it.name, Data.TIERS[it.tier][0]], "good")
