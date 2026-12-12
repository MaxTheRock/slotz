extends Control

@onready var title_label = $PanelContainer/VBoxContainer/title/Label
@onready var sprite = $PanelContainer/VBoxContainer/image/AnimatedSprite2D
@onready var rarety_label = $PanelContainer/VBoxContainer/rarety/Label


func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func detail_filler(title, sprite_no, rarety):
	title_label.text = title
	sprite.play(str(sprite_no))
	rarety_label.text = str(rarety)
