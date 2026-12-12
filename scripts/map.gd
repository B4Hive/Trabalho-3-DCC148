class_name Map
extends GridMap

enum mapMode {
	OVERLAND,
	DUNGEON
}
var mode:mapMode = mapMode.OVERLAND

var genRange:int = 32

signal enemyDeath

@onready var enemy:PackedScene = load("res://scenes/enemy.tscn")
@onready var portal:PackedScene = load("res://portal.tscn") #TODO remember to change this when moving the scene (i won't remember... i know i won't...)

func setMapMode(newMode:mapMode)->void:
	mode = newMode

func genFloorAround(pos:Vector3i)->void:
	if mode == mapMode.OVERLAND: genFloor(pos)
	elif mode == mapMode.DUNGEON: genDungeon()

func genFloor(center:Vector3i)->void:
	#TODO: if there's enough time i want to use one of the terrain algorithms here for elevated terrain in a minecraft-like visual
	var floorID := mesh_library.find_item_by_name("Floor")
	for x in range(-genRange, genRange): for z in range(-genRange, genRange):
		var pos:= Vector3i(center.x + x, 0, center.z + z)
		if get_cell_item(pos) == INVALID_CELL_ITEM:
			set_cell_item(pos, floorID)
			if randf() < 0.01:
				genTree(pos)
			if not (pos.x > -genRange and pos.x < genRange and pos.y > -genRange and pos.y < genRange):
				if randf() < 0.001: #TODO enemy chance based on player's score (to make it harder the longer the player stays on the game)
					placeEnemy(pos)
				if randf() < 0.0001: #TODO portal chance based on Player's score (to speed up the end of the game)
					placePortal(pos)

func genTree(root:Vector3i)->void:
	var trunkID := mesh_library.find_item_by_name("TreeTrunk")
	var tipID := mesh_library.find_item_by_name("TreeTip")
	var bushID := mesh_library.find_item_by_name("Bush")
	var pos := root + Vector3i.UP
	if get_cell_item(pos) == INVALID_CELL_ITEM:
		set_cell_item(pos, trunkID)
	#TODO: add tree branches... to make it pretty yk
	while get_cell_item(pos) != INVALID_CELL_ITEM:
		if get_cell_item(pos) == trunkID:
			pos += Vector3i.UP
			if randf() < 0.5:
				set_cell_item(pos, trunkID)
			else: set_cell_item(pos, tipID)
		elif get_cell_item(pos) == tipID:
			pos += Vector3i.UP
			set_cell_item(pos, bushID)
		else: pos += Vector3i.UP

func placeEnemy(pos:Vector3i)->void:
	var e:Enemy = enemy.instantiate()
	add_child(e)
	e.global_position = pos + Vector3i.UP
	e.death.connect(_on_enemy_death)

func _on_enemy_death() -> void:
	enemyDeath.emit()

func placePortal(pos:Vector3i)->void:
	var p:Portal = portal.instantiate()
	add_child(p)
	p.global_position = pos + (Vector3i.UP * 2)

func genDungeon()->void:
	pass #TODO

func _on_limit_body_entered(body: Node3D) -> void:
	if body is Enemy: body.queue_free()
	if body is PlayableCharacter:
		var activePortal: Portal = body.portal
		if is_instance_valid(activePortal):
			body.portal = null
			activePortal.call_deferred("closePortal")
		else:
			get_tree().quit(1)
