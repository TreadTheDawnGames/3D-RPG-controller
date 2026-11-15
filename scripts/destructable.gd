extends RigidBody3D
class_name Destructable

@onready var health: HealthComponent = %HealthComponent
@onready var hitbox: HitBoxComponent3D = %Hitbox

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hitbox.Hit.connect(_on_hitbox_hit)
	health.Died.connect(queue_free)
	pass # Replace with function body.

func _on_hitbox_hit(area : Area3D):
	if area.owner == owner:
		return
	take_knockback((global_position - area.global_position).normalized() + (Vector3.UP), 200.0)
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func take_knockback(direction : Vector3, knock_power : float):
	apply_central_impulse(direction * knock_power)
	
