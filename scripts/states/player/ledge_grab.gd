extends PlayerState


# private virtual, expected to be overridden by the inherited state
func _set_name() -> void:
	self._state_name = "LedgeGrab"

# private virtual, expected to be overridden by the inherited state
# logic to accept a transition is written here
func _confirm_transition() -> void:
	pass

# private virtual, expected to be overridden by the inherited state
# called from the state machine logic
func _enter() -> void:
	super._enter()
	player.reset_flaps()
	player.reset_dashes()
	player.lock_facing_direction(true)
	player.animator.play("Jump")
	player.velocity.y = 0
	pass

func _exit():
	player.lock_facing_direction(false)
	

func _physics_process(_delta : float) -> void:
	if Input.is_action_just_pressed("Jump"):
		transition_to(player.state_jump)
		return
	
	if Input.is_action_just_pressed("Dodge"):
		player.set_facing(player.model.global_rotation_degrees.y + 180)
		transition_to(player.state_dodge)
		return
	
	if not player.can_grab():
		transition_to(player.state_idle)
		return
	
	player.velocity.y = 0
		
	player.handle_movement(_delta, 0.25, false)
	
	
