extends PlayerState
class_name Dodge_PlayerState

## Whether to dash backwards while idle.
@export var reverse_dodge : bool = false

# private virtual, expected to be overridden by the inherited state
func _set_name() -> void:
	self._state_name = "Dash-Attack"

func _accept_transition(_from_state : StateAbstract) -> bool:
	super._enter()
	return player.can_dash()

func _enter():
	super._enter()
	if not player.can_dash():
		return
	player.iterate_dashes()
	
	#player.set_collision_mask_value(2, false)
	player.animator.play("Dodge")
	#player._handle_stamina(1)
	var dash_direction : Vector3 = Vector3.ZERO

	if player.handle_facing(false, 0) == Vector3.ZERO:
		dash_direction = player.model.global_transform.basis.z.normalized() * (1.0 if reverse_dodge else -1.0)
	else:
		dash_direction = player.handle_facing(false, 0)
	
	vel_buffer = dash_direction * player.DASH_MULTIPLIER
	print("facing", player.get_facing())
	vel_buffer.y=0
	print("thinging 4")
	
	await player.animator.animation_finished
	
	if player.is_on_floor():
		player.reset_dashes()
	#player.set_facing(saved_facing)
	if(Input.get_axis("Left", "Right")):
		if Input.is_action_pressed("Block"):
			transition_to(player.state_walk_block)
		else:
			transition_to(player.state_walk)
	elif Input.is_action_pressed("Block"):
		transition_to(player.state_block)
	else:
		player.velocity.x = 0
		player.velocity.z = 0
		transition_to(player.state_idle)
	
	pass

# private virtual, intended to implement the logic of the method
# called from the state machine logic
# _physics_process(delta : float)
func _physics_process(delta : float) -> void:
	if(Input.is_action_just_pressed("Attack")):
		transition_to(player.state_attack_ground)
	vel_buffer.x = vel_buffer.x * 0.75
	vel_buffer.z = vel_buffer.z * 0.75
	
	player.velocity = vel_buffer
	player.handle_gravity(delta)
	player.move_and_slide()
	pass

func handle_damaged(area : Area3D):
	pass
