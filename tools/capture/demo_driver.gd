extends Node

# Scripted demo for the preview video. It loads the real opener scene, then
# feeds input over time: a press from too far away, walking, a leap, a pause,
# the pickup, the grove, and the pack rules. Each check prints PASS or FAIL.
#
# Record:
#   blazium --path . res://tools/capture/capture.tscn --write-movie out.avi --fixed-fps 30 --quit-after 450
# Opening capture.tscn in the editor does nothing until you run it.
# Set DEMO_NO_CAPTIONS=1 to hide the caption bar and the game HUD (for a clean header frame).

const Rules = preload("res://scripts/rules.gd")
const OPENER := "res://scenes/opener.tscn"
const END_AT := 16.5
# Device id stamped on the demo's own events; anything else from a mouse or keyboard is dropped.
const DEMO_DEVICE := 77

var clock := 0.0
var beats: Array = []
var next_beat := 0
var misses := 0
var caption: Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_caption()
	beats = [
		[0.2, _intro],
		[1.2, _press_far],
		[2.0, _tap_action.bind("stride_east", true)],
		[2.6, _tap_action.bind("stride_east", false)],
		[2.8, _leap],
		[3.6, _tap_action.bind("stride_north", true)],
		[4.3, _tap_action.bind("stride_north", false)],
		[4.5, _tap_action.bind("stride_west", true)],
		[5.1, _tap_action.bind("stride_west", false)],
		[5.5, _pause_on],
		[6.5, _pause_off],
		[7.3, _pick_token],
		[8.6, _in_grove],
		[9.8, _pick_grove],
		[11.4, _pick_again],
		[13.0, _pack_rules],
		[15.2, _report],
	]
	# Survive change_scene_to_file by living on the root, then open the real main scene.
	_adopt.call_deferred()

# Real mouse and keyboard input is dropped, so every recording is the same.
func _input(event: InputEvent) -> void:
	if event.device != DEMO_DEVICE and (event is InputEventMouse or event is InputEventKey):
		get_viewport().set_input_as_handled()

func _adopt() -> void:
	var tree := get_tree()
	# Let BootGuard see this scene's camera before swapping scenes.
	await tree.process_frame
	await tree.process_frame
	reparent(tree.root)
	tree.change_scene_to_packed(load(OPENER))

func _process(delta: float) -> void:
	clock += delta
	while next_beat < beats.size() and clock >= beats[next_beat][0]:
		beats[next_beat][1].call()
		next_beat += 1
	if not caption.get_parent().visible:
		_hide_hud()
	if clock >= END_AT:
		get_tree().quit(misses)

func _hide_hud() -> void:
	if _scene() == null:
		return
	var hud := _scene().get_node_or_null("Hud")
	if hud != null:
		hud.visible = false

func _build_caption() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.anchor_left = 0.0
	panel.anchor_right = 1.0
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 40
	panel.offset_right = -40
	panel.offset_top = -130
	panel.offset_bottom = -54
	var look := StyleBoxFlat.new()
	look.bg_color = Color(0.05, 0.07, 0.1, 0.78)
	look.set_corner_radius_all(10)
	look.content_margin_left = 18
	look.content_margin_right = 18
	panel.add_theme_stylebox_override("panel", look)
	panel.visible = OS.get_environment("DEMO_NO_CAPTIONS") != "1"
	layer.add_child(panel)
	caption = Label.new()
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.add_theme_font_size_override("font_size", 26)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(caption)

func _note(text: String) -> void:
	caption.text = text
	print("[demo %.1fs] %s" % [clock, text])

func _expect(ok: bool, what: String) -> void:
	if not ok:
		misses += 1
	print("%s: %s" % ["PASS" if ok else "FAIL", what])

func _scene() -> Node:
	return get_tree().current_scene

func _tap_action(action: String, down: bool) -> void:
	if down:
		Input.action_press(action)
	else:
		Input.action_release(action)

func _send_key(code: Key) -> void:
	for down in [true, false]:
		var ev := InputEventKey.new()
		ev.device = DEMO_DEVICE
		ev.physical_keycode = code
		ev.keycode = code
		ev.pressed = down
		Input.parse_input_event(ev)

func _intro() -> void:
	_note("Walk (WASD) to the gold token and press F to pick it up.")

func _press_far() -> void:
	# Left click is also primary. The walker starts 3 m from the token.
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.device = DEMO_DEVICE
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		ev.position = Vector2(640, 360)
		Input.parse_input_event(ev)
	_note("Click from 3 m away: rejected, the token is out of reach.")

func _leap() -> void:
	Input.action_press("leap")
	_note("D strides east, Space leaps, W strides north.")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("leap")
	var opener := _scene()
	_expect(opener.last_result == "far" and opener.token.visible, "far press rejected, token still there")
	await get_tree().create_timer(0.25).timeout
	_expect(opener.walker.global_position.y > 1.2, "leap lifts the walker (y=%.2f)" % opener.walker.global_position.y)

func _pause_on() -> void:
	_send_key(KEY_ESCAPE)
	_note("Esc pauses the game. Esc again resumes.")

func _pause_off() -> void:
	_expect(get_tree().paused, "Esc paused the tree")
	_send_key(KEY_ESCAPE)

func _pick_token() -> void:
	var opener := _scene()
	_expect(not get_tree().paused, "Esc resumed")
	_expect(opener.token_in_reach(), "walker reached the token at %s" % opener.walker.global_position)
	var pack = opener.rules
	_send_key(KEY_F)
	_note("F picks up the token: 1 of 4 slots. The grove opens.")
	# Queued input is delivered on the next frame.
	await get_tree().process_frame
	_expect(pack.slots == ["token"], "F stored the token (1 of 4 slots)")

func _in_grove() -> void:
	_expect(_scene().name == "Follow", "scene changed to grove.tscn")

func _pick_grove() -> void:
	var grove := _scene()
	_send_key(KEY_F)
	_note("Grove: F takes the crystal. The pack carries over: 2 of 4.")
	await get_tree().process_frame
	_expect(not grove.get_node("GroveToken").visible and grove.rules.slots == ["token", "grove_token"], "grove crystal stored next to the token")

func _pick_again() -> void:
	var grove := _scene()
	_send_key(KEY_F)
	_note("F again: rejected, the crystal is already in the pack.")
	await get_tree().process_frame
	_expect(grove.rules.slots.size() == 2, "same item twice rejected")

func _pack_rules() -> void:
	# The rules in scripts/rules.gd, on a fresh pack.
	var pack = Rules.new()
	for i in 4:
		pack.store_item("item-%d" % i)
	var fifth: String = pack.store_item("extra")
	var again: String = pack.store_item("item-0")
	var blank: String = pack.store_item("  ")
	_expect(fifth == "full" and again == "duplicate" and blank == "blank", "pack rejects fifth/duplicate/blank")
	_note("Pack of four is full. A fifth item: %s. Same item again: %s. Blank id: %s." % [fifth, again, blank])

func _report() -> void:
	_note("Demo checks: %s" % ("all passed" if misses == 0 else "%d failed" % misses))
