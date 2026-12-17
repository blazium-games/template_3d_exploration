extends Node3D

const Rules = preload("res://scripts/rules.gd")
# How close the walker must stand to the token before primary picks it up.
const REACH := 1.5
# Where the follow camera sits relative to the walker.
const EYE_OFFSET := Vector3(0, 2.6, 4.2)
const LEAP_SPEED := 5.5
# Seconds between taking the token and opening the grove, so the pickup reads.
const GROVE_DELAY := 0.9
const IN_REACH_TINT := Color("#AD41DE")
const OUT_REACH_TINT := Color(1, 1, 1, 0.35)
const REJECT_TINT := Color(1, 0.45, 0.4)
var rules = Rules.new()
var taken := false
# Last outcome of a primary press: "far", or whatever rules.store_item returned.
var last_result := ""
var clock := 0.0
var token_rest := Vector3.ZERO

@onready var walker: CharacterBody3D = $Walker
@onready var orbit_eye: Camera3D = $OrbitEye
@onready var token: MeshInstance3D = $Token
@onready var look: Node3D = $Walker/Look
@onready var reach_ring: MeshInstance3D = $ReachRing
@onready var prompt: Label3D = $TokenPrompt
@onready var feel: Node3D = $Feel
@onready var hud: CanvasLayer = $Hud

func _ready() -> void:
	orbit_eye.global_position = walker.global_position + EYE_OFFSET
	token_rest = token.position
	hud.show_pack(rules.slots)
	hud.say("Find the glowing token")

func _physics_process(_delta: float) -> void:
	var wish := Vector2(
		Input.get_action_strength("stride_east") - Input.get_action_strength("stride_west"),
		Input.get_action_strength("stride_south") - Input.get_action_strength("stride_north")
	)
	walker.velocity.x = wish.x * 4.0
	walker.velocity.z = wish.y * 4.0
	if walker.is_on_floor():
		if Input.is_action_just_pressed("leap"):
			walker.velocity.y = LEAP_SPEED
			feel.play("leap")
	else:
		walker.velocity.y -= 12.0 * _delta
	walker.move_and_slide()
	look.pose(walker.velocity, walker.is_on_floor(), _delta)
	# The camera trails the walker and keeps it centered.
	var goal := walker.global_position + EYE_OFFSET
	orbit_eye.global_position = orbit_eye.global_position.lerp(goal, minf(1.0, 6.0 * _delta))
	orbit_eye.look_at(walker.global_position)
	var jolt: Vector2 = feel.jitter()
	orbit_eye.h_offset = jolt.x
	orbit_eye.v_offset = jolt.y
	_spin_token(_delta)

func _spin_token(delta: float) -> void:
	# The token spins and bobs; the ring under it lights up when it is in reach.
	clock += delta
	token.rotate_y(1.5 * delta)
	token.position.y = token_rest.y + sin(clock * 2.4) * 0.12
	var near := token_in_reach() and not taken
	prompt.visible = near
	reach_ring.material_override.albedo_color = IN_REACH_TINT if near else OUT_REACH_TINT

func token_in_reach() -> bool:
	var gap := walker.global_position - token.global_position
	gap.y = 0.0
	return gap.length() <= REACH

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("primary") and not taken:
		if not token_in_reach():
			last_result = "far"
			_reject("Too far: walk within %.1f m of the token" % REACH)
			return
		last_result = rules.store_item("token")
		if last_result == "stored":
			taken = true
			token.visible = false
			_celebrate()
			if rules.may_grove():
				get_tree().set_meta("pack", rules.slots.duplicate())
				get_tree().create_timer(GROVE_DELAY, false).timeout.connect(_go.bind("res://scenes/grove.tscn"))
		else:
			_reject("Pack says: %s" % last_result)

func _reject(text: String) -> void:
	hud.say(text, REJECT_TINT)
	hud.shake_pack()
	feel.play("reject")
	feel.bump(0.6)
	look.gesture("general/Hit_B", 1.4)
	var flash := create_tween()
	reach_ring.scale = Vector3.ONE * 1.15
	flash.tween_property(reach_ring, "scale", Vector3.ONE, 0.3)

func _celebrate() -> void:
	feel.play("take")
	feel.burst(token.global_position, Color(1, 0.8, 0.25), 18)
	feel.bump(0.3)
	look.gesture("general/PickUp", 1.5)
	hud.show_pack(rules.slots, "token")
	hud.say("Token stored: %d of %d slots. The grove opens..." % [rules.slots.size(), Rules.LIMIT], Color(1, 0.85, 0.4))
	reach_ring.visible = false

func _go(next_path: String) -> void:
	get_tree().change_scene_to_file.call_deferred(next_path)
