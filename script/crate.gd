extends carryable

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
@export var max_draw: float = 100.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
		pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func pull_hook(offset):
		sprite.position.y -= offset
		collision.position.y -= offset

func draw_hook(offset):
	sprite.position.y += offset
	collision.position.y += offset

func picked():
	#freeze = true
	pass




#func _on_hurtbox_body_entered(body: Node2D) -> void:
	#get_tree().reload_current_scene()
