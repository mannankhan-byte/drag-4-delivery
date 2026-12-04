extends CharacterBody2D

@onready var fan_1: CharacterBody2D = $fan1
@onready var fan_2: CharacterBody2D = $fan2
@onready var camera_2d: Camera2D = $Camera2D
@onready var fan_face: AnimationPlayer = $FanFace
@onready var m_line: Line2D = $m_line
@onready var hook: RigidBody2D = $chains/Hook
@onready var h_c: PinJoint2D = $joints/h_c
@onready var rope_l: Line2D = $ropeL
@onready var rope_r: Line2D = $ropeR


enum d_states {
	SCOUT,
	CARRY,
}
@export var state :d_states = d_states.CARRY
@export var rope_adjust = 2

var mouse_dir = get_global_mouse_position() - global_position
var in_range = false
var target_obj : Node2D
var is_facing_right
var rope_length = 0

func _physics_process(delta: float) -> void:
	var vel = (get_global_mouse_position() - global_position) * Vector2(2.0,2.0)
	velocity = vel
	move_and_slide()
	pickup()
	dropobj()


func _process(delta: float) -> void:
	
	var target_offset := (mouse_dir * 0.25).limit_length(1000.0) + Vector2(0,170)
	camera_2d.offset = camera_2d.offset.lerp(target_offset, 8.0 * delta)
	m_line.points = [
		to_local(global_position),
		to_local(get_global_mouse_position()),
	]
	fanfacing(get_global_mouse_position().x)
	ropes()

#work in progress:
func fanfacing(mouse_x: float) -> void:
	if mouse_x > global_position.x and not is_facing_right:
		is_facing_right = true
		fan_face.clear_queue()
		fan_face.queue("fan_f")
		fan_face.queue("fan_f")
		fan_face.play("fanb_reset", 0.1)
	elif mouse_x < global_position.x and is_facing_right:
		is_facing_right = false
		fan_face.clear_queue()
		fan_face.play("fanf_reset", 0.1)
		fan_face.queue("fans_b")
	

func pickup():
	if target_obj != null and state == d_states.SCOUT:
		var body_node = target_obj.get_node("anchor")
		if in_range and Input.is_action_just_pressed("picks"):
			target_obj.reparent(self)
			target_obj.picked()
			h_c.node_b = target_obj.get_path()
			body_node.global_position = hook.global_position
			state = d_states.CARRY
			print("PICKED")

func dropobj():
	if target_obj != null and state == d_states.CARRY:
		var body_node = target_obj.get_node_or_null("anchor")
		var stretch = global_position.distance_to(body_node.global_position)
		if Input.is_action_just_pressed("drops") or  stretch > 600:
			h_c.node_b = NodePath("")
			target_obj.droped()
			target_obj.reparent(get_tree().current_scene)#reparents to world
			state = d_states.SCOUT
			rope_l.clear_points()
			rope_r.clear_points()
			target_obj = null
			in_range = false
			print("DROPED")

func _unhandled_input(event: InputEvent) -> void:
	#drawing the rope down
	if event.is_action_pressed("draw" ) and rope_length < 250:
		rope_length += rope_adjust
		if target_obj != null:
			target_obj.draw_hook(rope_adjust)
	#pulling the rope up
	if event.is_action_pressed("pull") and rope_length > -30:
		rope_length -= rope_adjust
		if target_obj != null:
			target_obj.pull_hook(rope_adjust)

func ropes():
	#checks for  marker2ds in target_obj
	if target_obj != null and state == d_states.CARRY:
		# line2d variables
		var body_nodel = target_obj.get_node("markL")
		var body_noder = target_obj.get_node("markR")
		var object_a: Node2D = hook
		var object_l: Node2D = body_nodel
		var object_r: Node2D = body_noder
		if object_a and object_r and object_l:
			# Convert global positions to local coordinates relative to the Line2D
			rope_l.points = [
				to_local(object_a.global_position),
				to_local(object_l.global_position)
			]
			rope_r.points = [
				to_local(object_a.global_position),
				to_local(object_r.global_position)
			]

func _on_hook_body_entered(body: Node) -> void:
	if state == d_states.SCOUT:
		in_range = true
		target_obj = body
		print("inRange")


func _on_hook_body_exited(body: Node) -> void:
	if state == d_states.SCOUT:
		in_range = false
		target_obj = null
		print("!Range")


func _on_area_2d_body_entered(body: Killer) -> void:
	get_tree().reload_current_scene()
