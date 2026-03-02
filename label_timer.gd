extends Label

func _ready():
	# Keep this empty! We want to start the animation 
	# ONLY after we know where the enemy is.
	pass

func set_values(amount: int, start_pos: Vector2):
	text = str(amount)
	# Set the position FIRST
	global_position = start_pos
	
	# Now that we are at the enemy, calculate the float up
	var tween = create_tween()
	tween.set_parallel(true)
	
	# We use global_position here to ensure it's absolute world space
	tween.tween_property(self, "global_position:y", global_position.y - 50, 0.5)
	tween.tween_property(self, "modulate:a", 0, 0.5)
	
	tween.set_parallel(false)
	tween.tween_callback(queue_free)
