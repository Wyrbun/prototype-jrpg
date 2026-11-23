class_name Footsteps
extends RefCounted
## Footstep sounds for everyone (Thiago: even if faint), made in code: a
## short soft thud with a little grit, a different one each step, played
## from the walker's own position (so you hear those near you). The walk
## cycle (FigureAnim) calls step() each time a foot comes down.
##
## The ground decides the sound: set Footsteps.ground when a room or set
## loads ("grass", "dirt", "stone", "wood", "metal").

const RATE := 22050
const VARIANTS := 4
## How loud, before the Sound volume: faint, under everything else.
const VOLUME_DB := -21.0

static var ground := "dirt"
static var _sounds := {}  # ground -> [AudioStreamWAV]


## A foot comes down (`strength` 0..1: how fast they're going; `size`:
## how big the walker is, 1 = a person: bigger steps sound lower and a
## little heavier, smaller ones higher and lighter).
static func step(walker: Node3D, strength := 1.0, size := 1.0) -> void:
	if walker == null or not walker.is_inside_tree():
		return
	var percent := Settings.sound_volume() * Settings.master_volume() / 100.0
	if percent <= 0.0:
		return
	var player := walker.get_node_or_null("Footsteps") as AudioStreamPlayer3D
	if player == null:
		player = AudioStreamPlayer3D.new()
		player.name = "Footsteps"
		player.unit_size = 2.0
		player.max_distance = 16.0
		player.max_polyphony = 2
		walker.add_child(player)
	var set: Array = sounds(ground)
	player.stream = set[randi() % set.size()]
	size = clampf(size, 0.4, 3.0)
	player.volume_db = VOLUME_DB + linear_to_db(clampf(0.5 + strength * 0.5, 0.1, 1.0)) + linear_to_db(percent / 100.0) + 6.0 * log(size) / log(2.0)
	player.pitch_scale = randf_range(0.92, 1.08) / pow(size, 0.7)
	player.play()


## The step sounds for a ground (made once).
static func sounds(kind: String) -> Array:
	if _sounds.has(kind):
		return _sounds[kind]
	var out: Array = []
	for v in VARIANTS:
		out.append(_make(kind, v))
	_sounds[kind] = out
	return out


## [length s, thud pitch Hz, thud amount, grit amount, grit smoothing 0..1
## (higher: duller), ring pitch Hz (0: none)]
const GROUNDS := {
	"grass": [0.11, 90.0, 0.35, 0.55, 0.55, 0.0],
	"dirt": [0.08, 100.0, 0.6, 0.35, 0.75, 0.0],
	"stone": [0.06, 140.0, 0.55, 0.45, 0.35, 0.0],
	"wood": [0.08, 170.0, 0.7, 0.25, 0.6, 0.0],
	"metal": [0.09, 150.0, 0.45, 0.3, 0.4, 620.0],
}


static func _make(kind: String, variant: int) -> AudioStreamWAV:
	var g: Array = GROUNDS.get(kind, GROUNDS["dirt"])
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(kind) + variant * 101
	var length := float(g[0]) * rng.randf_range(0.85, 1.15)
	var n := int(RATE * length)
	var data := PackedByteArray()
	data.resize(n * 2)
	var smooth := float(g[4])
	var low := 0.0
	var pitch := float(g[1]) * rng.randf_range(0.9, 1.1)
	for i in n:
		var t := float(i) / RATE
		var env := minf(t / 0.003, 1.0) * exp(-t / (length * 0.3))
		low = lerpf(rng.randf() * 2.0 - 1.0, low, smooth)
		var v := float(g[2]) * sin(TAU * pitch * t) * exp(-t / (length * 0.2)) + float(g[3]) * low
		if float(g[5]) > 0.0:
			v += 0.15 * sin(TAU * float(g[5]) * t) * exp(-t / (length * 0.5))
		data.encode_s16(i * 2, int(clampf(v * env, -1.0, 1.0) * 26000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = data
	return w
