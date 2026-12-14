extends CharacterBody3D
class_name Pushable

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

#func _mouse_enter() -> void:
	#print("mouse detected")
	#move_with_velocity(Vector3(1,0,0), 0.5)
	#pass

## move for time with velocity
func move_with_velocity(new_velocity : Vector3, time : float):
	#print('velo start')
	velocity = new_velocity
	await get_tree().create_timer(time).timeout
	#print('velo end')
	velocity = Vector3.ZERO
	pass

func _physics_process(delta: float) -> void:
	move_and_slide()
