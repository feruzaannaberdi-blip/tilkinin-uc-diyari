# This script is an autoload, that can be accessed from any other script!

extends Node2D

var score : int = 0
var max_lives : int = 3
var lives : int = 3
var half_hit : bool = false # The current (last) heart already lost its first half
var level_start_score : int = 0 # Score when the current level was entered

# Adds 1 to score variable
func add_score():
	score += 1

# Called when the player takes damage. Every heart takes two hits:
# 1st hit = half a heart is lost (returns false, the player keeps playing where he is),
# 2nd hit = the whole heart is lost (returns true, the player returns to the level start).
# When the last heart is gone the game restarts from the first level.
func take_hit() -> bool:
	if not half_hit:
		half_hit = true
		return false
	half_hit = false
	lives -= 1
	if lives <= 0:
		reset()
		SceneTransition.load_scene(load("res://Scenes/UI/MainMenu.tscn"))
	return true

# Restores one full heart (two halves), never above the maximum.
# Returns false when the player is already at full health.
func add_life() -> bool:
	var halves := lives * 2 - (1 if half_hit else 0)
	var cap := max_lives * 2
	if halves >= cap:
		return false
	halves = mini(halves + 2, cap)
	lives = int((halves + 1) / 2.0)
	half_hit = halves % 2 == 1
	return true

# Restores all hearts
func heal():
	lives = max_lives
	half_hit = false

# Resets score and hearts (new game)
func reset():
	score = 0
	heal()

# Loads next level
func load_next_level(next_scene : PackedScene):
	get_tree().change_scene_to_packed(next_scene)
