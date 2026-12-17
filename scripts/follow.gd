extends Node3D

const Rules = preload("res://scripts/rules.gd")
var rules = Rules.new()
var clock := 0.0
var crystal_rest := Vector3.ZERO

@onready var crystal: MeshInstance3D = $GroveToken
@onready var look: Node3D = $Look
@onready var feel: Node3D = $Feel
@onready var hud: CanvasLayer = $Hud

func _ready() -> void:
	# The pack carries over from the field (the opener stores it on the tree).
	for item in get_tree().get_meta("pack", []):
		rules.store_item(item)
	crystal_rest = crystal.position
	hud.show_pack(rules.slots)
	feel.play("open")
	hud.say("The grove. Press F to take the crystal", Color("#E7B6FF"))

func _process(delta: float) -> void:
	clock += delta
	crystal.rotate_y(0.8 * delta)
	crystal.position.y = crystal_rest.y + sin(clock * 1.8) * 0.1
	var jolt: Vector2 = feel.jitter()
	$RigEye.h_offset = jolt.x
	$RigEye.v_offset = jolt.y

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("primary"):
		var result: String = rules.store_item("grove_token")
		if result == "stored":
			crystal.visible = false
			$Sign.visible = false
			feel.play("crystal")
			feel.burst(crystal.global_position, Color("#D07CFF"), 22, 1.6)
			feel.bump(0.3)
			look.gesture("general/PickUp", 1.5)
			hud.show_pack(rules.slots, "grove_token")
			hud.say("Crystal stored: %d of %d slots" % [rules.slots.size(), Rules.LIMIT], Color("#E7B6FF"))
		else:
			feel.play("reject")
			hud.shake_pack()
			hud.say("Pack says: %s" % result, Color(1, 0.45, 0.4))
