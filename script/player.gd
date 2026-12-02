extends CharacterBody2D

enum d_states {
	SCOUT,
	CARRY,
}
@export var state :d_states = d_states.CARRY
@export var crate: carryable
@onready var fan_1: CharacterBody2D = $fan1
@onready var fan_2: CharacterBody2D = $fan2
@onready var camera_2d: Camera2D = $Camera2D
@onready var rope_line: Line2D = $Line2D
@onready var marker_2d: Marker2D = $Marker2D
@onready var fan_face: AnimationPlayer = $FanFace
@onready var spriteLA: Sprite2D = $Lattach/Sprite2D
@onready var spriteRA: Sprite2D = $Rattach/Sprite2D
@onready var m_line: Line2D = $m_line
@onready var hook: RigidBody2D = $chains/Hook
@onready var hooker: PinJoint2D = $hooker
@onready var rsprite: Sprite2D = $attachR/rsprite
@onready var lsprite: Sprite2D = $attachL/lsprite
@onready var h_c: PinJoint2D = $joints/h_c
@onready var h_c2: PinJoint2D = $joints/h_c2
@onready var picker: Area2D = $picker
@onready var line_2d: Line2D = $Line2D
@onready var line_2d_2: Line2D = $Line2D2


var in_range = false
var target_obj : Node2D
var held_obj
var is_facing_right
var rope_length = 0
@export var rope_adjust = 2
@export var mouse_dir = get_global_mouse_position() - global_position
#@onready var crate: RigidBody2D = $crate
#var max_radius = 200

func _physics_process(delta: float) -> void:
	
	var vel = (get_global_mouse_position() - global_position) * Vector2(2.0,2.0)
	velocity = vel
	
	fanfacing(get_global_mouse_position().x)
	move_and_slide()
	pickup()
	


func _process(delta: float) -> void: 
	ropes()
	var target_offset := (mouse_dir * 0.25).limit_length(1000.0) + Vector2(0,170)
	camera_2d.offset = camera_2d.offset.lerp(target_offset, 8.0 * delta)
	#spriteLA.position.y = rope_length
	#spriteRA.position.y = rope_length
	m_line.points = [
		to_local(global_position),
		to_local(get_global_mouse_position()),
	]
	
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
	if in_range and Input.is_action_just_pressed("ui_accept"):
		target_obj.reparent(self)
		#var body_nodel = target_obj.get_node("StaticBody2D")
		#var body_noder = target_obj.get_node("StaticBody2D2")
		target_obj.picked()
		h_c.node_b = target_obj.get_path()
		#h_c2.node_b = body_noder.get_path()
		target_obj.global_position = picker.global_position
		state = d_states.CARRY
		#hooker.node_b = "crate"
		print("picked")
		
func _unhandled_input(event: InputEvent) -> void:
	#lsprite.position.y = rope_length
	#rsprite.position.y = rope_length
	if event.is_action_pressed("draw" ) and rope_length < 250:
		rope_length += rope_adjust
		#marker_2d.position.y += rope_adjust 
		if target_obj != null:
			target_obj.draw_hook(rope_adjust)
	if event.is_action_pressed("pull") and rope_length > -30:
		rope_length -= rope_adjust
		#marker_2d.position.y -= rope_adjust
		if target_obj != null:
			target_obj.pull_hook(rope_adjust)
	pass

func ropes():
	if target_obj != null and state == d_states.CARRY:
		var body_nodel = target_obj.get_node("markL")
		var body_noder = target_obj.get_node("markR")
		#var body_noder = target_obj.get_node("StaticBody2D2")
		var object_a: Node2D = hook
		var object_l: Node2D = body_nodel
		var object_r: Node2D = body_noder
		if object_a and object_r and object_l:
			# Convert global positions to local coordinates relative to the Line2D
			line_2d.points = [
				to_local(object_a.global_position),
				to_local(object_l.global_position)
			]
			line_2d_2.points = [
				to_local(object_a.global_position),
				to_local(object_r.global_position)
			]



#func _on_hook_body_entered(body: Node) -> void:
	#in_range = true
	#target_obj = body
	#print(target_obj)
#
#
#func _on_hook_body_exited(body: Node) -> void:
	#in_range = false
	#target_obj = null
	#print(target_obj)


func _on_picker_body_entered(body: Node2D) -> void:
	if state == d_states.SCOUT:
		in_range = true
		target_obj = body
		print(target_obj)


func _on_picker_body_exited(body: Node2D) -> void:
	if state == d_states.SCOUT:
		in_range = false
		target_obj = null
		print(target_obj)
