@tool
class_name FollowCamera
extends Camera3D

@export_group("Follow")
@export var target: Node3D
@export var offset: Vector3
@export var follow_damping: float = 7.0
@export var rotation_damping: float = 5.0

var _height: float
var _distance: float
var _target_position: Vector3

@export_group("Look")
@export_range(-1.0, 1.0, 0.01) var vertical_axis: float = 0.0
@export_range(-1.0, 1.0, 0.01) var horizontal_axis: float = 0.0
@export var top_height: float = 8.0
@export var top_radius: float = 4.0
@export var middle_height: float = 3.0
@export var middle_radius: float = 7.0
@export var bottom_height: float = -1.0
@export var bottom_radius: float = 5.0
@export var do_return : bool = true
@export var return_delay: float = 3.0
@export var return_speed: float = 3.0

var _initial_vertical_axis: float
var _horizontal_angle: float = 0.0
var _initial_horizontal_angle: float = 0.0
var _idle_time: float = 0.0

@export_group("Collision")
@export var enable_collision: bool = true
@export var camera_radius: float = 0.35
@export_flags_3d_physics var collision_mask: int = 1

@export_group("Input")
@export var use_mouse: bool = true :
	set(value):
		use_mouse = value
		invert_y = value
		if use_mouse:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		else:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			

@export_range(0.0001, 0.01, 0.0001) var mouse_sensitivity_y: float = 0.001
@export_range(0.0001, 0.01, 0.0001) var mouse_sensitivity_x: float = 0.001
@export var use_gamepad: bool = true
@export_range(0.01, 10.0, 0.01) var gamepad_sensitivity_y: float = 3.0
@export_range(0.01, 10.0, 0.01) var gamepad_sensitivity_x: float = 3.0
@export var invert_y: bool

@export_group("Debug")
@export var show_debug: bool:
	set(value):
		show_debug = value
		if not is_inside_tree():
			_debug_setup_pending = value
			return
		if value:
			_setup_debug()
		else:
			_cleanup_debug()

var _dbg_mesh: ImmediateMesh
var _dbg_inst: MeshInstance3D
var _debug_setup_pending := false

func _ready() -> void:
	_initial_vertical_axis = vertical_axis
	_initial_horizontal_angle = deg_to_rad(horizontal_axis)

	if not Engine.is_editor_hint():
		if use_mouse:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		if show_debug:
			_setup_debug()
func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	
	_set_height_offset()
	_get_target_position()
	_translate(delta)

	if Engine.is_editor_hint():
		_draw_debug()

#region Follow
func _set_height_offset() -> void:
	var t: float = clampf(vertical_axis, -1.0, 1.0)
	var t2: float = t * t

	var h_linear: float = (top_height - bottom_height) * 0.5
	var h_curvature: float = (top_height - 2.0 * middle_height + bottom_height) * 0.5
	_height = middle_height + (h_linear * t) + (h_curvature * t2)

	var r_linear: float = (top_radius - bottom_radius) * 0.5
	var r_curvature: float = (top_radius - 2.0 * middle_radius + bottom_radius) * 0.5
	_distance = middle_radius + (r_linear * t) + (r_curvature * t2)

func _get_target_position() -> void:
	var target_forward: Vector3 = -target.global_transform.basis.z
	target_forward.y = 0.0
	target_forward = target_forward.normalized()
	var target_pos := target.global_position + offset

	var orbit_direction := target_forward.rotated(Vector3.UP, _horizontal_angle)

	if not Engine.is_editor_hint() and Input.is_action_pressed("look_back"):
		orbit_direction = -target_forward
		_target_position = target_pos \
			- orbit_direction * top_radius \
			+ Vector3.UP * top_height
	else:
		_target_position = target_pos \
			- orbit_direction * _distance \
			+ Vector3.UP * _height

func _translate(delta: float) -> void:
	var target_pos := target.global_position + offset
	var safe_target_position: Vector3 = _resolve_camera_collision(target_pos, _target_position)
	global_position = global_position.lerp(safe_target_position, follow_damping * delta)
	
	var look_target: Vector3 = target_pos
	var desired_rot: Transform3D = global_transform.looking_at(look_target, Vector3.UP)
	global_transform.basis = global_transform.basis.slerp(desired_rot.basis, rotation_damping * delta)

func _resolve_camera_collision(from_pos: Vector3, to_pos: Vector3) -> Vector3:
	if not enable_collision:
		return to_pos
		
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var shape := SphereShape3D.new()
	shape.radius = camera_radius
	
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.collision_mask = collision_mask
	if is_instance_valid(target):
		if target is CollisionObject3D:
			query.exclude = [target.get_rid()]
		else:
			var col_parents := target.find_children("*", "CollisionObject3D")
			var rids := []
			for c in col_parents:
				rids.append(c.get_rid())
			query.exclude = rids
			
	query.transform = Transform3D(Basis(), from_pos)
	query.motion = to_pos - from_pos
	
	var hit: PackedFloat32Array = space_state.cast_motion(query)
	
	if hit.size() > 0:
		var safe_fraction: float = hit[0]
		var collision_pos: Vector3 = from_pos + (to_pos - from_pos) * safe_fraction
		return collision_pos
		
	return to_pos
#endregion

#region Input
func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	
	if use_mouse:
		if event.is_action_pressed("ui_cancel"):
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			else:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	if use_mouse and event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var r: Vector2 = event.relative
		var sign_y: float = 1.0 if invert_y else -1.0

		_horizontal_angle -= r.x * mouse_sensitivity_x
		vertical_axis = clampf(
			vertical_axis + r.y * mouse_sensitivity_y * sign_y,
			-1.0,
			1.0
		)
		_idle_time = 0.0

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
		
	var has_gamepad_input := false
	
	if use_gamepad:
		var joy_y: float = Input.get_axis("look_down", "look_up")
		var joy_x: float = Input.get_axis("look_left", "look_right")
		var sign_y: float = 1.0 if invert_y else -1.0
		
		if absf(joy_y) > 0.15:
			vertical_axis = clampf(
				vertical_axis + joy_y * gamepad_sensitivity_y * delta * sign_y,
				-1.0,
				1.0
			)
			has_gamepad_input = true
			
		if absf(joy_x) > 0.15:
			_horizontal_angle -= joy_x * gamepad_sensitivity_x * delta
			has_gamepad_input = true
			
	if has_gamepad_input:
		_idle_time = 0.0
	else:
		_idle_time += delta
		
	if do_return and _idle_time >= return_delay:
		vertical_axis = lerpf(
			vertical_axis,
			_initial_vertical_axis,
			return_speed * delta
		)
		_horizontal_angle = lerpf(
			_horizontal_angle,
			_initial_horizontal_angle,
			return_speed * delta
		)
#endregion


#region Debug
func _setup_debug() -> void:
	if not Engine.is_editor_hint():
		return
		
	if not is_inside_tree():
		_debug_setup_pending = true
		if not tree_entered.is_connected(_on_debug_tree_entered):
			tree_entered.connect(_on_debug_tree_entered, CONNECT_ONE_SHOT)
		return

	_debug_setup_pending = false

	var tree := get_tree()
	if tree == null or tree.root == null:
		return
		
	if is_instance_valid(_dbg_inst) and _dbg_inst.get_parent() == tree.root:
		return
		
	if is_instance_valid(_dbg_inst):
		_dbg_inst.queue_free()
		
	var old := tree.root.get_node_or_null("_TPCDebug")
	if old:
		old.queue_free()

	_dbg_mesh = ImmediateMesh.new()
	_dbg_inst = MeshInstance3D.new()
	_dbg_inst.name = "_TPCDebug"
	_dbg_inst.mesh = _dbg_mesh
	_dbg_inst.top_level = true
	_dbg_inst.extra_cull_margin = 16384.0
	_dbg_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.no_depth_test = true
	m.render_priority = 100
	_dbg_inst.material_override = m

	tree.root.add_child(_dbg_inst, false)

func _draw_debug() -> void:
	if _dbg_mesh == null or target == null:
		return
		
	var target_pos := target.global_position + offset

	_dbg_mesh.clear_surfaces()
	_dbg_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	_line(global_position, target_pos, Color.BLUE)
	_circle(target_pos + (Vector3.UP * top_height), top_radius, Color.GREEN)
	_circle(target_pos + (Vector3.UP * middle_height), middle_radius, Color.GREEN)
	_circle(target_pos + (Vector3.UP * bottom_height), bottom_radius, Color.GREEN)
	var prev := Vector3.ZERO
	const STEPS := 24
	for i in STEPS + 1:
		var p := _rig_point(float(i) / STEPS)
		var pt := target_pos + Vector3(0, p.y, p.x)
		if i > 0:
			_line(prev, pt, Color.GREEN)
		prev = pt
	if is_instance_valid(target):
		_sphere(target_pos, camera_radius, Color.RED)
	_dbg_mesh.surface_end()

func _line(a: Vector3, b: Vector3, c: Color) -> void:
	_dbg_mesh.surface_set_color(c)
	_dbg_mesh.surface_add_vertex(a)
	_dbg_mesh.surface_set_color(c)
	_dbg_mesh.surface_add_vertex(b)

func _circle(center: Vector3, r: float, c: Color, n := 32) -> void:
	for i in n:
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		_line(center + Vector3(sin(a0), 0, cos(a0)) * r, center + Vector3(sin(a1), 0, cos(a1)) * r, c)

func _sphere(center: Vector3, r: float, c: Color, n := 16) -> void:
	for i in n:
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		var s0 := sin(a0) * r
		var c0 := cos(a0) * r
		var s1 := sin(a1) * r
		var c1 := cos(a1) * r
		_line(center + Vector3(s0, c0, 0), center + Vector3(s1, c1, 0), c)
		_line(center + Vector3(s0, 0, c0), center + Vector3(s1, 0, c1), c)
		_line(center + Vector3(0, s0, c0), center + Vector3(0, s1, c1), c)

func _rig_point(t: float) -> Vector2:
	var b := Vector2(bottom_radius, bottom_height)
	var m := Vector2(middle_radius, middle_height)
	var tp := Vector2(top_radius, top_height)
	var c := 2.0 * m - 0.5 * (b + tp)
	var u := 1.0 - t
	return u * u * b + 2.0 * u * t * c + t * t * tp

func _on_debug_tree_entered() -> void:
	if _debug_setup_pending and show_debug:
		_setup_debug()

func _cleanup_debug() -> void:
	_debug_setup_pending = false
	
	if is_instance_valid(_dbg_inst):
		_dbg_inst.queue_free()
		
	_dbg_inst = null
	_dbg_mesh = null

func _exit_tree() -> void:
	_cleanup_debug()

#endregion

#region Private Additional Funcs
func _reset_facing():
	vertical_axis = lerpf(
			vertical_axis,
			_initial_vertical_axis,
			1
		)
	_horizontal_angle = lerpf(
		_horizontal_angle,
		_initial_horizontal_angle,
		1
	)
	pass
#endregion

#region Public Funcs
func reset(resetter : Node3D):
	_initial_horizontal_angle = resetter.rotation.y
	var tween : Tween = create_tween()
	tween.tween_callback(_reset_facing)
	pass

#endregion
