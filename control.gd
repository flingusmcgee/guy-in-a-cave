extends Control
var running = true
signal upgraded
signal type_upgraded(weap, frait, amount)
var can_click := false
var weapon_one
var trait_one
var amount_one
var weapon_two
var trait_two
var amount_two
var weapon_three
var trait_three
var amount_three

var CANCEL = false

func set_game_loop(boo):
	running = boo
func _ready():
	get_parent().get_parent().get_upgrade.connect(_on_upgrade)
	get_parent().get_parent().game_over.connect(_on_game_over)
func _on_game_over():
	CANCEL = true
	$BOTTOM.visible = false
	$MIDDLE.visible = false
	$TOP.visible = false
	$BOTTOM.disabled = true
	$MIDDLE.disabled = true
	$TOP.disabled = true
func _process(delta):
	position = Vector2.ZERO
	if !CANCEL:
		$BOTTOM.visible = !running
		$MIDDLE.visible = !running
		$TOP.visible = !running
		$BOTTOM.disabled = running
		$MIDDLE.disabled = running
		$TOP.disabled = running

var sword_sizes = [1, 1.5]
var gun_numbers = [2, 12]
var cooldowns = [0.5, 0.1]
var damage_sword = [10, 200]
var damage_gun = [20, 240]
var specials = ["fire"]
var regen_amounts = [5, 11]

var upgrade_counts = {
	"sword":  {"SIZE": 0, "ATTACK SPEED": 0, "DAMAGE": 0, "ATTACK": 0},
	"gun":    {"GUNS": 0, "ATTACK SPEED": 0, "DAMAGE": 0, "ATTACK": 0},
	"player": {"REGEN": 0}
}
var upgrade_caps = {
	"sword":  {"SIZE": 6, "ATTACK SPEED": 6, "DAMAGE": 10, "ATTACK": 1},
	"gun":    {"GUNS": 10, "ATTACK SPEED": 6, "DAMAGE": 8, "ATTACK": 1},
	"player": {"REGEN": 6}
}

func is_maxed(weap, frait) -> bool:
	return upgrade_counts[weap][frait] >= upgrade_caps[weap][frait]

func get_available_frait(weap) -> String:
	var options = []
	if weap == "sword":
		options = ["SIZE", "ATTACK SPEED", "DAMAGE", "ATTACK"]
	elif weap == "gun":
		options = ["GUNS", "ATTACK SPEED", "DAMAGE", "ATTACK"]
	elif weap == "player":
		options = ["REGEN"]
	var available = []
	for f in options:
		if not is_maxed(weap, f):
			available.append(f)
	if available.is_empty():
		return "MAXED"
	available.shuffle()
	return available[0]

func everything_maxed() -> bool:
	for f in upgrade_counts["sword"]:
		if not is_maxed("sword", f):
			return false
	for f in upgrade_counts["gun"]:
		if not is_maxed("gun", f):
			return false
	for f in upgrade_counts["player"]:
		if not is_maxed("player", f):
			return false
	return true

func _on_upgrade() -> void:
	can_click = false
	
	var result_one = pick_upgrade()
	weapon_one = result_one[0]
	trait_one = result_one[1]
	amount_one = result_one[2]
	$TOP.text = format_button(weapon_one, trait_one, amount_one)
	
	var result_two = pick_upgrade()
	weapon_two = result_two[0]
	trait_two = result_two[1]
	amount_two = result_two[2]
	$MIDDLE.text = format_button(weapon_two, trait_two, amount_two)
	
	var result_three = pick_upgrade()
	weapon_three = result_three[0]
	trait_three = result_three[1]
	amount_three = result_three[2]
	$BOTTOM.text = format_button(weapon_three, trait_three, amount_three)
	
	await get_tree().create_timer(1.0).timeout
	can_click = true

func pick_upgrade() -> Array:
	if everything_maxed():
		return ["", "MAXED", 0]
	var weapons = ["sword", "gun", "player"]
	weapons.shuffle()
	for weap in weapons:
		var frait = get_available_frait(weap)
		if frait != "MAXED":
			var amount = increase_frait(weap, frait)
			return [weap, frait, amount]
	return ["", "MAXED", 0]

func format_button(weap, frait, amount) -> String:
	if frait == "MAXED":
		return "jackie chan"
	if str(amount) == "fire":
		return weap + "\n+" + amount + " " + frait
	if abs(amount) < 0.1:
		amount = roundf(amount * 100)
	else:
		amount = roundf(amount * 100) / 100
	return weap + "\n+" + str(abs(amount)) + " " + frait

func _on_bottom_button_down() -> void:
	if !can_click:
		return
	if trait_three != "MAXED":
		upgrade_counts[weapon_three][trait_three] += 1
		type_upgraded.emit(weapon_three, trait_three, amount_three)
	upgraded.emit()
	$AudioStreamPlayer2D2.play()
func _on_middle_button_down() -> void:
	if !can_click:
		return
	if trait_two != "MAXED":
		upgrade_counts[weapon_two][trait_two] += 1
		type_upgraded.emit(weapon_two, trait_two, amount_two)
	upgraded.emit()
	$AudioStreamPlayer2D2.play()
func _on_top_button_down() -> void:
	if !can_click:
		return
	if trait_one != "MAXED":
		upgrade_counts[weapon_one][trait_one] += 1
		type_upgraded.emit(weapon_one, trait_one, amount_one)
	upgraded.emit()
	$AudioStreamPlayer2D2.play()

func _on_bottom_mouse_entered() -> void:
	if can_click:
		$AudioStreamPlayer2D.play()
func _on_middle_mouse_entered() -> void:
	if can_click:
		$AudioStreamPlayer2D.play()
func _on_top_mouse_entered() -> void:
	if can_click:
		$AudioStreamPlayer2D.play()

func increase_frait(weap, frait):
	var list
	var spacing
	match frait:
		"SIZE":
			list = sword_sizes
			spacing = upgrade_caps["sword"]["SIZE"]
		"ATTACK SPEED":
			list = cooldowns
			spacing = upgrade_caps["sword"]["ATTACK SPEED"]
		"DAMAGE":
			if weap == "sword":
				list = damage_sword
				spacing = upgrade_caps["sword"]["DAMAGE"]
			if weap == "gun":
				list = damage_gun
				spacing = upgrade_caps["gun"]["DAMAGE"]
		"ATTACK":
			list = specials
		"GUNS":
			list = gun_numbers
			spacing = upgrade_caps["gun"]["GUNS"]
		"REGEN":
			list = regen_amounts
			spacing = upgrade_caps["player"]["REGEN"]
	if list.size() == 1:
		return "fire"
	return (list[1] - list[0]) / float(spacing)
