class_name ModularButtonElement
extends ModularParameterElement

@export var icons : Array[Texture]
@export var tooltip : String

@export_group("private")
@export var button_node : ButtonElement

func _ready() -> void:
	button_node.tooltip = tooltip
	button_node.palette = palette
	button_node.shape = shape
	update()

func _on_down() -> void:
	button_node.down()

func _on_up() -> void:
	button_node.up()

func _on_press() -> void:
	button_node.press()
	var new_value := float((int(value) + 1) % icons.size())
	value = new_value
	update()

func update() -> void:
	button_node.icon = icons[int(value)]
	button_node.update()

func set_value(_value : float) -> void:
	value = _value
	update()

func get_value() -> float:
	return value

func contains_point(point : Vector2):
	return get_global_rect().has_point(point)
