extends Line2D

@export var object_a: Node2D
@export var object_b: Node2D

func _ready() -> void:
	_update_points()

func _process(_delta: float) -> void:
	_update_points()

func _update_points() -> void:
	if is_instance_valid(object_a) and is_instance_valid(object_b):
		visible = true
		# Convert global positions to local coordinates relative to the Line2D
		points = [
			to_local(object_a.global_position),
			to_local(object_b.global_position)
		]
	else:
		visible = false
		clear_points()
