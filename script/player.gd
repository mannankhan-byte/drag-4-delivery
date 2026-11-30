extends CharacterBody2D

enum d_states {
	SCOUT,
	CARRY,
}

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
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


var in_range = false
var target_obj : Node2D
var rope_length = 0
var is_facing_right: bool = true
@export var rope_adjust = 2
@export var mouse_dir = get_global_mouse_position() - global_position
#@onready var crate: RigidBody2D = $crate
#var max_radius = 200

func _physics_process(delta: float) -> void:
	
	var vel = (get_global_mouse_position() - global_position) * Vector2(2.0,2.0)
	velocity = vel
	
	fanfacing(get_global_mouse_position().x)
	move_and_slide()
	#pickup()
	

func _unhandled_input(event: InputEvent) -> void:
	lsprite.position.y = rope_length
	rsprite.position.y = rope_length
	if event.is_action_pressed("draw" ) and rope_length < 250:
		rope_length += rope_adjust
		#marker_2d.position.y += rope_adjust 
		crate.draw_hook(rope_adjust)
	if event.is_action_pressed("pull") and rope_length > -30:
		rope_length -= rope_adjust
		#marker_2d.position.y -= rope_adjust 
		crate.pull_hook(rope_adjust)

func _process(delta: float) -> void: 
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
		fan_face.play("fanb_reset", 0.1)
		fan_face.queue("fan_f")
	elif mouse_x < global_position.x and is_facing_right:
		is_facing_right = false
		fan_face.clear_queue()
		fan_face.play("fanf_reset", 0.1)
		fan_face.queue("fans_b")
	

#func pickup():
	#if in_range and Input.is_action_just_pressed("ui_accept"):
		#target_obj.reparent(hook)
		#target_obj.position = hook.position
		#hooker.node_b = "crate"
		#print(target_obj)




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
