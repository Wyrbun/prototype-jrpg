class_name Ambience
extends RefCounted
## Background sounds made in code (no files), looping seamlessly.
##
## bus_loop(): inside the transport (Thiago: only background sounds there,
## no music): a low engine drone that wavers, the road's rumble, and now
## and then a rattle of loose metal.

const RATE := 22050

static var _bus: AudioStreamWAV = null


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
