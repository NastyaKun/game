extends Area2D

@export var speed: float = 500.0

func _ready():
	body_entered.connect(_on_body_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)

func _process(delta):
	position.y -= speed * delta

func _on_body_entered(body):
	if body.is_in_group("enemies"):
		print("Попали во врага из группы!")
		body.take_damage(1)
		queue_free()
	elif body.name != "Player":
		queue_free()
