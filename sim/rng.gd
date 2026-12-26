class_name Rng
## Mulberry32. The state lives in the game so a save continues identically.

static func f(g: Dictionary) -> float:
	const M := 0xffffffff
	g.rng = (int(g.rng) + 0x6d2b79f5) & M
	var a: int = g.rng
	var t: int = ((a ^ (a >> 15)) * (1 | a)) & M
	t = ((t + (((t ^ (t >> 7)) * (61 | t)) & M)) & M) ^ t
	return float((t ^ (t >> 14)) & M) / 4294967296.0

static func between(g: Dictionary, a: float, b: float) -> float:
	return a + f(g) * (b - a)

static func i(g: Dictionary, a: int, b: int) -> int:
	return a + int(f(g) * (b - a + 1))

static func pick(g: Dictionary, xs: Array) -> Variant:
	return xs[int(f(g) * xs.size())]

static func chance(g: Dictionary, p: float) -> bool:
	return f(g) < p

## A place in a list, likelier the heavier its weight.
static func weighted(g: Dictionary, weights: Array) -> int:
	var total := 0.0
	for w: float in weights: total += w
	var roll := f(g) * total
	for k in weights.size():
		roll -= weights[k]
		if roll <= 0: return k
	return weights.size() - 1
