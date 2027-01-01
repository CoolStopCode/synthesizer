class_name IconButtonElement
extends ButtonElement

@export var icon: Texture2D
@export var highlighted: bool

@export_group("private")
@export var icon_node: TextureRect

func update() -> void:
	super()
	
	if is_pressed:
		if highlighted:
			icon_node.self_modulate = palette.get_highlight_icon_pressed_color()
		else:
			icon_node.self_modulate = palette.get_icon_pressed_color()
	elif highlighted:
		icon_node.self_modulate = palette.get_highlight_icon_color()
	else:
		icon_node.self_modulate = palette.get_icon_color()
	
	icon_node.texture = icon
	
	var icon_material := icon_node.material as ShaderMaterial
	if icon_material:
		icon_material.set_shader_parameter("highlighted", highlighted)
		icon_material.set_shader_parameter("outline_color", outline_node.self_modulate)
