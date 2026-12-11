extends Dodge_PlayerState

# private virtual, expected to be overridden by the inherited state
func _set_name() -> void:
	self._state_name = "Dodge-Attack"

func _enter():
	super._enter()
	if player.can_dash():
		player.animator.play("DashAttack0")
		player.increase_attack_combo_index()

	#player._handle_stamina(1)
	
#func _exit():

# private virtual, intended to implement the logic of the method
# called from the state machine logic
# _physics_process(delta : float)
func _physics_process(delta : float) -> void:
	#if(Input.is_action_just_pressed("Attack")):
		#transition_to(player.state_attack_ground)
	vel_buffer.x = vel_buffer.x * 0.75
	vel_buffer.z = vel_buffer.z * 0.75
	
	player.velocity = vel_buffer
	player.handle_gravity(delta)
	player.move_and_slide()
	pass

func handle_damaged(area : Area3D):
	pass
