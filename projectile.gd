extends Area2D
@export var direction: float
@export var speed: float
var pierce = 7
var damage = 40
var special = ""
var hit_bodies := []
func _ready():
	$Polygon2D.rotation_degrees = direction
func _process(delta):
	global_position += Vector2.RIGHT.rotated(deg_to_rad(direction)) * speed * delta
	if global_position.distance_to(get_parent().get_node("Player").global_position) > 500 or pierce <= 0:
		queue_free()
	for body in get_overlapping_bodies():
		if body.has_method("take_damage") and body not in hit_bodies:
			hit_bodies.append(body)
			body.knockback(get_parent().get_node("Player").global_position, 1)
			body.take_damage(damage * (pierce / 7.0))
			if body.has_method("apply_effect"):
				body.apply_effect(special)
			pierce -= 1
