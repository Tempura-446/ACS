class_name Mounts
## The mountains of the other sects 诸宗山门, each drawn by hand in its own manner: a court on a lake, a fortress of forges, a web
## of red lanes. The same ground is walked on a visit and stormed in a war. What a sect can pay for stands; what it cannot is a bare
## foundation, and may be a hall by the next visit.
##
## PEAKS[id].draw is a list of strokes, laid down in order on SIZE x SIZE tiles with the middle line at x = 26:
##   [land, "o", x, y, rx, ry]          an oval of "grass", "water" or "rock"
##   [land, "r", x0, y0, x1, y1]        a rectangle of it
##   [land, "ring", x, y, rx, ry, w]    an oval band, w wide, inside that edge
##   ["way", floor, width, x, y, x, y…] a road along these points; it lies dry even over water, floor "" is trodden earth
##   ["pave", floor, x0, y0, x1, y1]
##   ["wall", x0, y0, x1, y1]           four walls;  ["line", x, y, x, y…] a wall along these points;  ["open", x0, y0, x1, y1] a gap
##   ["room", type, x, y]               in the order in which the sect builds them: the first `core` always stand
##   ["set", ornament, x, y, x, y…]
##   ["twin", …]                        any of these, and its mirror image on the other side of the middle line

const SIZE := 52
const MID := 26
## Where things happen, unless a peak says otherwise: the camp at the foot, the yard behind the gate, the front of the great hall, where
## those stand who come over the wall by night, the top of the goat path, and the square where people meet on a peaceful day.
const MARKS := {"camp": Vector2(26, 43), "gate": Vector2(26, 29), "hall": Vector2(26, 19), "night": Vector2(26, 37), "path": Vector2(41, 15), "square": Vector2(26, 24)}
const DOORS := {"inn": ["guest", "dorm", "long", "kitchen"], "store": ["market", "treasury", "outer", "loom"], "herbs": ["infirmary", "alchemy", "garden", "hall"], "smith": ["forge", "yard", "kiln", "tower"], "sale": ["library", "stage", "teach", "law", "ancestral"]}

const PEAKS := {
	"iron": {"style": "A fortress of forges", "han": "铁壁熔城", "text": "Three walls, one inside the other, and a fire behind each of them. The gates do not face each other: whoever gets through the first has to walk along the second.",
		"wild": [-0.05, -0.6, 0.12], "core": 7, "marks": {"gate": Vector2(26, 33), "square": Vector2(26, 27)},
		"draw": [["grass", "r", 8, 5, 44, 37], ["wall", 8, 5, 44, 37], ["open", 24, 37, 28, 37], ["wall", 14, 9, 38, 30], ["open", 24, 30, 28, 30], ["wall", 19, 12, 33, 23], ["open", 24, 23, 28, 23],
			["way", "slate", 3, 26, 44, 26, 18], ["way", "slate", 3, 10, 34, 42, 34], ["way", "slate", 2, 11, 8, 11, 34], ["way", "slate", 2, 41, 8, 41, 34], ["pave", "carpet", 25, 17, 27, 21], ["pave", "sand", 20, 24, 32, 28], ["way", "", 2, 41, 15, 34, 15], ["open", 38, 14, 38, 16], ["open", 33, 14, 33, 16],
			["room", "great", 24, 13], ["room", "forge", 15, 24], ["room", "forge", 34, 24], ["room", "tower", 20, 32], ["room", "tower", 31, 32], ["room", "treasury", 21, 14], ["room", "dorm", 15, 11], ["room", "kiln", 35, 11], ["room", "dorm", 15, 16], ["room", "forge", 34, 18], ["room", "yard", 9, 12],
			["room", "infirmary", 15, 20], ["room", "market", 9, 29], ["room", "library", 9, 24], ["room", "law", 9, 18], ["room", "tower", 9, 6], ["room", "tower", 42, 6], ["room", "cell", 42, 21],
			["twin", "set", "brazier", 23, 27, 23, 35, 20, 29], ["twin", "set", "pagoda", 12, 32], ["twin", "set", "lion", 23, 39]]},
	"reed": {"style": "A court on the lake", "han": "水上苇庭", "text": "Seven islands and the bridges between them. The healers say the water keeps fevers out. It also keeps out everybody who cannot say which bridge is the real one.",
		"wild": [-0.6, -0.1, 0.3], "core": 6, "marks": {"gate": Vector2(26, 31), "square": Vector2(26, 26), "path": Vector2(43, 18)},
		"draw": [["water", "o", 26, 21, 23, 19], ["grass", "o", 26, 17, 8, 6], ["grass", "o", 26, 29, 7, 4.5], ["twin", "grass", "o", 12, 18, 5.5, 4.5], ["twin", "grass", "o", 14, 29, 4.5, 3.6], ["grass", "o", 26, 6, 6, 3.5],
			["way", "slate", 3, 26, 44, 26, 19], ["twin", "way", "sand", 1.6, 19, 29, 14, 29, 12, 20], ["twin", "way", "sand", 1.6, 12, 18, 20, 18], ["way", "sand", 1.6, 31, 17, 31, 8, 26, 8], ["way", "", 1.6, 47, 18, 38, 18], ["pave", "jade", 24, 17, 28, 20],
			["room", "great", 24, 13], ["room", "infirmary", 21, 26], ["room", "infirmary", 29, 26], ["room", "library", 9, 15], ["room", "dorm", 40, 15], ["room", "garden", 13, 26], ["room", "garden", 37, 26], ["room", "ancestral", 25, 4], ["room", "library", 13, 16], ["room", "teach", 36, 14], ["room", "alchemy", 19, 14], ["room", "market", 10, 29], ["room", "guest", 38, 29], ["room", "forge", 30, 18],
			["twin", "set", "basin", 23, 21, 22, 30], ["twin", "set", "blossom", 19, 18, 9, 20, 17, 31, 23, 6]]},
	"cinder": {"style": "Kilns in a crater", "han": "赤炉火口", "text": "A dead volcano that is not quite dead. The furnaces stand round the rim in a ring, and the oldest one in the middle has not gone out in three hundred years.",
		"wild": [0.1, -0.7, 0.05], "core": 7, "marks": {"gate": Vector2(26, 31), "hall": Vector2(26, 17), "square": Vector2(26, 30)},
		"draw": [["rock", "o", 26, 21, 24, 20], ["grass", "o", 26, 21, 20, 16], ["twin", "grass", "r", 11, 29, 17, 34], ["rock", "ring", 26, 23, 8, 5.4, 2], ["water", "o", 26, 23, 5, 2.6], ["way", "sand", 3, 26, 44, 26, 30], ["way", "sand", 2.4, 26, 30, 15, 28, 11, 21, 15, 14, 26, 16, 37, 14, 41, 21, 37, 28, 26, 30], ["way", "", 2, 48, 15, 37, 15],
			["room", "great", 24, 9], ["room", "alchemy", 12, 23], ["room", "alchemy", 38, 23], ["room", "alchemy", 13, 15], ["room", "alchemy", 37, 11], ["room", "kiln", 18, 32], ["room", "market", 31, 32], ["room", "treasury", 21, 11], ["room", "dorm", 17, 10], ["room", "dorm", 32, 9], ["room", "kiln", 9, 19], ["room", "forge", 32, 24], ["room", "library", 16, 23], ["room", "infirmary", 40, 18], ["room", "garden", 12, 30], ["room", "guest", 37, 30],
			["twin", "set", "brazier", 17, 21, 20, 28, 20, 18, 23, 15, 23, 36], ["twin", "set", "lion", 23, 40]]},
	"moss": {"style": "Halls inside the rock", "han": "苔洞幽居", "text": "From outside it is a hill. Inside there are nine caves with a crooked passage through all of them, and a hermit in each who would rather you had knocked.",
		"wild": [0.9, -0.9, 0.5], "core": 6, "marks": {"gate": Vector2(26, 32), "hall": Vector2(26, 14), "square": Vector2(15, 25), "path": Vector2(43, 12)},
		"draw": [["rock", "r", 0, 0, 51, 51], ["grass", "o", 26, 43, 14, 5], ["grass", "o", 26, 32, 7, 3.6], ["grass", "o", 14, 26, 7, 4.6], ["grass", "o", 38, 26, 7, 4.6], ["grass", "o", 12, 13, 7, 5], ["grass", "o", 26, 12, 8, 6.4], ["grass", "o", 41, 13, 6, 5], ["grass", "o", 26, 23, 4, 2.6], ["grass", "r", 11, 29, 17, 32],
			["way", "", 2.4, 26, 44, 26, 32, 14, 27, 11, 20, 12, 14, 26, 14], ["way", "", 2, 26, 32, 38, 27, 42, 20, 41, 14, 32, 14], ["way", "", 1.6, 14, 25, 26, 23, 38, 25], ["way", "", 1.6, 41, 14, 47, 12, 50, 20, 49, 34, 38, 44], ["pave", "jade", 24, 13, 28, 15],
			["room", "great", 24, 8], ["room", "ancestral", 10, 9], ["room", "dorm", 16, 23], ["room", "garden", 36, 22], ["room", "stage", 38, 9], ["room", "library", 9, 23], ["room", "infirmary", 21, 30], ["room", "guest", 29, 30], ["room", "forge", 41, 24], ["room", "treasury", 21, 11], ["room", "market", 12, 28], ["room", "hall", 14, 13], ["room", "hall", 25, 21],
			["set", "lion", 23, 40, 29, 40, 20, 13, 32, 12], ["set", "blossom", 8, 26, 44, 27, 7, 14, 45, 11, 23, 24]]},
	"kite": {"style": "Pavilions along a ridge", "han": "鸢台云栈", "text": "One path, seven bends, and a pavilion at each of them. They fly a kite from every one, and lift somebody's hat with every kite.",
		"wild": [0.02, -0.5, 0.6], "core": 6, "marks": {"gate": Vector2(26, 33), "hall": Vector2(26, 13), "square": Vector2(26, 27), "path": Vector2(42, 9)},
		"draw": [["grass", "r", 10, 31, 42, 36], ["grass", "r", 8, 24, 44, 29], ["grass", "r", 10, 17, 42, 22], ["grass", "r", 13, 6, 39, 15], ["twin", "rock", "r", 14, 30, 22, 30], ["rock", "r", 12, 23, 39, 23], ["rock", "r", 13, 16, 40, 16],
			["way", "slate", 3, 26, 44, 26, 33], ["way", "sand", 2.2, 26, 33, 40, 34, 40, 27, 12, 27, 12, 20, 40, 20, 40, 13, 26, 13], ["way", "", 2, 48, 30, 48, 9, 36, 9],
			["room", "great", 24, 8], ["room", "yard", 24, 24], ["room", "tower", 42, 31], ["room", "tower", 9, 24], ["room", "tower", 42, 17], ["room", "dorm", 17, 17], ["room", "dorm", 22, 17], ["room", "guest", 14, 31], ["room", "market", 30, 24], ["room", "library", 16, 8], ["room", "forge", 27, 17], ["room", "stage", 32, 8], ["room", "infirmary", 18, 24], ["room", "kitchen", 32, 18], ["room", "garden", 20, 31],
			["set", "pagoda", 14, 28, 38, 22, 36, 14], ["set", "blossom", 23, 36, 29, 36, 36, 29, 16, 22, 15, 13, 37, 7, 21, 13]]},
	"veil": {"style": "A temple under the water", "han": "沉钟水寺", "text": "The lake took the temple long ago, bell and all, and they went on living in it. The walls stand to their knees in black water. One causeway is dry. It is not always the same one.",
		"wild": [0.05, -0.05, 0.1], "core": 6, "marks": {"gate": Vector2(26, 31), "square": Vector2(26, 23)},
		"draw": [["water", "r", 5, 4, 47, 38], ["grass", "r", 19, 9, 33, 20], ["grass", "r", 21, 24, 31, 32], ["twin", "grass", "r", 8, 10, 15, 16], ["twin", "grass", "r", 8, 23, 15, 33], ["wall", 17, 7, 35, 22], ["open", 24, 22, 28, 22], ["open", 17, 12, 17, 14], ["open", 35, 12, 35, 14], ["twin", "line", 17, 26, 17, 33, 21, 33], ["twin", "line", 6, 8, 10, 8], ["twin", "line", 6, 31, 6, 26], ["open", 17, 28, 17, 29], ["open", 35, 28, 35, 29], ["open", 19, 7, 22, 7], ["open", 35, 18, 35, 20],
			["way", "slate", 3, 26, 44, 26, 18], ["twin", "way", "slate", 1.6, 21, 28, 12, 28, 12, 13, 20, 13], ["way", "", 1.8, 49, 14, 40, 14], ["pave", "jade", 24, 17, 28, 20],
			["room", "great", 24, 12], ["room", "ancestral", 9, 11], ["room", "cell", 41, 11], ["room", "tower", 20, 17], ["room", "tower", 31, 17], ["room", "library", 38, 24], ["room", "dorm", 9, 24], ["room", "altar", 25, 25], ["room", "alchemy", 13, 23], ["room", "treasury", 31, 10], ["room", "forge", 42, 25], ["room", "infirmary", 20, 10], ["room", "market", 38, 29],
			["twin", "set", "basin", 22, 21, 22, 30, 14, 30], ["twin", "set", "brazier", 24, 34, 24, 39], ["set", "lion", 20, 25, 33, 16, 10, 16]]},
	"scale": {"style": "The palace of the long stair", "han": "天衡九阶", "text": "Nine gates on one straight line, and the great hall at the top, exactly in the middle. Everything has its answer on the other side, down to the lamps. They check.",
		"wild": [-0.2, -0.7, 0.2], "core": 10, "marks": {"gate": Vector2(26, 35), "square": Vector2(26, 24), "path": Vector2(43, 12)},
		"draw": [["grass", "r", 5, 2, 47, 39], ["wall", 5, 2, 47, 39], ["open", 24, 39, 28, 39], ["line", 5, 31, 47, 31], ["open", 24, 31, 28, 31], ["line", 5, 21, 47, 21], ["open", 24, 21, 28, 21], ["wall", 16, 5, 36, 21], ["open", 24, 21, 28, 21], ["twin", "open", 16, 13, 16, 15], ["twin", "open", 11, 21, 12, 21], ["twin", "open", 11, 31, 12, 31], ["open", 47, 11, 47, 13],
			["way", "slate", 5, 26, 45, 26, 18], ["way", "carpet", 1, 26, 38, 26, 16], ["pave", "sand", 18, 22, 34, 26], ["twin", "way", "slate", 1.8, 24, 29, 11, 29, 11, 14, 18, 14], ["twin", "way", "slate", 1.8, 24, 37, 11, 37, 11, 29], ["way", "", 2, 50, 30, 50, 12, 42, 12],
			["room", "great", 24, 11], ["room", "law", 19, 10], ["room", "law", 31, 10], ["room", "tower", 21, 32], ["room", "tower", 30, 32], ["room", "library", 13, 22], ["room", "library", 37, 22], ["room", "stage", 16, 26], ["room", "stage", 33, 26], ["room", "ancestral", 25, 6], ["room", "dorm", 13, 32], ["room", "dorm", 37, 32], ["room", "dorm", 17, 32], ["room", "dorm", 33, 32], ["room", "teach", 6, 7], ["room", "teach", 43, 7], ["room", "treasury", 18, 6], ["room", "treasury", 33, 6], ["room", "forge", 6, 17], ["room", "alchemy", 44, 17], ["room", "infirmary", 6, 25], ["room", "market", 42, 24], ["room", "guest", 6, 33], ["room", "yard", 42, 33],
			["twin", "set", "lion", 23, 41, 23, 38, 23, 22, 23, 17], ["twin", "set", "brazier", 22, 36, 22, 29, 20, 24, 21, 18], ["twin", "set", "pagoda", 8, 13, 8, 28]]},
	"crane": {"style": "A cloister in the snow", "han": "雪庭鹤观", "text": "A round cloister about a round pool that never freezes. Cranes stand in it on one leg, novices beside them, also on one leg. Nobody has said for how long.",
		"wild": [0.15, -0.6, 0.35], "core": 6, "marks": {"gate": Vector2(26, 33), "hall": Vector2(26, 14), "square": Vector2(26, 29), "path": Vector2(43, 21)},
		"draw": [["grass", "o", 26, 21, 19, 16], ["water", "o", 26, 21, 7, 5], ["way", "slate", 3, 26, 44, 26, 28], ["way", "jade", 2, 26, 28, 18, 26, 16, 21, 18, 16, 26, 14, 34, 16, 36, 21, 34, 26, 26, 28], ["way", "", 2, 49, 21, 36, 21], ["twin", "line", 24, 36, 17, 34, 11, 30], ["twin", "line", 11, 12, 17, 7], ["grass", "o", 26, 21, 2.2, 1.4],
			["room", "great", 24, 9], ["room", "hall", 12, 19], ["room", "dorm", 38, 17], ["room", "library", 14, 13], ["room", "teach", 35, 12], ["room", "infirmary", 20, 30], ["room", "guest", 29, 30], ["room", "hall", 38, 23], ["room", "dorm", 13, 24], ["room", "garden", 17, 8], ["room", "alchemy", 31, 8], ["room", "stage", 34, 27], ["room", "forge", 16, 28], ["room", "market", 8, 22],
			["set", "pagoda", 26, 21], ["twin", "set", "blossom", 19, 24, 19, 18, 23, 15], ["twin", "set", "lion", 24, 39]]},
	"ink": {"style": "The academy round its inkstone", "han": "砚池书院", "text": "Four courts about a square black pool where three hundred years of students have washed their brushes. Nothing lives in it, but it is said to know a good deal.",
		"wild": [-0.35, -0.45, 0.4], "core": 7, "marks": {"gate": Vector2(26, 33), "hall": Vector2(26, 13), "square": Vector2(26, 26)},
		"draw": [["grass", "r", 7, 4, 45, 36], ["wall", 7, 4, 45, 36], ["open", 24, 36, 28, 36], ["open", 45, 14, 45, 16], ["water", "r", 21, 16, 31, 23], ["twin", "line", 17, 5, 17, 13], ["twin", "line", 17, 27, 17, 35], ["twin", "line", 8, 20, 14, 20],
			["way", "slate", 3, 26, 44, 26, 26], ["way", "slate", 2, 18, 25, 34, 25, 34, 14, 18, 14, 18, 25], ["twin", "way", "slate", 2, 18, 17, 11, 17], ["twin", "way", "slate", 2, 18, 24, 11, 24], ["way", "", 2, 49, 15, 34, 15],
			["room", "great", 24, 7], ["room", "library", 9, 12], ["room", "library", 13, 12], ["room", "library", 36, 11], ["room", "teach", 40, 11], ["room", "dorm", 9, 27], ["room", "dorm", 13, 27], ["room", "library", 19, 8], ["room", "library", 31, 8], ["room", "teach", 19, 29], ["room", "guest", 30, 29], ["room", "dorm", 36, 27], ["room", "dorm", 40, 27], ["room", "infirmary", 9, 21], ["room", "forge", 41, 20], ["room", "market", 8, 31], ["room", "garden", 9, 6], ["room", "garden", 41, 6], ["room", "stage", 38, 31],
			["twin", "set", "blossom", 20, 26, 20, 15, 12, 18], ["twin", "set", "brazier", 24, 28, 24, 34], ["twin", "set", "lion", 23, 38]]},
	"night": {"style": "A palace shaped like the last moon", "han": "无夜残月", "text": "A crescent of lamps round a black lake, lit at dusk and never put out. The sky above it has not been dark since the palace was built. The stars have complained.",
		"wild": [0.2, -0.35, 0.1], "core": 9, "marks": {"gate": Vector2(26, 35), "hall": Vector2(26, 13), "square": Vector2(13, 22), "path": Vector2(44, 14)},
		"draw": [["grass", "o", 26, 21, 23, 18], ["water", "o", 27, 23, 11, 8.6], ["way", "slate", 3, 26, 45, 26, 35], ["way", "carpet", 3, 26, 35, 15, 31, 10, 22, 15, 14, 26, 13], ["way", "slate", 2, 26, 35, 36, 33, 42, 25, 40, 16, 32, 13, 26, 13], ["way", "", 2, 50, 26, 50, 14, 40, 14], ["way", "sand", 1.6, 13, 22, 26, 23], ["grass", "o", 27, 24, 5, 4], ["twin", "line", 22, 38, 14, 36, 7, 30, 4, 21], ["twin", "line", 4, 21, 6, 13, 13, 6, 21, 3], ["open", 45, 13, 48, 15],
			["room", "great", 24, 7], ["room", "altar", 25, 22], ["room", "tower", 18, 34], ["room", "tower", 33, 35], ["room", "stage", 5, 20], ["room", "law", 11, 9], ["room", "cell", 7, 16], ["room", "alchemy", 12, 25], ["room", "library", 18, 7], ["room", "treasury", 30, 9], ["room", "long", 8, 28], ["room", "dorm", 34, 8], ["room", "dorm", 38, 10], ["room", "market", 41, 19], ["room", "forge", 43, 26], ["room", "infirmary", 38, 29], ["room", "guest", 29, 31], ["room", "ancestral", 14, 17], ["room", "loom", 39, 23],
			["set", "brazier", 24, 32, 18, 30, 13, 27, 12, 19, 13, 15, 20, 12, 29, 15, 35, 16, 39, 20, 39, 27, 34, 31, 24, 21, 30, 25], ["twin", "set", "lion", 23, 41]]},
	"maw": {"style": "The mouth of the mountain", "han": "饕山巨口", "text": "The road goes in between the teeth. Nobody has filed them down, and nobody has explained them either. Behind them there is a throat, and at the end of it a very large dining hall.",
		"wild": [0.4, -0.8, 0.05], "core": 9, "marks": {"gate": Vector2(26, 33), "hall": Vector2(26, 12), "square": Vector2(26, 20), "path": Vector2(44, 12)},
		"draw": [["rock", "r", 3, 2, 49, 38], ["grass", "o", 26, 32, 17, 6], ["grass", "o", 26, 18, 9, 9], ["grass", "o", 26, 10, 17, 7], ["twin", "grass", "o", 10, 21, 5.5, 5], ["way", "sand", 5, 26, 45, 26, 12], ["grass", "r", 9, 33, 25, 35], ["twin", "way", "sand", 2.2, 24, 20, 11, 21, 13, 11, 22, 11], ["twin", "way", "", 2, 12, 24, 14, 31], ["twin", "grass", "r", 9, 34, 25, 35],
			["twin", "rock", "o", 21, 38, 1.4, 3.4], ["twin", "rock", "o", 16, 37.6, 1.4, 1.8], ["twin", "rock", "o", 11, 37, 1.4, 1.4], ["twin", "rock", "o", 21, 27, 1.2, 2.6], ["way", "", 2, 50, 28, 50, 12, 40, 12],
			["room", "great", 24, 6], ["room", "kitchen", 19, 9], ["room", "kitchen", 30, 9], ["room", "tower", 17, 31], ["room", "tower", 33, 31], ["room", "cell", 11, 7], ["room", "den", 7, 18], ["room", "den", 41, 18], ["room", "treasury", 39, 7], ["room", "long", 11, 31], ["room", "kitchen", 19, 5], ["room", "kitchen", 30, 5], ["room", "yard", 34, 33], ["room", "forge", 14, 6], ["room", "market", 34, 6], ["room", "stage", 40, 22], ["room", "infirmary", 8, 23], ["room", "library", 30, 16], ["room", "alchemy", 19, 16],
			["twin", "set", "brazier", 22, 33, 22, 23, 21, 13, 13, 19], ["twin", "set", "lion", 22, 42]]},
	"silk": {"style": "A web of red lanes", "han": "千丝罗网", "text": "Eight lanes run out from one small house, and rings of lanes tie them together. Whoever steps on one is felt in the middle.",
		"wild": [-0.3, -0.7, 0.5], "core": 7, "marks": {"gate": Vector2(26, 33), "hall": Vector2(26, 21), "square": Vector2(26, 27), "path": Vector2(43, 19)},
		"draw": [["grass", "o", 26, 20, 20, 17], ["way", "carpet", 1.6, 26, 44, 26, 4], ["way", "carpet", 1.6, 7, 20, 45, 20], ["twin", "way", "carpet", 1.6, 12, 8, 26, 20], ["twin", "way", "carpet", 1.6, 12, 32, 26, 20],
			["way", "sand", 1.6, 26, 28, 18, 26, 15, 20, 18, 14, 26, 12, 34, 14, 37, 20, 34, 26, 26, 28], ["way", "sand", 1.6, 26, 35, 14, 32, 8, 20, 14, 9, 26, 5, 38, 9, 44, 20, 38, 32, 26, 35], ["way", "", 2, 50, 20, 44, 20],
			["room", "great", 24, 16], ["room", "loom", 28, 24], ["room", "loom", 21, 24], ["room", "loom", 32, 17], ["room", "loom", 17, 17], ["room", "cell", 29, 14], ["room", "dorm", 21, 29], ["room", "dorm", 29, 29], ["room", "treasury", 21, 14], ["room", "guest", 10, 22], ["room", "market", 38, 22], ["room", "library", 10, 14], ["room", "alchemy", 39, 14], ["room", "infirmary", 21, 8], ["room", "stage", 28, 7], ["room", "forge", 37, 26],
			["twin", "set", "blossom", 19, 21, 23, 10, 11, 18, 12, 26, 24, 31], ["twin", "set", "brazier", 24, 37, 24, 22, 17, 28]]},
	# --- the small ones: a gate, a few roofs, a view ---
	"bell": {"style": "One court and a crack in the bell", "han": "破钟小寺", "text": "A yard, a hall, and a bell tower that leans a little further every year.",
		"wild": [0.1, -0.5, 0.45], "core": 4, "marks": {"square": Vector2(26, 25), "path": Vector2(26, 25)},
		"draw": [["grass", "r", 16, 12, 36, 32], ["wall", 16, 12, 36, 32], ["open", 24, 32, 28, 32], ["way", "slate", 3, 26, 44, 26, 18], ["pave", "sand", 19, 21, 33, 26],
			["room", "ancestral", 25, 14], ["room", "tower", 18, 28], ["room", "dorm", 18, 14], ["room", "forge", 32, 14], ["room", "kitchen", 31, 28], ["room", "library", 29, 14], ["room", "infirmary", 18, 18], ["room", "market", 32, 18],
			["twin", "set", "lion", 23, 34, 23, 19], ["set", "pagoda", 20, 23], ["set", "brazier", 26, 20], ["set", "blossom", 33, 30, 22, 13]]},
	"moth": {"style": "Lamps down a dark hollow", "han": "夜灯飞蛾", "text": "A hollow so deep in the trees that it is evening there at noon, with a lamp every four steps.",
		"wild": [-0.6, -0.7, 0.9], "core": 3, "marks": {"square": Vector2(26, 22), "gate": Vector2(26, 31), "path": Vector2(26, 22)},
		"draw": [["grass", "o", 26, 20, 9, 7], ["way", "sand", 1.8, 26, 44, 21, 38, 31, 33, 22, 28, 26, 22],
			["room", "hall", 25, 14], ["room", "kiln", 19, 18], ["room", "market", 30, 17], ["room", "dorm", 21, 13], ["room", "library", 29, 21], ["room", "infirmary", 19, 21], ["room", "forge", 29, 13],
			["set", "brazier", 23, 42, 20, 40, 24, 36, 28, 37, 32, 31, 27, 32, 23, 26, 25, 29, 24, 20, 28, 20, 24, 24, 28, 25, 18, 16]]},
	"willow": {"style": "Both banks of a ferry", "han": "柳渡两岸", "text": "Half the school lives on this side and half on the other, and the ferry is the only place where they all meet.",
		"wild": [-0.6, -0.5, 0.4], "core": 4, "marks": {"square": Vector2(26, 32), "gate": Vector2(26, 33), "hall": Vector2(26, 16), "path": Vector2(26, 32)},
		"draw": [["water", "r", 0, 20, 51, 28], ["twin", "grass", "r", 0, 19, 0, 19], ["grass", "r", 14, 29, 38, 36], ["grass", "r", 14, 10, 38, 19], ["way", "slate", 2, 26, 44, 26, 16], ["way", "sand", 2, 15, 31, 37, 31], ["way", "sand", 2, 15, 17, 37, 17], ["twin", "way", "sand", 1.6, 19, 31, 19, 26],
			["room", "hall", 25, 12], ["room", "guest", 28, 33], ["room", "loom", 21, 33], ["room", "dorm", 19, 13], ["room", "market", 32, 33], ["room", "infirmary", 31, 14], ["room", "forge", 16, 32], ["room", "library", 35, 13],
			["twin", "set", "blossom", 23, 29, 16, 29, 23, 19, 29, 11, 15, 19], ["set", "basin", 24, 18, 28, 18]]},
	"gourd": {"style": "A garden in the shape of a gourd", "han": "葫芦药圃", "text": "Two round gardens, a small one above a large one, with a waist between them just wide enough for a doctor.",
		"wild": [-0.1, -0.6, 0.6], "core": 4, "marks": {"square": Vector2(26, 28), "gate": Vector2(26, 33), "hall": Vector2(26, 15), "path": Vector2(26, 28)},
		"draw": [["rock", "o", 26, 28, 13, 9.4], ["rock", "o", 26, 14, 9.6, 7.6], ["grass", "o", 26, 28, 11, 7.6], ["grass", "o", 26, 14, 7.8, 6], ["way", "sand", 2, 26, 44, 26, 14], ["way", "sand", 1.6, 18, 28, 34, 28],
			["room", "infirmary", 25, 10], ["room", "garden", 20, 24], ["room", "garden", 30, 24], ["room", "garden", 20, 30], ["room", "garden", 30, 30], ["room", "alchemy", 21, 13], ["room", "dorm", 29, 13], ["room", "treasury", 17, 26], ["room", "market", 28, 20], ["room", "tower", 34, 26],
			["twin", "set", "blossom", 24, 21, 24, 32], ["set", "basin", 24, 26, 28, 26]]},
	"brick": {"style": "A very square place", "han": "方正砖城", "text": "Square walls, square yard, square halls, all measured twice. The masons apologise for the round well.",
		"wild": [-0.3, -0.7, 0.2], "core": 4, "marks": {"square": Vector2(26, 23), "gate": Vector2(26, 30), "path": Vector2(26, 23)},
		"draw": [["grass", "r", 13, 10, 39, 36], ["wall", 13, 10, 39, 36], ["open", 25, 36, 27, 36], ["wall", 19, 16, 33, 30], ["open", 25, 30, 27, 30], ["open", 25, 16, 27, 16], ["twin", "open", 19, 22, 19, 24], ["pave", "slate", 20, 17, 32, 29], ["way", "slate", 3, 26, 44, 26, 12], ["way", "slate", 3, 14, 23, 38, 23],
			["room", "hall", 25, 11], ["room", "forge", 15, 12], ["room", "kiln", 34, 12], ["room", "dorm", 15, 31], ["room", "market", 34, 31], ["room", "library", 20, 17], ["room", "yard", 28, 17], ["room", "infirmary", 20, 27], ["room", "kitchen", 29, 27], ["room", "treasury", 15, 18],
			["set", "basin", 26, 23], ["twin", "set", "lion", 24, 38, 24, 32]]},
	"fox": {"style": "Roofs under the trees", "han": "狐尾林寨", "text": "Nine huts in the wood, no two facing the same way, and between them paths too narrow for boots. The ones that wear boots walk round.",
		"wild": [-0.6, -0.8, 1.0], "core": 4, "marks": {"square": Vector2(26, 23), "gate": Vector2(27, 31), "path": Vector2(26, 23), "hall": Vector2(26, 23)},
		"draw": [["grass", "o", 26, 22, 13, 10], ["way", "", 2, 26, 44, 29, 36, 26, 23], ["way", "", 1.4, 26, 23, 17, 27, 15, 20], ["way", "", 1.4, 26, 23, 36, 26, 38, 19], ["way", "", 1.4, 26, 23, 22, 14], ["way", "", 1.4, 26, 23, 32, 13],
			["room", "den", 24, 18], ["room", "loom", 14, 17], ["room", "dorm", 36, 15], ["room", "yard", 28, 25], ["room", "den", 18, 28], ["room", "dorm", 20, 11], ["room", "market", 30, 10], ["room", "infirmary", 34, 27], ["room", "forge", 13, 23], ["room", "library", 38, 22],
			["set", "brazier", 24, 24, 27, 30], ["set", "lion", 21, 20, 32, 21], ["set", "blossom", 17, 24, 29, 16, 34, 18, 24, 27]]},
	"crow": {"style": "Lanes that lead back to themselves", "han": "乌巢鬼市", "text": "Open from midnight to cockcrow. Everything here fell off a cart, and some of it fell off its owner. There is one way in and nobody will say how many ways out.",
		"wild": [-0.1, -0.5, 0.3], "core": 4, "marks": {"square": Vector2(26, 24), "gate": Vector2(26, 31), "path": Vector2(26, 24)},
		"draw": [["grass", "r", 11, 11, 41, 36], ["way", "slate", 2, 26, 44, 26, 35, 32, 32, 26, 27, 26, 23], ["way", "slate", 1.8, 26, 23, 16, 24, 14, 33, 24, 34], ["way", "slate", 1.8, 26, 23, 36, 21, 38, 32, 32, 32], ["way", "slate", 1.8, 16, 24, 15, 14, 27, 15, 26, 23], ["way", "slate", 1.8, 27, 15, 38, 13, 37, 21], ["line", 11, 36, 11, 11, 22, 11], ["line", 30, 10, 41, 10, 41, 26],
			["room", "market", 28, 20], ["room", "market", 20, 20], ["room", "market", 17, 29], ["room", "cell", 22, 25], ["room", "forge", 33, 27], ["room", "library", 33, 16], ["room", "dorm", 18, 16], ["room", "infirmary", 28, 34], ["room", "market", 28, 11], ["room", "alchemy", 21, 30], ["room", "guest", 34, 34], ["room", "treasury", 12, 26],
			["set", "brazier", 24, 24, 28, 24, 17, 26, 35, 23, 25, 17, 30, 30, 16, 12], ["set", "lion", 23, 37, 29, 38]]},
	"needle": {"style": "One tower in a crack of the rock", "han": "一线静楼", "text": "A crack in the cliff, one person wide. At the end of it stand a tower with no windows and a very clean floor.",
		"wild": [0.9, -0.9, 0.3], "core": 3, "marks": {"square": Vector2(26, 21), "gate": Vector2(26, 31), "night": Vector2(26, 40), "path": Vector2(26, 21)},
		"draw": [["rock", "r", 0, 0, 51, 51], ["grass", "o", 26, 44, 12, 5], ["way", "", 1.6, 26, 45, 26, 39, 23, 35, 28, 30, 26, 24], ["grass", "o", 26, 18, 10, 7.4], ["pave", "jade", 21, 19, 31, 22], ["twin", "grass", "o", 14, 17, 4, 3.6], ["way", "", 1.6, 14, 18, 38, 18],
			["room", "tower", 25, 14], ["room", "cell", 21, 14], ["room", "infirmary", 29, 14], ["room", "dorm", 12, 14], ["room", "library", 38, 14], ["room", "yard", 28, 10], ["room", "forge", 21, 11], ["room", "market", 24, 11],
			["twin", "set", "brazier", 24, 20, 23, 17], ["set", "lion", 24, 41, 28, 41]]},
}

static func has(id: String) -> bool: return PEAKS.has(id)

static func mark(id: String, what: String) -> Vector2: return PEAKS[id].get("marks", {}).get(what, MARKS[what]) if PEAKS.has(id) else MARKS[what]

## Halls a peak can hold, and how many of them stand whatever happens.
static func plots(id: String) -> int: return PEAKS[id].draw.filter(func(q: Array) -> bool: return q[0] == "room").size()

## How many halls stand: a poor sect lives between bare foundations.
static func standing(id: String, built: float) -> int:
	var core: int = PEAKS[id].core
	return core + roundi((plots(id) - core) * clampf(built, 0, 1))

static func _flip(q: Array) -> Array:
	var o := q.duplicate()
	var over := func(from: int) -> void: for i in range(from, o.size(), 2): o[i] = MID * 2 - o[i]
	match q[0]:
		"grass", "water", "rock":
			if q[1] == "r":
				o[2] = MID * 2 - q[4]
				o[4] = MID * 2 - q[2]
			else: o[2] = MID * 2 - q[2]
		"way": over.call(3)
		"line": over.call(1)
		"set": over.call(2)
		"pave":
			o[2] = MID * 2 - q[4]
			o[4] = MID * 2 - q[2]
		"wall", "open":
			o[1] = MID * 2 - q[3]
			o[3] = MID * 2 - q[1]
		"room": o[2] = MID * 2 - q[2] - Data.ROOMS[q[1]].w + 1
	return o

static func strokes(id: String) -> Array:
	var out := []
	for q: Array in PEAKS[id].draw:
		if q[0] == "twin":
			out.append(q.slice(1))
			out.append(_flip(q.slice(1)))
		else: out.append(q)
	return out

static func _points(q: Array, from: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(from, q.size(), 2): out.append(Vector2(q[i], q[i + 1]))
	return out

## The ground of a peak. el: what they build with; built: 0 to 1; dice: for the wild around it, the same dice give the same ground.
static func ground(id: String, el: String, built: float, dice: int) -> Dictionary:
	var peak: Dictionary = PEAKS[id]
	var luck := RandomNumberGenerator.new()
	luck.seed = dice
	var n := FastNoiseLite.new()
	n.seed = luck.randi() % 100000
	n.frequency = 0.1
	var wild: Array = peak.wild
	var land := PackedByteArray()
	land.resize(SIZE * SIZE)
	var tame := {}  # what a hand has touched: no wild tree grows there by chance
	for y in SIZE: for x in SIZE:
		var v := n.get_noise_2d(x, y)
		land[y * SIZE + x] = World.ROCK if v < wild[0] else World.GRASS
		if v > -wild[1]: land[y * SIZE + x] = World.WATER
	var lay := func(x: int, y: int, what: int) -> void: if x >= 0 and y >= 0 and x < SIZE and y < SIZE: land[y * SIZE + x] = what
	# The foot of the mountain, where every road arrives and every army camps.
	for y in range(39, 50): for x in range(5, 48):
		if ((Vector2(x, y) - Vector2(26, 45)) / Vector2(21, 5.4)).length() < 1.0 + n.get_noise_2d(x * 2, y * 2) * 0.12: lay.call(x, y, World.GRASS)
	var floors := {}
	var walls := {}
	var decor := []
	var rooms := []
	var bare := []
	var stand := standing(id, built)
	var seen := 0
	for q: Array in strokes(id):
		match q[0]:
			"grass", "water", "rock":
				var what: int = {"grass": World.GRASS, "water": World.WATER, "rock": World.ROCK}[q[0]]
				if q[1] == "r":
					for y in range(q[3], q[5] + 1): for x in range(q[2], q[4] + 1): lay.call(x, y, what)
				else:
					var c := Vector2(q[2], q[3])
					var r := Vector2(q[4], q[5])
					for y in range(int(c.y - r.y) - 1, int(c.y + r.y) + 2): for x in range(int(c.x - r.x) - 1, int(c.x + r.x) + 2):
						var p := Vector2(x, y) - c
						# A shore is never quite the line on the drawing.
						var far := (p / r).length() + n.get_noise_2d(x * 2.4 + 90, y * 2.4) * 0.14
						if far <= 1.0 and (q[1] == "o" or (p / (r - Vector2(q[6], q[6]))).length() > 1.0): lay.call(x, y, what)
			"way":
				var pts := _points(q, 3)
				for i in pts.size() - 1:
					var box := Rect2(pts[i], Vector2.ZERO).expand(pts[i + 1]).grow(q[2])
					for y in range(int(box.position.y), int(box.end.y) + 1): for x in range(int(box.position.x), int(box.end.x) + 1):
						var p := Vector2(x, y)
						if Geometry2D.get_closest_point_to_segment(p, pts[i], pts[i + 1]).distance_to(p) > q[2] / 2.0: continue
						lay.call(x, y, World.GRASS)
						tame[Vector2i(p)] = true
						if q[1] and not floors.has(Vector2i(p)): floors[Vector2i(p)] = q[1]
			"pave": for y in range(q[3], q[5] + 1): for x in range(q[2], q[4] + 1):
				lay.call(x, y, World.GRASS)
				floors[Vector2i(x, y)] = q[1]
			"wall":
				for x in range(q[1], q[3] + 1): for y: int in [q[2], q[4]]: walls[Vector2i(x, y)] = true
				for y in range(q[2], q[4] + 1): for x: int in [q[1], q[3]]: walls[Vector2i(x, y)] = true
			"line":
				var pts := _points(q, 1)
				for i in pts.size() - 1:
					var at := Vector2i(pts[i])
					var to := Vector2i(pts[i + 1])
					walls[at] = true
					# One step at a time and never across a corner: a wall has no holes.
					while at != to:
						var d := (to - at).abs()
						if d.x >= d.y: at.x += signi(to.x - at.x)
						else: at.y += signi(to.y - at.y)
						walls[at] = true
			"open": for y in range(q[2], q[4] + 1): for x in range(q[1], q[3] + 1): walls.erase(Vector2i(x, y))
			"room":
				var def: Dictionary = Data.ROOMS[q[1]]
				var tiles := []
				for y in range(q[3], q[3] + def.h): for x in range(q[2], q[2] + def.w): tiles.append(Vector2i(x, y))
				seen += 1
				if seen > stand:
					bare.append(tiles)
					continue
				for t: Vector2i in tiles:
					lay.call(t.x, t.y, World.GRASS)
					floors.erase(t)
					walls.erase(t)
				rooms.append({"id": -1 - rooms.size(), "type": q[1], "mat": War.MAT[el], "x": q[2], "y": q[3], "progress": 1.0, "done": true, "growth": 0.8 if q[1] == "garden" else -1.0, "cool": 0, "scar": 0.0})
			"set": for i in range(2, q.size(), 2): decor.append({"kind": q[1], "x": q[i], "y": q[i + 1]})
	# Foundations wait for better days.
	for tiles: Array in bare: for t: Vector2i in tiles:
		lay.call(t.x, t.y, World.GRASS)
		walls.erase(t)
		floors[t] = "sand"
	for t: Vector2i in walls.keys():
		if land[t.y * SIZE + t.x] != World.GRASS: lay.call(t.x, t.y, World.GRASS)
		floors.erase(t)
	var roofs := rooms.map(func(r: Dictionary) -> Rect2i: return World.room_rect(r))
	decor = decor.filter(func(o: Dictionary) -> bool: return not walls.has(Vector2i(o.x, o.y)) and roofs.all(func(r: Rect2i) -> bool: return not r.has_point(Vector2i(o.x, o.y))))
	for o: Dictionary in decor: lay.call(o.x, o.y, World.GRASS)
	# In front of every door one can stand.
	for r: Dictionary in rooms:
		var y: int = r.y + Data.ROOMS[r.type].h
		for x in range(r.x, r.x + Data.ROOMS[r.type].w): if not walls.has(Vector2i(x, y)): lay.call(x, y, World.GRASS)
	# A ledge nobody can climb to is part of the cliff.
	var been := {}
	var front: Array[Vector2i] = [Vector2i(mark(id, "camp"))]
	been[front[0]] = true
	while front:
		var at: Vector2i = front.pop_back()
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var t := at + d
			if t.x < 0 or t.y < 0 or t.x >= SIZE or t.y >= SIZE or been.has(t) or land[t.y * SIZE + t.x] != World.GRASS: continue
			been[t] = true
			front.append(t)
	for y in SIZE: for x in SIZE: if land[y * SIZE + x] == World.GRASS and not been.has(Vector2i(x, y)): land[y * SIZE + x] = World.ROCK
	decor = decor.filter(func(o: Dictionary) -> bool: return been.has(Vector2i(o.x, o.y)))
	var nodes := []
	var used := {}
	for o: Dictionary in decor: used[Vector2i(o.x, o.y)] = true
	var veins := PackedFloat32Array()
	for y in SIZE: for x in SIZE:
		var p := Vector2i(x, y)
		veins.append(clampf(0.7 - Vector2(p).distance_to(mark(id, "hall")) / 20.0, 0, 1))
		if land[y * SIZE + x] != World.GRASS or tame.has(p) or floors.has(p) or walls.has(p) or used.has(p) or roofs.any(func(r: Rect2i) -> bool: return r.grow(1).has_point(p)): continue
		if y > 38 and absi(x - 26) < 12 or MARKS.keys().any(func(k: String) -> bool: return mark(id, k).distance_to(p) < 3.6): continue
		var near := walls.has(p + Vector2i.DOWN) or walls.has(p + Vector2i.UP) or walls.has(p + Vector2i.LEFT) or walls.has(p + Vector2i.RIGHT)
		if not near and luck.randf() < wild[2] * (0.75 if n.get_noise_2d(x * 1.7, y * 1.7 + 40) > -0.05 else 0.2): nodes.append({"id": -1 - nodes.size(), "kind": "tree", "x": x, "y": y, "regrow": 0})
	return {"w": SIZE, "h": SIZE, "terrain": land, "vein": veins, "nodes": nodes, "rooms": rooms, "floors": floors, "walls": walls, "decor": decor}

## Which door leads to which keeper on a peaceful day: {index of the room: role}. Every trade finds a roof, even where the hall for it is missing.
static func doors(rooms: Array) -> Dictionary:
	var out := {}
	for role: String in DOORS:
		for type: String in DOORS[role]:
			var i := range(rooms.size()).filter(func(k: int) -> bool: return rooms[k].type == type and not out.has(k))
			if i.is_empty(): continue
			out[i[0]] = role
			break
		if not out.values().has(role):
			for k: int in rooms.size():
				if out.has(k) or rooms[k].type == "great": continue
				out[k] = role
				break
	return out
