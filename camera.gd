extends Camera2D

@export var target_path: NodePath
var _target: Node2D

func _ready() -> void:
	if target_path:
		_target = get_node(target_path)
	
	position_smoothing_enabled = true
	position_smoothing_speed = 10.0

func _physics_process(_delta: float) -> void:
	if _target:
		global_position = _target.global_position
