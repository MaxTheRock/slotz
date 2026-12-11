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
@onready var luck_mult_label = $coin_base/Control/luck_mult
@onready var crank_bar = $crank_meter/TextureProgressBar

var money = 100
var currently_spinning = false
var jackpots = 0
var click_stress = 0.0 # 0 to 1
var prize_stress = 0.0 # 0 to 3
var left_till_powerup = 11
var luck = 1
var unlocked_coins = []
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
	"full_house": [30, "Full house", "Three of the same icon with two of the same icon.", "uncommon"],
	"three_of_a_kind": [15, "Three of a kind", "Three of the same icon.", "uncommon"],
	"two_pair": [10, "Two pair", "Two pairs of icons.", "common"],
	"pair": [5, "Pair", "One pair of icons.", "common"],
}

func hide_lights():
	light1.hide()
	light2.hide()
	light3.hide()
	light4.hide()
	light5.hide()

func show_lights(_1,_2,_3,_4,_5):
	light1.visible = _1
	light2.visible = _2
	light3.visible = _3
	light4.visible = _4
	light5.visible = _5

func _ready():
	hide_lights()
	MusicManager.set_music_state(1, 0)
	popup.hide()
	generate_coin_album()
	crank_bar.value = (11 - left_till_powerup) * 10 - 5

func _process(delta: float) -> void:
	money_label.text = "Money: $%s" % money
	crank_bar.value = (11 - left_till_powerup) * 10 - 5

func generate_coin_album():
	for child in coins_grid.get_children():
		coins_grid.remove_child(child)
		child.queue_free()
	for i in 12:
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
	hide_lights()
	change_stress_by("click", 0.5)
	left_till_powerup -= 1
	currently_spinning = true
	var done = 0
	var speed1 = 0.02
	var speed2 = 0.02
	var speed3 = 0.02
	var speed4 = 0.02
	var speed5 = 0.02
	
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
			currently_spinning = false
			winning_handler(slot1_sprite.animation,slot2_sprite.animation,slot3_sprite.animation,slot4_sprite.animation,slot5_sprite.animation)
			if left_till_powerup == 0:
				left_till_powerup = 11
			break

func winning_handler(slot1, slot2, slot3, slot4, slot5):
	var winning_string = winning_calculator(slot1, slot2, slot3, slot4, slot5)
	if winning_string != "":
		reward_info_spawner(rewards[winning_string][3], rewards[winning_string][1], rewards[winning_string][2], roundi(rewards[winning_string][0] * most_valuable_slot_mult(slot1,slot2,slot3,slot4,slot5)))
		change_stress_by("prize", 1.0)
		money += roundi(rewards[winning_string][0] * most_valuable_slot_mult(slot1,slot2,slot3,slot4,slot5))
		show_lights(true,true,true,true,true)
	
	if slot3 == "coin":
		while true:
			var chosen_coin = randi_range(1,12)
			if not(chosen_coin in unlocked_coins):
				unlocked_coins.append(randi_range(1,12))
				break
		generate_coin_album()
		reward_info_spawner("epic", "Silver coin!", "You rolled a coin to add to your collection", 0)
		change_stress_by("prize", 0.2)
		money += 0

func _on_spin_button_pressed() -> void:
	if not currently_spinning and money >= 10:
		lever_ping_pong()
		money -= 10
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
		rng = randi_range(95,100)
	else:
		rng = randi_range(1,100)
	if rng == 100:
		return "coin"
	else:
		return str(randi_range(1,jackpots+2))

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
		change_stress_by("click", -0.01)
	if prize_stress > 0:
		change_stress_by("prize", -0.01)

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
	if amounts == [5]:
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
