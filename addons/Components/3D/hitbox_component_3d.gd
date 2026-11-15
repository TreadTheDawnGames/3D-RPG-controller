@icon("../../module.svg")
extends Area3D
class_name HitBoxComponent3D
## Used for managing when a Node gets hit by a [HurtBoxComponent3D].

@export_group("Components")
## Health component used for taking damage.
@export var health_component : HealthComponent

var do_automatic_damage : bool = true

## Signal that is emitted when the HitBoxComponent3D is hit by a [HurtBoxComponent3D].
signal Hit(Area3D)

func _init() -> void:
	monitorable = false
	collision_layer = 0
	
	connect("area_entered", hurtbox_entered)

func _ready() -> void:
	if (!health_component):
		printerr("Missing HealthComponent on " + str(get_path()) + "'s HitBoxComponent")

## Function that is run on a [HurtBoxComponent3D] collision.[br]
## Applies the [member HurtBoxComponent3D.damage] to the health component
## and emits [signal HitBoxComponent3D.Hit].
func hurtbox_entered(area : Area3D) -> void:
	if (area is HurtBoxComponent3D and area.owner != owner):
		Hit.emit(area)
		
		if (health_component and do_automatic_damage):
			health_component.damage(area.damage)
