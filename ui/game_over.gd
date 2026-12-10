## GameOver overlay that displays Game Over or Congratulations
class_name GameOver extends CanvasLayer

const MUSIC_GAME_OVER = preload("res://assets/music/Three Red Hearts - Save the City.ogg")
const MUSIC_CONGRATULATIONS = preload("res://assets/music/Three Red Hearts - Sanctuary.ogg")

@onready var lbl_game_over = $PanelContainer/VBoxContainer/LblGameOver
@onready var lbl_fps = $PanelContainer/VBoxContainer/LblFPS


func _ready():
	lbl_fps.text = "Min FPS: " + str(GameManager.min_fps)
	var music = MUSIC_GAME_OVER
	
	if GameManager.people_town > 0:
		lbl_game_over.text = "Congratulations!"
		music = MUSIC_CONGRATULATIONS
	
	AudioManager.play_music(music)


func _on_btn_try_again_pressed():
	GameManager.restart_game()
	queue_free()


func _on_btn_exit_pressed():
	get_tree().quit()


func _on_lbl_game_over_gui_input(event):
	if event is InputEventMouseButton and event.pressed:
		lbl_fps.visible = !lbl_fps.visible
