extends CanvasLayer

# Full-screen level transition video. Emits "finished" when the video ends (or when the player skips it).

signal finished

@onready var video_player = $VideoStreamPlayer

func _ready():
	video_player.finished.connect(_end)

# Press Space / Enter (ui_accept) to skip the video
func _unhandled_input(event):
	if event.is_action_pressed("ui_accept"):
		_end()

func _end():
	video_player.stop()
	finished.emit()
