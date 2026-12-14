extends CharacterBody3D
class_name Player

@export var max_stamina : int = 15

@export var SPEED = 300.0
@export var JUMP_VELOCITY = -400.0
@export var DASH_MULTIPLIER = 1.5
@export var PARRY_FRAMES = 12
@export var curr_parry_frames = 0
@export var MAX_COMBO : int = 4
@export var attack_combo_index : int = 0:
	set(value):
		attack_combo_index = wrap(value, 0, MAX_COMBO)
@export var MAX_FLAPS : int = 10
var current_flaps : int = 0:
	set(value):
		current_flaps = clamp(value, 0, MAX_FLAPS)
@export var MAX_DASHES : int = 10
var current_dashes : int = 0:
	set(value):
		current_dashes = clamp(value, 0, MAX_DASHES)

#@onready var punch_box_shape: CollisionShape3D = $Punch/PunchBoxd
@onready var health: HealthComponent = %HealthComponent
@onready var animator: AnimationPlayer = %Animator
@onready var model: MeshInstance3D = %Sprite3D
@onready var stamina_reset: Timer = %StaminaReset
@onready var stamina_bar: ProgressBar = %ProgressBar
@onready var hurtbox_shape: CollisionShape3D = %PunchBoxShape
@onready var faint_time: Timer = %FaintTime
@onready var hitbox: HitBoxComponent3D = %HitBoxComponent3D
@onready var near_area: Area3D = %NearArea
@onready var camera: FollowCamera = %Camera3D
@onready var eyes_ray_top: RayCast3D = %EyesRay_Top
@onready var eyes_ray: RayCast3D = %EyesRay

#Debug Labels
@onready var parry_frames_debug: Label = %ParryFramesDebug
@onready var velocity_debug: Label = %VelocityDebug
@onready var facing_debug: Label = %FacingDebug
@onready var flap_counter: Label = %FlapCounter
@onready var state_debug: Label = %StateDebug


@export var CLASS_STATE_AIR  : Script
@export var CLASS_STATE_ATTACK_AIR  : Script
@export var CLASS_STATE_ATTACK_GROUND  : Script
@export var CLASS_STATE_ATTACK_GROUND_INVINCIBLE  : Script
@export var CLASS_STATE_ATTACK_DODGE  : Script
@export var CLASS_STATE_DODGE  : Script
@export var CLASS_STATE_FALL : Script
@export var CLASS_STATE_FAINT : Script
@export var CLASS_STATE_FLAP : Script
@export var CLASS_STATE_GRAB_IDLE : Script
@export var CLASS_STATE_GRAB_WALK : Script
@export var CLASS_STATE_GRAB_DROP : Script
@export var CLASS_STATE_IDLE : Script
@export var CLASS_STATE_JUMP : Script
@export var CLASS_STATE_LEDGE_GRAB : Script
@export var CLASS_STATE_PUSHABLE : Script
@export var CLASS_STATE_WALK : Script
@export var CLASS_STATE_WALK_BLOCK : Script
@export var CLASS_STATE_BLOCK : Script
@export var CLASS_STATE_PARRY : Script
@export var CLASS_STATE_DAMAGED : Script

signal hit_floor()

var state_air : StateAbstract
var state_attack_air : StateAbstract
var state_attack_ground : StateAbstract
var state_attack_ground_invincible : StateAbstract
var state_attack_dodge : StateAbstract
var state_dodge : StateAbstract
var state_fall : StateAbstract
var state_faint : StateAbstract
var state_flap : StateAbstract
var state_grab_idle : StateAbstract
var state_grab_walk : StateAbstract
var state_grab_drop : StateAbstract
var state_idle : StateAbstract
var state_jump : StateAbstract
var state_ledge_grab : StateAbstract
var state_pushable : StateAbstract
var state_walk : StateAbstract
var state_walk_block : StateAbstract
var state_block : StateAbstract
var state_parry : StateAbstract
var state_damaged : StateAbstract

var state_machine : StateMachine

var _was_on_floor : bool = false

var is_facing_locked : bool = false

func _ready():
	state_machine = %StateMachine.get_stage_machine()

	# Create new state machine for movements
	state_machine.create("PlayerSM")

	state_air  = CLASS_STATE_AIR. new()
	state_attack_air=  CLASS_STATE_ATTACK_AIR.new()
	state_attack_ground = CLASS_STATE_ATTACK_GROUND.new()
	state_attack_ground_invincible = CLASS_STATE_ATTACK_GROUND_INVINCIBLE.new()
	state_attack_dodge = CLASS_STATE_ATTACK_DODGE.new()
	state_dodge = CLASS_STATE_DODGE.new()
	state_fall = CLASS_STATE_FALL.new()
	state_faint = CLASS_STATE_FAINT.new()
	state_flap = CLASS_STATE_FLAP.new()
	state_grab_idle= CLASS_STATE_GRAB_IDLE.new()
	state_grab_walk = CLASS_STATE_GRAB_WALK.new()
	state_grab_drop = CLASS_STATE_GRAB_DROP.new()
	state_idle=  CLASS_STATE_IDLE.new()
	state_jump=  CLASS_STATE_JUMP.new()
	state_ledge_grab =  CLASS_STATE_LEDGE_GRAB.new()
	state_pushable = CLASS_STATE_PUSHABLE.new()
	state_walk = CLASS_STATE_WALK.new()
	state_walk_block = CLASS_STATE_WALK_BLOCK.new()
	state_block = CLASS_STATE_BLOCK.new()
	state_parry = CLASS_STATE_PARRY.new()
	state_damaged = CLASS_STATE_DAMAGED.new()
	
	# Assign owner and state machine to the state
	state_air.create(self, state_machine)
	state_attack_air.create(self, state_machine)
	state_attack_ground.create(self, state_machine)
	state_attack_ground_invincible.create(self, state_machine)
	state_attack_dodge.create(self, state_machine)
	state_dodge.create(self, state_machine)
	state_fall.create(self, state_machine)
	state_faint.create(self, state_machine)
	state_flap.create(self, state_machine)
	state_grab_idle.create(self, state_machine)
	state_grab_walk.create(self, state_machine)
	state_grab_drop.create(self, state_machine)
	state_idle.create(self, state_machine)
	state_jump.create(self, state_machine)
	state_ledge_grab.create(self, state_machine)
	state_pushable.create(self, state_machine)
	state_walk.create(self, state_machine)
	state_walk_block.create(self, state_machine)
	state_block.create(self, state_machine)
	state_parry.create(self, state_machine)
	state_damaged.create(self, state_machine)
	# Assign initial state
	state_machine.set_init_state(state_idle)
	
	stamina_reset.timeout.connect(_reset_stamina)
	
	hitbox.Hit.connect(handle_damage)
	hit_floor.connect(reset_dashes)

func _physics_process(delta : float) -> void:
	#print("model rotation: ", model.rotation)
	if Input.is_action_just_pressed("CameraReset"):
		camera.reset(model)
	
	##TODO: Remove debug:
	if Input.is_action_just_pressed("DebugKey"):
		camera.use_mouse = !camera.use_mouse
	
	state_machine.physics_process(delta)
	var cur_state : StateAbstract = state_machine._current_state
	velocity_debug.text = "Speed: " + str(velocity.length())
	facing_debug.text = "Facing: " + str(Utils.get_direction_name(model))
	flap_counter.text = "Flap Count: " + str(current_flaps) + "/" + str(MAX_FLAPS)
	state_debug.text = "state: " + current_state().get_name()
	
	#TODO: Remove debug controls
	if Input.is_action_just_pressed("DebugKey"):
		MAX_FLAPS += 1
	
	if is_on_floor() and not _was_on_floor:
		#just entered the floor
		hit_floor.emit()
	_was_on_floor = is_on_floor()
	
func free() -> void:
	state_air.free()
	state_attack_air.free()
	state_attack_ground.free()
	state_attack_dodge.free()
	state_dodge.free()
	state_fall.free()
	state_grab_idle.free()
	state_grab_walk.free()
	state_grab_drop.free()
	state_idle.free()
	state_jump.free()
	state_pushable.free()
	state_walk.free()
	state_walk_block.free()
	state_block.free()
	state_parry.free()
	state_damaged.free()

var stamina : int = 0 :
	set(value):
		stamina = value
		stamina_bar.value = stamina
		pass

#region Movement
func handle_gravity(delta : float):
	if not is_on_floor():
		velocity += get_gravity() * delta

func increase_attack_combo_index():
	attack_combo_index += 1
	pass

func get_attack_combo_index() -> int:
	return attack_combo_index

func handle_movement(delta : float, multiplier : float = 1.0, transition_to_idle : bool = true, flip_sprite : bool = true):
	
	var direction : Vector3 = handle_facing(flip_sprite, delta)
	if direction:
		velocity.x = direction.x * SPEED * multiplier
		velocity.z = direction.z * SPEED * multiplier
	else:
		velocity.x = move_toward(velocity.x, 0, 2)
		velocity.z = move_toward(velocity.z, 0, 2)
		if transition_to_idle:
			state_machine._current_state.transition_to(state_idle)
	#move_and_collide(velocity)
	move_and_slide()
	
func handle_facing(_flip_sprite : bool, _delta : float) -> Vector3:
	var input_direction : Vector2 = Input.get_vector("Left",  "Right", "Forward", "Backward")
	var move_direction : Vector3 = (camera.transform.basis * Vector3(input_direction.x, 0, input_direction.y))
	move_direction.y = 0
	move_direction = move_direction.normalized()
	
	#model.rotation.x = direction.x
	if not is_facing_locked:
		if abs(move_direction.length()) > 0 and not Input.is_action_pressed("CameraReset"):
			model.rotation_degrees.y = camera.rotation_degrees.y - rad_to_deg(input_direction.angle()) - 90
		#var target_position = move_direction.normalized().rotated(Vector3.UP,deg_to_rad(-90))
		#var new_transform = model.transform.looking_at(target_position, Vector3.UP)
		#model.transform  = model.transform.interpolate_with(new_transform, 5 * delta)		#model.look_at(global_position + direction, Vector3.UP);

	#model.rotation.y = direction.z
		#set_facing(direction)

	return move_direction / 2.0 if Input.is_action_pressed("CameraReset") else move_direction

func get_facing() -> Vector3:
	var return_me : Vector3 = model.global_rotation_degrees
	return_me.y = 0
	return return_me
	#return sign(sprite.scale.x)
	
func set_facing(facing_degrees : float):
	#var facing_direction : Vector3 = Vector3.FORWARD.rotated(Vector3.UP,facing_radians)
	#print("facing_direction: ", facing_direction)
	#facing_direction.y = facing_radians
	model.global_rotation_degrees.y = facing_degrees
	pass



func lock_facing_direction(locked : bool):
	is_facing_locked = locked
	pass

static func is_movement_input_active():
	return Input.get_axis("Forward", "Backward") or Input.get_axis("Left", "Right")


#endregion

#region Stamina
func _handle_stamina(amount : int):
	stamina += amount
	stamina_reset.start()
	
	if(stamina <= max_stamina):
		return
	stamina_reset.stop()
	state_machine.transition_to(state_faint)
	#animator.play("Faint")
	#fainted = true
	faint_time.start()

func _reset_stamina():
	stamina = 0
#endregion

#region Flap
func can_flap() -> bool:
	return current_flaps < MAX_FLAPS

func reset_flaps():
	current_flaps = 0

func iterate_flaps():
	current_flaps += 1

func get_flap_velocity() -> float:
	return JUMP_VELOCITY * 0.75 #(float(MAX_FLAPS - current_flaps)/float(MAX_FLAPS)) #I could do a curve here, but I'm lazy and don't particularly want to do that so :skull_emoji:
#endregion

#region Dash
func can_dash() -> bool:
	return current_dashes < MAX_DASHES

func reset_dashes():
	current_dashes = 0

func iterate_dashes():
	current_dashes += 1
#endregion

#region Environment Detection

func get_near_bodies() -> Array[Node3D]:
	return near_area.get_overlapping_bodies()
	
func get_near_areas() -> Array[Area3D]:
	return near_area.get_overlapping_areas()

func get_looked_at_body() -> Object:
	return eyes_ray.get_collider()

func can_enter_drag_state() -> bool:
	return get_near_bodies().has(get_looked_at_body()) and get_looked_at_body() is Pushable

func eyes_see_object() -> bool:
	return eyes_ray.is_colliding()

func can_grab() -> bool:
	var eyes : bool = eyes_ray.is_colliding()
	var top_eyes : bool = not eyes_ray_top.is_colliding()
	var is_falling : bool = velocity.y <= 0
	var on_wall : bool = is_on_wall_only()
	#var in_fall_state : bool = current_state().get_name() == state_ledge_grab.get_name()
	var able_to_grab : bool = eyes and top_eyes and is_falling and on_wall #and not in_fall_state
	#print("current state: ", current_state().get_name())
	#print("eyes: ", eyes)
	#print("top_eyes: ", top_eyes)
	#print("is_falling: ", is_falling)
	#print("on_wall: ", on_wall)
	#print("in_fall_state: ", in_fall_state)
	#print("able_to_grab: ", able_to_grab)
	#print("______________")
	return able_to_grab

#endregion

func handle_damage(area : Area3D):
	#velocity += (((global_position - area.global_position).normalized() * 200 + (Vector2.UP * 20)) )
	state_machine._current_state.handle_damaged(area)

	#transition_to(player.state_damaged)
	pass
func current_state() -> StateAbstract:
	return state_machine._current_state

func current_state_name() -> String:
	return state_machine._current_state.get_name()
