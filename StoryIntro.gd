extends Control

# Short story slideshow before Level_01. Space / Enter / click = next, Esc = skip all.

const LEVEL_01 := "res://Scenes/Levels/Level_01.tscn"

@onready var background = %Background
@onready var story_label = %StoryLabel
@onready var hint_label = %HintLabel
@onready var page_label = %PageLabel
@onready var dimmer = %Dimmer
@onready var fox = %Fox

var slides : Array[Dictionary] = []
var index : int = 0
var busy : bool = false

func _ready():
	# Keep menu music softly under the story SFX
	AudioManager.set_menu_music_volume(-18.0)
	AudioManager.play_menu_music()
	_build_slides()
	_show_slide(0)

func _build_slides():
	slides = [
		{
			"texture": preload("res://Assets/Backgrounds/bg_level1_sky.jpg"),
			"text": "Bu Kızıl.\nBoynunda kırmızı atkı taşıyan küçük, çevik bir tilki.\nKış gelmeden erzak toplamak için yollara düştü.",
			"sfx": preload("res://Assets/Sound/FX/story_who.ogg"),
			"show_fox": true,
		},
		{
			"texture": preload("res://Assets/Backgrounds/bg_level2_desert.jpg"),
			"text": "Bir fırtına onu uzak bir diyara savurdu.\nEve dönmenin tek yolu,\neski kapıların bağladığı üç diyarı geçmek.",
			"sfx": preload("res://Assets/Sound/FX/story_storm.ogg"),
		},
		{
			"texture": preload("res://Assets/Backgrounds/bg_level3_autumn.jpg"),
			"text": "Önünde ova, çöl ve sonbahar ormanı var.\nYolu dikenler, alevler, testereler\nve kozalak fırlatan Bekçi Kurtlar kapatıyor.",
			"sfx": preload("res://Assets/Sound/FX/story_journey.ogg"),
		},
		{
			"texture": preload("res://Assets/Backgrounds/menu_background.jpg"),
			"text": "Amacın: her seviyenin sonundaki kapıya ulaş.\nA / D ile koş, Boşluk veya W ile zıpla.\nKurtların üstüne zıplayarak onları yenebilirsin.",
			"sfx": preload("res://Assets/Sound/FX/story_ready.ogg"),
		},
	]

func _unhandled_input(event):
	if busy:
		return
	if event.is_action_pressed("ui_cancel"):
		_start_game()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("Left"):
		_prev()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("Right") or event.is_action_pressed("ui_accept") or event.is_action_pressed("jump"):
		_next()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_next()
		get_viewport().set_input_as_handled()

func _next():
	if index >= slides.size() - 1:
		_start_game()
	else:
		AudioManager.play_page_turn()
		_show_slide(index + 1)

func _prev():
	if index <= 0:
		return
	AudioManager.play_page_turn()
	_show_slide(index - 1)

func _show_slide(i : int):
	index = i
	var slide = slides[index]
	background.texture = slide["texture"]
	story_label.text = slide["text"]
	page_label.text = "%d / %d" % [index + 1, slides.size()]
	if index <= 0:
		hint_label.text = "Sağ: devam     Esc: atla"
	elif index >= slides.size() - 1:
		hint_label.text = "Sol: geri     Sağ: oyuna başla     Esc: atla"
	else:
		hint_label.text = "Sol / Sağ: kaydır     Esc: atla"
	fox.visible = slide.get("show_fox", false)
	AudioManager.play_story_sfx(slide["sfx"])
	# Gentle fade-in for the text box
	dimmer.modulate.a = 0.0
	story_label.modulate.a = 0.0
	if fox.visible:
		fox.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(dimmer, "modulate:a", 1.0, 0.25)
	tween.parallel().tween_property(story_label, "modulate:a", 1.0, 0.35)
	if fox.visible:
		tween.parallel().tween_property(fox, "modulate:a", 1.0, 0.35)

func _start_game():
	if busy:
		return
	busy = true
	AudioManager.stop_story_sfx()
	AudioManager.stop_menu_music()
	AudioManager.set_menu_music_volume(-10.0)
	GameManager.reset()
	SceneTransition.load_scene(load(LEVEL_01))
