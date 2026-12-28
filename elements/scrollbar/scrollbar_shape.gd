class_name ScrollbarShape
extends ButtonShape

@export var background_margin : int
@export var background : Texture

@export var padding_top : int
@export var padding_bottom : int
@export var padding_left : int
@export var padding_right : int

func get_background_texture() -> Texture:
	return background
