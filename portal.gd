class_name Portal
extends Area3D

@onready var map:PackedScene = load("res://scenes/map.tscn")
var character:PlayableCharacter = null
var previousMap:Map = null
var previousPosition:Vector3i = Vector3i.ZERO

func _on_body_entered(body: Node3D) -> void:
	if body is PlayableCharacter:
		character = body
		previousMap = character.get_parent()
		previousPosition = character.global_position
		var dungeon:Map = map.instantiate()
		dungeon.setMapMode(Map.mapMode.DUNGEON)
		dungeon.genFloorAround(Vector3i.ZERO)
		call_deferred("changeScene", dungeon)
		character.reparent(dungeon, false)
		character.global_position = Vector3i.ZERO + Vector3i.UP

func changeScene(scene:Node)->void:
	get_tree().change_scene_to_node(scene)
