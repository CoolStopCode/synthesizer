class_name MonotouchService
extends Service

var active_index : int = -1

func _input(event: InputEvent) -> void:
	if not (event is InputEventScreenTouch or event is InputEventScreenDrag):
		return
	
	if event is InputEventScreenTouch and event.pressed:
		if active_index != -1:
			get_viewport().set_input_as_handled()
			return
		
		active_index = event.index
		return
	
	if event.index != active_index:
		get_viewport().set_input_as_handled()
		return
	
	if event is InputEventScreenTouch:
		active_index = -1
