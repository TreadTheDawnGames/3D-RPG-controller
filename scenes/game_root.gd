@tool
extends MetSysGame
class_name GameRoot

@onready var player_node: Player = %Player


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	MetSys.reset_state()
	MetSys.set_save_data()
	
	set_player(player_node)
	load_room("res://scripts/rooms/default/FirstRoom.tscn")
	add_module("RoomTransitions.gd")
	MetSys.current_room.adjust_camera_limits($SmartCamera2D)
	room_loaded.connect(room_update)
	pass # Replace with function body.

func room_update():
	MetSys.current_room.adjust_camera_limits($SmartCamera2D)
	print("thinging")
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
