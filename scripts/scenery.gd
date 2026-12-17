extends Node3D

# Dresses a scene with KayKit Forest trees, bushes, and grass. The trees form a
# ring around the play area, and invisible walls on its edge keep the walker in.
# Positions come from a fixed seed, so the layout is the same every run.

const TREES: Array[PackedScene] = [
	preload("res://assets/kaykit_forest/Tree_1_A_Color1.gltf"),
	preload("res://assets/kaykit_forest/Tree_2_A_Color1.gltf"),
	preload("res://assets/kaykit_forest/Tree_3_A_Color1.gltf"),
	preload("res://assets/kaykit_forest/Tree_4_A_Color1.gltf"),
	preload("res://assets/kaykit_forest/Tree_Bare_1_A_Color1.gltf"),
]
const BUSHES: Array[PackedScene] = [
	preload("res://assets/kaykit_forest/Bush_1_A_Color1.gltf"),
	preload("res://assets/kaykit_forest/Bush_2_A_Color1.gltf"),
	preload("res://assets/kaykit_forest/Rock_2_A_Color1.gltf"),
]
const GRASS: Array[PackedScene] = [
	preload("res://assets/kaykit_forest/Grass_1_A_Color1.gltf"),
	preload("res://assets/kaykit_forest/Grass_2_A_Color1.gltf"),
]

# Half the width of the walkable square. 0 means no walls.
@export var half_span := 8.0
@export var ring_inner := 9.0
@export var ring_outer := 16.0
@export var tree_count := 34
@export var tuft_count := 90
@export var bush_count := 22
@export var layout_seed := 7
# Spots (x, z) where nothing small grows: paths, the token, the rocks.
@export var keep_clear: PackedVector2Array = []
# Nothing small grows past this z (trees: 2 m further), so a fixed camera keeps a clear foreground.
@export var max_z := 99.0

var dice := RandomNumberGenerator.new()

func _ready() -> void:
	dice.seed = layout_seed
	for i in tree_count:
		var angle := TAU * (i + dice.randf_range(-0.3, 0.3)) / tree_count
		var reach := dice.randf_range(ring_inner, ring_outer)
		var art := TREES[dice.randi() % TREES.size()]
		var spot := Vector2(cos(angle), sin(angle)) * reach
		var grow := dice.randf_range(0.9, 1.4)
		if spot.y <= max_z + 2.0:
			_place(art, spot, grow)
	var spread := ring_inner - 0.5
	for i in bush_count:
		_scatter(BUSHES[i % BUSHES.size()], spread, dice.randf_range(1.2, 2.2))
	for i in tuft_count:
		_scatter(GRASS[i % GRASS.size()], ring_outer, dice.randf_range(0.8, 1.4))
	if half_span > 0.0:
		_fence()

func _scatter(art: PackedScene, spread: float, grow: float) -> void:
	var spot := Vector2(dice.randf_range(-spread, spread), dice.randf_range(-spread, spread))
	if spot.y > max_z:
		return
	for clear in keep_clear:
		if spot.distance_to(clear) < 1.6:
			return
	_place(art, spot, grow)

func _place(art: PackedScene, spot: Vector2, grow: float) -> void:
	var piece: Node3D = art.instantiate()
	add_child(piece)
	piece.position = Vector3(spot.x, 0, spot.y)
	piece.rotation.y = dice.randf() * TAU
	piece.scale = Vector3.ONE * grow

func _fence() -> void:
	# Four invisible walls on the edge of the walkable square.
	for side in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		var wall := StaticBody3D.new()
		var hit := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(0.5, 6, half_span * 2) if side.x != 0 else Vector3(half_span * 2, 6, 0.5)
		hit.shape = box
		wall.add_child(hit)
		add_child(wall)
		wall.position = side * (half_span + 0.25) + Vector3(0, 3, 0)
