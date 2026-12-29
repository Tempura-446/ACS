class_name RelayPage
extends RefCounted
## Relay stations 驿站: the beasts, what they eat, and where the stations out on the map are.

var h: Hud
var g: Dictionary:
	get: return h.g

func show() -> void:
	h.close_modal()
	h._open_sheet("relay", "Relay stations 驿站", func() -> String: return str([g.relay.beasts.size(), g.relay.fed, Relay.stations(g).size(), Relay.posts(g).size(), int(g.stock.spirit), int(g.stock.rice) / 5]), _body)

func _body() -> void:
	h.hint("relay", "Cranes fetch whoever has a long walk ahead, the weary first. A roc carries a crowd between two stations that lie far apart. Nobody tires on the way.")
	var all := Relay.stations(g)
	var n: int = g.relay.beasts.size()
	h.body.add_child(h.section("At home"))
	if all.size() < 2: h.body.add_child(h.lab("One station is enough for cranes. A roc needs a second one to fly to, on the other side of the sect." if all else "No station is finished yet.", 17, Look.CINNABAR.lightened(0.3)))
	h.body.add_child(h.lab("%d stations, %d of %d perches taken. Rides so far: %d." % [all.size(), n, Relay.room_for(g), g.relay.flown], 16, Look.MUTED))
	if n: h.body.add_child(h.lab("They eat %d rice a day." % Relay.eats(g) if g.relay.fed else "They are hungry and do not fly. They eat %d rice a day." % Relay.eats(g), 16, Look.MUTED if g.relay.fed else Look.CINNABAR.lightened(0.3)))
	for k: String in Relay.BEASTS:
		var kind: Dictionary = Relay.BEASTS[k]
		var have: int = g.relay.beasts.filter(func(b: Dictionary) -> bool: return b.kind == k).size()
		h.body.add_child(h.section(kind.name))
		h.body.add_child(h.lab(kind.text, 16, Look.MUTED))
		h.body.add_child(h.lab("We have %d. Eats %d rice a day." % [have, kind.eats], 16, Look.MUTED))
		var no := Relay.buy_problem(g, k)
		var b := h.btn(("Send for one, %s" % Sim.cost_text(kind.price)) if not no else no, func() -> void:
			if Relay.buy(g, k): h.main.sfx.play("good")
			h._rebuild(h._sheet_sig.call()), true)
		b.disabled = no != ""
		h.body.add_child(b)
	h.body.add_child(h.section("Out on the map"))
	var posts := Relay.posts(g)
	h.body.add_child(h.lab("Stations at %s. Every road that leads past one is shorter." % ", ".join(posts.map(func(s: Dictionary) -> String: return s.name)) if posts else "None yet. Choose a place on the World map and open a station there. Every road that leads past it gets shorter.", 16, Look.MUTED))
