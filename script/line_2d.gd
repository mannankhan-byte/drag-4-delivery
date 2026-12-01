extends Line2D

@export var object_a: Node2D
@export var object_b: Node2D 

func _process(_delta: float) -> void:
	if object_a and object_b:
		# Convert global positions to local coordinates relative to the Line2D
		points = [
			to_local(object_a.global_position),
			to_local(object_b.global_position)
		]
