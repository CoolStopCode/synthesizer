class_name ModularNewMenu
extends Control

@export var new_menu_close_button_node : IconButtonElement
@export var scrollbar_node : ScrollbarElement
@export var layout_node : ModularLayout
@export var layout_width : float = 600.0

func open():
	show()

func close():
	hide()

func _on_thumb_position_changed() -> void:
	var minimum_x := scrollbar_node.get_minimum_thumb_position().x
	var maximum_x := scrollbar_node.get_maximum_thumb_position().x
	var progress := inverse_lerp(minimum_x, maximum_x, scrollbar_node.thumb_position.x)
	
	var scroll_range := layout_width - size.x
	layout_node.position.x = -progress * scroll_range
