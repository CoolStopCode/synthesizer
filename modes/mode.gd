@icon("res://tools/at-icons/control/ground.svg")
@abstract class_name Mode
extends Control

@export var sidebar : Sidebar
@export var audio : Audio
@export var stage : Stage

func key_pressed(index: int) -> void:
	audio.key_pressed(index)

func key_released(index: int) -> void:
	audio.key_released(index)

func bend_changed(bend: int) -> void:
	audio.bend_changed(bend)
