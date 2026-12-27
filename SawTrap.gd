extends AnimatableBody2D

# Moving saw: slides between its start position and (start + move_offset) and spins all the time.
# The node is in the "Traps" group, so touching it kills/respawns the player.

@export var move_offset : Vector2 = Vector2(192, 0)
@export var move_time : float = 1.8   # seconds for one way
@export var spin_time : float = 0.6   # seconds for one full rotation

@onready var sprite = $Sprite2D

func _ready():
	var start = position
	var move_tween = create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	move_tween.tween_property(self, "position", start + move_offset, move_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	move_tween.tween_property(self, "position", start, move_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var spin_tween = create_tween().set_loops()
	spin_tween.tween_property(sprite, "rotation", TAU, spin_time).from(0.0)
