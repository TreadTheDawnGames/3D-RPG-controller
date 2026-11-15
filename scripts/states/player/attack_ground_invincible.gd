extends GroundAttack_PlayerState

# private virtual, expected to be overridden by the inherited state
func _set_name() -> void:
	self._state_name = "AttackGroundInvincible"

func handle_damaged(_area : Area3D):
	return
