extends RigidBody2D
class_name Carryable

enum states{
	HELD,
	FREE
}
var current_state: states

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func picked():
	current_state = states.HELD
	
func droped():
	current_state = states.FREE
