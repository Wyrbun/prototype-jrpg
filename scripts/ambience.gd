class_name Ambience
extends RefCounted
## Background sounds made in code (no files), looping seamlessly.
##
## bus_loop(): inside the transport (Thiago: only background sounds there,
## no music): a low engine drone that wavers, the road's rumble, and now
## and then a rattle of loose metal.

const RATE := 22050

static var _bus: AudioStreamWAV = null
static var _fire: AudioStreamWAV = null
static var _glitch: AudioStreamWAV = null
static var _burst: AudioStreamWAV = null


static func bus_loop() -> AudioStreamWAV:
	if _bus:
		return _bus
	var seconds := 8.0
	var n := int(RATE * seconds)
	var data := PackedByteArray()
	data.resize(n * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2210
	var low := 0.0
	var lower := 0.0
	# Rattles: [start, length, pitch].
	var rattles: Array = []
	for k in 9:
		rattles.append([rng.randf_range(0.0, seconds - 0.3), rng.randf_range(0.05, 0.14), rng.randf_range(900.0, 2200.0)])
	for i in n:
		var t := float(i) / RATE
		# The engine: 46 Hz and its harmonics (whole cycles over the loop),
		# wavering a little (two slow wobbles that also fit the loop).
		var wobble := 1.0 + 0.04 * sin(TAU * t / 4.0) + 0.02 * sin(TAU * t / 2.0)
		var v := (0.16 * sin(TAU * 46.0 * t) + 0.08 * sin(TAU * 92.0 * t) + 0.04 * sin(TAU * 138.0 * t)) * wobble
		# The road: low rumbling noise.
		low = lerpf(rng.randf() * 2.0 - 1.0, low, 0.92)
		lower = lerpf(low, lower, 0.6)
		v += 0.35 * lower
		for r in rattles:
			var dt := t - float(r[0])
			if dt >= 0.0 and dt < float(r[1]):
				var tick := 1.0 if fmod(dt, 0.018) < 0.004 else 0.0
				v += 0.08 * tick * sin(TAU * float(r[2]) * t) * (1.0 - dt / float(r[1]))
		# A gentle fade at the loop's ends (the noise isn't periodic).
		var edge := minf(minf(t, seconds - t) / 0.05, 1.0)
		v = lerpf(0.16 * sin(TAU * 46.0 * t), v, edge)
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 30000.0))
	_bus = AudioStreamWAV.new()
	_bus.format = AudioStreamWAV.FORMAT_16_BITS
	_bus.mix_rate = RATE
	_bus.data = data
	_bus.loop_mode = AudioStreamWAV.LOOP_FORWARD
	_bus.loop_begin = 0
	_bus.loop_end = n
	return _bus


static func campfire_loop() -> AudioStreamWAV:
	if _fire:
		return _fire
	var seconds := 12.0
	var n := int(RATE * seconds)
	var data := PackedByteArray()
	data.resize(n * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4407
	var roar := 0.0
	var wind := 0.0
	var wind2 := 0.0
	# Crackles: [start, length, brightness]; a few bigger pops.
	var cracks: Array = []
	for k in 70:
		cracks.append([rng.randf_range(0.0, seconds - 0.1), rng.randf_range(0.004, 0.02), rng.randf_range(0.3, 0.9), 0.35])
	for k in 6:
		cracks.append([rng.randf_range(0.0, seconds - 0.2), rng.randf_range(0.03, 0.06), rng.randf_range(0.6, 1.0), 0.8])
	cracks.sort_custom(func(a, b): return a[0] < b[0])
	var ci := 0
	var active: Array = []
	for i in n:
		var t := float(i) / RATE
		var white := rng.randf() * 2.0 - 1.0
		# The fire's low roar: dark noise, breathing (cycles fit the loop).
		roar = lerpf(white, roar, 0.97)
		var v := roar * 0.5 * (0.8 + 0.2 * sin(TAU * t / 3.0))
		# The wind: very dark noise, swelling and easing over the loop.
		wind = lerpf(white, wind, 0.995)
		wind2 = lerpf(wind, wind2, 0.9)
		var gust := 0.55 + 0.45 * sin(TAU * t / 12.0) * sin(TAU * t / 6.0 + 1.0)
		v += wind2 * 2.6 * gust
		while ci < cracks.size() and float(cracks[ci][0]) <= t:
			active.append(cracks[ci])
			ci += 1
		for c in active:
			var dt := t - float(c[0])
			if dt < float(c[1]):
				var env := 1.0 - dt / float(c[1])
				v += white * float(c[3]) * env * env * float(c[2])
		active = active.filter(func(c): return t - float(c[0]) < float(c[1]))
		var edge := minf(minf(t, seconds - t) / 0.05, 1.0)
		v *= edge * 0.9 + 0.1
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 26000.0))
	_fire = AudioStreamWAV.new()
	_fire.format = AudioStreamWAV.FORMAT_16_BITS
	_fire.mix_rate = RATE
	_fire.data = data
	_fire.loop_mode = AudioStreamWAV.LOOP_FORWARD
	_fire.loop_begin = 0
	_fire.loop_end = n
	return _fire


## The haywire fight before Aurora (Thiago, 23 Nov: sounds to go with the
## HUD glitching): a low, uneasy drone (two close tones beating against
## each other, a slow swell) under a bed of faint static that comes and
## goes in waves.
static func glitch_loop() -> AudioStreamWAV:
	if _glitch:
		return _glitch
	var seconds := 6.0
	var n := int(RATE * seconds)
	var data := PackedByteArray()
	data.resize(n * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2311
	var hiss := 0.0
	for i in n:
		var t := float(i) / RATE
		# The drone: 55 Hz against 57.5 Hz (a slow beat), a fifth above,
		# swelling over the loop (whole cycles, so it loops cleanly).
		var swell := 0.75 + 0.25 * sin(TAU * t / 6.0)
		var v := (0.2 * sin(TAU * 55.0 * t) + 0.16 * sin(TAU * 57.5 * t) + 0.05 * sin(TAU * 82.5 * t)) * swell
		# Static: bright noise, in waves, now and then breaking up.
		hiss = lerpf(rng.randf() * 2.0 - 1.0, hiss, 0.35)
		var wave := 0.5 + 0.5 * sin(TAU * t / 3.0 + 1.0)
		var chop := 1.0 if fmod(t * 31.0, 1.0) < 0.7 else 0.3
		v += 0.12 * hiss * wave * chop
		var edge := minf(minf(t, seconds - t) / 0.05, 1.0)
		v = lerpf((0.2 * sin(TAU * 55.0 * t) + 0.16 * sin(TAU * 57.5 * t) + 0.05 * sin(TAU * 82.5 * t)) * swell, v, edge)
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 30000.0))
	_glitch = AudioStreamWAV.new()
	_glitch.format = AudioStreamWAV.FORMAT_16_BITS
	_glitch.mix_rate = RATE
	_glitch.data = data
	_glitch.loop_mode = AudioStreamWAV.LOOP_FORWARD
	_glitch.loop_begin = 0
	_glitch.loop_end = n
	return _glitch


## A short burst of static (the HUD jolting).
static func static_burst() -> AudioStreamWAV:
	if _burst:
		return _burst
	var n := int(RATE * 0.18)
	var data := PackedByteArray()
	data.resize(n * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in n:
		var t := float(i) / RATE
		var env := clampf(t / 0.01, 0.0, 1.0) * clampf((0.18 - t) / 0.06, 0.0, 1.0)
		var gate := 1.0 if fmod(t * 60.0, 1.0) < 0.6 else 0.2
		data.encode_s16(i * 2, int((rng.randf() * 2.0 - 1.0) * 0.5 * env * gate * 30000.0))
	_burst = AudioStreamWAV.new()
	_burst.format = AudioStreamWAV.FORMAT_16_BITS
	_burst.mix_rate = RATE
	_burst.data = data
	return _burst
