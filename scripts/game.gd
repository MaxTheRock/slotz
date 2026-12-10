extends Control

@onready var slot1_sprite = $PanelContainer/HBoxContainer/slot1/AnimatedSprite2D
@onready var slot2_sprite = $PanelContainer/HBoxContainer/slot2/AnimatedSprite2D
@onready var slot3_sprite = $PanelContainer/HBoxContainer/slot3/AnimatedSprite2D
@onready var slot4_sprite = $PanelContainer/HBoxContainer/slot4/AnimatedSprite2D
@onready var slot5_sprite = $PanelContainer/HBoxContainer/slot5/AnimatedSprite2D
@onready var money_label = $money_label
@onready var popup = $coin_base
@onready var coins_grid = %coins_grid
@onready var reward_notice_container = %reward_container
@export var coin_item_scene: PackedScene
@export var reward_scene: PackedScene
@onready var powerup_label = %powerup_left

var money = 100
var currently_spinning = false
var jackpots = 0
var click_stress = 0.0 # 0 to 1
var prize_stress = 0.0 # 0 to 3
var left_till_powerup = 11

func _ready():
	MusicManager.set_music_state(1, 0)
	popup.hide()
	for i in 12:
		var item = coin_item_scene.instantiate()
		coins_grid.add_child(item)
	powerup_label.text = str(left_till_powerup)

func _process(delta: float) -> void:
	money_label.text = "Money: $%s" % money

func spin():
	change_stress_by("click", 0.5)
	left_till_powerup -= 1
	if left_till_powerup == 0:
		powerup_label.text = "11"
	else:
		powerup_label.text = str(left_till_powerup)
	currently_spinning = true
	var done = 0
	var speed1 = 0.02
	var speed2 = 0.02
	var speed3 = 0.02
	var speed4 = 0.02
	var speed5 = 0.02
	
	for i in range(10000):
		if speed1 < 1.0:
			slot1_sprite.play(chosen_icon())
		if speed2 < 1.0:
			slot2_sprite.play(chosen_icon())
		if speed3 < 1.0:
			slot3_sprite.play(chosen_icon())
		if speed4 < 1.0:
			slot4_sprite.play(chosen_icon())
		if speed5 < 1.0:
			slot5_sprite.play(chosen_icon())
			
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
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "2":
		reward_info_spawner("rare", "Orange overload!", "5 oranges in a row.", 100)
		change_stress_by("prize", 1.0)
		jackpots += 1
		money += 100
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "3":
		reward_info_spawner("rare", "Lightning lineup!", "5 lightnings in a row.", 120)
		change_stress_by("prize", 1.05)
		jackpots += 1
		money += 120
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "4":
		reward_info_spawner("epic", "Leafy luck!", "5 leafs in a row.", 150)
		change_stress_by("prize", 1.1)
		jackpots += 1
		money += 150
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "5":
		reward_info_spawner("epic", "Game jam winner!", "5 hackclub peeps in a row.", 200)
		change_stress_by("prize", 1.15)
		jackpots += 1
		money += 200
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "6":
		reward_info_spawner("legendary", "Diamond dealer!", "5 diamonds in a row.", 300)
		change_stress_by("prize", 1.2)
		jackpots += 1
		money += 300
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "7":
		reward_info_spawner("legendary", "Irrisistable ice lolly!", "5 ice lolly's in a row.", 450)
		change_stress_by("prize", 1.25)
		jackpots += 1
		money += 450
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "8":
		reward_info_spawner("legendary", "Huge stake!", "5 poker chips in a row.", 650)
		change_stress_by("prize", 1.4)
		jackpots += 1
		money += 650
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "9":
		reward_info_spawner("mythic", "Classic win!", "5 seven's in a row.", 777)
		change_stress_by("prize", 1.5)
		jackpots += 1
		money += 777
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "10":
		reward_info_spawner("mythic", "Flush!", "5 spades in a row.", 999)
		change_stress_by("prize", 1.5)
		jackpots += 1
		money += 999
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5 and slot5 == "coin":
		reward_info_spawner("mythic", "Collector's wish!", "5 special coins in a row.", 5555)
		change_stress_by("prize", 1.5)
		jackpots += 1
		money += 5555
	
	# middle different
	elif slot1 == slot2 and slot2 == slot4 and slot4 == slot5 and slot5 != slot3:
		reward_info_spawner("uncommon", "Imposter...", "1 anomaly in the centre slot.", 50)
		change_stress_by("prize", 0.5)
		money += 50
	
	# 4 of a kind
	elif slot1 == slot2 and slot2 == slot3 and slot3 == slot4:
		reward_info_spawner("uncommon", "4 of a kind", "First 4 slots are the same, if only that last slot flipped one more time...", 50)
		change_stress_by("prize", 0.4)
		money += 50
	elif slot2 == slot3 and slot3 == slot4 and slot4 == slot5:
		reward_info_spawner("uncommon", "4 of a kind", "Last 4 slots are the same, if only that first slot flipped one more time...", 50)
		change_stress_by("prize", 0.4)
		money += 50
	
	# full house
	elif slot1 == slot2 and slot2 == slot3 and slot4 == slot5:
		reward_info_spawner("common", "Full house", "3 slots in order are the same along with 2 slots in order that are also the same.", 5)
		change_stress_by("prize", 0.2)
		money += 5
	elif slot1 == slot2 and slot3 == slot4 and slot4 == slot5:
		reward_info_spawner("common", "Full house", "2 slots in order are the same along with 3 slots in order that are also the same.", 5)
		change_stress_by("prize", 0.2)
		money += 5
	elif slot1 == slot5 and slot2 == slot3 and slot3 == slot4:
		reward_info_spawner("common", "Full house - Centre variation", "First and last slot are the same and the 3 slots in the middle are the same", 4)
		change_stress_by("prize", 0.2)
		money += 4
	elif slot1 == slot3 and slot3 == slot5 and slot2 == slot4:
		reward_info_spawner("common", "Full house - Alternating variation", "Alternating pattern where the 1st, 3rd and last slots are the same and the 2nd and 4th slots are the same.", 4)
		change_stress_by("prize", 0.2)
		money += 4
	
	if slot3 == "coin":
		reward_info_spawner("epic", "Silver coin!", "You rolled a coin to add to your collection", 0)
		change_stress_by("prize", 0.2)
		money += 0

func _on_spin_button_pressed() -> void:
	if not currently_spinning and money >= 10:
		money -= 10
		spin()

func _on_popup_button_pressed() -> void:
	popup.show()

func chosen_icon():
	var rng
	if left_till_powerup == 0:
		rng = randi_range(97,100)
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
