extends Node2D

var damage = 10
var cooldown = 0.5
var size = 1
var special = ""

var startdeg
var swinging = false
var buffer_swing = false

var hit_bodies := []

func _ready():
	visible = false
	
func _process(_delta):
	$AnimatedSprite2D.modulate = Color(1, 0.8, 0.7, 1.0)
	scale = Vector2(size, size)
	if special == "fire":
		$AnimatedSprite2D.modulate = Color(0.995, 0.565, 0.269, 1.0)

func attack():
	var total_frames = $AnimatedSprite2D.sprite_frames.get_frame_count("default")
	if swinging:
		# only buffer if we're in the last third of the swing
		if $AnimatedSprite2D.frame >= int(total_frames - 1):
			buffer_swing = true
		return
	get_parent().shake(15)
	swinging = true
	buffer_swing = false
	visible = true
	hit_bodies.clear()
	look_at(get_global_mouse_position())
	startdeg = rotation_degrees
	$AnimatedSprite2D.frame = 0
	$AnimatedSprite2D.play("default")

	for i in range(21):
		$Melee.rotation_degrees = (i - 10) * -18		
		for body in $Melee.get_overlapping_bodies():
			if body.has_method("take_damage") and body not in hit_bodies:
				body.knockback(get_parent().global_position, 3)
				body.take_damage(damage)
				body.apply_effect(special)
				hit_bodies.append(body)
			if $AnimatedSprite2D.frame == total_frames - 1:
				$AnimatedSprite2D.pause()
				visible = false
		await get_tree().create_timer(cooldown / 21).timeout
	$AnimatedSprite2D.pause()
	visible = false
	swinging = false

	if buffer_swing:
		attack()

func update_stats(sz, cd, dmg, spc):
	print(sz)
	print(cd)
	print(dmg)
	print(spc)
	size += sz
	cooldown += cd
	damage += dmg
	special = spc
