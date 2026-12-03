extends CanvasLayer

@onready var hpBar := $Control/ProgressBar
@onready var score := $Control/Label

func updateHP(hp:float, maxHP:float)->void:
	hpBar.value = 100.0 * hp / maxHP

func updateScore(points:int)->void:
	score.text = "Score: "
	score.text += points
