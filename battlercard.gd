extends Label
class_name BattlerCard

export var gate_1_medallion_tile: int = 318
export var gate_1_medallion_x: int = 2
export var gate_1_medallion_y: int = 7
export var gate_1_medallion_flag: String = "medallion:arc_medallion"

func _ready():
	refresh()

func _process(delta: float):
	text = "NAME: " + GLOBAL_VARS.player_name + "\nCREDITS: " + str(GLOBAL_VARS.credits) + "\nE-DEVICE: " + str(GLOBAL_VARS.e_device_caught.size()) + "/70\nTIME: " + GLOBAL_VARS.time
	if Input.is_action_just_pressed("ui_cancel") && get_parent().visible == true:
		get_parent().get_node("TileMap").visible = false
		get_parent().visible = false
		GLOBAL_VARS.cutscenePlaying = false

func refresh():
	if GLOBAL_VARS.get_flag(gate_1_medallion_flag):
		get_parent().get_node("TileMap").set_cell(gate_1_medallion_x, gate_1_medallion_y, gate_1_medallion_tile)
