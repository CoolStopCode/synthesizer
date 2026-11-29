class_name ModularValueElement
extends ModularParameterElement

func get_value() -> float:
	return value

func set_value(_value : float) -> void:
	value = _value

func update() -> void:
	pass

func contains_point(point : Vector2):
	return false
