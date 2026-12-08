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

var money = 100
var currently_spinning = false
var jackpots = 0

func _ready():
	popup.hide()
	for i in 12:
		var item = coin_item_scene.instantiate()
		coins_grid.add_child(item)

func _process(delta: float) -> void:
	money_label.text = "Money: $%s" % money

func spin():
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
			break

func winning_handler(slot1, slot2, slot3, slot4, slot5):
	if slot1 == slot2 and slot2 == slot3 and slot3 == slot4 and slot4 == slot5:
		reward_info_spawner("legendary", "5lotz Jackpot!", 100)
		jackpots += 1
		money += 100

func _on_spin_button_pressed() -> void:
	if not currently_spinning and money >= 10:
		money -= 10
		spin()

func _on_popup_button_pressed() -> void:
	popup.show()

func chosen_icon():
	var rng = randi_range(1,100)
	if rng == 100:
		return "coin"
	else:
		return str(randi_range(1,jackpots+2))

func _on_popup_close_pressed() -> void:
	popup.hide()

func reward_info_spawner(rarety, title, added):
	var reward = reward_scene.instantiate()
	reward_notice_container.add_child(reward)
	reward.reward_detail_filler(rarety, title, added)
