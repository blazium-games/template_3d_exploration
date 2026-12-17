extends Node3D

# The explorer's look: the KayKit Ranger, turned toward the way it walks, with
# clips borrowed from the KayKit Rig_Medium libraries (same skeleton).

const MOVES := "res://assets/kaykit_adventurers/Rig_Medium_MovementBasic.glb"
const GENERAL := "res://assets/kaykit_adventurers/Rig_Medium_General.glb"
const LOOPED: PackedStringArray = ["general/Idle_A", "move/Running_A", "move/Jump_Idle"]

var player: AnimationPlayer
var facing := 0.0
# A one-shot clip (pick up, flinch) that the walk cycle must not cut off.
var gesture_clip := ""

func _ready() -> void:
	facing = rotation.y
	var body: Node3D = get_child(0)
	player = AnimationPlayer.new()
	body.add_child(player)
	player.root_node = NodePath("..")
	player.add_animation_library("move", _library(MOVES))
	player.add_animation_library("general", _library(GENERAL))
	for clip in LOOPED:
		player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	player.animation_finished.connect(_on_clip_done)
	player.play("general/Idle_A")

func _library(path: String) -> AnimationLibrary:
	# The library .glb files carry a mannequin mesh too; only the clips are kept.
	var holder: Node = load(path).instantiate()
	var source: AnimationPlayer = holder.find_child("AnimationPlayer", true, false)
	var library: AnimationLibrary = source.get_animation_library("")
	source.remove_animation_library("")
	holder.free()
	return library

func _on_clip_done(clip: StringName) -> void:
	if String(clip) == gesture_clip:
		gesture_clip = ""
		player.play("general/Idle_A", 0.2)

# Plays a one-shot clip such as "general/PickUp" over the walk cycle.
func gesture(clip: String, speed := 1.0) -> void:
	gesture_clip = clip
	player.play(clip, 0.1, speed)

func pose(velocity: Vector3, grounded: bool, delta: float) -> void:
	var flat := Vector2(velocity.x, velocity.z)
	if flat.length() > 0.1:
		facing = atan2(flat.x, flat.y)
		gesture_clip = ""
	rotation.y = lerp_angle(rotation.y, facing, minf(1.0, delta * 12.0))
	if gesture_clip != "":
		return
	var clip := "general/Idle_A"
	if not grounded:
		clip = "move/Jump_Idle"
	elif flat.length() > 0.1:
		clip = "move/Running_A"
	if player.current_animation != clip:
		player.play(clip, 0.15)
