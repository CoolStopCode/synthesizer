class_name ScrollbarElement
extends Element

signal thumb_position_changed

@export var thumb_size : Vector2 = Vector2(12, 4):
	set(value):
		thumb_size = value
		_on_property_changed()

@export var thumb_position : Vector2 = Vector2.ZERO:
	set(value):
		thumb_position = value
		_on_property_changed()

@export_group("private")
@export var background_node : NinePatchRect
@export var thumb_node : ButtonElement

var is_dragging : bool = false
var drag_index : int = -1
var drag_offset : Vector2
var is_updating : bool = false
var last_thumb_position : Vector2 = Vector2.ZERO

func _enter_tree() -> void:
	if thumb_node == null:
		return
	if palette != null:
		thumb_node.palette = palette
	if shape != null:
		thumb_node.shape = shape

func _ready() -> void:
	resized.connect(update)
	super()

func _on_property_changed() -> void:
	if is_updating:
		return
	if not is_node_ready():
		return
	update()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if is_dragging:
				return
			
			var local_position := to_local_position(event.position)
			if Rect2(thumb_position, thumb_size).has_point(local_position):
				is_dragging = true
				drag_index = event.index
				drag_offset = local_position - thumb_position
		elif is_dragging and event.index == drag_index:
			is_dragging = false
			drag_index = -1
	elif event is InputEventScreenDrag:
		if not is_dragging or event.index != drag_index:
			return
		
		thumb_position = to_local_position(event.position) - drag_offset

func to_local_position(viewport_position : Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * viewport_position

func clamp_thumb_position(position : Vector2) -> Vector2:
	var minimum := Vector2.ZERO
	var maximum := size - thumb_size
	if shape != null:
		minimum = Vector2(shape.padding_left, shape.padding_top)
		maximum -= Vector2(shape.padding_right, shape.padding_bottom)
	maximum = maximum.max(minimum)
	return position.clamp(minimum, maximum)

func update() -> void:
	if not is_node_ready():
		return
	
	is_updating = true
	thumb_position = clamp_thumb_position(thumb_position)
	is_updating = false
	
	if thumb_position != last_thumb_position:
		last_thumb_position = thumb_position
		thumb_position_changed.emit()
	
	background_node.patch_margin_top    = shape.background_margin
	background_node.patch_margin_bottom = shape.background_margin
	background_node.patch_margin_left   = shape.background_margin
	background_node.patch_margin_right  = shape.background_margin
	background_node.self_modulate = palette.get_background_color()
	background_node.texture = shape.get_background_texture()
	
	thumb_node.position = thumb_position
	thumb_node.size = thumb_size
	thumb_node.palette = palette
	thumb_node.shape = shape
	thumb_node.update()
