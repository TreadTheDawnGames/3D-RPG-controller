#meta-default: true
# File:
# Date:
# Author:

extends Camera2D
class_name SmoothCamera

@export var TargetNodepath : NodePath

var targetNode : Node2D
@export var lerpSpeedX : float = 4
@export var lerpSpeedY : float = 4
@export var baseLerpSpeedY : float = 4

func _ready() -> void:
	assert(TargetNodepath, "Target Path not assigned")
	targetNode = get_node(TargetNodepath)
	pass


func _process(delta: float) -> void:
	var cameraPosition : Vector2
	cameraPosition.x = lerp(global_position.x, targetNode.global_position.x, lerpSpeedX * delta)	
	cameraPosition.y = lerp(global_position.y, targetNode.global_position.y, lerpSpeedY * delta)
	global_position = cameraPosition
