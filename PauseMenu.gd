extends CanvasLayer

# Pause menu (autoload). Press Esc to open/close it.

func _ready():
	hide()
	%ResumeButton.pressed.connect(toggle_pause)
	%RestartButton.pressed.connect(_on_restart_pressed)
	%QuitButton.pressed.connect(get_tree().quit)

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		# Ignore Esc on menu / story screens and while another pause overlay is active
		var scene = get_tree().current_scene
		if scene != null:
			var path = scene.scene_file_path
			if path.ends_with("MainMenu.tscn") or path.ends_with("StoryIntro.tscn"):
				return
		if get_tree().paused and not visible:
			return
		toggle_pause()

func toggle_pause():
	visible = !visible
	get_tree().paused = visible

# Restarts the current level with full lives; coins return, so the score goes back to the level-start value
func _on_restart_pressed():
	toggle_pause()
	GameManager.heal()
	GameManager.score = GameManager.level_start_score
	get_tree().reload_current_scene()
