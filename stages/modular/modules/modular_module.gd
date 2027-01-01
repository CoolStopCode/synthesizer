@abstract class_name ModularModule
extends Control

signal deleted

@export var string_name : String
@export var id : int
@export var parameters : Array[ModularParameterElement]
@export var outputs : Array[ModularOutputElement]

@export_group("private")
@export var inspector_node : ModularInspector

func is_inspector_open() -> bool:
	return inspector_node.visible

func open_inspector() -> void:
	inspector_node.open()

func close_inspector() -> void:
	inspector_node.close()

func get_parameter_at(point : Vector2) -> ModularParameterElement:
	for parameter in parameters:
		if parameter == null: continue
		if parameter.contains_point(point):
			return parameter
	
	for output in outputs:
		if output == null: continue
		if output.contains_point(point):
			return output
	
	return null

func get_parameter_values() -> Array[float]:
	var parameter_values : Array[float]
	
	for parameter in parameters:
		if parameter == null:
			parameter_values.append(0.0)
		else:
			parameter_values.append(parameter.get_value())
	
	return parameter_values

func _on_delete_pressed():
	deleted.emit()

func get_ports() -> Array[ModularPortElement]:
	var ports: Array[ModularPortElement]
	
	for parameter in parameters:
		if parameter is ModularPortElement:
			ports.append(parameter)
	
	for output in outputs:
		ports.append(output)
	
	return ports
