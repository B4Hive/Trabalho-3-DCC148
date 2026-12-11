extends GridMap

var mapSize:int = 50

var TitleScene:PackedScene = load("res://scenes/ui/title_screen.tscn")
var PCScene:PackedScene = load("res://scenes/characters/pc.tscn")
var NPCScene:PackedScene = load("res://scenes/characters/npc.tscn")
@onready var NavRegion:NavigationRegion3D = $".."
@onready var exitConfirmation:ConfirmationDialog = $ConfirmationDialog

func _ready() -> void:
	fillFloor()
	#TODO fillLayer
	NavRegion.bake_navigation_mesh()
	placeCharacter(PCScene, Vector3i.UP)
	placeCharacter(NPCScene, randomCell())

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		exitConfirmation.show()
	if exitConfirmation.visible:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func placeCharacter(character:PackedScene, pos:Vector3i)->bool:
	if get_cell_item(pos+Vector3i.DOWN) == INVALID_CELL_ITEM or character == null:
		return false
	var c:CharacterBase = character.instantiate()
	c.position = map_to_local(pos)
	c.setLevelMap(self)
	add_child(c)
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

func fillNeighbours(x:int,z:int)->bool:
	var floorID := mesh_library.find_item_by_name("Floor")
	if get_cell_item(Vector3i(x,0,z)) == floorID:
		for i in range(x-1,x+2): for j in range(z-1,z+2):
			if i < -mapSize or i > mapSize-1 or j < -mapSize or j > mapSize-1: return false
			if randi_range(0, 100) < 10:
				set_cell_item(Vector3i(i,0,j), floorID, 0)
	return true

func _on_limit_body_entered(body: Node3D) -> void:
	if body is CharacterBase:
		body.global_position = randomCell()
		body.takeDamage()

func _on_confirmation_dialog_confirmed() -> void:
	get_tree().change_scene_to_packed(TitleScene)
