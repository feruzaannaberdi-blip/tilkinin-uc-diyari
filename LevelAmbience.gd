extends Node

# Occasional quiet seasonal sounds (birds, a breeze, leaves). Long gaps so they never pile up.

@export var clips: Array[AudioStream] = []
@export var min_gap := 10.0
@export var max_gap := 18.0
@export var volume_db := -16.0

var wait := 3.0

func _ready():
	if not clips.is_empty():
		return
	var scene := get_tree().current_scene
	var path := "" if scene == null else scene.scene_file_path
	if "Level_01" in path:
		clips = [AudioManager.BIRD]
		volume_db = -18.0
	elif "Level_02" in path:
		clips = [AudioManager.WIND]
		volume_db = -20.0
	elif "Level_03" in path:
		clips = [AudioManager.LEAVES]
		volume_db = -18.0

func _process(delta):
	if clips.is_empty():
		return
	wait -= delta
	if wait > 0.0:
		return
	wait = randf_range(min_gap, max_gap)
	AudioManager.play_ambient(clips.pick_random(), volume_db)
