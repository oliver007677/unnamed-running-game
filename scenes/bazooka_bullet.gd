extends CharacterBody2D

const SPEED = 300

var direction: Vector2 = Vector2.RIGHT

func _physics_process(delta: float) -> void:
	velocity = direction * SPEED
	move_and_slide()

func _on_area_destruccion_body_entered(body: Node2D) -> void:
	#print(body)
	if body.name.contains("TileMapLayer"):
		queue_free()
