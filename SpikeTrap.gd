extends StaticBody2D

# Animated spike trap: hidden -> warning (shake + red tint) -> active (deadly) -> hidden.
# The node is in the "Traps" group, so the player's collision area kills/respawns it on contact.

@export var hidden_time : float = 2.0   # seconds spikes stay hidden
@export var warning_time : float = 0.6  # seconds of shaking/red tint before spikes pop out
@export var active_time : float = 1.0   # seconds spikes stay up and deadly
@export var start_delay : float = 0.0   # offset so several traps don't move in sync

const HIDDEN_Y : float = 40.0 # sprite sunk inside the floor tile below
const PEEK_Y : float = 26.0   # only the spike tips are visible during the warning
const WARNING_COLOR := Color(1, 0.35, 0.35)

@onready var sprite = $Sprite2D
@onready var hitbox = $CollisionShape2D

func _ready():
	sprite.position.y = HIDDEN_Y
	if start_delay > 0.0:
		await get_tree().create_timer(start_delay).timeout
	var tween = create_tween().set_loops()
	tween.tween_interval(hidden_time)
	# Warning: spike tips peek out, turn red and shake
	tween.tween_property(sprite, "modulate", WARNING_COLOR, 0.1)
	tween.parallel().tween_property(sprite, "position:y", PEEK_Y, 0.1)
	tween.tween_method(shake, 0.0, 1.0, warning_time)
	# Active: spikes fully out and deadly
	tween.tween_callback(set_active.bind(true))
	tween.tween_property(sprite, "position:y", 0.0, 0.08)
	tween.tween_interval(active_time)
	# Retract
	tween.tween_callback(set_active.bind(false))
	tween.tween_property(sprite, "position:y", HIDDEN_Y, 0.2)
	tween.parallel().tween_property(sprite, "modulate", Color.WHITE, 0.2)

func shake(progress : float):
	sprite.position.x = sin(progress * warning_time * 80.0) * 3.0

func set_active(active : bool):
	sprite.position.x = 0.0
	hitbox.set_deferred("disabled", !active)
	if active:
		AudioManager.play_trap_cue(self)
