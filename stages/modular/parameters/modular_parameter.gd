@abstract class_name ModularParameterElement
extends Element

signal down
signal up
signal press

@export var value : float

@abstract func get_value() -> float
@abstract func set_value(_value : float) -> void

@abstract func contains_point(point : Vector2)
