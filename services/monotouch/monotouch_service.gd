class_name MonotouchService
extends Service

var active_index : int = -1
var active_position : Vector2
var active_device : int
var synthetic : bool = false

func _input(event: InputEvent) -> void:
	if synthetic: return
	if not (event is InputEventScreenTouch or event is InputEventScreenDrag):
		return
	
	if event is InputEventScreenTouch and event.pressed:
		if active_index != -1 and event.index != active_index:
			var release := InputEventScreenTouch.new()
			release.index = active_index
			release.position = active_position
			release.device = active_device
			release.pressed = false
			
			var press := event.duplicate() as InputEventScreenTouch
			
			active_index = event.index
			active_position = event.position
			active_device = event.device
			
			synthetic = true
			get_viewport().push_input(release, true)
			get_viewport().push_input(press, true)
			synthetic = false
			get_viewport().set_input_as_handled()
			return
		
		active_index = event.index
		active_position = event.position
		active_device = event.device
		return
	
	if event.index != active_index:
		get_viewport().set_input_as_handled()
		return
	
	if event is InputEventScreenDrag:
		active_position = event.position
	elif event is InputEventScreenTouch:
		active_index = -1
