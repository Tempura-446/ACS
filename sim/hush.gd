class_name Hush
## What is worth words 静. A big sect has sixty pieces of news a day. Those who made them wear a sign over their head, and the chronicle
## has all of it; words on the screen are for what the player did, for the people they keep near, and for what threatens everybody.

const CALM := 8.0  ## seconds between two pieces of good news in words
const FIGHT := 4.0  ## and between any two in a fight

## touched: seconds since the last finger came down. quiet: seconds since something was last put into words.
static func words(g: Dictionary, line: Dictionary, touched: float, quiet: float) -> bool:
	if line.tone in ["info", "small"]: return false
	var d := Person.find(g, line.who) if line.who >= 0 else {}
	if touched < 0.7: return true
	if Battle.on(g) and not g.enemies.is_empty(): return d.is_empty() and (line.tone == "bad" or quiet > FIGHT)
	if d and Crowd.many(g) and not Tray._close(g, d.id) and not d.get("mine", false): return false
	return line.tone == "bad" or quiet > CALM
