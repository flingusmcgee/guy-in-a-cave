extends Area2D

var gotoplayer = false
var hasbeentouched = false
var running = true

func _process(delta):
	if running:
		if gotoplayer:
			var direction = get_parent().get_node("Main/Player").position - position
			global_position += direction.normalized() * 800 * delta * sin($Timer.time_left + 90)
	#if $Timer.time_left == 0:
		#$AnimatedSprite2D.frame = 1
		#await get_tree().create_timer(0.2).timeout
		#$AnimatedSprite2D.frame = 0
		#$Timer.start()

func set_game_loop(boo):
	running = boo
	
func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		body.collect(10)
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if area.name == "Collection":
		gotoplayer = true
		if !hasbeentouched:
			$Timer.start()
			hasbeentouched = true

func suicide():
	queue_free()
