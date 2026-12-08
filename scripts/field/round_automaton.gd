class_name RoundAutomaton
extends FieldEnemy
## The Compound's round automatons (Prologue): a rolling sphere of plates
## with one red eye, some plates gone round the eye and wires showing. They
## never fight (alarm_only): seeing the party, they beep and call a
## sentry out of the walls (the room decides). They roll their round at
## their own steady pace. A marble knocks one back and stuns it (its eye
## flickers out for a moment).

const SHELL := Color(0.4, 0.42, 0.44)
const SHELL_DARK := Color(0.3, 0.31, 0.33)
const EYE := Color(0.82, 0.22, 0.18)
const EYE_OFF := Color(0.22, 0.12, 0.11)
const WIRE := Color(0.55, 0.42, 0.22)
const RADIUS := 0.42

var _ball: Node3D  # the shell (rolls as it moves)
var _eye: MeshInstance3D
var _last_pos := Vector3.ZERO
var _beep_t := 0.0


func _init() -> void:
	alarm_only = true
	own_pace = true
	patrol_speed = 1.4
	pause_at_points = 0.0
	sight_range = 4.5
	sight_angle = 60.0
	hear_radius = 0.0
	notice_seconds = 0.6


func _ready() -> void:
	on_track = true  # (its groove: knocked aside a little at most)
	super._ready()
	body_radius = RADIUS
	# (The capsule FieldEnemy made fits a person: a smaller one for a ball.)
	for c in get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape is CapsuleShape3D:
			var cap := (c as CollisionShape3D).shape as CapsuleShape3D
			cap.radius = RADIUS
			cap.height = RADIUS * 2.0
			(c as CollisionShape3D).position.y = RADIUS
	var holder := Node3D.new()
	holder.name = "Model"
	add_child(holder)
	_ball = Node3D.new()
	_ball.position.y = RADIUS
	holder.add_child(_ball)
	# The shell: a low-poly sphere, a band round its middle.
	Props.ball(_ball, RADIUS, Vector3.ZERO, SHELL, 8)
	Props.cyl(_ball, RADIUS * 1.02, RADIUS * 1.02, 0.07, Vector3.ZERO, SHELL_DARK, Vector3.ZERO, 8)
	# The eye sits on a head that doesn't roll (it looks where it goes).
	var head := Node3D.new()
	head.name = "Eye"
	head.position.y = RADIUS
	holder.add_child(head)
	Props.box(head, Vector3(0.34, 0.3, 0.06), Vector3(0, 0.05, -RADIUS + 0.06), Color(0.12, 0.12, 0.13))  # plates gone
	_eye = Props.cyl(head, 0.09, 0.09, 0.05, Vector3(0, 0.06, -RADIUS + 0.02), EYE, Vector3(90, 0, 0), 8)
	Props.box(head, Vector3(0.025, 0.14, 0.025), Vector3(-0.12, -0.04, -RADIUS + 0.04), WIRE, Vector3(0, 0, 25))
	Props.box(head, Vector3(0.025, 0.12, 0.025), Vector3(0.13, 0.12, -RADIUS + 0.05), Color(0.35, 0.45, 0.5), Vector3(0, 0, -35))
	_last_pos = global_position


func look_toward(yaw: float) -> void:
	super.look_toward(yaw)
	var head := get_node_or_null("Model/Eye") as Node3D
	if head:
		head.rotation.y = yaw


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if gone:
		return
	if off:
		if _eye:
			_eye.material_override = Figure.material(EYE_OFF)  # (switched off: its eye dark)
		return
	var head := get_node_or_null("Model/Eye") as Node3D
	if head:
		head.rotation.y = facing
	# Roll by the distance travelled.
	var moved := global_position - _last_pos
	moved.y = 0.0
	if moved.length() > 0.0005 and _ball:
		var axis := Vector3(0, 1, 0).cross(moved.normalized())
		_ball.rotate(axis, moved.length() / RADIUS)
	_last_pos = global_position
	# Stunned: the eye flickers out.
	if _eye:
		var dim := is_stunned() and fmod(stunned_left * 6.0, 1.0) < 0.6
		_eye.material_override = Figure.material(EYE_OFF if dim else EYE)


## The alarm: a few rising beeps from it, then the room's answer.
func _sound_alarm() -> void:
	super._sound_alarm()
	_beeps()


func _beeps() -> void:
	for k in 3:
		if not is_inside_tree():
			return
		var p := AudioStreamPlayer3D.new()
		p.stream = MineDecor.tone(880.0 + k * 220.0, 0.09)
		p.volume_db = -6.0
		p.unit_size = 6.0
		add_child(p)
		p.finished.connect(p.queue_free)
		p.play()
		await get_tree().create_timer(0.16).timeout
