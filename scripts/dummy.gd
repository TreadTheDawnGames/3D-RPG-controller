#meta-default: true
# File:
# Date:
# Author:

extends Destructable
class_name Dummy

@onready var shape: CollisionShape3D = $HurtBoxComponent3D/CollisionShape3D
@onready var repeat_attack_timer: Timer = $RepeatAttack
@onready var sprite_3D: Sprite3D = $Sprite3D
@onready var label: Label = $Label
@onready var body_area: Area3D = %BodyArea

func _ready() -> void:
	super._ready()
	label.text = str(health.health)
	hitbox.Hit.connect(report_damage)
	shape.disabled = true
	repeat_attack_timer.timeout.connect(timeout)
	repeat_attack_timer.stop()
	await get_tree().create_timer(randf()).timeout
	repeat_attack_timer.start(0.75+randf())
	body_area.body_entered.connect(player_overlapped)
	pass

func player_overlapped(body : Node3D):
	if body is Player:
		attack()
	pass

func timeout():
	var tween : Tween = create_tween()
	tween.tween_property(sprite_3D, "modulate", Color.GREEN, 0)
	tween.tween_property(sprite_3D, "modulate", Color.GREEN, 0.25)
	attack(tween)
	pass

func attack(tween : Tween = create_tween()):
	tween.tween_property(sprite_3D, "modulate", Color.RED, 0)
	tween.tween_property(shape, "disabled", false, 0)
	tween.tween_property(shape, "disabled", false, 0.2)
	tween.tween_property(shape, "disabled", true, 0)
	
	tween.tween_property(sprite_3D, "modulate", Color.WHITE, 0)
	
	pass

func _process(delta: float) -> void:
	pass

func report_damage(area):
	label.text = str(health.health)
	pass
