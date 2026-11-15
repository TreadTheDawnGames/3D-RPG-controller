extends StateAbstract
class_name PlayerState

var player : Player
var vel_buffer : Vector3

func _enter() -> void:
	if not self.player:
		self.player = self.get_owner()
	vel_buffer = player.velocity

func handle_damaged(area : Area3D):
	player.velocity = (player.global_position - area.global_position).normalized() * 500
	transition_to(player.state_damaged)
	CameraControl.apply_camera_shake(2,0.2)
