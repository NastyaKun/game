extends CharacterBody2D

signal health_changed(new_health)
signal player_died

@export var speed: float = 400.0
@export var acceleration: float = 20.0
@export var max_health: int = 3

# НОВЫЕ ПЕРЕМЕННЫЕ ДЛЯ СТРЕЛЬБЫ
@export var bullet_scene: PackedScene
@export var fire_rate: float = 0.3  # Секунд между выстрелами
var can_shoot: bool = true

var health: int
var invincible: bool = false
var flash_duration: float = 0.2

func _ready():
	health = max_health
	health_changed.emit(health)
	print("Player ready, health = ", health)

func _process(delta):
	# ДВИЖЕНИЕ
	var direction = Input.get_axis("left", "right")
	var target_velocity = direction * speed
	velocity.x = move_toward(velocity.x, target_velocity, acceleration)
	move_and_slide()
	
	# Границы экрана
	var viewport_size = get_viewport_rect().size
	var sprite = $Sprite2D
	if sprite and sprite.texture:
		var sprite_size = sprite.texture.get_size() * sprite.scale
		position.x = clamp(position.x, sprite_size.x/2, viewport_size.x - sprite_size.x/2)
		position.y = clamp(position.y, sprite_size.y/2, viewport_size.y - sprite_size.y/2)
	
	# СТРЕЛЬБА (НОВОЕ)
	if Input.is_action_pressed("shoot") and can_shoot:
		shoot()
		can_shoot = false
		await get_tree().create_timer(fire_rate).timeout
		can_shoot = true

func shoot():
	if bullet_scene:
		var bullet = bullet_scene.instantiate()
		bullet.global_position = global_position + Vector2(-525, -425)
		get_parent().add_child(bullet)
func take_damage(amount: int = 1):
	if invincible:
		return
	
	health -= amount
	if health < 0:
		health = 0
	
	health_changed.emit(health)
	print("Player took damage, health = ", health)
	
	if health <= 0:
		die()
	 #else:
		 #_flash_effect()

func _flash_effect():
	invincible = true
	var sprite = $Sprite2D 
	var original_modulate = sprite.modulate
	sprite.modulate = Color(1, 0.5, 0.5)
	await get_tree().create_timer(flash_duration).timeout
	sprite.modulate = original_modulate
	await get_tree().create_timer(flash_duration).timeout
	invincible = false

func die():
	print("Player died!")
	player_died.emit()
	call_deferred("queue_free")
