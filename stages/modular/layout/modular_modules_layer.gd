class_name ModularModulesLayer
extends Control

@export var modules : Array[ModularModule]

signal module_deleted(module : ModularModule)

func create_module(module_scene : PackedScene) -> ModularModule:
	var module_instance : ModularModule = module_scene.instantiate()
	module_instance.deleted.connect(func(): module_deleted.emit(module_instance))
	add_child(module_instance)
	modules.append(module_instance)
	return module_instance

func delete_module(module : ModularModule) -> void:
	if not modules.has(module):
		return
	
	modules.erase(module)
	remove_child(module)
	module.queue_free()

func get_module_at(point : Vector2) -> ModularModule:
	for module in modules:
		if module.get_global_rect().has_point(point):
			return module
	
	return null

func get_all_ports() -> Array[ModularPortElement]:
	var ports : Array[ModularPortElement]
	
	for module : ModularModule in modules:
		for parameter : ModularParameterElement in module.parameters:
			if parameter is ModularPortElement:
				ports.append(parameter)
		for output : ModularOutputElement in module.outputs:
			ports.append(output)
	
	return ports

func start_highlight_from(from : ModularPortElement) -> void:
	for port in get_all_ports():
		if port.can_connect_to(from):
			port.highlight_on()

func stop_highlight() -> void:
	for port in get_all_ports():
		port.highlight_off()

func get_module_definitions() -> Array[ModularModuleDefinition]:
	var module_definitions : Array[ModularModuleDefinition]
	
	for module in modules:
		var module_definition := ModularModuleDefinition.new()
		module_definition.id               = module.id
		module_definition.position         = module.position
		module_definition.parameter_values = module.get_parameter_values()
		module_definition.output_count     = module.outputs.size()
		module_definitions.append(module_definition)
	
	return module_definitions

func get_input_map() -> Dictionary[ModularInputElement, Vector2i]:
	var input_map : Dictionary[ModularInputElement, Vector2i]
	
	for module_index in range(modules.size()):
		var module := modules[module_index]
		for parameter_index in range(module.parameters.size()):
			var parameter := module.parameters[parameter_index]
			if parameter is ModularInputElement:
				var input := parameter as ModularInputElement
				input_map[input] = Vector2i(module_index, parameter_index)
	
	return input_map

func get_output_map() -> Dictionary[ModularOutputElement, Vector2i]:
	var output_map : Dictionary[ModularOutputElement, Vector2i]
	for module_index in range(modules.size()):
		var module := modules[module_index]
		for output_index in range(module.outputs.size()):
			var output := module.outputs[output_index]
			output_map[output] = Vector2i(module_index, output_index)
	return output_map
