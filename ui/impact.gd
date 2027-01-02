class_name Impact
extends RefCounted
## What a blow does to those who are in it: whoever strikes leans in, whoever is struck gives way and lights up,
## and whoever falls goes down instead of vanishing. Heavy blows hold the fight for a blink.
## Nothing here changes who wins. Everything comes back to where it was.

static var force := 1.0  ## how hard it is felt: 1, 0.5, or 0 for still
static var flashes := true

const LONG := 0.24  ## seconds until somebody who was struck stands straight again
const FALL := 1.15
const REST := 0.7  ## between two held moments
const HOLD := [0.0, 0.0, 0.085, 0.13]
const QUAKE := [0.0, 0.24, 0.5, 0.75]
const PUSH := [3.0, 7.0, 11.0, 13.0]
const BLUNT := ["fist", "claw", "staff", "hammer", "great"]

var live := {}  ## figure to {way, far, age, kind, light, turn}
var falls := []
var even := true  ## the day runs at its own pace, so there is time to hold it
var _until := 0
var _free := 0
var _heard := 0

## How much a blow weighs, from 0 to 3. Most of them weigh nothing much, so that the others can.
static func weight(x: Dictionary) -> int:
	var share: float = x.get("share", 0.0)
	if x.kind == "hurt":
		if x.get("fell", false): return 3 if x.get("me", false) else 2
		return 2 if x.get("me", false) and share > 0.25 else int(share > 0.25)
	if x.get("fell", false): return 3 if x.get("chief", false) else (2 if x.get("me", false) else 1)
	if x.get("clean", false): return 2 if x.get("me", false) else 1
	return int(share > 0.3)

## Whoever strikes goes into it. Whoever shoots is pushed back a little.
func lunge(id: String, from: Vector2, to: Vector2, big: float) -> void:
	if live.has(id) and live[id].kind == "struck" and live[id].age < 0.1: return
	var way := (Art.iso(to) - Art.iso(from)).normalized()
	live[id] = {"way": way, "far": minf(9.0, 5.0 * big) if from.distance_to(to) < 3.5 else -3.0, "age": 0.0, "kind": "lunge", "light": 0.0, "turn": signf(way.x) * 0.1}

func struck(id: String, from: Vector2, at: Vector2, w: int) -> void:
	# Ten blades at once are one push, not ten.
	if live.has(id) and live[id].kind == "struck" and live[id].age < 0.1 and live[id].w >= w: return
	var way := (Art.iso(at) - Art.iso(from)).normalized() if from.distance_to(at) > 0.05 else Vector2.DOWN
	live[id] = {"way": way, "far": PUSH[w], "age": 0.0, "kind": "struck", "light": [0.35, 0.8, 1.0, 1.0][w], "turn": signf(way.x) * (0.06 + 0.05 * w), "w": w}

## The fight stands still for a blink. One at a time, never in a hurry, and never when the days run fast.
func hold(w: int) -> void:
	var now := Time.get_ticks_usec()
	if HOLD[w] <= 0 or force <= 0 or not even or now < _free: return
	_until = now + int(HOLD[w] * force * 1e6)
	_free = _until + int(REST * 1e6)

func held() -> bool: return Time.get_ticks_usec() < _until

## The sound of it: [pitch, volume], or nothing when there has just been one.
func sound(w: int, with: String) -> Array:
	var now := Time.get_ticks_msec()
	if now - _heard < (140 if w == 0 else 60): return []
	_heard = now
	return [(0.6 if with in BLUNT else 1.05) * [1.0, 0.88, 0.72, 0.6][w] * randf_range(0.93, 1.07), [-23.0, -15.0, -10.0, -7.0][w]]

## Somebody who has lost goes over, away from the blow. A beast goes down on its legs.
func down(f: Figure, from: Vector2, at: Vector2, human := true) -> void:
	_undo(f)
	var way := (Art.iso(at) - Art.iso(from)).normalized() if from.distance_to(at) > 0.05 else Vector2.RIGHT
	if falls.size() >= 14: _gone(falls.pop_front())
	falls.append({"f": f, "age": 0.0, "way": way, "at": f.position, "side": 1.0 if way.x >= 0 else -1.0, "ink": f.modulate, "human": human, "size": f.scale})

func _gone(q: Dictionary) -> void:
	if is_instance_valid(q.f): q.f.queue_free()

func clear() -> void:
	for q: Dictionary in falls: _gone(q)
	falls.clear()
	live.clear()
	_until = 0

static func _undo(f: Figure) -> void:
	if not f.moved: return
	f.position -= f.nudge
	f.rotation -= f.tilt
	f.scale /= f.squash
	f.self_modulate = Color.WHITE
	f.nudge = Vector2.ZERO
	f.tilt = 0.0
	f.squash = Vector2.ONE
	f.moved = false

## Before anybody is put where they stand, everybody gets their own place back.
func undo(figs: Dictionary) -> void:
	for id: String in live: if figs.has(id): _undo(figs[id])

func apply(figs: Dictionary, dt: float) -> void:
	for id: String in live.keys():
		var q: Dictionary = live[id]
		q.age += dt
		if q.age >= LONG or not figs.has(id):
			live.erase(id)
			continue
		var f: Figure = figs[id]
		var u: float = q.age / LONG
		# A push is there at once and eases off. A lunge goes out first.
		var k := pow(1.0 - u, 2.0) if q.kind == "struck" else sin(minf(1.0, u / 0.35) * PI / 2) * (1.0 - smoothstep(0.35, 1.0, u))
		var much := maxf(force, 0.35)
		f.nudge = q.way * q.far * k * much
		f.tilt = q.turn * k * much
		f.squash = Vector2(1.0 + 0.016 * q.far * k * much, 1.0 - 0.014 * q.far * k * much) if q.kind == "struck" else Vector2.ONE
		if q.light and flashes: f.self_modulate = Color.WHITE.lerp(Color(2.6, 2.5, 2.2), q.light * (1.0 - smoothstep(0.0, 0.45, u)))
		f.position += f.nudge
		f.rotation += f.tilt
		f.scale *= f.squash
		f.moved = true
	for q: Dictionary in falls.duplicate():
		q.age += dt
		if q.age >= FALL or not is_instance_valid(q.f):
			_gone(q)
			falls.erase(q)
			continue
		var f: Figure = q.f
		var u := minf(1.0, q.age / 0.34)
		f.rotation = q.side * deg_to_rad(86 if q.human else 9) * (u * u - (0.07 * sin((q.age - 0.34) * 24) * exp(-(q.age - 0.34) * 9) if q.age > 0.34 else 0.0))
		f.position = q.at + q.way * 15.0 * (1.0 - pow(1.0 - u, 2.0))
		if not q.human: f.scale = q.size * Vector2(1.0 + 0.12 * u, 1.0 - 0.5 * u * u)
		f.modulate = (q.ink as Color).lerp(Color(0.62, 0.58, 0.6), u * 0.7)
		f.modulate.a = 1.0 - smoothstep(0.62, FALL, q.age)

## Where the camera goes while the ground shakes. Waves, not dice, so that it rolls and does not buzz.
static func quake(much: float) -> Vector2:
	if much <= 0 or force <= 0: return Vector2.ZERO
	var t := Time.get_ticks_msec() / 1000.0
	return Vector2(0.6 * sin(t * 51.0) + 0.4 * sin(t * 83.0 + 1.0), 0.6 * sin(t * 64.0 + 2.0) + 0.4 * sin(t * 97.0)) * 10.0 * much * much * force
