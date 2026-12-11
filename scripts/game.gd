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
	# jackpots
	if slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "1":
		reward_info_spawner("rare", "Strawberry stampede!", "5 strawberries in a row.", 100)
		change_stress_by("prize", 1.0)
		jackpots += 1
		money += 100
		show_lights(true,true,true,true,true)
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "2":
		reward_info_spawner("rare", "Orange overload!", "5 oranges in a row.", 100)
		change_stress_by("prize", 1.0)
		jackpots += 1
		money += 100
		show_lights(true,true,true,true,true)
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "3":
		reward_info_spawner("rare", "Lightning lineup!", "5 lightnings in a row.", 120)
		change_stress_by("prize", 1.05)
		jackpots += 1
		money += 120
		show_lights(true,true,true,true,true)
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "4":
		reward_info_spawner("epic", "Leafy luck!", "5 leafs in a row.", 150)
		change_stress_by("prize", 1.1)
		jackpots += 1
		money += 150
		show_lights(true,true,true,true,true)
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "5":
		reward_info_spawner("epic", "Game jam winner!", "5 hackclub peeps in a row.", 200)
		change_stress_by("prize", 1.15)
		jackpots += 1
		money += 200
		show_lights(true,true,true,true,true)
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "6":
		reward_info_spawner("legendary", "Diamond dealer!", "5 diamonds in a row.", 300)
		change_stress_by("prize", 1.2)
		jackpots += 1
		money += 300
		show_lights(true,true,true,true,true)
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "7":
		reward_info_spawner("legendary", "Irrisistable ice lolly!", "5 ice lolly's in a row.", 450)
		change_stress_by("prize", 1.25)
		jackpots += 1
		money += 450
		show_lights(true,true,true,true,true)
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "8":
		reward_info_spawner("legendary", "Huge stake!", "5 poker chips in a row.", 650)
		change_stress_by("prize", 1.4)
		jackpots += 1
		money += 650
		show_lights(true,true,true,true,true)
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "9":
		reward_info_spawner("mythic", "Classic win!", "5 seven's in a row.", 777)
		change_stress_by("prize", 1.5)
		jackpots += 1
		money += 777
		show_lights(true,true,true,true,true)
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "10":
		reward_info_spawner("mythic", "Flush!", "5 spades in a row.", 999)
		change_stress_by("prize", 1.5)
		jackpots += 1
		money += 999
		show_lights(true,true,true,true,true)
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "coin":
		reward_info_spawner("mythic", "Collector's wish!", "5 special coins in a row.", 5555)
		change_stress_by("prize", 1.5)
		jackpots += 1
		money += 5555
		show_lights(true,true,true,true,true)
		
	# middle different
	elif slot1 == slot2 and slot2 == slot4 and slot4 == slot5 and slot5 != slot3:
		reward_info_spawner("uncommon", "Imposter...", "1 anomaly in the centre slot.", 50 * most_valuable_slot_mult(slot1, slot2, 1, slot4, slot5))
		change_stress_by("prize", 0.5)
		money += 50 * most_valuable_slot_mult(slot1, slot2, 1, slot4, slot5)
		show_lights(true,true,false,true,true)
	
	# 4 of a kind
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4:
		reward_info_spawner("uncommon", "4 of a kind", "First 4 slots are the same, if only that last slot flipped one more time...", 50 * most_valuable_slot_mult(1, slot2, slot3, slot4, slot5))
		change_stress_by("prize", 0.4)
		money += 50 * most_valuable_slot_mult(1, slot2, slot3, slot4, slot5)
		show_lights(true,true,true,true,false)
	elif slot2 == slot3 and slot3 == slot4 and slot4 == slot5:
		reward_info_spawner("uncommon", "4 of a kind", "Last 4 slots are the same, if only that first slot flipped one more time...", 50 * most_valuable_slot_mult(slot1, slot2, slot3, slot4, 1))
		change_stress_by("prize", 0.4)
		money += 50 * most_valuable_slot_mult(slot1, slot2, slot3, slot4, 1)
		show_lights(false,true,true,true,true)
	
	# full house
	elif slot1 == slot2 and slot2 == slot3 and slot4 == slot5:
		reward_info_spawner("common", "Full house", "3 slots in order are the same along with 2 slots in order that are also the same.", 5 * most_valuable_slot_mult(slot1, slot2, slot3, slot4, slot5))
		change_stress_by("prize", 0.2)
		money += 5 * most_valuable_slot_mult(slot1, slot2, slot3, slot4, slot5)
		show_lights(true,true,true,true,true)
	elif slot1 == slot2 and slot3 == slot4 and slot4 == slot5:
		reward_info_spawner("common", "Full house", "2 slots in order are the same along with 3 slots in order that are also the same.", 5 * most_valuable_slot_mult(slot1, slot2, slot3, slot4, slot5))
		change_stress_by("prize", 0.2)
		money += 5 * most_valuable_slot_mult(slot1, slot2, slot3, slot4, slot5)
		show_lights(true,true,true,true,true)
	elif slot1 == slot5 and slot2 == slot3 and slot3 == slot4:
		reward_info_spawner("common", "Full house - Centre variation", "First and last slot are the same and the 3 slots in the middle are the same", 4 * most_valuable_slot_mult(slot1, slot2, slot3, slot4, slot5))
		change_stress_by("prize", 0.2)
		money += 4 * most_valuable_slot_mult(slot1, slot2, slot3, slot4, slot5)
		show_lights(true,true,true,true,true)
	elif slot1 == slot3 and slot3 == slot5 and slot2 == slot4:
		reward_info_spawner("common", "Full house - Alternating variation", "Alternating pattern where the 1st, 3rd and last slots are the same and the 2nd and 4th slots are the same.", 4 * most_valuable_slot_mult(slot1, slot2, slot3, slot4, slot5))
		change_stress_by("prize", 0.2)
		money += 4 * most_valuable_slot_mult(slot1, slot2, slot3, slot4, slot5)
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
	return roundi(current_most)
