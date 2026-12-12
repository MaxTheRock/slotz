extends Control

signal hovered(power_name, item_rect)
signal unhovered
signal used(powerup)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	z_index = 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func switch_sprite(sprite_name):
	$sprites.play(sprite_name)


func _on_button_mouse_entered() -> void:
	z_index = 99
	hovered.emit(str($sprites.animation), Rect2($Button.global_position, $Button.size))

func _on_button_mouse_exited() -> void:
	z_index = 0
	unhovered.emit()


func _on_button_pressed() -> void:
	used.emit(self)
