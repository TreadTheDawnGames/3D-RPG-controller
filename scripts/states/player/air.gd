extends PlayerState

# se ejecuta cuando se entra al estado
func _enter() -> void:
	super._enter()
	player.animator.play("Jump")

# se asigna un nombre al estado
func _set_name() -> void:
	self._state_name = "Air"

# condiciones de transicion entre estados
func _confirm_transition() -> void:
	if self.player.velocity.y > 0:
		self.transition_to(self.player.state_fall)
		return

# logica
func _physics_process(delta : float) -> void:
	print("ticking")
	if(Input.is_action_just_pressed("Attack")):
		transition_to(player.state_attack_air)
	if Input.is_action_just_pressed("Dodge"):
		transition_to(player.state_dodge)
	if Input.is_action_just_pressed("Jump") and player.can_flap():
		transition_to(player.state_flap)
	if player.is_on_floor():
		transition_to(player.state_idle)
		
	player.handle_gravity(delta)

	player.handle_movement(delta, 1.0, false)
