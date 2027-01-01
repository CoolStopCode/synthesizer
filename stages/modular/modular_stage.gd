class_name ModularStage
extends Stage

@export var audio : ModularAudio

@export_group("private")
@export var module_bindings : Dictionary[int, PackedScene]
@export var workspace_node : Control
@export var scrollbar_node : ScrollbarElement
@export var new_module_button_node : IconButtonElement
@export var new_module_menu_node : Control
@export var layout_node : ModularLayout
@export var layout_scene : PackedScene
@export var layout_width : float = 600.0

func load_save(save : ModularSave) -> void:
	var layout_layer_index := layout_node.get_index()
	if layout_node: layout_node.queue_free()
	layout_node = save.to_layout(layout_scene, module_bindings)
	layout_node.input_enabled = not new_module_menu_node.visible
	workspace_node.add_child(layout_node)
	workspace_node.move_child(layout_node, layout_layer_index)
	_on_thumb_position_changed()

func _on_new_module_button_pressed() -> void:
	var is_open := not new_module_menu_node.visible
	new_module_button_node.highlighted =     is_open
	new_module_menu_node.visible       =     is_open
	layout_node.input_enabled          = not is_open
	new_module_button_node.update()

func _on_thumb_position_changed() -> void:
	var minimum_x := scrollbar_node.get_minimum_thumb_position().x
	var maximum_x := scrollbar_node.get_maximum_thumb_position().x
	var progress := inverse_lerp(minimum_x, maximum_x, scrollbar_node.thumb_position.x)
	
	var scroll_range := layout_width - workspace_node.size.x
	layout_node.position.x = -progress * scroll_range

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("Debug"):
		var audio_layout := layout_node.to_voice_layout()
		audio.voice_layout = audio_layout
		audio.build()

func _ready() -> void:
	load_save(preload("res://stages/modular/save/default_save.tres"))
