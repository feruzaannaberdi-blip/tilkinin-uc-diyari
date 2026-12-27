extends Control

func _on_ana_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/UI/MainMenu.tscn")

func _on_tekrar_oyna_button_pressed() -> void:
	GameManager.reset()
	get_tree().change_scene_to_file("res://Scenes/Levels/Level_01.tscn")
