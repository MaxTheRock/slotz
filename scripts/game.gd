extends Control

@onready var slot1_sprite = $Slot/SlotControl/PanelContainer/HBoxContainer/slot1/AnimatedSprite2D
@onready var slot2_sprite = $Slot/SlotControl/PanelContainer/HBoxContainer/slot2/AnimatedSprite2D
@onready var slot3_sprite = $Slot/SlotControl/PanelContainer/HBoxContainer/slot3/AnimatedSprite2D
@onready var slot4_sprite = $Slot/SlotControl/PanelContainer/HBoxContainer/slot4/AnimatedSprite2D
@onready var slot5_sprite = $Slot/SlotControl/PanelContainer/HBoxContainer/slot5/AnimatedSprite2D
@onready var light1 = $Slot/SlotControl/PanelContainer/HBoxContainer/slot1/light
@onready var light2 = $Slot/SlotControl/PanelContainer/HBoxContainer/slot2/light
@onready var light3 = $Slot/SlotControl/PanelContainer/HBoxContainer/slot3/light
@onready var light4 = $Slot/SlotControl/PanelContainer/HBoxContainer/slot4/light
@onready var light5 = $Slot/SlotControl/PanelContainer/HBoxContainer/slot5/light
@onready var money_label = $Slot/SlotControl/money_label
@onready var popup = $coin_base
@onready var coins_grid = %coins_grid
@onready var reward_notice_container = %reward_container
@export var coin_item_scene: PackedScene
@export var reward_scene: PackedScene
@export var powerup_item_scene: PackedScene
@export var mini_icon_scene: PackedScene
@onready var luck_mult_label = $coin_base/Control/luck_mult
@onready var crank_bar = $crank_meter/TextureProgressBar
@onready var tooltip = %tooltip
@onready var tooltip_title = %tooltip_title
@onready var tooltip_description = %tooltip_description
@onready var particle_emiter = $CPUParticles2D
@onready var win_screen = %win
@onready var lose_screen = %lose
@onready var overlay_screens = %overlay_screens
@onready var sfx_player_crank = $SFX_Player_crank
@onready var sfx_player_spin = $SFX_Player_spin

var playing = false
var score = 0
var money = 100
var currently_spinning = false
var jackpots = 0
var click_stress = 0.0 # 0 to 1
var prize_stress = 0.0 # 0 to 3
var left_till_powerup = 11
var luck = 1
var unlocked_coins = []
var powerups_loaded = []
var double_mult = 1
var triple_mult = 1
var triple_activated = false
var select_lock = false
var select_reroll = false
var selected_to_lock = []
var reels_locked = []
var total_triples = 0
var higher_ranked = false
var take_per_turn = 10
var state = ""
var keep_playing = false
var spins = 0
var powerups_used = 0
var coins = {
	1: ["Mystery", 0.5],
	2: ["JAM", 0.5],
	3: ["Minted", 1.0],
	4: ["Slots", 2.0],
	5: ["Godot", 3.0],
	6: ["Smiley", 3.5],
	7: ["Radioactive", 3.0],
	8: ["Basketball", 4.0],
	9: ["Blank", 4.0],
	10: ["Eye", 4.5],
	11: ["Exclemation", 4.5],
	12: ["Compass", 5],
}

var icon_values = {
	"1": 1.0,
	"2": 1.0,
	"3": 1.2,
	"4": 1.5,
	"5": 2.0,
	"6": 2.5,
	"7": 3.5,
	"8": 5.0,
	"9": 7.0,
	"10": 9.0,
	"coin": 5.0,
	"double": 1.1,
	"lock": 1.1,
	"recycle": 1.1,
	"swap": 1.1,
	"eleven": 1.1,
	"triple": 1.1,
	"upgrade": 1.1,
	"bomb": 1.1,
	"snake": 1.1,
	"pickpocket": 1.1,
}

var powers = {
	"good": ["double", "lock", "recycle", "swap", "eleven", "triple", "upgrade"],
	"bad": ["bomb", "snake", "pickpocket"],
}

var power_descriptions = {
	"double": "Get double the prize money from your next roll.",
	"lock": "Lock a reel of your choice for one turn.",
	"recycle": "Re-roll one reel of your choice.",
	"swap": "Swaps this powerup with another random one.",
	"eleven": "Automatically make the bar rise to 11 to get your lucky spin.",
	"triple": "Any slot formation involving three of a kind gets a multiplied earning of x3",
	"upgrade": "Use higher ranked icons for one turn.",
}

var rewards = {
	"strawberry_jackpot": [100, "Strawberry Stampede!", "Five strawberries in a row.", "rare"],
	"orange_jackpot": [100, "Orange Overload!", "Five oranges in a row.", "rare"],
	"lightning_jackpot": [100, "Lightning Lineup!", "Five lightnings in a row.", "rare"],
	"leaf_jackpot": [100, "Leafy Luck!", "Five leaf's in a row.", "epic"],
	"hackclub_jackpot": [100, "Game Jam Winner!", "Five hackclub peeps in a row.", "epic"],
	"diamond_jackpot": [100, "Diamond Dealer!", "Five diamond's in a row.", "legendary"],
	"icelolly_jackpot": [100, "Irrisistable Ice Lolly!", "Five ice lolly's in a row.", "legendary"],
	"poker_chips_jackpot": [100, "Huge Stake!", "Five poker chips in a row.", "legendary"],
	"sevens_jackpot": [100, "Classic Win!", "Five seven's in a row.", "mythic"],
	"spades_jackpot": [100, "Flush!", "Five spades in a row.", "mythic"],
	"coins_jackpot": [100, "Collector's Wish!", "Five coins in a row.", "mythic"],
	"four_of_a_kind": [50, "Four of a kind", "Four of the same icon.", "uncommon"],
	"full_house": [35, "Full house", "Three of the same icon with two of the same icon.", "uncommon"],
	"three_of_a_kind": [15, "Three of a kind", "Three of the same icon.", "uncommon"],
	"two_pair": [8, "Two pair", "Two pairs of icons.", "common"],
	"pair": [4, "Pair", "One pair of icons.", "common"],
}

func hide_lights():
	light1.play("h")
	light2.play("h")
	light3.play("h")
	light4.play("h")
	light5.play("h")

func show_lights(_1,_2,_3,_4,_5):
	light1.play(_1)
	light2.play(_2)
	light3.play(_3)
	light4.play(_4)
	light5.play(_5)

func _ready():
	reset()

func _process(delta: float) -> void:
	score = roundi((spins*10) + (jackpots*100) + (powerups_used*1000) * (len(unlocked_coins) * 10))
	if money < take_per_turn and not currently_spinning:
		lose()
	if len(unlocked_coins) > 11 and not keep_playing:
		win()
	if playing:
		show()
	else:
		hide()
	money_label.text = "Money: $%s" % money
	crank_bar.value = (11 - left_till_powerup) * 10 - 5

func generate_coin_album():
	for child in coins_grid.get_children():
		coins_grid.remove_child(child)
		child.queue_free()
	for i in range (1,13):
		var item = coin_item_scene.instantiate()
		coins_grid.add_child(item)
		if i in unlocked_coins:
			item.detail_filler(coins[i][0], i, coins[i][1])
		else:
			item.detail_filler("", 0, "")
	luck = 1
	if len(unlocked_coins) > 0:
		for coin in unlocked_coins:
			luck += coins[coin][1]
	luck_mult_label.text = "Luck multiplier: x" + str(luck)

func spin():
	sfx_player_crank.play()
	sfx_player_spin.play()
	spawn_money_popup(take_per_turn)
	spins += 1
	hide_lights()
	change_stress_by("click", 0.1)
	left_till_powerup -= 1
	currently_spinning = true
	for child in %powerup_using_container.get_children():
		%powerup_using_container.remove_child(child)
		child.queue_free()
	double_mult = 1
	for powerup in powerups_loaded:
		if powerup == "double":
			double_mult *= 2
	powerups_loaded = []
	var done = 0
	var speed1 = 0.02
	var speed2 = 0.02
	var speed3 = 0.02
	var speed4 = 0.02
	var speed5 = 0.02
	
	if 1 in reels_locked:
		speed1 = 1
		reels_locked.erase(1)
	if 2 in reels_locked:
		speed2 = 1
		reels_locked.erase(2)
	if 3 in reels_locked:
		speed3 = 1
		reels_locked.erase(3)
	if 4 in reels_locked:
		speed4 = 1
		reels_locked.erase(4)
	if 5 in reels_locked:
		speed5 = 1
		reels_locked.erase(5)
		
	for i in range(10000):
		if speed1 < 1.0:
			slot1_sprite.play(chosen_icon("-1",luck))
		if speed2 < 1.0:
			slot2_sprite.play(chosen_icon(slot1_sprite.animation,luck))
		if speed3 < 1.0:
			slot3_sprite.play(chosen_icon(slot2_sprite.animation,luck))
		if speed4 < 1.0:
			slot4_sprite.play(chosen_icon(slot3_sprite.animation,luck))
		if speed5 < 1.0:
			slot5_sprite.play(chosen_icon(slot4_sprite.animation,luck))
			
		await get_tree().create_timer(0.02).timeout

		if speed1 < 1.0:
			speed1 += 0.03
		if speed2 < 1.0:
			speed2 += 0.02
		if speed3 < 1.0:
			speed3 += 0.015
		if speed4 < 1.0:
			speed4 += 0.01
		if speed5 < 1.0:
			speed5 += 0.0075
		
		if speed1 >= 1.0 and speed2 >= 1.0 and speed3 >= 1.0 and speed4 >= 1.0 and speed5 >= 1.0:
			sfx_player_spin.stop()
			currently_spinning = false
			higher_ranked = false
			winning_handler(slot1_sprite.animation,slot2_sprite.animation,slot3_sprite.animation,slot4_sprite.animation,slot5_sprite.animation)
			if left_till_powerup == 0:
				take_per_turn = roundi(take_per_turn * 1.3)
				left_till_powerup = 11
			break

func winning_handler(slot1, slot2, slot3, slot4, slot5):
	var winning_string = winning_calculator(slot1, slot2, slot3, slot4, slot5)
	if winning_string != "":
		reward_info_spawner(rewards[winning_string][3], rewards[winning_string][1], rewards[winning_string][2], roundi(rewards[winning_string][0] * most_valuable_slot_mult(slot1,slot2,slot3,slot4,slot5) * double_mult * triple_mult))
		change_stress_by("prize", 0.1)
		money += roundi(rewards[winning_string][0] * most_valuable_slot_mult(slot1,slot2,slot3,slot4,slot5) * double_mult * triple_mult)
		show_lights("red","red","red","red","red")
	triple_activated = false
	triple_mult = 1
	total_triples = 0
	if slot3 == "coin" and len(unlocked_coins) < 12:
		var chosen_coin = randi_range(1,12)
		while chosen_coin in unlocked_coins:
			chosen_coin = randi_range(1,12)
		unlocked_coins.append(chosen_coin)
		generate_coin_album()
		reward_info_spawner("epic", "Silver coin!", "You rolled a coin to add to your collection", 0)
		change_stress_by("prize", 0.1)
	if slot3 in powers["good"]:
		initialise_powerup(slot3)
	elif slot3 == "bomb":
		var took = roundi(money * 0.5)
		money -= took
		reward_info_spawner("red", "BOOM...", "Your total money has halfed.", -took)
	elif slot3 == "snake":
		var took = roundi(250)
		money -= took
		reward_info_spawner("red", "Savage Snake!", "The snake took some of your money.", -took)
	elif slot3 == "pickpocket":
		if %powerup_container.get_child_count() > 0:
			%powerup_container.get_children().pick_random().queue_free()
			reward_info_spawner("red", "Pickpocketing Pirate!", "The theif stole a random powerup in your inventory.", 0)
		else:
			reward_info_spawner("red", "Pickpocketing Pirate!", "The theif stole some of your money since you didn't have any powerups.", -500)
			money -= 500

func initialise_powerup(slot3):
	var power_icon = powerup_item_scene.instantiate()
	%powerup_container.add_child(power_icon)
	%powerup_container.move_child(power_icon, 0)
	power_icon.switch_sprite(slot3)
	power_icon.hovered.connect(on_powerup_hovered)
	power_icon.unhovered.connect(on_powerup_unhovered)
	power_icon.used.connect(on_powerup_used)

func _on_spin_button_pressed() -> void:
	if not currently_spinning and money >= take_per_turn and state == "":
		lever_ping_pong()
		money -= take_per_turn
		spin()

func _on_popup_button_pressed() -> void:
	popup.show()

func chosen_icon(last_icon, luck):
	var luck_decider
	if left_till_powerup == 0:
		luck_decider = randi_range(-15, 36)
	else:
		luck_decider = randi_range(1, 36)
	if luck > luck_decider and last_icon != "-1":
		return last_icon
	var rng
	if left_till_powerup == 0:
		rng = randi_range(99,100)
	else:
		rng = randi_range(95,100)
	if rng == 100:
		var good_bad_coin = randi_range(1,4)
		if good_bad_coin == 1:
			return "coin"
		elif good_bad_coin == 2:
			return powers["bad"].pick_random()
		else:
			return powers["good"].pick_random()
	elif higher_ranked:
		return str(randi_range(3, mini(jackpots + 5, 10)))
	else:
		return str(randi_range(1, mini(jackpots + 2, 10)))
func _on_popup_close_pressed() -> void:
	popup.hide()

func reward_info_spawner(rarety, title, description, added):
	var reward = reward_scene.instantiate()
	reward_notice_container.add_child(reward)
	reward_notice_container.move_child(reward, 0)
	reward.reward_detail_filler(rarety, title, description, added)

func change_stress_by(type, value):
	if type == "click" and value + click_stress >= 1:
		click_stress = 1
	elif type == "click":
		click_stress += value
	elif type == "prize" and value + prize_stress >= 3:
		prize_stress = 3
	elif type == "prize":
		prize_stress += value
		
	MusicManager.set_music_state(roundi(1 + click_stress + prize_stress))


func _on_stress_timer_timeout() -> void:
	if click_stress > 0:
		change_stress_by("click", -0.005)
	if prize_stress > 0:
		change_stress_by("prize", -0.005)

func lever_ping_pong():
	%slotsprite.play("default")
	await %slotsprite.animation_finished
	%slotsprite.play_backwards("default")
	%slotsprite.frame = %slotsprite.sprite_frames.get_frame_count("default") - 2

func most_valuable_slot_mult(slot1, slot2, slot3, slot4, slot5):
	var current_most = 1.0
	for slot in [slot1, slot2, slot3, slot4, slot5]:
		var value = icon_values.get(str(slot), 1.0)
		if value > current_most:
			current_most = value
	return current_most

func winning_calculator(slot1, slot2, slot3, slot4, slot5):
	var slots = [slot1, slot2, slot3, slot4, slot5]
	var counts = {}
	for slot in slots:
		if counts.has(slot):
			counts[slot] += 1
		else:
			counts[slot] = 1
	
	var amounts = counts.values()
	amounts.sort()
	amounts.reverse()
	
	if triple_activated and amounts[0] >= 3:
		triple_mult = pow(3, total_triples)
		
	if amounts == [5]:
		jackpot_animation(slot1)
		jackpots += 1
		if slot1 == "1":
			return "strawberry_jackpot"
		elif slot1 == "2":
			return "orange_jackpot"
		elif slot1 == "3":
			return "lightning_jackpot"
		elif slot1 == "4":
			return "leaf_jackpot"
		elif slot1 == "5":
			return "hackclub_jackpot"
		elif slot1 == "6":
			return "diamond_jackpot"
		elif slot1 == "7":
			return "icelolly_jackpot"
		elif slot1 == "8":
			return "poker_chips_jackpot"
		elif slot1 == "9":
			return "sevens_jackpot"
		elif slot1 == "10":
			return "spades_jackpot"
		elif slot1 == "coin":
			return "coins_jackpot"
	elif amounts == [4,1]:
		return "four_of_a_kind"
	elif amounts == [3,2]:
		return "full_house"
	elif amounts == [3,1,1]:
		return "three_of_a_kind"
	elif amounts == [2,2,1]:
		return "two_pair"
	elif amounts == [2,1,1,1]:
		return "pair"
	return ""


func _on_auto_button_toggled(toggled_on: bool) -> void:
	while %AutoButton.button_pressed:
		if not currently_spinning and money >= roundi(take_per_turn * 1.5) and state == "":
			lever_ping_pong()
			money -= roundi(take_per_turn * 1.5)
			spin()
		
		await get_tree().create_timer(1.0).timeout

func on_powerup_hovered(power_name, item_rect):
	tooltip_title.text = power_name.capitalize()
	tooltip_description.text = power_descriptions[power_name]
	tooltip.show()

	var x = item_rect.end.x + 8
	var y = item_rect.position.y
	if x + tooltip.size.x > get_viewport_rect().size.x:
		x = item_rect.position.x - tooltip.size.x - 15

	tooltip.global_position = Vector2(x, y)

func on_powerup_unhovered():
	tooltip.hide()

func on_powerup_used(powerup_item):
	powerups_used += 1
	if powerup_item.get_node("sprites").animation == "lock" or powerup_item.get_node("sprites").animation == "recycle":
		await select_reel(powerup_item.get_node("sprites").animation)
	if powerup_item.get_node("sprites").animation == "swap":
		powerup_item.queue_free()
		initialise_powerup(powers["good"].pick_random())
	if powerup_item.get_node("sprites").animation == "eleven":
		left_till_powerup = 1
	if powerup_item.get_node("sprites").animation == "triple":
		triple_activated = true
		total_triples += 1
	if powerup_item.get_node("sprites").animation == "upgrade":
		higher_ranked = true
	powerups_loaded.append(str(powerup_item.get_node("sprites").animation))
	var mini_icon = mini_icon_scene.instantiate()
	mini_icon.get_node("sprite").animation = str(powerup_item.get_node("sprites").animation)
	%powerup_using_container.add_child(mini_icon)
	powerup_item.queue_free()

func select_reel(type):
	if type == "lock":
		selected_to_lock = []
		%select_focus.show()
		show_lights("h","h","h","h","h")
		select_lock = true
	elif type == "recycle":
		if not("recycle" in powerups_loaded):
			reels_locked = [1,2,3,4,5]
		select_reroll = true
		%select_focus.show()
		show_lights("h","h","h","h","h")

func _on_slot_1_select_pressed() -> void:
	if select_lock:
		selected_to_lock.append(1)
		show_lights("blue","h","h","h","h")
	elif select_reroll:
		reels_locked.erase(1)
		show_lights("blue","h","h","h","h")

func _on_slot_2_select_pressed() -> void:
	if select_lock:
		selected_to_lock.append(2)
		show_lights("h","blue","h","h","h")
	elif select_reroll:
		reels_locked.erase(2)
		show_lights("h","blue","h","h","h")

func _on_slot_3_select_pressed() -> void:
	if select_lock:
		selected_to_lock.append(3)
		show_lights("h","h","blue","h","h")
	elif select_reroll:
		reels_locked.erase(3)
		show_lights("h","h","blue","h","h")

func _on_slot_4_select_pressed() -> void:
	if select_lock:
		selected_to_lock.append(4)
		show_lights("h","h","h","blue","h")
	elif select_reroll:
		reels_locked.erase(4)
		show_lights("h","h","h","blue","h")

func _on_slot_5_select_pressed() -> void:
	if select_lock:
		selected_to_lock.append(5)
		show_lights("h","h","h","h","blue")
	elif select_reroll:
		reels_locked.erase(5)
		show_lights("h","h","h","h","blue")

func _on_confirm_lock_pressed() -> void:
	if select_lock and len(selected_to_lock) > 0:
		%select_focus.hide()
		select_lock = false
		reels_locked.append(selected_to_lock[-1])
	elif select_reroll and len(reels_locked) < 5:
		%select_focus.hide()
		select_reroll = false

func jackpot_animation(type):
	particle_emiter.texture = load("res://assets/falling_assets/" + type + ".png")
	particle_emiter.show()
	await get_tree().create_timer(5.0).timeout
	particle_emiter.hide()

func win():
	state = "win"
	overlay_screens.show()
	lose_screen.hide()
	win_screen.show()
	win_screen.get_node("score_label").text = "Score: " + str(score)

func lose():
	state = "lose"
	overlay_screens.show()
	win_screen.hide()
	lose_screen.show()
	lose_screen.get_node("score_label").text = "Score: " + str(score)
	
func reset():
	for child in reward_notice_container.get_children():
		child.queue_free()
	overlay_screens.hide()
	win_screen.hide()
	lose_screen.hide()
	particle_emiter.hide()
	%select_focus.hide()
	hide_lights()
	MusicManager.set_music_state(1, 0)
	popup.hide()
	generate_coin_album()
	crank_bar.value = (11 - left_till_powerup) * 10 - 5
	tooltip.hide()
	playing = false
	money = 100
	currently_spinning = false
	jackpots = 0
	click_stress = 0.0
	prize_stress = 0.0
	left_till_powerup = 11
	luck = 1
	unlocked_coins = []
	generate_coin_album()
	powerups_loaded = []
	double_mult = 1
	triple_mult = 1
	triple_activated = false
	select_lock = false
	select_reroll = false
	selected_to_lock = []
	reels_locked = []
	total_triples = 0
	higher_ranked = false
	take_per_turn = 10
	state = ""
	keep_playing = false
	score = 0
	spins = 0
	powerups_used = 0
	%AutoButton.button_pressed = false

func _on_back_pressed() -> void:
	reset()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _on_playing_pressed() -> void:
	keep_playing = true
	state = ""
	overlay_screens.hide()
	lose_screen.hide()
	win_screen.hide()

func spawn_money_popup(amount, color = Color.RED):
	var label = Label.new()
	if color == Color.RED:
		label.text = "-$" + str(amount)
	else:
		label.text = "+$" + str(amount)
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", 32)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.z_index = 100
	add_child(label)

	label.global_position = money_label.global_position
	var start_x = label.position.x
	var start_y = label.position.y

	var tween = create_tween()
	tween.set_parallel(true)

	tween.tween_property(label, "position:x", start_x + randf_range(-120, 120), 1.0)

	tween.tween_property(label, "position:y", start_y - 60, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "position:y", start_y + 120, 0.7).set_delay(0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	tween.tween_property(label, "modulate:a", 0.0, 0.4).set_delay(0.6)

	await tween.finished
	label.queue_free()
