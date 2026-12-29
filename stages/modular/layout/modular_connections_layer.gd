class_name ModularConnectionsLayer
extends Control

@export var connection_scene : PackedScene
@export var connections : Array[ModularConnection]

func create_finished_connection(input : ModularInputElement, output : ModularOutputElement) -> ModularConnection:
	var connection = create_connection()
	
	connection.connect_port(input)
	connection.connect_port(output)
	
	return connection

func create_dragging_connection(from : ModularPortElement) -> ModularConnection:
	var connection = create_connection()
	
	connection.connect_port(from)
	connection.dragging = true
	
	return connection

func create_connection() -> ModularConnection:
	var connection : ModularConnection = connection_scene.instantiate()
	
	connections.append(connection)
	add_child(connection)
	
	return connection

func disconnect_port(port: ModularPortElement) -> void:
	var connection := get_port_connection(port)
	if connection == null: return
	
	connection.disconnect_port(port)
	connection.dragging = true

func get_port_connection(port: ModularPortElement) -> ModularConnection:
	for connection in connections:
		if connection.input == port: return connection
		if connection.output == port: return connection
	return null

func delete_connection(connection : ModularConnection) -> void:
	connections.erase(connection)
	if connection.input:
		connection.input .disconnected.emit()
		connection.input .connection = null
	if connection.output:
		connection.output.disconnected.emit()
		connection.output.connection = null
	
	connection.dragging = false
	connection.queue_free()

func get_dragging_connection() -> ModularConnection:
	for connection in connections:
		if connection.dragging:
			return connection
	
	return null

func get_connection_definitions(
	input_map : Dictionary[ModularInputElement , Vector2i],
	output_map: Dictionary[ModularOutputElement, Vector2i]
) -> Array[ModularConnectionDefinition]:
	var connection_definitions : Array[ModularConnectionDefinition]
	
	for connection in connections:
		var input_location  : Vector2i = input_map [connection.input ]
		var output_location : Vector2i = output_map[connection.output]
		var connection_definition := ModularConnectionDefinition.new()
		connection_definition.input_module_index     = input_location .x
		connection_definition.input_parameter_index  = input_location .y
		connection_definition.output_module_index    = output_location.x
		connection_definition.output_output_index    = output_location.y
		connection_definitions.append(connection_definition)
	
	return connection_definitions
