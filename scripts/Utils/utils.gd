#meta-default: true
# File: utils.gd
# Date: 11-15-2026
# Author: Caspian Tyler

extends Node 
class_name Utils
## Static class with helper functions

const DIRECTIONS = ["East", "South-East", "South", "South-West", "West", "North-West", "North", "North-East"]

static func get_direction_name(node: Node3D) -> String:
	var rotation_y = node.global_transform.basis.get_euler().y
	var index = int(rotation_y / TAU * 8) % 8
	return DIRECTIONS[index]   
