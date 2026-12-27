extends AnimatableBody2D

# Platform that glides between its start position and (start + move_offset), pausing at both ends.

@export var move_offset : Vector2 = Vector2(128, 0)
@export var move_time : float = 1.5   # seconds for one way
@export var pause_time : float = 0.4  # seconds to wait at each end

func _ready():
	var start = position
	var tween = create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, "position", start + move_offset, move_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_interval(pause_time)
	tween.tween_property(self, "position", start, move_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_interval(pause_time)
