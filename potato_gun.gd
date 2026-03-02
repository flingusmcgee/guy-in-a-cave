extends Node2D
var cooldown = 0.1
var projectile = preload("res://projectile.tscn")
var deg = 0
var damage = 40
var special
func _process(_delta):
	rotation_degrees = deg % 360
	await get_tree().create_timer(0.01).timeout
	deg += 1
func attack():
	var potato = projectile.instantiate()
	get_parent().get_parent().add_child(potato)
	potato.global_position = global_position
	potato.direction = rotation_degrees
	potato.speed = 700
	potato.damage = damage
	if special == "fire":
		potato.special = "fire"
	bounce()
func bounce():
	$AnimatedSprite2D.position.x -= 4
	await get_tree().create_timer(0.1).timeout
	$AnimatedSprite2D.position.x += 4
