extends Node3D

# Game feel shared by the field and the grove: sounds, an ambient wind loop,
# small bursts of glowing bits, and a camera shake. No rules live here.

const SOUNDS := {
	"leap": preload("res://assets/pixelboy_ninja_adventure/Jump.wav"),
	"take": preload("res://assets/pixelboy_ninja_adventure/Coin.wav"),
	"reject": preload("res://assets/obsydianx_interface_sfx/error_style_1_001.ogg"),
	"open": preload("res://assets/pixelboy_ninja_adventure/Success1.wav"),
	"crystal": preload("res://assets/pixelboy_ninja_adventure/Magic1.wav"),
	"bird": preload("res://assets/pixelboy_ninja_adventure/Bird.wav"),
	"pause": preload("res://assets/obsydianx_interface_sfx/confirm_style_1_001.ogg"),
}
# Wind.ogg is imported with loop=true (see its .import file).
const WIND := preload("res://assets/pixelboy_ninja_adventure/Wind.ogg")

@export var wind_db := -24.0
var players := {}
var shake := 0.0
var was_paused := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for key in SOUNDS:
		var player := AudioStreamPlayer.new()
		player.stream = SOUNDS[key]
		player.volume_db = -12.0
		add_child(player)
		players[key] = player
	var wind := AudioStreamPlayer.new()
	wind.stream = WIND
	wind.volume_db = wind_db
	add_child(wind)
	wind.play()

func _process(delta: float) -> void:
	shake = move_toward(shake, 0.0, delta * 1.5)
	# A soft click whenever pause toggles.
	if get_tree().paused != was_paused:
		was_paused = get_tree().paused
		play("pause")
	# A bird now and then, quietly.
	if not get_tree().paused and randf() < delta * 0.12:
		players["bird"].volume_db = randf_range(-26.0, -20.0)
		players["bird"].play()

func play(key: String) -> void:
	players[key].play()

func bump(amount: float) -> void:
	shake = maxf(shake, amount)

# Camera offsets for the current shake; add them to Camera3D h_offset / v_offset.
func jitter() -> Vector2:
	return Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake * 0.12

# A burst of small glowing bits that fly out and shrink. Tweened meshes, so it
# also shows up in Movie Maker captures.
func burst(at: Vector3, tint: Color, count := 14, reach := 1.2) -> void:
	var bit := BoxMesh.new()
	bit.size = Vector3.ONE * 0.09
	var paint := StandardMaterial3D.new()
	paint.albedo_color = tint
	paint.emission_enabled = true
	paint.emission = tint
	paint.emission_energy_multiplier = 2.0
	bit.material = paint
	for i in count:
		var piece := MeshInstance3D.new()
		piece.mesh = bit
		add_child(piece)
		piece.global_position = at
		var way := Vector3(randf_range(-1, 1), randf_range(0.4, 1.4), randf_range(-1, 1)).normalized()
		var fly := create_tween().set_parallel(true)
		fly.tween_property(piece, "global_position", at + way * reach * randf_range(0.6, 1.0), 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		fly.tween_property(piece, "rotation", Vector3(randf(), randf(), randf()) * TAU, 0.6)
		fly.tween_property(piece, "scale", Vector3.ZERO, 0.6).set_delay(0.15)
		fly.chain().tween_callback(piece.queue_free)
