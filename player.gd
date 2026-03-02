extends RigidBody2D
@export var speed: float = 450.0
@export var direction: int
var input_velocity := Vector2.ZERO
var ismoving: bool = false
var immune = false
var MAXHEALTH = 290
var health = MAXHEALTH
var xp = 0
var regen = 5
var xplevels = [100, 500, 1000, 1500, 2000, 3000, 4000, 5000, 6000, 7000, 8000, 9000, 10000, 11000, 12000, 13000, 14000, 15000, 16000, 18000, 20000, 22000, 24000, 28000, 30000, 35000, 40000, 45000, 50000, 100000, 1000000, 10000000]
var level = 0
var running = true
var enemy_damage = 5
signal game_loop
signal get_upgrade
signal game_over
func _ready():
	$HEALTH.max_value = MAXHEALTH
	$Camera2D/Control.upgraded.connect(_on_upgraded)
	$Camera2D/Control.type_upgraded.connect(_on_type_upgraded)
func _process(_delta):
	if running:
		print(enemy_damage)
		if health <= 0:
			running = false
			game_over.emit()
			var death_part = load("res://playerdtshjhgpapttyile.tscn").instantiate()
			get_parent().add_child(death_part)
			death_part.position = position
		if xp > xplevels[level]:
			game_loop.emit()
			get_upgrade.emit()
			running = false
		health = min(health, MAXHEALTH)
		$HEALTH.value = health
		$Camera2D/CanvasLayer/ProgressBar.max_value = xplevels[level]
		if level != 0:
			$Camera2D/CanvasLayer/ProgressBar.min_value = xplevels[level - 1]
		$Camera2D/CanvasLayer/ProgressBar.value = xp
		
		if $RegenTimer.time_left == 0:
			health += regen
			$RegenTimer.start()
		
		if $ImmuneTimer.time_left == 0:
			immune = false
		if $ImmuneTimer.time_left > 0.15:
			$Sprite2D.modulate = Color(0.42, 0.42, 0.42, 1.0)
		elif $ImmuneTimer.time_left > 0.1:
			$Sprite2D.modulate = Color(1.0, 1.0, 1.0, 1.0)
		if $ImmuneTimer.time_left > 0.05:
			$Sprite2D.modulate = Color(0.42, 0.42, 0.42, 1.0)
		else:
			$Sprite2D.modulate = Color(1.0, 1.0, 1.0, 1.0)
		$Sprite2D.play()
		if linear_velocity.length() > 0.1:
			$Sprite2D.animation = "walk"
			if linear_velocity.x > 0:
				$Sprite2D.flip_h = false
			else:
				$Sprite2D.flip_h = true
		else:
			$Sprite2D.animation = "default"
func _physics_process(_delta):
	if running:
		var dir = Vector2.ZERO
		dir.x = Input.get_action_strength("right") - Input.get_action_strength("left")
		dir.y = Input.get_action_strength("down") - Input.get_action_strength("up")
		input_velocity = dir.normalized() * speed
func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	var choker
	if running:
		choker = 1
	else:
		choker = 0
	state.linear_velocity = state.linear_velocity.move_toward(input_velocity, speed * 0.4) * choker
func shake(amount):
	var cam = get_node("Camera2D")
	for i in range(amount):
		cam.offset.x = randi_range(-i, i)
		cam.offset.y = randi_range(-i, i)
		await get_tree().create_timer(0.005).timeout
	cam.offset.x = 0
	cam.offset.y = 0
func collect(amount):
	xp += amount
	$XP.text = str(xp)
func _on_damage_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage") and !immune:
		health -= enemy_damage
		immune = true
		$ImmuneTimer.start()
func _on_upgraded():
	running = true
	level += 1
func _on_type_upgraded(weapon, type, amount):
	if weapon == "sword":
		match type:
			"SIZE": $"Melee Weapon".update_stats(amount, 0, 0, "")
			"ATTACK SPEED": $"Melee Weapon".update_stats(0, amount, 0, "")
			"DAMAGE": $"Melee Weapon".update_stats(0, 0, amount, "")
			"ATTACK": $"Melee Weapon".update_stats(0, 0, 0, "fire")
	elif weapon == "player":
		match type:
			"REGEN": regen += amount
