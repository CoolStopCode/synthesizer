class_name ScrollbarPalette
extends ButtonPalette

@export var background : int

func get_background_color() -> Color:
	return get_color(background)
