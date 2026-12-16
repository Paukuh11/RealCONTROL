extends Node3D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")

func _ready() -> void:
	var player := PLAYER_SCENE.instantiate()
	player.position = Vector3(0, 0.05, 3.2)
	add_child(player)
