extends GridMap

var mapSize:int = 50

@export var PCScene:PackedScene
@export var NPCScene:PackedScene

func _ready() -> void:
	fillFloor()
	# fillLayer
	placeCharacter(PCScene, Vector3i.UP)
	placeCharacter(NPCScene, randomCell())

func placeCharacter(character:PackedScene, pos:Vector3i)->bool:
	if get_cell_item(pos+Vector3i.DOWN) == INVALID_CELL_ITEM or character == null:
		return false
	var c:CharacterBase = character.instantiate()
	add_child(c)
	c.position = map_to_local(pos)
	c.setLevelMap(self)
	return true

func randomCell()->Vector3i:
	while true:
		var cellPos = Vector3i(randi_range(-mapSize,mapSize),0,randi_range(-mapSize,mapSize))
		var floorID := mesh_library.find_item_by_name("Floor")
		if get_cell_item(cellPos) == floorID:
			return cellPos + Vector3i.UP
	return Vector3i.UP

func fillFloor()->void:
	var floorID := mesh_library.find_item_by_name("Floor")
	set_cell_item(Vector3i.ZERO, floorID, 0)
	var limit:bool = true
	while limit:
		var floors:Array[Vector3i]
		for i in range(-mapSize,mapSize):
			for j in range(-mapSize,mapSize):
				if get_cell_item(Vector3i(i,0,j)) == floorID:
					floors.append(Vector3i(i,0,j))
		for f in floors:
			if limit:
				limit = fillNeighbours(f.x, f.z)
	# Walls and the rest will be on fillLayer

func fillNeighbours(x:int,z:int)->bool:
	var floorID := mesh_library.find_item_by_name("Floor")
	if get_cell_item(Vector3i(x,0,z)) == floorID:
		for i in range(x-1,x+2): for j in range(z-1,z+2):
			if i < -mapSize or i > mapSize-1 or j < -mapSize or j > mapSize-1: return false
			if randi_range(0, 100) < 25:
				set_cell_item(Vector3i(i,0,j), floorID, 0)
	return true

func _on_limit_body_entered(body: Node3D) -> void:
	print(body)
	body.global_position = randomCell()
