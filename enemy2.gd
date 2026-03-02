extends RigidBody2D
@export var speed: float = 230.0
var target: Node2D
var _input_velocity := Vector2.ZERO
var health := 100
var normal_move = true
var running = true
var effect = ""
var burncolor = Color(0.965, 0.447, 0.353, 1.0)

var death_part = preload("res://death_particles.tscn")
var hit_part = preload("res://hit_particles_for_enemy.tscn")

func _process(_delta):
	if running:
		$Sprite2D.play()
		if $EffectTimer.time_left == 0:
			if effect == "fire":
				if $FlashTimer.time_left == 0:
					$Sprite2D.modulate = burncolor
				$EffectTimer.start()
				take_damage(10)
	else:
		$Sprite2D.pause()
func _physics_process(_delta: float) -> void:
	if running:
		if not target:
			_input_velocity = Vector2.ZERO
			return
		var direction = global_position.direction_to(target.global_position)
		if $Knockback.time_left == 0:
			_input_velocity = direction * speed
		if direction.x > 0:
			$Sprite2D.flip_h = false
		elif direction.x < 0:
			$Sprite2D.flip_h = true
		if health <= 0 and $FlashTimer.time_left == 0:
			get_parent().get_node("Player/SoundManager/AudioStreamPlayer2D3").play()
			if randi_range(1,2) == 1:
				var xp = preload("res://xp.tscn").instantiate()
				get_parent().get_parent().add_child(xp)
				xp.position = position
			var particle = death_part.instantiate()
			get_parent().add_child(particle)
			particle.position = position
			queue_free()
func knockback(source_pos: Vector2, strength: float):
	$Knockback.start()
	var dir = (global_position - source_pos).normalized()
	_input_velocity = dir * speed * strength
func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	var choker
	if running:
		choker = 1
	else:
		choker = 0
	if $Knockback.time_left > 0:
		state.linear_velocity = _input_velocity * choker
	else:
		var direction = (target.global_position - global_position).normalized()
		state.linear_velocity = direction * speed * choker
var damage_node = preload("res://health_label.tscn")
func take_damage(amount):
	if health > 0:
		health -= amount
		var label = damage_node.instantiate()
		get_parent().add_child(label)
		label.set_values(amount, global_position)
		if health > 0:
			get_parent().get_node("Player/SoundManager/AudioStreamPlayer2D2").play()
			var particle = hit_part.instantiate()
			get_parent().add_child(particle)
			particle.position = position
			$FlashTimer.start()
			$Sprite2D.modulate = Color(3.0, 0.0, 0.309, 1.0)
func set_health(hth):
	health = hth
func apply_effect(efc):
	effect = efc
func set_game_loop(boo):
	running = boo
func _on_flash_timer_timeout():
	if effect == "fire":
		$Sprite2D.modulate = burncolor
	else:
		$Sprite2D.modulate = Color(1, 1, 1)
func _on_label_timer_timeout():
	$HealthLabel.text = ""
