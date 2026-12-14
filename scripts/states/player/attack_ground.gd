extends PlayerState
class_name GroundAttack_PlayerState

# private virtual, expected to be overridden by the inherited state
func _set_name() -> void:
	self._state_name = "AttackGround"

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
	#player.attack_combo = wrap(player.attack_combo + 1, 0,4)
	#player.stamina_reset.start()
	
	#player.velocity.x = 1000 * sign(player.sprite.scale.x)
	
	await player.animator.animation_finished #player.stamina_reset.timeout

	if not exited:
		transition_to(player.state_idle)
	
	pass

# private virtual, expected to be overridden by the inherited state
# called from the state machine logic
func _exit() -> void:
	player.stamina_reset.stop()
	exited = true
	player.hurtbox_shape.set_deferred("disabled", true)
	
	pass

# private virtual, intended to implement the logic of the method
# called from the state machine logic
# _physics_process(delta : float)
func _physics_process(delta : float) -> void:
	
	
	if Input.is_action_just_pressed("Dodge"):
		transition_to(player.state_dodge)
	
	if(Input.is_action_just_pressed("Attack")):
		exited = true
		transition_to(player.state_attack_ground)

	player.handle_facing(true, delta)
	
	if Input.is_action_just_pressed("Jump"):
		transition_to(player.state_jump)
	
	if Input.is_action_just_pressed("Block"):
		transition_to(player.state_block)
		
	player.velocity.x = lerp(player.velocity.x, 0.0, 0.5)
	#player.handle_movement(0.125, false)
	player.handle_gravity(delta)
	
	player.move_and_slide()
	
	pass
