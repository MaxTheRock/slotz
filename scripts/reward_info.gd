extends Control

@onready var rarety_panel = $PanelContainer/container/PanelContainer
@onready var title_box = $PanelContainer/container/VBoxContainer/HBoxContainer/MarginContainer/title
@onready var added = $PanelContainer/container/VBoxContainer/HBoxContainer/MarginContainer2/money_added
@onready var description_label = %description

func reward_detail_filler(rarety, title, description ,amount):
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
		style.bg_color = Color("b43313ff")
	elif rarety == "red":
		style.bg_color = Color("ff1e22ff")
	rarety_panel.add_theme_stylebox_override("panel", style)
	
	title_box.text = title
	if amount == 0:
		added.text = ""
	elif amount < 0:
		added.text = "-$" + str(-amount)
		added.add_theme_color_override("font_color", Color.LIGHT_CORAL)
	else:
		added.text = "+$" + str(amount)

	description_label.text = description
