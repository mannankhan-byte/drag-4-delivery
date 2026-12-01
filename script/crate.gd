extends carryable

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var attach_l: Marker2D = $AttachL
@onready var attach_r: Marker2D = $AttachR
@onready var hook_point: Marker2D = $HookPoint
@export var max_draw: float = 100.0

var rope_offset: float = 0.0

func get_hook_offset() -> Vector2:
	if hook_point != null:
		return hook_point.position
	return Vector2(0, -22)

func is_picked(hook_node: Node2D = null) -> void:
	super.is_picked(hook_node)

func is_dropped() -> void:
	super.is_dropped()
	reset_rope_offset()

func pull_hook(offset: float) -> bool:
	var col := KinematicCollision2D.new()
	if test_move(global_transform, Vector2(0, -offset), col, 0.02):
		if col.get_normal().y > 0.3:
			return false
	_apply_rope_offset(-offset)
	return true

func draw_hook(offset: float) -> bool:
	var col := KinematicCollision2D.new()
	if test_move(global_transform, Vector2(0, offset), col, 0.02):
		if col.get_normal().y < -0.3:
			return false
	_apply_rope_offset(offset)
	return true

func _apply_rope_offset(delta_y: float) -> void:
	rope_offset += delta_y
	sprite.position.y += delta_y
	collision.position.y += delta_y
	attach_l.position.y += delta_y
	attach_r.position.y += delta_y

func reset_rope_offset() -> void:
	if is_zero_approx(rope_offset):
		rope_offset = 0.0
		return
	var offset_vec := Vector2(0, rope_offset)
	var target_transform := global_transform
	target_transform.origin += offset_vec
	PhysicsServer2D.body_set_state(get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, target_transform)
	global_position += offset_vec
	sprite.position.y -= rope_offset
	collision.position.y -= rope_offset
	attach_l.position.y -= rope_offset
	attach_r.position.y -= rope_offset
	rope_offset = 0.0
