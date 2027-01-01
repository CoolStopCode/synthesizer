class_name ModularLayout
extends Control

@export var input_enabled : bool

@export var modules_layer : ModularModulesLayer
@export var connections_layer : ModularConnectionsLayer

var active_parameter : ModularParameterElement

func _input(event: InputEvent) -> void:
	if not event is InputEventScreenTouch: return
	if not input_enabled: return
	
	var module    := modules_layer.get_module_at(event.position)
	var parameter := module.get_parameter_at(event.position) if module else null
	
	if event.is_pressed():
		if module == null:
			return
		
		if module.is_inspector_open():
			return
		
		if parameter == null:
			module.open_inspector()
			get_viewport().set_input_as_handled()
			return
		
		active_parameter = parameter
		parameter.down.emit()
		
		if parameter is ModularPortElement:
			if parameter.has_connection():
				var opposite : ModularPortElement
				if parameter is ModularInputElement:
					opposite = parameter.connection.output
				else:
					opposite = parameter.connection.input
				
				parameter.connection.dragging = true
				parameter.connection.disconnect_port(parameter)
				
				modules_layer.start_highlight_from(opposite)
			else:
				if parameter.can_create_connection:
					modules_layer.start_highlight_from(parameter)
					connections_layer.create_dragging_connection(parameter)
	
	if not event.is_pressed():
		if active_parameter:
			active_parameter.up.emit()
			if active_parameter.contains_point(event.position):
				active_parameter.press.emit()
			active_parameter = null
		
		var released_connection := connections_layer.get_dragging_connection()
		
		if released_connection == null:
			return
		
		if parameter == null or not parameter is ModularPortElement:
			modules_layer.stop_highlight()
			connections_layer.delete_connection(released_connection)
			return
		
		if released_connection.can_connect_to(parameter):
			modules_layer.stop_highlight()
			released_connection.dragging = false
			released_connection.connect_port(parameter)
		else:
			modules_layer.stop_highlight()
			connections_layer.delete_connection(released_connection)
		
		

func to_save() -> ModularSave:
	var save := ModularSave.new()
	
	var module_definitions := modules_layer.get_module_definitions()
	var connection_definitions := connections_layer.get_connection_definitions(
		modules_layer.get_input_map(),
		modules_layer.get_output_map()
	)
	
	save.module_definitions = module_definitions
	save.connection_definitions = connection_definitions
	
	return save

func to_voice_layout() -> ModularVoiceLayout:
	var layout := ModularVoiceLayout.new()
	
	var module_definitions := modules_layer.get_module_definitions()
	var connection_definitions := connections_layer.get_connection_definitions(
		modules_layer.get_input_map(),
		modules_layer.get_output_map()
	)
	
	var types : PackedByteArray
	var module_offsets : PackedInt32Array
	var output_offsets : PackedInt32Array
	
	var output_routes : PackedInt32Array
	var memory_data : PackedFloat64Array = PackedFloat64Array([0.0, 0.0, 0.0, 0.0])
	
	for module_definition in module_definitions:
		types.append(module_definition.id)
		module_offsets.append(memory_data.size())
		memory_data.append_array(module_definition.parameter_values)
	
	var total_outputs := 0
	for module_definition in module_definitions:
		output_offsets.append(total_outputs)
		total_outputs += module_definition.output_count
	
	output_routes.resize(total_outputs)
	for connection_definition in connection_definitions:
		var output_route_index : int      = output_offsets[connection_definition.output_module_index] + connection_definition.output_output_index
		output_routes[output_route_index] = module_offsets[connection_definition.input_module_index ] + connection_definition.input_parameter_index
	
	layout.types = types
	layout.module_offsets = module_offsets
	layout.output_offsets = output_offsets
	layout.output_routes = output_routes
	layout.memory_data = memory_data
	
	return layout

func _on_module_deleted(module: ModularModule) -> void:
	modules_layer.stop_highlight()
	
	for port in module.get_ports():
		var connection := connections_layer.get_port_connection(port)
		if connection == null:
			continue
		connections_layer.delete_connection(connection)
	
	modules_layer.delete_module(module)
