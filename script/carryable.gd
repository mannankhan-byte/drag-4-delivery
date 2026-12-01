extends RigidBody2D
class_name carryable

enum states {
	HELD,
	FREE
}

var current_state: states = states.FREE

func is_picked(_hook_node: Node2D = null) -> void:
	current_state = states.HELD

func is_dropped() -> void:
	current_state = states.FREE

func get_hook_offset() -> Vector2:
	return Vector2(0, -20)
