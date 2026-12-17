extends Node3D

# Fireflies for the grove: small glowing dots that drift on slow loops.

@export var count := 24
@export var spread := 4.0
@export var tint := Color(0.85, 1.0, 0.55)

func _ready() -> void:
	var dot := SphereMesh.new()
	dot.radius = 0.03
	dot.height = 0.06
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = tint
	glow.emission_enabled = true
	glow.emission = tint
	glow.emission_energy_multiplier = 4.0
	dot.material = glow
	var dice := RandomNumberGenerator.new()
	dice.seed = 11
	for i in count:
		var mote := MeshInstance3D.new()
		mote.mesh = dot
		mote.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mote)
		var home := Vector3(dice.randf_range(-spread, spread), dice.randf_range(0.4, 2.4), dice.randf_range(-spread, spread * 0.5))
		mote.position = home
		_drift(mote, home, dice)

func _drift(mote: Node3D, home: Vector3, dice: RandomNumberGenerator) -> void:
	var loop := create_tween().set_loops()
	for leg in 3:
		var hop := home + Vector3(dice.randf_range(-0.6, 0.6), dice.randf_range(-0.3, 0.3), dice.randf_range(-0.6, 0.6))
		loop.tween_property(mote, "position", hop, dice.randf_range(1.2, 2.4)).set_trans(Tween.TRANS_SINE)
	loop.tween_property(mote, "position", home, 1.5).set_trans(Tween.TRANS_SINE)
