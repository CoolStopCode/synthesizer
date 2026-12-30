class_name ModularNewModuleItem
extends Control

@export var module : PackedScene

@export_group("private")
@export var module_container : Control
@export var label : Label

var module_instance : ModularModule

func _ready() -> void:
	module_instance = module.instantiate()
	module_container.add_child(module_instance)
	label.text = module_instance.string_name
	
	module_instance.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
