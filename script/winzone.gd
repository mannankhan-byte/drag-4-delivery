extends Area2D

@onready var label: Label = $Label
@onready var label_2: Label = $Label2
var time = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	label.visible = true
	label_2.text += str(GameManager.format_time(time))
	pass # Replace with function body.
