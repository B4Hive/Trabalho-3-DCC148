class_name Map
extends GridMap

enum mapMode {
	NONE,
	OVERLAND,
	DUNGEON
} #TODO: i'll use this to change the map generation modes between openworld and dungeon cuz i want both
var mode:mapMode = mapMode.NONE

var genRange:int = 32

#TEST
@onready var enemy:PackedScene = load("res://enemy.tscn")

func _ready() -> void:
	setCenter(Vector3i.ZERO)

func setMapMode(newMode:mapMode)->void:
	mode = newMode

func setCenter(pos:Vector3i)->void:
	genFloor(pos)

func genFloor(center:Vector3i)->void:
	#TODO: if there's enough time i want to use one of the terrain algorithms here for elevated terrain in a minecraft-like visual
	var floorID := mesh_library.find_item_by_name("Floor")
	for x in range(-genRange, genRange): for z in range(-genRange, genRange):
		var pos:= Vector3i(center.x + x, 0, center.z + z)
		if get_cell_item(pos) == INVALID_CELL_ITEM:
			set_cell_item(pos, floorID)
			if randf() < 0.01:
				genTree(pos)
			if randf() < 0.001: #TODO remove this
				var e:Enemy = enemy.instantiate()
				add_child(e)
				e.global_position = pos + Vector3i.UP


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
