class_name ModularStage
extends Stage

@export var audio : ModularAudio

@export_group("private")
@export var workspace_node : ModularWorkspace
@export var new_menu_node : ModularNewMenu

func _on_new_menu_open_button_pressed() -> void:
	workspace_node.close()
	new_menu_node.open()

func _on_new_menu_close_button_pressed() -> void:
	workspace_node.open()
	new_menu_node.close()

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("Debug"):
		var audio_layout := workspace_node.layout_node.to_voice_layout()
		audio.voice_layout = audio_layout
		audio.build()

func _ready() -> void:
	workspace_node.load_save(preload("res://stages/modular/save/default_save.tres"))
