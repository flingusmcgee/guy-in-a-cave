extends Node2D

@export var enemy_scene_one = load("res://enemy.tscn")
@export var enemy_scene_two = load("res://enemy2.tscn")
@export var player_path: NodePath

@export_group("Spawn Flow")
@export var enemies_per_second: float = 1
@export var spawn_margin: float = 30.0        

var difficulty = 0

var max_enemies = 300

var _player: Node2D
var _timer: float = 0.0

var running = true

func _ready() -> void:
	if player_path:
		_player = get_node(player_path)
	
	await get_tree().process_frame 
	_spawn_single_enemy()

func _process(delta: float) -> void:
	enemies_per_second = 12 + floor(difficulty / 2)
	get_parent().get_node("Player").enemy_damage = 5 + floor(difficulty / 2)
	if running:
		if $Progression.time_left == 0:
			difficulty += 1
			$Progression.start()
	_timer += delta
	var spawn_delay = 1.0 / enemies_per_second
	
	while _timer >= spawn_delay:   # handles multiple spawns if laggy
		_timer -= spawn_delay      # keep leftover delta
		if running:
			if get_tree().get_nodes_in_group("enemies").size() < max_enemies:
				_spawn_single_enemy()

func _spawn_single_enemy() -> void:
	var enemy_scene
	if randi_range(1,3) == 1:
		enemy_scene = enemy_scene_two
	else:
		enemy_scene = enemy_scene_one
	if !enemy_scene or !_player: return
	
	var enemy = enemy_scene.instantiate()
	
	if "target" in enemy: 
		enemy.target = _player
	
	get_parent().add_child(enemy)
	enemy.set_health(10 * difficulty)
	enemy.global_position = _get_camera_edge_position()

func _get_camera_edge_position() -> Vector2:
	var canvas_transform = get_canvas_transform()
	var view_rect = get_viewport_rect()
	var inv = canvas_transform.affine_inverse()
	
	var top_left = inv * Vector2.ZERO
	var bottom_right = inv * view_rect.size
	
	var m = spawn_margin
	var edge = randi() % 4
	
	match edge:
		0: return Vector2(randf_range(top_left.x, bottom_right.x), top_left.y - m)
		1: return Vector2(bottom_right.x + m, randf_range(top_left.y, bottom_right.y))
		2: return Vector2(randf_range(top_left.x, bottom_right.x), bottom_right.y + m)
		3: return Vector2(top_left.x - m, randf_range(top_left.y, bottom_right.y))
	return Vector2.ZERO

func set_game_loop(boo):
	running = boo
