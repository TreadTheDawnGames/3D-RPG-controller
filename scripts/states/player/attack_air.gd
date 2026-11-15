extends PlayerState
# private virtual, expected to be overridden by the inherited state
func _set_name() -> void:
	self._state_name = "AttackAir"

# private virtual, expected to be overridden by the inherited state
# logic to accept a transition is written here
func _confirm_transition() -> void:
	pass

var exited : bool = true

# private virtual, expected to be overridden by the inherited state
# called from the state machine logic
func _enter() -> void:
	exited = false
	super._enter()
	player.animator.play("Attack" + str(player.get_attack_combo_index()))
	player.increase_attack_combo_index()
	#player._handle_stamina(1)
	#attack_count = wrap(attack_count + 1, 0,4)
	#player.stamina_reset.start()
	
	await player.animator.animation_finished #player.stamina_reset.timeout

	if not exited:
		transition_to(player.state_fall)
	
	pass

# private virtual, expected to be overridden by the inherited state
# called from the state machine logic
func _exit() -> void:
	player.stamina_reset.stop()
	player.hurtbox_shape.disabled = true
	pass

# private virtual, intended to implement the logic of the method
# called from the state machine logic
# _physics_process(delta : float)
func _physics_process(delta : float) -> void:
	
	
	player.handle_gravity(delta)
	
	if(Input.is_action_just_pressed("Attack")):
		exited = true
		transition_to(player.state_attack_air)
	
	
	self.player.handle_movement(delta, 1.0, false)

	if player.is_on_floor():
		transition_to(player.state_idle)
		return

	#self.player.move_and_slide()

	
	pass

# private virtual, intended to implement the logic of the method
# called from the state machine logic
# _integrate_forces(state)

# in Godot v3, state is of type Physics3DDirectBodyState
# in Godot v4, state is of type PhysicsDirectBodyState3D
# to avoid problems between versions, it is changed to Object
func _integrate_forces(state: Object) -> void:
	pass

# public
# special methods, to detect whether it is a state or a state machine
func is_class_state_machine() -> bool:
	return false

# public
# special methods, to detect whether it is a state or a state machine
func is_class_state() -> bool:
	return true
