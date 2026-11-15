extends PlayerState

# private virtual, expected to be overridden by the inherited state
func _set_name() -> void:
	self._state_name = "Jump"

# private virtual, expected to be overridden by the inherited state
# logic to accept a transition is written here
func _confirm_transition() -> void:
	pass

# private virtual, expected to be overridden by the inherited state
# called from the state machine logic
func _enter() -> void:
	super._enter()
	player.animator.play("Jump")
	player.velocity.y += player.JUMP_VELOCITY
	print("player velocity: " + str(player.velocity))
	transition_to(player.state_air)
	#player._handle_stamina(1)
	pass
