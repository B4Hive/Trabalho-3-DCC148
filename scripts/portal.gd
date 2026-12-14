class_name Portal
extends Area3D

@onready var map:PackedScene = load("res://scenes/map.tscn")
var character:PlayableCharacter = null
var previousMap:Map = null
var previousPosition:Vector3i = Vector3i.ZERO
var previousLimit:Area3D = null
var previousMapProcessMode:Node.ProcessMode
var previousMapCollisionLayerOne:bool
var previousLimitMonitoring:bool
var entering:bool = false

func _on_body_entered(body: Node3D) -> void:
	if body is PlayableCharacter and not entering:
		entering = true
		call_deferred("enterDungeon", body)

func enterDungeon(body: PlayableCharacter) -> void:
	if not is_instance_valid(body) or not body.is_inside_tree():
		entering = false
		return
	character = body
	previousMap = character.get_parent()
	previousPosition = character.global_position
	previousLimit = previousMap.get_node("Limit") as Area3D
	previousMapProcessMode = previousMap.process_mode
	previousMapCollisionLayerOne = previousMap.get_collision_layer_value(1)
	previousLimitMonitoring = previousLimit.monitoring
	var world := get_tree().current_scene
	var dungeon: Map = map.instantiate()
	world.add_child(dungeon)
	previousMap.hide()
	previousMap.process_mode = Node.PROCESS_MODE_DISABLED
	previousMap.set_collision_layer_value(1, false)
	previousLimit.monitoring = false
	character.reparent(dungeon, true)
	character.setMap(dungeon)
	character.portal = self
	dungeon.setMapMode(Map.mapMode.DUNGEON)
	dungeon.genLevel()
	character.global_position = Vector3i.ZERO + Vector3i(0, 2, 0)

func closePortal()->void:
	var dungeon := character.get_parent() as Map
	var dungeonLimit := dungeon.get_node("Limit") as Area3D
	dungeonLimit.monitoring = false
	character.global_position = previousPosition + Vector3i(0,2,0)
	character.reparent(previousMap, true)
	character.setMap(previousMap)
	character.portalAmount += 1
	for i in range(10): character.addScore()
	previousMap.show()
	previousMap.process_mode = previousMapProcessMode
	previousMap.set_collision_layer_value(1, previousMapCollisionLayerOne)
	previousLimit.monitoring = previousLimitMonitoring
	dungeon.queue_free()
	queue_free()
