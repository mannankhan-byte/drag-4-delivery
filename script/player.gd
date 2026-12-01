extends CharacterBody2D

enum d_states {
	SCOUT,
	CARRY,
}

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

@export var state: d_states = d_states.SCOUT
@export var crate: carryable
@export var rope_adjust: float = 2.0

@onready var fan_1: CharacterBody2D = $fans/fan1
@onready var fan_2: CharacterBody2D = $fans/fan2
@onready var camera_2d: Camera2D = $Camera2D
@onready var line_left: Line2D = $Line2D
@onready var line_right: Line2D = $Line2D2
@onready var fan_face: AnimationPlayer = $FanFace
@onready var m_line: Line2D = $m_line
@onready var hook: RigidBody2D = $chains/Hook
@onready var hook_joint: PinJoint2D = $chains/Hook/HookJoint
@onready var pickup_area: Area2D = $chains/Hook/PickupArea

var in_range: bool = false
var target_obj: carryable = null
var held_obj: carryable = null
var nearby_objects: Array[carryable] = []
var rope_length: float = 0.0
var is_facing_right: bool = true

func _ready() -> void:
	_update_sling_lines(null)
	if crate != null and held_obj == null:
		_attach_carryable(crate)

func _physics_process(_delta: float) -> void:
	var vel := (get_global_mouse_position() - global_position) * Vector2(2.0, 2.0)
	velocity = vel

	fanfacing(get_global_mouse_position().x)
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		if held_obj == null:
			pickup()
		else:
			drop()

	if event.is_action_pressed("draw") and rope_length < 250.0:
		if is_instance_valid(held_obj) and held_obj.has_method("draw_hook"):
			if held_obj.draw_hook(rope_adjust):
				rope_length += rope_adjust

	if event.is_action_pressed("pull") and rope_length > -30.0:
		if is_instance_valid(held_obj) and held_obj.has_method("pull_hook"):
			if held_obj.pull_hook(rope_adjust):
				rope_length -= rope_adjust

func _process(delta: float) -> void:
	var mouse_dir := get_global_mouse_position() - global_position
	var target_offset := (mouse_dir * 0.25).limit_length(1000.0) + Vector2(0, 170)
	camera_2d.offset = camera_2d.offset.lerp(target_offset, 8.0 * delta)

	m_line.points = [
		to_local(global_position),
		to_local(get_global_mouse_position()),
	]

func fanfacing(mouse_x: float) -> void:
	if mouse_x > global_position.x and not is_facing_right:
		is_facing_right = true
		fan_face.clear_queue()
		fan_face.play("fanb_reset", 0.1)
		fan_face.queue("fan_f")
	elif mouse_x < global_position.x and is_facing_right:
		is_facing_right = false
		fan_face.clear_queue()
		fan_face.play("fanf_reset", 0.1)
		fan_face.queue("fans_b")

func pickup() -> void:
	if is_instance_valid(held_obj):
		return
	var candidate := _get_pickup_candidate()
	if candidate == null:
		return
	_attach_carryable(candidate)

func drop() -> void:
	hook_joint.node_b = NodePath("")
	if is_instance_valid(held_obj):
		_set_chain_collision_exception(held_obj, false)
		held_obj.sleeping = false
		held_obj.is_dropped()
	held_obj = null
	crate = null
	state = d_states.SCOUT
	rope_length = 0.0
	_update_sling_lines(null)
	_refresh_target_obj()

func _attach_carryable(obj: carryable) -> void:
	held_obj = obj
	crate = obj
	obj.sleeping = false
	_set_chain_collision_exception(obj, true)

	var hook_offset := Vector2(0, -22)
	if obj.has_method("get_hook_offset"):
		hook_offset = obj.get_hook_offset()

	var desired_pos := hook.global_position - hook_offset
	var delta_pos := desired_pos - obj.global_position
	if not obj.test_move(obj.global_transform, delta_pos):
		_set_body_position(obj, desired_pos)
	else:
		if not is_zero_approx(delta_pos.x) and not obj.test_move(obj.global_transform, Vector2(delta_pos.x, 0.0)):
			_set_body_position(obj, obj.global_position + Vector2(delta_pos.x, 0.0))
		if delta_pos.y < 0.0 and not obj.test_move(obj.global_transform, Vector2(0.0, delta_pos.y)):
			_set_body_position(obj, obj.global_position + Vector2(0.0, delta_pos.y))
		_set_body_position(hook, obj.global_position + hook_offset)

	PhysicsServer2D.body_set_state(obj.get_rid(), PhysicsServer2D.BODY_STATE_LINEAR_VELOCITY, Vector2.ZERO)
	PhysicsServer2D.body_set_state(hook.get_rid(), PhysicsServer2D.BODY_STATE_LINEAR_VELOCITY, Vector2.ZERO)
	obj.linear_velocity = Vector2.ZERO
	hook.linear_velocity = Vector2.ZERO

	hook_joint.position = Vector2.ZERO
	hook_joint.node_a = hook_joint.get_path_to(hook)
	hook_joint.node_b = hook_joint.get_path_to(obj)

	obj.is_picked(hook)
	state = d_states.CARRY
	rope_length = 0.0
	_update_sling_lines(obj)
	_refresh_target_obj()

func _set_body_position(body: RigidBody2D, pos: Vector2) -> void:
	var xf := body.global_transform
	xf.origin = pos
	PhysicsServer2D.body_set_state(body.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, xf)
	body.global_position = pos

func _set_chain_collision_exception(obj: PhysicsBody2D, exempt: bool) -> void:
	for child in $chains.get_children():
		if child is PhysicsBody2D:
			if exempt:
				obj.add_collision_exception_with(child)
			else:
				obj.remove_collision_exception_with(child)

func _update_sling_lines(obj: carryable) -> void:
	if is_instance_valid(obj):
		line_left.object_a = hook
		line_right.object_a = hook
		var left_pt := obj.get("attach_l") as Node2D
		var right_pt := obj.get("attach_r") as Node2D
		line_left.object_b = left_pt if left_pt != null else obj
		line_right.object_b = right_pt if right_pt != null else obj
	else:
		line_left.object_b = null
		line_right.object_b = null

func _get_pickup_candidate() -> carryable:
	_refresh_target_obj()
	if is_instance_valid(target_obj):
		return target_obj
	for body in pickup_area.get_overlapping_bodies():
		if body is carryable and body.current_state == carryable.states.FREE:
			return body
	return null

func _refresh_target_obj() -> void:
	var best: carryable = null
	var best_dist := INF
	var valid_list: Array[carryable] = []
	for obj in nearby_objects:
		if is_instance_valid(obj):
			valid_list.append(obj)
			if obj.current_state == carryable.states.FREE:
				var d := hook.global_position.distance_squared_to(obj.global_position)
				if d < best_dist:
					best_dist = d
					best = obj
	nearby_objects = valid_list
	target_obj = best
	in_range = target_obj != null

func _on_hook_body_entered(body: Node) -> void:
	if body is carryable and not nearby_objects.has(body):
		nearby_objects.append(body)
		_refresh_target_obj()

func _on_hook_body_exited(body: Node) -> void:
	if body is carryable:
		nearby_objects.erase(body)
		_refresh_target_obj()
