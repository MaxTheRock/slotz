extends Control

func _ready() -> void:
	Game.playing = false


func _process(delta: float) -> void:
	pass

func _on_play_button_pressed() -> void:
	Game.playing = true
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _on_credits_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/credits.tscn")

func _on_quit_button_pressed() -> void:
	get_tree().quit()
