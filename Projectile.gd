extends CharacterBody2D

# Düşmanın fırlattığı kozalak. "Traps" grubunda olduğu için oyuncuya değince
# player.gd içindeki mevcut ölüm/can sistemi çalışır. Düz bir çizgide uçar;
# zemine/duvara çarpınca veya ömrü dolunca yok olur.

@export var speed : float = 300.0 # px/sn (oyuncunun koşma hızı 400)
@export var spin_speed : float = 10.0 # Dönme hızı (rad/sn)
@export var lifetime : float = 1.6 # Hiçbir şeye çarpmazsa kaç sn sonra yok olur (yaklaşık 480 px yol)

var direction : int = 1 # 1 = sağ, -1 = sol (Enemy.gd atarken belirler)

@onready var sprite = $Sprite2D

func _ready():
	# Oyuncunun gövdesine takılıp durmasın; teması oyuncunun "Collision" alanı algılar
	for player in get_tree().get_nodes_in_group("Player"):
		add_collision_exception_with(player)

func _physics_process(delta):
	sprite.rotation += direction * spin_speed * delta
	lifetime -= delta
	var hit = move_and_collide(Vector2(direction * speed * delta, 0))
	if hit != null or lifetime <= 0.0:
		queue_free()
