extends Area2D

signal enemy_destroyed

var speed: float = 100.0

func _ready():
	body_entered.connect(_on_body_entered)

func _process(delta):
	position.y += speed * delta
	
	if position.y > get_viewport_rect().size.y + 100:
		queue_free()

func _on_body_entered(body):
	if body.has_method("take_damage"):
		body.take_damage(1)
		
		var sound = get_tree().get_first_node_in_group("collision_sound")
		if sound:
			sound.play()
		
		enemy_destroyed.emit()
		queue_free()

# ДОБАВЬТЕ ЭТОТ МЕТОД
func take_damage(amount: int = 1):
	print("Враг получил урон!")  # Для проверки
	enemy_destroyed.emit()
	queue_free()
