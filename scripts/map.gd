class_name Map
extends GridMap

enum mapMode {OVERLAND, DUNGEON}
var mode:mapMode = mapMode.OVERLAND
var dungeonGenerated:bool = false
var dungeonCleared:bool = false

var genRange:int = 32

signal enemyDeath
var enemies:Array = []

@onready var enemy:PackedScene = load("res://scenes/enemy.tscn")
@onready var portal:PackedScene = load("res://scenes/portal.tscn")

func setMapMode(newMode:mapMode)->void:
	mode = newMode

func genLevel(pos:Vector3i = Vector3i.ZERO)->void:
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
			if not (pos.x > -genRange and pos.x < genRange and pos.z > -genRange and pos.z < genRange):
				if randf() < 0.001:
					placeEnemy(pos)
				if randf() < 0.0001:
					placePortal(pos)

func genTree(root:Vector3i)->void:
	var rootID := mesh_library.find_item_by_name("TreeRoot")
	var trunkID := mesh_library.find_item_by_name("TreeTrunk")
	var tipID := mesh_library.find_item_by_name("TreeTip")
	var bushID := mesh_library.find_item_by_name("Bush")
	var pos := root + Vector3i.UP
	set_cell_item(root, rootID)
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

func placeEnemy(pos:Vector3i)->Enemy:
	var e:Enemy = enemy.instantiate()
	add_child(e)
	e.global_position = pos + Vector3i.UP
	e.death.connect(_on_enemy_death)
	return e

func _on_enemy_death(e:Enemy) -> void:
	if enemies.has(e): enemies.remove_at(enemies.find(e))
	enemyDeath.emit()

func placePortal(pos:Vector3i)->void:
	var p:Portal = portal.instantiate()
	add_child(p)
	p.global_position = pos + (Vector3i.UP * 2)

func genDungeon()->void:
	if dungeonGenerated:
		if enemies.is_empty():
			if not dungeonCleared: eraseDungeon()
		return
	dungeonGenerated = true
	var pos:Vector3i
	var dungeonSize := genRange
	var wallHeight := 8
	var floorID := mesh_library.find_item_by_name("DungeonFloor")
	for x in range(-dungeonSize, dungeonSize+1): for z in range(-dungeonSize, dungeonSize+1):
		pos = Vector3i(x, 0, z)
		if get_cell_item(pos) == INVALID_CELL_ITEM:
			set_cell_item(pos, floorID)
	var wallID := mesh_library.find_item_by_name("DungeonWall")
	for x in range(-dungeonSize, dungeonSize+1): for y in range(wallHeight):
		pos = Vector3i(x, y, dungeonSize)
		if get_cell_item(pos) == INVALID_CELL_ITEM:
			set_cell_item(pos, wallID)
		pos = Vector3i(x, y, -dungeonSize)
		if get_cell_item(pos) == INVALID_CELL_ITEM:
			set_cell_item(pos, wallID)
	for z in range(-dungeonSize, dungeonSize+1): for y in range(wallHeight):
		pos = Vector3i(dungeonSize, y, z)
		if get_cell_item(pos) == INVALID_CELL_ITEM:
			set_cell_item(pos, wallID)
		pos = Vector3i(-dungeonSize, y, z)
		if get_cell_item(pos) == INVALID_CELL_ITEM:
			set_cell_item(pos, wallID)
	var begin := Vector3i(-dungeonSize+1, 0, -dungeonSize+1)
	var end := Vector3i(dungeonSize, 0, dungeonSize)
	genWalls(begin, end)
	while enemies.size() < 5:
		var xR := randi_range(-dungeonSize, dungeonSize)
		var zR := randi_range(-dungeonSize, dungeonSize)
		pos = Vector3i(xR, 1, zR)
		if get_cell_item(pos) == INVALID_CELL_ITEM:
			enemies.append(placeEnemy(pos))

func eraseDungeon()->void:
	print("DungeonCleared")
	dungeonCleared = true
	while true:
		var x := randi_range(-genRange, genRange)
		var z := randi_range(-genRange, genRange)
		var pos := Vector3i(x, 0, z)
		if not get_cell_item(pos) == INVALID_CELL_ITEM:
			set_cell_item(pos, INVALID_CELL_ITEM)
			await get_tree().create_timer(0.01).timeout

func genWalls(begin:Vector3i, end:Vector3i)->void:
	#TODO: fix issue where wall generates where a door exists, blocking parts of the map 
	const minDist := 2
	var wallID := mesh_library.find_item_by_name("DungeonWall")
	var newBorder1:Vector3i
	var newBorder2:Vector3i
	if end.x - begin.x < 1+(minDist*2) or end.z - begin.z < 1+(minDist*2): return
	if randf() < 0.5:
		var cutX := randi_range(begin.x, end.x-1)
		if cutX - begin.x < 1+(minDist*2) or end.x - cutX < 1+(minDist*2): return
		var door := randi_range(begin.z+1, end.z-2)
		for z in range(begin.z, end.z): for y in range(8):
			var pos := Vector3i(cutX, y, z)
			if z == door and y <= 2: continue
			if get_cell_item(pos) == INVALID_CELL_ITEM:
				set_cell_item(pos, wallID)
		newBorder1 = Vector3i(cutX, 0, end.z)
		newBorder2 = Vector3i(cutX + 1, 0, begin.z)
	else:
		var cutZ := randi_range(begin.z, end.z-1)
		if cutZ - begin.z < 1+(minDist*2) or end.z - cutZ < 1+(minDist*2): return
		var door := randi_range(begin.x+1, end.x-2)
		for x in range(begin.x, end.x): for y in range(8):
			var pos := Vector3i(x, y, cutZ)
			if x == door and y <= 2: continue
			if get_cell_item(pos) == INVALID_CELL_ITEM:
				set_cell_item(pos, wallID)
		newBorder1 = Vector3i(end.x, 0, cutZ)
		newBorder2 = Vector3i(begin.x, 0, cutZ + 1)
	genWalls(begin, newBorder1)
	genWalls(newBorder2, end)

func _on_limit_body_entered(body: Node3D) -> void:
	if body is Enemy: body.queue_free()
	if body is PlayableCharacter:
		var activePortal: Portal = body.portal
		if is_instance_valid(activePortal):
			body.portal = null
			activePortal.call_deferred("closePortal")
		else:
			get_tree().quit(1)
