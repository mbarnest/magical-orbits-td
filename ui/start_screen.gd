## StartScreen overlay. Let's the player starts or exits the game 
class_name StartScreen extends CanvasLayer

const MUSIC = preload("res://assets/music/Three Red Hearts - Three Red Hearts.ogg")
const SCENE_CREDITS: PackedScene = preload("res://ui/credits.tscn")

func _ready() -> void:
	AudioManager.play_music(MUSIC)


func _on_button_pressed():
	GameManager.start_game()
	queue_free()


func _on_btn_exit_pressed():
	get_tree().quit()


func _on_btn_credits_pressed():
	var credits: CanvasLayer = SCENE_CREDITS.instantiate()
	credits.tree_exited.connect(show)
	hide()
	add_child(credits)
