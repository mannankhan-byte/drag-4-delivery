extends CanvasLayer

@export var player = CharacterBody2D
@onready var timer: Label = $HBoxContainer/Label

var time = 0

func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
		timer.text = GameManager.format_time(time)
