class_name IconButtonPalette
extends ButtonPalette

@export var icon : int
@export var icon_pressed : int

@export var highlight_icon : int = -1
@export var highlight_icon_pressed : int = -1

func get_icon_color() -> Color:
	return get_color(icon)

func get_icon_pressed_color() -> Color:
	return get_color(icon_pressed)

func get_highlight_icon_color() -> Color:
	return get_color(highlight_icon)

func get_highlight_icon_pressed_color() -> Color:
	return get_color(highlight_icon_pressed)
