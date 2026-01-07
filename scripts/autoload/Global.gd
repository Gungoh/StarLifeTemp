extends Node


func get_game_root():
	if has_node("/root/Game"):
		return get_node("/root/Game")
	else:
		return null
