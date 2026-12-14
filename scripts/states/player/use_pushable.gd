extends PlayerState

var pushable : Pushable = null

# se ejecuta cuando se entra al estado
func _enter() -> void:
	super._enter()
	player.lock_facing_direction(true)
	
	
	
	#Sanity check
	if player.get_looked_at_body() is Pushable:
		pushable = player.get_looked_at_body() as Pushable
	else:
		push_error("Not looking at something pushable: Unable to move looked-at object.")
	#player.set_facing()
	
	#player.animator.play("Pull")
	player.model.scale.y = 0.75
	
func _exit():
	player.lock_facing_direction(false)
	player.model.scale.y = 1
	pass
# se asigna un nombre al estado
func _set_name() -> void:
	self._state_name = "UsePushable"

## condiciones de transicion entre estados
#func _confirm_transition() -> void:
	#if not self.player.is_on_floor():
		#self.transition_to(self.player.state_air)
		#return


func _physics_process(_delta : float) -> void:
	if Input.is_action_just_released("CameraReset"):
		print("released")
		transition_to(player.state_idle)
	
	if not player.is_on_floor():
		transition_to(player.state_air)
	
	if pushable:
		var pushable_velocity : Vector3 = player.handle_facing(false,_delta) * player.SPEED * 0.5
		if not pushable.move_and_collide(player.handle_facing(false,_delta)*0.02,true) and not player.move_and_collide(player.handle_facing(false,_delta)*0.02,true):
			pushable.move_with_velocity(pushable_velocity,0)
			player.handle_movement(_delta,0.5, false)
