class_name ModularStage
extends Stage

@export var audio : ModularAudio

@export_group("private")
@export var module_bindings : Dictionary[int, PackedScene]
@export var workspace_node : Control
@export var layout_node : ModularLayout
@export var layout_scene : PackedScene

func load_save(save : ModularSave) -> void:
	if layout_node: layout_node.queue_free()
	layout_node = save.to_layout(layout_scene, module_bindings)
	workspace_node.add_child(layout_node)

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("Debug"):
		var audio_layout := layout_node.to_voice_layout()
		audio.voice_layout = audio_layout
		audio.build()

func _ready() -> void:
	load_save(preload("res://stages/modular/save/default_save.tres"))
