class_name ModularWorkspace
extends Control

@export var module_bindings : Dictionary[int, PackedScene]

@export var new_menu_open_button_node : IconButtonElement
@export var scrollbar_node : ScrollbarElement
@export var layout_node : ModularLayout
@export var layout_scene : PackedScene
@export var layout_width : float = 600.0

func open():
	show()
	layout_node.input_enabled = true

func close():
	hide()
	layout_node.input_enabled = false

func load_save(save : ModularSave) -> void:
	var layout_layer_index := layout_node.get_index()
	if layout_node: layout_node.queue_free()
	layout_node = save.to_layout(layout_scene, module_bindings)
	add_child(layout_node)
	move_child(layout_node, layout_layer_index)
	_on_thumb_position_changed()

func _on_thumb_position_changed() -> void:
	var minimum_x := scrollbar_node.get_minimum_thumb_position().x
	var maximum_x := scrollbar_node.get_maximum_thumb_position().x
	var progress := inverse_lerp(minimum_x, maximum_x, scrollbar_node.thumb_position.x)
	
	var scroll_range := layout_width - size.x
	layout_node.position.x = -progress * scroll_range
