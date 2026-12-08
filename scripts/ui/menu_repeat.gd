class_name MenuRepeat
extends Node
## Holding a direction in a menu keeps the cursor moving that way (Thiago,
## 6 Dec), keyboard or pad: after a short hold, the direction is pressed
## again and again, a little faster the longer it's held. Only while a menu
## is up: the game paused (the field menu and its windows, the pause menu,
## the Command List, the party picker), or a menu that asks for it (the
## title screen). Never in play, where a held direction is walking and a
## repeated press would count as a spell code or a dodge.
##
## One node under the root, made the first time a menu calls ensure().

## Seconds held before the first repeat, then between repeats (it speeds up
## to the fastest after a few).
const FIRST := 0.38
const EVERY := 0.11
const FASTEST := 0.06
## The four directions, each with the actions that mean it (one repeat per
## direction, whichever is held).
const DIRECTIONS := {
	"up": ["move_forward", "ui_up"],
	"down": ["move_back", "ui_down"],
	"left": ["move_left", "ui_left"],
	"right": ["move_right", "ui_right"],
}

static var _node: MenuRepeat = null
## Menus that want repeats while unpaused: owner -> Callable returning bool.
static var _askers := {}

var _held := {}  # direction -> seconds held
var _next := {}  # direction -> when the next repeat goes
var _count := {}  # direction -> repeats so far
## (Tests) Repeats sent.
var sent := 0


## Makes sure the node exists (any menu calls this when it opens).
static func ensure(from: Node) -> MenuRepeat:
	if _node == null or not is_instance_valid(_node):
		_node = MenuRepeat.new()
		_node.name = "MenuRepeat"
		_node.process_mode = Node.PROCESS_MODE_ALWAYS
		from.get_tree().root.add_child.call_deferred(_node)
	return _node


## A menu that isn't paused (the title screen) asks for repeats while
## `wants` says so.
static func allow(owner: Object, wants: Callable) -> void:
	_askers[owner] = wants


func _active() -> bool:
	if get_tree().paused:
		return true
	for owner in _askers.keys():
		if not is_instance_valid(owner):
			_askers.erase(owner)
		elif bool((_askers[owner] as Callable).call()):
			return true
	return false


func _process(delta: float) -> void:
	var on := _active()
	for dir in DIRECTIONS:
		var action := ""
		for a in DIRECTIONS[dir]:
			if InputMap.has_action(a) and Input.is_action_pressed(a):
				action = a
				break
		if not on or action == "":
			_held[dir] = 0.0
			_count[dir] = 0
			_next[dir] = FIRST
			continue
		_held[dir] = float(_held.get(dir, 0.0)) + delta
		if _held[dir] >= float(_next.get(dir, FIRST)):
			_count[dir] = int(_count.get(dir, 0)) + 1
			_next[dir] = _held[dir] + maxf(EVERY - 0.01 * _count[dir], FASTEST)
			var ev := InputEventAction.new()
			ev.action = action
			ev.pressed = true
			# Straight to the menus (the viewport), not through Input: what's
			# held stays exactly what the player holds (no stuck direction).
			get_tree().root.push_input(ev)
			sent += 1
