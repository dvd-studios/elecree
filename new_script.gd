extends Node2D
class_name StartingScript

onready var global = get_node("/root/GLOBAL_VARS")
onready var data = load("res://creatures.tres")


# Called when the node enters the scene tree for the first time.
func _ready():
	randomize() # No more predictable seeding!
	print("==[ Elecree v0.0.85.1 ]==")
	global.cutscenePlaying = true
	print(data.attack_list)

# Called every frame. 'delta' is the elapsed time since the previous frame.
# func _process(delta):
	# pass

# Will advance to game
func _process(delta):
	GLOBAL_VARS.cutscenePlaying = true
	if Input.is_action_pressed("ui_accept"):
		print("Switching to game...")
		get_tree().change_scene("res://new_or_load.tscn")
