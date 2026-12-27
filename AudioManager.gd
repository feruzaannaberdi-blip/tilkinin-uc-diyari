# This script is an autoload, that can be accessed from any other script!

extends Node

const L1 := preload("res://Assets/Sound/Music/level1_music.ogg")
const L2 := preload("res://Assets/Sound/Music/level2_music.ogg")
const L3 := preload("res://Assets/Sound/Music/level3_music.ogg")
const FOX := preload("res://Assets/Sound/FX/fox_yip.wav")
const WOLF := preload("res://Assets/Sound/FX/wolf_notice.wav")
const THROW := preload("res://Assets/Sound/FX/pinecone_throw.wav")
const TRAP := preload("res://Assets/Sound/FX/trap_rise.wav")
const HEART := preload("res://Assets/Sound/FX/heart_pickup.wav")
const BIRD := preload("res://Assets/Sound/FX/bird_chirp.wav")
const WIND := preload("res://Assets/Sound/FX/wind_gust.wav")
const LEAVES := preload("res://Assets/Sound/FX/leaf_rustle.wav")

@onready var jump_sfx = $JumpSfx
@onready var coin_pickup_sfx = $CoinPickup
@onready var death_sfx = $DeathSfx
@onready var respawn_sfx = $RespawnSfx
@onready var level_complete_sfx = $LevelCompleteSfx
@onready var menu_music = $MenuMusic
@onready var level_music = $LevelMusic
@onready var ui_click_sfx = $UiClickSfx
@onready var page_turn_sfx = $PageTurnSfx
@onready var story_sfx = $StorySfx
@onready var cue_sfx = $CueSfx
@onready var ambient_sfx = $AmbientSfx

var cue_until := {}
var next_cue_ms := 0

func _ready():
	_enable_loop(menu_music.stream)

func _enable_loop(stream: AudioStream):
	if stream is AudioStreamOggVorbis:
		stream.loop = true

func play_menu_music():
	_enable_loop(menu_music.stream)
	if level_music.playing:
		level_music.stop()
	if not menu_music.playing:
		menu_music.play()

func stop_menu_music():
	if menu_music.playing:
		menu_music.stop()

func set_menu_music_volume(db : float):
	menu_music.volume_db = db

func play_scene_music(scene_path: String):
	var stream: AudioStream = null
	if "Level_01" in scene_path:
		stream = L1
	elif "Level_02" in scene_path:
		stream = L2
	elif "Level_03" in scene_path:
		stream = L3
	if stream == null:
		return
	stop_menu_music()
	if level_music.stream == stream and level_music.playing:
		return
	_enable_loop(stream)
	level_music.stream = stream
	level_music.volume_db = -16.0
	level_music.play()

func play_ui_click():
	ui_click_sfx.play()

func play_page_turn():
	page_turn_sfx.play()

func play_story_sfx(stream : AudioStream):
	if stream == null:
		return
	story_sfx.stop()
	story_sfx.stream = stream
	story_sfx.play()

func stop_story_sfx():
	if story_sfx.playing:
		story_sfx.stop()

# Short gameplay cue. A shared gap keeps spikes, throws and the fox from stacking.
# force is for the one-time wolf notice, so a recent trap sound cannot swallow it.
func play_cue(stream: AudioStream, cooldown := 0.8, db := -12.0, force := false):
	if stream == null:
		return
	var now := Time.get_ticks_msec()
	var key := stream.resource_path
	if int(cue_until.get(key, 0)) > now:
		return
	if not force and now < next_cue_ms:
		return
	cue_until[key] = now + int(cooldown * 1000.0)
	next_cue_ms = now + 320
	cue_sfx.stream = stream
	cue_sfx.volume_db = db
	cue_sfx.play()

# Trap sounds stay local: nothing is heard until the player is close to that trap.
func play_trap_cue(from: Node2D):
	var player := get_tree().get_first_node_in_group("Player")
	if player == null:
		return
	if from.global_position.distance_to(player.global_position) > 300.0:
		return
	play_cue(TRAP, 0.8, -16.0)

func play_ambient(stream: AudioStream, db := -16.0):
	if stream == null or ambient_sfx.playing:
		return
	ambient_sfx.stream = stream
	ambient_sfx.volume_db = db
	ambient_sfx.play()
