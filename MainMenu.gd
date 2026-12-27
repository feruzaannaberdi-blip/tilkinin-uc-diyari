extends Control

# Title screen: themed background, looping music, Play -> story, Quit -> exit.

@onready var play_button = %PlayButton
@onready var quit_button = %QuitButton

func _ready():
	AudioManager.set_menu_music_volume(-10.0)
	AudioManager.play_menu_music()
	play_button.pressed.connect(_on_play_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	play_button.grab_focus()

func _on_play_pressed():
	AudioManager.play_ui_click()
	SceneTransition.load_scene(load("res://Scenes/UI/StoryIntro.tscn"))

func _on_quit_pressed():
	AudioManager.play_ui_click()
	get_tree().quit()
