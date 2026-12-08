extends Control

@onready var rarety_panel = $PanelContainer/container/PanelContainer
@onready var title_box = $PanelContainer/container/MarginContainer/title
@onready var added = $PanelContainer/container/MarginContainer2/money_added

func reward_detail_filler(rarety, title, amount):
	var style = StyleBoxFlat.new()
	if rarety == "common":
		style.bg_color = Color("baabb0ff")
	elif rarety == "uncommon":
		style.bg_color = Color("4faa42ff")
	elif rarety == "rare":
		style.bg_color = Color("1b57ffff")
	elif rarety == "epic":
		style.bg_color = Color("9001f5ff")
	elif rarety == "legendary":
		style.bg_color = Color("dfc10dff")
	elif rarety == "mythic":
		style.bg_color = Color("c22d16ff")
	rarety_panel.add_theme_stylebox_override("panel", style)
	
	title_box.text = title
	added.text = "+$" + str(amount)
