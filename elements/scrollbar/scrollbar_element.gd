class_name ScrollbarElement
extends Element

signal thumb_position_changed

@export var thumb_size : Vector2 = Vector2(12, 4)
@export var thumb_position : Vector2 = Vector2.ZERO

@export_group("private")
@export var background_node : NinePatchRect
@export var thumb_node : ButtonElement

var is_dragging : bool = false
var drag_offset : Vector2
var last_thumb_position : Vector2 = Vector2.ZERO

func _enter_tree() -> void:
	thumb_node.palette = palette
	thumb_node.shape = shape

func _ready() -> void:
	resized.connect(update)
	super()

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree(): return
	if not (event is InputEventScreenTouch or event is InputEventScreenDrag): return
	
	if event is InputEventScreenTouch:
		if event.pressed:
			if is_dragging: return
			
			var local_position := to_local_position(event.position)
			if not Rect2(thumb_position, thumb_size).has_point(local_position): return
			
			is_dragging = true
			drag_offset = local_position - thumb_position
		elif is_dragging:
			is_dragging = false
		return
	
	if not is_dragging: return
	
	thumb_position = to_local_position(event.position) - drag_offset
	update()

func to_local_position(viewport_position : Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * viewport_position

func get_minimum_thumb_position() -> Vector2:
	return Vector2(shape.padding_left, shape.padding_top)

func get_maximum_thumb_position() -> Vector2:
	var minimum := get_minimum_thumb_position()
	var maximum := size - thumb_size - Vector2(shape.padding_right, shape.padding_bottom)
	return maximum.max(minimum)

func get_clamped_thumb_position(unclamped_position : Vector2) -> Vector2:
	return unclamped_position.clamp(get_minimum_thumb_position(), get_maximum_thumb_position())

func update() -> void:
	thumb_position = get_clamped_thumb_position(thumb_position)
	
	background_node.patch_margin_top    = shape.background_margin
	background_node.patch_margin_bottom = shape.background_margin
	background_node.patch_margin_left   = shape.background_margin
	background_node.patch_margin_right  = shape.background_margin
	background_node.self_modulate = palette.get_background_color()
	background_node.texture = shape.get_background_texture()
	
	thumb_node.position = thumb_position
	thumb_node.size = thumb_size
	thumb_node.update()
	
	if thumb_position != last_thumb_position:
		last_thumb_position = thumb_position
		thumb_position_changed.emit()
