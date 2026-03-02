extends Node2D
var sword_scene = preload("res://melee_weapon.tscn")
var gun_scene = preload("res://potato_gun.tscn")
var sword
var guns := []
var gun_number = 5
var gun_attack = ""
var running = true:
	set(value):
		running = value
		_update_game_state(value)
func _ready():
	get_tree().call_group("collectables", "suicide")
	$DEATH.visible = false
	sword = sword_scene.instantiate()
	$Player.add_child(sword)
	$Player.game_loop.connect(_on_game_loop_stopped)
	$Player.game_over.connect(_on_game_over)
	$Player/Camera2D/Control.upgraded.connect(_on_upgraded)
	$Player/Camera2D/Control.type_upgraded.connect(_on_type_upgraded)
	update_guns(gun_number, 0.5)
	$Player/Cooldown.wait_time = sword.cooldown

func _update_game_state(is_running: bool):
	$Spawner.set_game_loop(is_running)
	$Player/Camera2D/Control.set_game_loop(is_running)
	get_tree().call_group("enemies", "set_game_loop", is_running)
	get_tree().call_group("collectables", "set_game_loop", is_running)

func _process(_delta):
	$DEATH/CanvasModulate/Crosshair.position = get_global_mouse_position()
	if running:
		if Input.is_action_pressed("click"):
			if $Player/Cooldown.time_left == 0:
				sword.attack()
				$Player/SoundManager/AudioStreamPlayer2D.play()
				$Player/Cooldown.start()
		if $Player/GunCooldown.time_left == 0:
			for i in guns:
				i.attack()
			$Player/GunCooldown.start()

func _on_game_loop_stopped():
	running = false

func _on_upgraded():
	running = true

func _on_type_upgraded(weap, frait, amount):
	if weap == "sword":
		match frait:
			"SIZE":     sword.update_stats(amount, 0, 0, "")
			"ATTACK SPEED": sword.update_stats(0, -amount, 0, "")
			"DAMAGE":   sword.update_stats(0, 0, amount, "")
			"ATTACK":   sword.update_stats(0, 0, 0, amount)
		$Player/Cooldown.wait_time = sword.cooldown
	elif weap == "gun":
		match frait:
			"GUNS":
				for g in guns:
					g.queue_free()
				guns.clear()
				gun_number += int(amount)
				update_guns(gun_number, $Player/GunCooldown.wait_time)
			"ATTACK SPEED":
				var new_cd = max(0.05, $Player/GunCooldown.wait_time - amount)
				$Player/GunCooldown.wait_time = new_cd
			"DAMAGE":
				for g in guns:
					g.damage += amount
			"ATTACK":
				gun_attack = amount
				for g in guns:
					g.special = amount

func _on_control_mouse_entered() -> void:
	print("entered")

func update_guns(gunnum, cd):
	for i in range(gunnum):
		var gun = gun_scene.instantiate()
		guns.append(gun)
		$Player.add_child(gun)
		gun.special = gun_attack
		gun.deg = 360 / gunnum * i
	$Player/GunCooldown.wait_time = cd

func _on_game_over():
	running = false
	await get_tree().create_timer(1).timeout
	$DEATH.visible = true
	$DEATH/CanvasModulate.modulate.a = 0
	for i in range(20):
		$DEATH/CanvasModulate.modulate.a += 0.05
		await get_tree().create_timer(0.05).timeout
