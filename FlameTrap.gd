extends StaticBody2D

# Flame vent: off -> warning (vent glows red, shakes, embers) -> active (tall deadly flame) -> off.
# The node is in the "Traps" group, so touching the flame hurts the player.

@export var off_time : float = 2.0      # seconds the vent stays quiet
@export var warning_time : float = 0.7  # seconds of glow/embers before the flame bursts out
@export var active_time : float = 1.2   # seconds the flame burns and is deadly
@export var start_delay : float = 0.0   # offset so several vents don't burn in sync

const IDLE_COLOR := Color(0.3, 0.27, 0.27)
const WARNING_COLOR := Color(1, 0.3, 0.2)

@onready var vent = $Vent
@onready var flame = $Flame
@onready var embers = $Embers
@onready var hitbox = $CollisionShape2D

func _ready():
	if start_delay > 0.0:
		await get_tree().create_timer(start_delay).timeout
	var tween = create_tween().set_loops()
	tween.tween_interval(off_time)
	# Warning: vent turns red, shakes and spits embers
	tween.tween_callback(set_warning.bind(true))
	tween.tween_method(shake, 0.0, 1.0, warning_time)
	# Active: flame is up and deadly
	tween.tween_callback(set_active.bind(true))
	tween.tween_interval(active_time)
	tween.tween_callback(set_active.bind(false))

func shake(progress : float):
	vent.position.x = sin(progress * warning_time * 80.0) * 2.0

func set_warning(on : bool):
	embers.emitting = on
	vent.color = WARNING_COLOR if on else IDLE_COLOR

func set_active(active : bool):
	vent.position.x = 0.0
	set_warning(false)
	flame.emitting = active
	hitbox.set_deferred("disabled", !active)
	if active:
		AudioManager.play_trap_cue(self)
