extends CharacterBody2D

# --------- VARIABLES ---------- #

@export var move_speed : float = 400
@export var jump_force : float = 650
@export var gravity : float = 30
@export var max_jump_count : int = 2
var jump_count : int = 2

@export_group("Toggle Functions") # Double jump feature is disable by default (Can be toggled from inspector)
@export var double_jump : = true

@export_group("Damage")
@export var invulnerable_time : float = 1.5 # seconds the player cannot be hurt after the first (half heart) hit
@export var hurt_bounce : float = 350 # small upward hop after the first hit

var is_grounded : bool = false
var movement_enabled : bool = true
var invulnerable : bool = false
var fox_voice_wait : float = 6.0

@onready var player_sprite = $AnimatedSprite2D
@onready var spawn_point = %SpawnPoint
@onready var particle_trails = $ParticleTrails
@onready var death_particles = $DeathParticles
@onready var collision_area = $Collision

# --------- BUILT-IN FUNCTIONS ---------- #

func _ready():
	# Remember the score when the level starts (used by the pause menu's Restart Level)
	GameManager.level_start_score = GameManager.score
	var scene := get_tree().current_scene
	if scene != null:
		AudioManager.play_scene_music(scene.scene_file_path)

func _physics_process(_delta):
	movement()

func _process(delta):
	player_animations()
	flip_player()
	fox_voice(delta)
	
# --------- CUSTOM FUNCTIONS ---------- #

# <-- Player Movement Code -->
func movement():
	# Gravity
	if !is_on_floor():
		velocity.y += gravity
	elif is_on_floor():
		jump_count = max_jump_count
	
	handle_jumping()
	
	# Move Player
	var inputAxis = 0.0
	if movement_enabled:
		inputAxis = Input.get_axis("Left", "Right")
	velocity.x = inputAxis * move_speed
	move_and_slide()

# Handles jumping functionality (double jump or single jump, can be toggled from inspector)
func handle_jumping():
	if Input.is_action_just_pressed("Jump") and movement_enabled:
		if is_on_floor() and !double_jump:
			jump()
		elif double_jump and jump_count > 0:
			jump()
			jump_count -= 1

# Player jump
func jump():
	jump_tween()
	AudioManager.jump_sfx.play()
	velocity.y = -jump_force

# Handle Player Animations
func player_animations():
	particle_trails.emitting = false
	
	if is_on_floor():
		if abs(velocity.x) > 0:
			particle_trails.emitting = true
			player_sprite.play("Walk", 1.5)
		else:
			player_sprite.play("Idle")
	else:
		player_sprite.play("Jump")

# Flip player sprite based on X velocity
func flip_player():
	if velocity.x < 0: 
		player_sprite.flip_h = true
	elif velocity.x > 0:
		player_sprite.flip_h = false

# Tween Animations
func death_tween():
	movement_enabled = false
	var tween = create_tween()
	tween.tween_property(player_sprite, "scale", Vector2.ZERO, 0.15)
	tween.parallel().tween_property(player_sprite, "position", Vector2.ZERO, 0.15)
	await tween.finished
	global_position = spawn_point.global_position
	await get_tree().create_timer(0.3).timeout
	movement_enabled = true
	AudioManager.respawn_sfx.play()
	respawn_tween()
	start_invulnerability(1.0)

# Blinks and ignores damage for a short time. Dangers the player is still touching hurt again when it ends.
func start_invulnerability(time : float):
	invulnerable = true
	var tween = create_tween().set_loops(int(time / 0.2))
	tween.tween_property(player_sprite, "modulate:a", 0.3, 0.1)
	tween.tween_property(player_sprite, "modulate:a", 1.0, 0.1)
	await tween.finished
	invulnerable = false
	for body in collision_area.get_overlapping_bodies():
		_on_collision_body_entered(body)

func respawn_tween():
	var tween = create_tween()
	tween.stop(); tween.play()
	tween.tween_property(player_sprite, "scale", Vector2.ONE, 0.15) 
	tween.parallel().tween_property(player_sprite, "position", Vector2(0,-48), 0.15)

# A quiet yip every so often while running. Skipped when hurt so it never piles onto the damage sound.
func fox_voice(delta):
	if not movement_enabled or invulnerable or not is_on_floor():
		return
	fox_voice_wait -= delta
	if fox_voice_wait > 0.0:
		return
	fox_voice_wait = randf_range(11.0, 18.0)
	AudioManager.play_cue(AudioManager.FOX, 8.0, -14.0)

func jump_tween():
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(0.7, 1.4), 0.1)
	tween.tween_property(self, "scale", Vector2.ONE, 0.1)

# --------- SIGNALS ---------- #

# Touching any trap hurts: the 1st hit takes half a heart (the player keeps playing on the spot),
# the 2nd hit takes the whole heart and sends the player back to the level start (score/coins are kept).
func _on_collision_body_entered(body):
	# movement_enabled is false while dying/respawning, so a second hit (e.g. enemy + projectile) costs nothing extra
	if not body.is_in_group("Traps") or not movement_enabled:
		return
	# Stomp: falling onto the upper part of an enemy defeats it and bounces the player, no damage is taken
	if body.has_method("stomp") and velocity.y > 0 and global_position.y < body.global_position.y - body.stomp_height:
		body.stomp()
		jump()
		return
	if invulnerable:
		return
	AudioManager.death_sfx.play()
	death_particles.emitting = true
	if GameManager.take_hit():
		death_tween()
	else:
		velocity.y = -hurt_bounce # small hop so the player gets out of the danger
		start_invulnerability(invulnerable_time)
