extends CharacterBody2D

# Devriye gezen ve ara ara durup kozalak fırlatan düşman (Bekçi Kurt).
# "Traps" grubunda olduğu için oyuncuya değince player.gd içindeki mevcut
# ölüm/can sistemi otomatik çalışır. Oyuncu üstüne zıplarsa düşman ölür (stomp).

# --------- VARIABLES ---------- #

@export var speed : float = 70.0
@export_enum("Sağ:1", "Sol:-1") var start_direction : int = 1
@export var turn_at_ledges : bool = true # Zemin bitince geri dön (uçuruma düşme)
@export var patrol_distance : float = 0.0 # 0 = sınırsız; >0 ise başlangıç noktasından bu kadar uzaklaşınca döner
@export var stomp_height : float = 40.0 # Oyuncu düşerken ayakları yerden bu kadar yukarıdaysa (px) düşman ezilir; daha alttan temas oyuncuya hasar verir

@export_group("Fırlatma")
@export var can_throw : bool = true # Kapatılırsa yalnızca devriye gezer
@export var projectile_scene : PackedScene
@export var throw_interval : float = 2.5 # İki atış arasında yürüdüğü süre (sn)
@export var warning_time : float = 0.6 # Atmadan önce durup kızararak uyardığı süre (sn)
@export var throw_range : float = 450.0 # Oyuncu bundan uzaktaysa atış yapmaz (px)

const WARNING_COLOR := Color(1, 0.45, 0.45)

var direction : int = 1
var origin_x : float = 0.0
var is_throwing : bool = false
var throw_tween : Tween
var noticed_player : bool = false

@onready var sprite = $AnimatedSprite2D
@onready var collision_shape = $CollisionShape2D
@onready var ledge_check = $LedgeCheck
@onready var throw_point = $ThrowPoint
@onready var throw_timer = $ThrowTimer

# --------- BUILT-IN FUNCTIONS ---------- #

func _ready():
	direction = start_direction
	origin_x = global_position.x
	sprite.play("Walk")
	update_direction_visuals()
	# Düşman oyuncunun fiziksel olarak yolunu kesmesin / oyuncu düşmanı itmesin
	for player in get_tree().get_nodes_in_group("Player"):
		add_collision_exception_with(player)
	if can_throw and projectile_scene != null:
		throw_timer.start(throw_interval)

func _physics_process(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta
	velocity.x = 0.0 if is_throwing else direction * speed
	move_and_slide()

	if is_on_floor() and not is_throwing and should_turn():
		turn_around()
	notice_player()

# --------- CUSTOM FUNCTIONS ---------- #

# Dönmek gerekiyor mu? (duvar, uçurum veya devriye sınırı)
func should_turn() -> bool:
	if is_on_wall():
		return true
	if turn_at_ledges and not ledge_check.is_colliding():
		return true
	if patrol_distance > 0.0:
		var offset = global_position.x - origin_x
		# Sadece sınırdan DIŞARI doğru gidiyorsa dön (aksi halde takılıp kalır)
		if abs(offset) >= patrol_distance and sign(offset) == direction:
			return true
	return false

func turn_around():
	direction *= -1
	update_direction_visuals()

# Sprite'ı, uçurum ışınını ve atış noktasını baktığı yöne çevir
func update_direction_visuals():
	sprite.flip_h = direction < 0
	ledge_check.position.x = abs(ledge_check.position.x) * direction
	ledge_check.force_raycast_update()
	throw_point.position.x = abs(throw_point.position.x) * direction

# Atış: dur -> oyuncuya dön -> kızarıp titreyerek uyar -> kozalağı fırlat -> devriyeye dön
func start_throw(player : Node2D):
	is_throwing = true
	direction = 1 if player.global_position.x > global_position.x else -1
	update_direction_visuals()
	sprite.play("Throw")
	throw_tween = create_tween()
	throw_tween.tween_property(sprite, "modulate", WARNING_COLOR, 0.1)
	throw_tween.tween_method(shake, 0.0, 1.0, warning_time)
	throw_tween.tween_callback(throw_projectile)
	throw_tween.tween_property(sprite, "modulate", Color.WHITE, 0.2)
	throw_tween.tween_interval(0.2)
	throw_tween.tween_callback(resume_patrol)

func shake(progress : float):
	sprite.position.x = sin(progress * warning_time * 80.0) * 2.0

func notice_player():
	if noticed_player:
		return
	var player = get_tree().get_first_node_in_group("Player")
	if player != null and global_position.distance_to(player.global_position) <= 220.0:
		noticed_player = true
		AudioManager.play_cue(AudioManager.WOLF, 1.0, -12.0, true)

func throw_projectile():
	sprite.position.x = 0.0
	sprite.play("Idle")
	AudioManager.play_cue(AudioManager.THROW, 0.9, -10.0)
	var projectile = projectile_scene.instantiate()
	projectile.direction = direction
	get_parent().add_child(projectile)
	projectile.global_position = throw_point.global_position

func resume_patrol():
	is_throwing = false
	sprite.play("Walk")
	throw_timer.start(throw_interval)

# Oyuncu üstüne zıpladı (player.gd çağırır): zararsız hale gelir, ezilip yok olur
func stomp():
	remove_from_group("Traps")
	set_physics_process(false)
	collision_shape.set_deferred("disabled", true)
	throw_timer.stop()
	if throw_tween:
		throw_tween.kill() # Yarıda kalan atış tamamlanmasın
	sprite.play("Idle")
	sprite.position.x = 0.0
	sprite.modulate = Color.WHITE
	var tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2(1.3, 0.2), 0.12)
	tween.parallel().tween_property(sprite, "position:y", -13.0, 0.12) # Ezilirken ayakları yerde kalsın
	tween.tween_property(sprite, "modulate:a", 0.0, 0.25)
	tween.tween_callback(queue_free)

# --------- SIGNALS ---------- #

# Atış zamanı geldi: oyuncu menzildeyse at, değilse yürümeye devam edip biraz sonra tekrar bak
func _on_throw_timer_timeout():
	var player = get_tree().get_first_node_in_group("Player")
	if player != null and is_on_floor() and global_position.distance_to(player.global_position) <= throw_range:
		start_throw(player)
	else:
		throw_timer.start(0.5)
