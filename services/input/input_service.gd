class_name InputService
extends Service

signal key_pressed(index: int)
signal key_released(index: int)
signal bend_changed(bend: int)
signal debug_pressed

var _bend_actions : Array[StringName] = []

func _ready() -> void:
	_collect_bend_actions()

func _collect_bend_actions() -> void:
	_bend_actions.clear()
	
	var indexed_actions : Array[Array] = []
	for action : StringName in InputMap.get_actions():
		var action_name := String(action)
		if not action_name.begins_with("Bend"):
			continue
		var suffix := action_name.trim_prefix("Bend")
		if not suffix.is_valid_int():
			continue
		indexed_actions.append([int(suffix), action])
	
	indexed_actions.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for entry in indexed_actions:
		_bend_actions.append(entry[1])

func _process(_delta: float) -> void:
	handle_input()

func handle_input() -> void:
	if Input.is_action_just_pressed("Debug"):
		debug_pressed.emit()
	
	for i in range(7):
		var action := "Key%d" % (i + 1)
		if Input.is_action_just_pressed(action):
			key_pressed.emit(i)
		if Input.is_action_just_released(action):
			key_released.emit(i)
	
	var bend := 0
	var bend_just_changed := false
	for i in _bend_actions.size():
		var action : StringName = _bend_actions[i]
		if Input.is_action_pressed(action):
			bend |= 1 << i
		if Input.is_action_just_pressed(action) or Input.is_action_just_released(action):
			bend_just_changed = true
	
	if bend_just_changed:
		bend_changed.emit(bend)
