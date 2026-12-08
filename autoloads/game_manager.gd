extends Node

const SCENE_START = preload("res://ui/start_screen.tscn")
const SCENE_PAUSE = preload("res://ui/pause.tscn")
const SCENE_GAME_OVER = preload("res://ui/game_over.tscn")

const G: float = 10000.0

const TOWER_MIN_DISTANCE: float = 80.0
const TOWER_PRICE: int = 1000
const MAX_TRANSFER_SPEED:float = 1500.0
const MAX_ORBIT_VELOCITY: float = 15.0

var show_debug: bool
var people_town: int
var mana: int
var wave: int
var wave_total: int
var min_fps: int
var frames: int

func start_game() -> void:
	show_debug = false
	min_fps = 99
	frames = 0
	
	if show_debug:
		mana = 1000000
		people_town = 100000
	else:
		mana = 3000
		people_town = 100
	
	get_tree().paused = false

func _process(_delta) -> void:
	var fps: int = Engine.get_frames_per_second() as int
	if frames > 200:
		min_fps = mini(min_fps, fps)
	else:
		frames += 1

func restart_game() -> void:
	get_tree().reload_current_scene()

func game_over() -> void:
	get_tree().paused = true
	var screen_game_over_instance: Node = SCENE_GAME_OVER.instantiate()
	add_child(screen_game_over_instance)


func pause() -> void:
	get_tree().paused = true
	var screen_game_over_instance: Node = SCENE_PAUSE.instantiate()
	add_child(screen_game_over_instance)


func resume() -> void:
	get_tree().paused = false
