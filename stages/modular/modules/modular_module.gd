@abstract class_name ModularModule
extends Control

@export var id : int
@export var parameters : Array[ModularParameterElement]
@export var outputs : Array[ModularOutputElement]

@export_group("private")
@export var inspector_node : ModularInspector

func is_inspector_open() -> bool:
	return inspector_node.visible

func open_inspector() -> void:
	inspector_node.show()

func close_inspector() -> void:
	inspector_node.hide()

func get_parameter_values() -> Array[float]:
	var parameter_values : Array[float]
	
	for parameter in parameters:
		if parameter == null:
			parameter_values.append(0.0)
		else:
			parameter_values.append(parameter.get_value())
	
	return parameter_values
