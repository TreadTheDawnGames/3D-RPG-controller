extends Node

func _process(delta: float) -> void:
	if Input.is_action_pressed("Block") and Input.is_action_just_pressed("NorthAction"):
		reload()

func reload():
	get_tree().reload_current_scene()
	pass
