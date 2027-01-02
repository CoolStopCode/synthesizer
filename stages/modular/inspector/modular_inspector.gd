class_name ModularInspector
extends Control

signal delete_pressed

@export var can_delete : bool

@export_group("private")
@export var delete_button : ButtonElement
@export var info_button : ButtonElement

func open():
	show()

func close():
	hide()

func _ready() -> void:
	if not can_delete:
		delete_button.queue_free()

func _input(event: InputEvent) -> void:
	if not event is InputEventScreenTouch: return
	
	if event.pressed:
		if not get_global_rect().has_point(event.position):
			hide()

func _on_delete_triggered() -> void:
	delete_pressed.emit()
