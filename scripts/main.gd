extends Node2D

@export var player_scene: PackedScene
@export var enemy_scene: PackedScene  # Шаблон врага

@export var spawn_delay: float = 1.5  # Задержка между появлениями врагов
@export var enemy_speed: float = 100.0  # Скорость врагов

var spawn_timer: float = 0.0

func _ready():
	print("Main ready")
	if not has_node("Player"):
		spawn_player()

func _process(delta):
	# Таймер для спавна врагов
	spawn_timer += delta
	if spawn_timer >= spawn_delay:
		spawn_timer = 0.0
		spawn_enemy()

func spawn_player():
	if not player_scene:
		print("ERROR: player_scene not assigned!")
		return
	
	var player = player_scene.instantiate()
	player.position = Vector2(576, 600)
	add_child(player)
	player.add_to_group("player")
	print("Player spawned")

func spawn_enemy():
	if not enemy_scene:
		print("ERROR: enemy_scene not assigned!")
		return
	
	var enemy = enemy_scene.instantiate()
	
	# Случайная позиция по X (ширина экрана)
	var screen_width = get_viewport_rect().size.x
	var random_x = randf_range(-500, screen_width - 500)
	enemy.position = Vector2(random_x, -360)  # Появляется сверху за экраном
	
	# Передаём скорость врагу (если нужно)
	if enemy.has_method("set_speed"):
		enemy.set_speed(enemy_speed)
	
	add_child(enemy)
	enemy.add_to_group("enemies")
	print("Enemy spawned at: ", enemy.position)
