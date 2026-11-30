extends Node



var deaths = 0
var time = 0
var is_running := true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.

func _process(delta: float) -> void:
	if is_running:
		time += delta
		
func format_time(time_f: float) -> String:
	var minutes := int(time / 60)
	var seconds := int(time) % 60
	var milliseconds := int(fmod(time, 1.0) * 1000)
	return "%02d:%02d.%03d" % [minutes, seconds, milliseconds]
