class_name FirstLore
## The words of the first days (see First). {a} is who wants to hold what is left, {b} who wants to get away from it,
## {c} who does not know yet how gifted they are.

## Who each of the three may be: past (a key of Origins): [the line that introduces them, traits, root, skill].
const FOUNDERS := {
	"a": {
		"guard": ["%s left a beacon unlit once. Since then no lamp near them has ever gone out.", ["diligent", "hardy"], "earth", "combat"],
		"healer": ["%s carries a doctor's bag, and has not opened it for two years.", ["warm", "diligent"], "wood", "alchemy"],
		"ferry": ["%s has carved a notch for every day of waiting. The stick is full.", ["serene", "diligent"], "water", "build"]},
	"b": {
		"thief": ["%s found the way up here in the dark, and will not say how.", ["reckless", "curious"], "metal", "combat"],
		"dice": ["%s keeps looking back down the path. Nobody is there. They keep looking.", ["reckless", "hardy"], "fire", "talk"],
		"wolf": ["%s sleeps outside, on the side the wind comes from.", ["reckless", "hardy"], "fire", "combat"]},
	"c": {
		"page": ["%s was sent away by a teacher for asking what page forty said.", ["curious", "timid"], "metal", "craft"],
		"twin": ["%s still leaves half of every meal for somebody who is not here.", ["warm", "curious"], "water", "alchemy"],
		"prince": ["%s folds their one good shirt as if somebody else used to do it.", ["serene", "curious"], "wood", "craft"]},
}

## The scenes, in order: hour of the game at which each may come, title, text, and what can be done.
## An answer: [label, what it does, what came of it] and, when it can fail, + [percent, what failure does, what came of that].
const SCENES := {
	"gate": {"at": 6.0, "title": "The broken gate 残门", "text": "There was a sect here once. Its gate stands on one leg, and somebody has cut the name off it with a single stroke.\n\n{la}\n{lb}\n{lc}\n\nIt is morning. By tonight you need a roof. Where do we begin?", "opts": [
		["Dig below the gate", {"spirit": 4, "insight": 4, "flag": "slip"}, "Under the threshold stood a jar with four spirit stones in it, and a slip of jade that was still warm."],
		["Cut timber, all four of us", {"wood": 24, "bonds": 4}, "Nobody said much. By noon there was enough for a roof, and four people with blisters in the same places."],
		["Sit down and eat together first", {"meals": -2, "mood": 10, "bonds": 9}, "The rice was burnt. It is what everybody will talk about in twenty years."]]},
	"words": {"at": 14.0, "title": "Whose mountain is it 谁说了算", "text": "{a} wants a wall before anything else: whoever cut that name off may come back. {b} says that people who begin with a wall have already lost. They are both quite loud by now.\n\n{c} is holding the only hammer. All three are looking at you.", "opts": [
		["{a} is right. We hold what we have", {"side": "a", "stone": 18}, "{a} nodded and went for stones. {b} helped carry, and dropped every third one."],
		["{b} is right. Leave the gate open", {"side": "b", "fame": 3, "mood": 4}, "{b} hung a lamp in the broken gate. One can see it from the valley road."],
		["Ask {c}, who has said nothing", {"side": "c", "bonds": 6}, "{c} said that a gate is both. It was quiet for a while, and then {b} laughed, and then {a} did."]]},
	"stranger": {"at": 18.5, "title": "Somebody at the gate", "text": "Just before dark somebody falls through the broken gate and does not get up. A sword wound, two days old. In their fist is half of an iron token, broken clean through.\n\nFar down the path a dog barks once, and stops.", "opts": [
		["Carry them in. Use the herbs", {"herbs": -2, "virtue": 5, "flag": "in"}, "It took both herbs and most of the night. They are breathing. They have not let go of the token."],
		["Hide them, and sweep the blood off the path", {"virtue": 3, "flag": "in hidden"}, "They lie under the floor of the old gatehouse now. {b} swept the path twice, the second time backwards."],
		["Put down water, and close what is left of the gate", {"virtue": -6, "demon": 4}, "In the morning the bowl was empty, and there was nobody there. {c} has not spoken to you since."]]},
	"night": {"at": 45.0, "title": "Those who came after", "text": "Two riders stop in front of the gate with grey dogs. They are polite. They are looking for a thief who took something from their master, and they look at the ground while they say it.", "opts": [
		["Nobody has come through here", {}, "They thanked us. The dogs did not want to go, and looked back until the bend.", 50, {"fight": 3}, "One of the dogs had lain down on the gatehouse floor. \"Ah,\" said the rider, and let go of the leads."],
		["Take them from us, if you can", {"fight": 2, "fame": 5, "bonds": 6}, "The riders smiled and turned their horses. They left the dogs."],
		["Under the floor of the gatehouse", {"spirit": 12, "virtue": -14, "demon": 6, "flag": "sold"}, "They paid. Nobody ate that evening. {b} has moved their blanket to the other side of the fire."]]},
	"alone": {"at": 45.0, "title": "Those who came after", "text": "Grey dogs come out of the trees at night, without a rider and without a sound. They have followed the smell of blood up to our gate. Whoever was bleeding is no longer here. We are.", "opts": [
		["Stand together in the gate", {"fight": 2, "bonds": 6}, "Four people, one gate, and it was just wide enough."],
		["Fire in the gate, and stay behind it", {"wood": -10, "fight": 1}, "One of them came through the fire all the same."]]},
	"stone": {"at": 53.5, "title": "The name comes back 残门剑影", "text": "The sun comes over the ridge and through the broken gate. Where the name was cut away, the light goes on, and lies down across the valley: not the shadow of a gate but that of a sword, as long as the whole mountain.\n\nThe stone is singing. The point of the shadow rests on {c}, who has gone quite pale.", "opts": [
		["{c}, take hold of it", {"gift": "swordheart", "own": 12, "fame": 4}, "{c} closed a hand round nothing at all, and the valley rang. When the light had gone they were still holding it.", 60, {"own": 20, "ownmood": -8}, "For one breath {c} held it. Then the sun was a hand higher, and it was only a gate. They remember every bit of it."],
		["All of us. Nobody lets go", {"insight": 14, "bonds": 12}, "Four hands on cold stone. It was not a sword then but a voice, and it said one word, and each of us heard a different one."],
		["Do not touch it. Bow", {"spirit": 10, "virtue": 5, "mood": 5}, "We bowed until the light had gone. On the threshold lay ten spirit stones in a row, as if somebody had counted them out."]]},
	"wakes": {"at": 78.0, "title": "They open their eyes", "text": "", "opts": [
		["There is a bed for you here", {"join": 1, "virtue": 2}, "{n} asked which of the brooms was theirs."],
		["Rest, and go when you can walk", {"virtue": 5, "spirit": 8, "insight": 5}, "They left at dawn four days later. The bed was made, and there were eight spirit stones under the pillow."]]},
	"token": {"at": 78.0, "title": "Half of a token", "text": "This morning half of an iron token hangs on the broken gate, tied there with a thread. It is clean. {a} has turned it over and over. There is one word on it: the first half of the name that used to be on our gate.\n\nWhoever hung it there could have come in.", "opts": [
		["Leave it where it hangs", {"demon": 3, "fame": 2}, "It turns in the wind, and in the evening it points at your window."],
		["Keep it, and ask in the villages", {"insight": 8, "virtue": 2}, "Nobody knew the name. Two people asked us, quite softly, not to say it again."],
		["Bury it below the gate", {"virtue": 6, "mood": -4}, "{b} dug the hole. {c} said something over it that none of us had taught them."]]},
	"name": {"at": 290.0, "title": "The other half", "text": "The other half of the token lies on the threshold this morning, wrapped in grey hair. There are no tracks in the dew.\n\nThe two halves fit. All of you have read the name now, once, and nobody has said it aloud. {b} says to throw it into the river. {a} says that a name is a debt. {c} only looks at the gate.", "opts": [
		["Carve the old name below our own", {"fame": 8, "insight": 6, "fight": 3}, "It took {c} one morning. By evening the dogs were there, as if they had been waiting for the last stroke."],
		["Melt both halves, and cast a small bell", {"demon": -8, "mood": 8}, "It has a crack, and it rings all the same. It hangs in the gate, and whoever comes home late touches it."],
		["Give it to the river, one half at a time", {"virtue": 6, "spirit": 6, "bonds": 5}, "The first half sank. The second one floated for a while, which iron does not do."]]},
}

## Who the stranger was: [what they say, name of the past, stage, law, skill, traits, demon].
const STRANGERS := {
	"heir": ["\"I was nine when they cut the name off that gate,\" says {n}. \"I was inside. I have carried half of it for eleven years, and I wanted to put it back before I died.\" They look at the four of you, and at the roof. \"You have built on it. Good.\"", 3, "metal", "combat", ["diligent", "hardy"], 5.0],
	"courier": ["\"Is this the mountain with the gate?\" asks {n}. \"Then I am not late.\" They carry a letter with no name on it, and it is for whoever lives here. It says: do not let them finish the name. {n} has not read it. They would like to know what it says.", 2, "water", "alchemy", ["curious", "warm"], 0.0],
	"runaway": ["\"They were not lying,\" says {n}. \"I did take something from their master. I took myself.\" There is a black vein below the bandage, thin as a hair, and it moves a little while they talk.", 4, "fire", "combat", ["reckless", "serene"], 34.0],
}
