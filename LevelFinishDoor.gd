extends Area2D

# Define the next scene to load in the inspector
@export var next_scene : PackedScene
# Optional transition video scene (LevelEndVideo.tscn) played before the next level loads
@export var end_video : PackedScene

# Load next level scene when player collide with level finish door.
func _on_body_entered(body):
	if body.is_in_group("Player"):
		get_tree().call_group("Player", "death_tween") # death_tween is called here just to give the feeling of player entering the door.
		AudioManager.level_complete_sfx.play()
		if end_video:
			var video = end_video.instantiate()
			get_tree().root.add_child(video)
			get_tree().paused = true # freeze the level while the video plays
			await video.finished
			get_tree().paused = false
			video.queue_free()
		if next_scene == null: # Last level: return to the main menu (loaded by path to avoid a circular scene reference)
			GameManager.reset()
			next_scene = load("res://Scenes/end_screen.tscn")
		SceneTransition.load_scene(next_scene)
