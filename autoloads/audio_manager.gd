## Audio singleton to manage music and sound effects.
extends Node

var music_player: AudioStreamPlayer

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	
## Plays music unless the stream is already playing.
func play_music(stream: AudioStream) -> void:
	if music_player.stream == stream and music_player.playing:
		return
		
	music_player.stream = stream
	music_player.play()


## Stops playing music.
func stop_music() -> void:
	music_player.stop()
	

## Plays a SFX stream. Creates a temporary player and deletes it after playback.
func play_sfx(stream: AudioStream) -> void:
	var sfx_player: AudioStreamPlayer =  AudioStreamPlayer.new()
	sfx_player.stream = stream
	add_child(sfx_player)
	sfx_player.play()
	sfx_player.finished.connect(sfx_player.queue_free)
	
