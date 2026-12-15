extends PlayerState

var speed_at_impact : float = 0
@export var roll_at_speed : float = 25

# private virtual, expected to be overridden by the inherited state
func _set_name() -> void:
	self._state_name = "Fall"

# se ejecuta cuando se entra al estado
func _enter() -> void:
	super._enter()
	player.animator.play("Fall")

func _exit() -> void:
	speed_at_impact = 0


# condiciones de transicion entre estados
## Continually checks whether this state is allowed
func _confirm_transition() -> void:
	
	print("speed at impact: ", speed_at_impact)
	if self.player.is_on_floor():
		if speed_at_impact < -abs(roll_at_speed):
			transition_to(player.state_dodge)
		else:
			self.transition_to(self.player.state_idle)
	speed_at_impact = player.velocity.y
	

func _physics_process(delta : float) -> void:
	if(Input.is_action_just_pressed("Attack")):
		transition_to(player.state_attack_air)
	
	if Input.is_action_just_pressed("Jump") and player.can_flap():
		transition_to(player.state_flap)
	
	if player.can_grab():
		transition_to(player.state_ledge_grab)

	if Input.is_action_just_pressed("Dodge"):
		transition_to(player.state_dodge)
	
	player.handle_gravity(delta)
	self.player.handle_movement(delta, 1.0, false)
