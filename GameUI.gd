extends Control

const SHEET = preload("res://Assets/Spritesheet/platformPack_tilesheet.png")
const HEART_REGION = Rect2(722, 276, 28, 24) # red heart in the tilesheet
const HALF_HEART_REGION = Rect2(722, 276, 14, 24) # left half of the same heart
const HEART_SIZE = Vector2(56, 48)
const LOST_HEART_COLOR = Color(0.15, 0.15, 0.15, 0.6)

@onready var score_texture = %Score/ScoreTexture
@onready var score_label = %Score/ScoreLabel

var hearts : Array[TextureRect] = []
var full_texture : AtlasTexture
var half_texture : AtlasTexture

# Builds the life counter (one heart per life) in the top right corner.
# Every heart is a dark background heart with a red "fill" child: full, half or hidden.
func _ready():
	var heart_box = HBoxContainer.new()
	add_child(heart_box)
	heart_box.anchor_left = 1.0
	heart_box.anchor_right = 1.0
	heart_box.offset_left = -200
	heart_box.offset_right = -20
	heart_box.offset_top = 20
	heart_box.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	heart_box.alignment = BoxContainer.ALIGNMENT_END
	heart_box.add_theme_constant_override("separation", 8)
	full_texture = AtlasTexture.new()
	full_texture.atlas = SHEET
	full_texture.region = HEART_REGION
	half_texture = AtlasTexture.new()
	half_texture.atlas = SHEET
	half_texture.region = HALF_HEART_REGION
	for i in GameManager.max_lives:
		var heart = TextureRect.new()
		heart.texture = full_texture
		heart.self_modulate = LOST_HEART_COLOR
		heart.custom_minimum_size = HEART_SIZE
		heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart.stretch_mode = TextureRect.STRETCH_SCALE
		var fill = TextureRect.new()
		fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fill.stretch_mode = TextureRect.STRETCH_SCALE
		heart.add_child(fill)
		heart_box.add_child(heart)
		hearts.append(heart)

func _process(_delta):
	# Set the score label text to the score variable in game maanger script
	score_label.text = "x %d" % GameManager.score
	# Full hearts are red, the heart that took its first hit is half red, lost hearts stay dark
	for i in hearts.size():
		var fill : TextureRect = hearts[i].get_child(0)
		var last_heart = i == GameManager.lives - 1
		fill.visible = i < GameManager.lives
		if last_heart and GameManager.half_hit:
			fill.texture = half_texture
			fill.size = Vector2(HEART_SIZE.x / 2.0, HEART_SIZE.y)
		else:
			fill.texture = full_texture
			fill.size = HEART_SIZE
