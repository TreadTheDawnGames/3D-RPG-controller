extends PlayerState
class_name Dodge_PlayerState

# private virtual, expected to be overridden by the inherited state
func _set_name() -> void:
	self._state_name = "Dash-Attack"

func _enter():
	super._enter()
	#player.set_collision_mask_value(2, false)
	player.animator.play("Dodge")
	#player._handle_stamina(1)
	
	
	print("thinging")
	var saved_facing : int = player.get_facing()
	print("thinging 2")
	var dash_direction : float = Input.get_axis("Left", "Right") if Input.get_axis("Left", "Right") != 0 else float(saved_facing)
	player.set_facing(dash_direction)
	print("thinging 3")
	#player.sprite.scale.x = )
	vel_buffer.x = player.velocity.x + player.DASH_SPEED * sign(dash_direction)
	vel_buffer.y=0
	print("thinging 4")
	
	await player.animator.animation_finished
	player.set_facing(saved_facing)
	if(Input.get_axis("Left", "Right")):
		if Input.is_action_pressed("Block"):
			transition_to(player.state_walk_block)
		else:
			transition_to(player.state_walk)
	elif Input.is_action_pressed("Block"):
		transition_to(player.state_block)
	else:
		player.velocity.x = 0
		transition_to(player.state_idle)
	
	pass
	#player.set_collision_mask_value(2, true)

#func _exit():

# private virtual, intended to implement the logic of the method
# called from the state machine logic
# _physics_process(delta : float)
func _physics_process(delta : float) -> void:
	if(Input.is_action_just_pressed("Attack")):
		transition_to(player.state_attack_ground)
	vel_buffer.x = vel_buffer.x * 0.75
	player.velocity = vel_buffer
	
	player.move_and_slide()
	pass

func handle_damaged(area : Area3D):
	pass
