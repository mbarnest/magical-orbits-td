## Class EnemySpawner. Spawns the waves in que WaveLoader
class_name EnemySpawner extends Marker2D

const SFX_WAVE = preload("res://assets/sfx/Retro_8bit_8bitCoin_010.mp3")

## Custom wave sequence to create test waves with the inspector. If empty uses the WaveLoader data
@export var waves: Array[WaveData] = []
#@export var initial_delay: float = 0.1

@onready var ground: TileMapLayer = $"../Map/Ground"
@onready var enemies: Node2D = $"../Enemies"
#@onready var lbl_wave = $"../HUD/PanelContainer/HBoxContainer/LblWave"
@onready var timer = $Timer


func _ready() -> void:
	if waves.is_empty():
		waves = WaveLoader.create_waves()
	
	start_waves()

## Spawns all the waves and ends the game when the final wave ends
func start_waves() -> void:
	for i: int in waves.size():
		AudioManager.play_sfx(SFX_WAVE)
		GameManager.wave = i + 1
		GameManager.wave_total = waves.size()
		SignalManager.hud_update.emit()
		
		await wait(waves[i].initial_delay)
		
		for group: SpawnGroup in waves[i].groups:
			for j: int in group.count:
				#spawn(group.enemy_scene, waves[i].hp_multiplier)
				spawn(group.enemy_scene)
				await wait(group.interval)
				
		#if i < waves.size() - 1:
			#await wait(waves[i].delay_after_wave)
			
		# Wait until all the enemies reach the town or are captured
		while get_tree().get_node_count_in_group("enemies") > 0:
			await wait(0.2)
	
	await wait(2.0)
	GameManager.game_over()


## Instantiates an enemy at a random y coordinate
func spawn(scene: PackedScene) -> void:
	var enemy: Enemy = scene.instantiate() as Enemy
	var row: int = randi_range(FlowField.AREA.position.y, FlowField.AREA.end.y - 1)
	var row_y: float = ground.to_global(ground.map_to_local(Vector2i(0, row))).y
	enemy.global_position = Vector2(global_position.x, row_y)
	enemies.add_child(enemy)


## Pauses the spawner with a child timer node
func wait(seconds: float) -> void:
	timer.start(seconds)
	await timer.timeout
