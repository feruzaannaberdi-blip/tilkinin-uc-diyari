extends Area2D

# Floating heart. Picking it up restores one full heart, up to the maximum.
# If the player is already full, the heart stays so it is not wasted.

@export var amplitude := 4.0
@export var frequency := 4.0

var time_passed := 0.0
var initial_position := Vector2.ZERO

func _ready():
	initial_position = position

func _process(delta):
	time_passed += delta
	position.y = initial_position.y + amplitude * sin(frequency * time_passed)

func _on_body_entered(body):
	if not body.is_in_group("Player"):
		return
	if not GameManager.add_life():
		return
	AudioManager.play_cue(AudioManager.HEART, 0.2, -4.0)
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2.ZERO, 0.12)
	await tween.finished
	queue_free()
