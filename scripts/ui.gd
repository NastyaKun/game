extends CanvasLayer

@onready var score_label = $ScoreLabel
@onready var health_label = $HealthLabel
@onready var game_over_screen = $GameOverScreen

var score: int = 0

func _ready():
	# Скрываем экран Game Over при старте
	game_over_screen.visible = false
	
	# Даём время на загрузку всех узлов
	await get_tree().process_frame
	
	# Ищем игрока
	var player = get_tree().get_first_node_in_group("player")
	if player:
		print("UI: Player found!")
		player.health_changed.connect(_on_health_changed)
		player.player_died.connect(_on_player_died)
	else:
		print("UI: Player NOT found! Check group 'player'")
	
	# Подключаем врагов
	_connect_all_enemies()
	
	# Кнопка рестарта
	var restart_button = $GameOverScreen/RestartButton
	if restart_button:
		restart_button.pressed.connect(_on_restart_pressed)
	
	print("UI ready!")

# Эта функция ищет всех врагов на сцене
func _connect_all_enemies():
	var enemies = get_tree().get_nodes_in_group("enemies")
	print("UI: Found ", enemies.size(), " enemies")
	
	for enemy in enemies:
		if enemy.has_signal("enemy_destroyed"):
			if not enemy.enemy_destroyed.is_connected(_on_enemy_destroyed):
				enemy.enemy_destroyed.connect(_on_enemy_destroyed)
				print("UI: Connected to enemy: ", enemy.name)

# Когда враг уничтожен
func _on_enemy_destroyed():
	score += 1
	score_label.text = "Score: " + str(score)
	print("UI: Score = ", score)

# Когда здоровье игрока изменилось
func _on_health_changed(new_health):
	var hearts = ""
	for i in range(new_health):
		hearts += "❤️ "
	health_label.text = hearts
	
	if new_health == 0:
		health_label.text = "💀 💀 💀"
	
	print("UI: Health = ", new_health)

# Когда игрок умер
func _on_player_died():
	print("UI: Player died, showing Game Over screen")
	game_over_screen.visible = true

# Кнопка рестарта
func _on_restart_pressed():
	print("UI: Restart button pressed")
	get_tree().reload_current_scene()
