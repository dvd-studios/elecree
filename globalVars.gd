extends Node
class_name Globals

var currentScene: String
#var destinationScene: String
var posMod: Vector2
var currentPos: Vector2
var cutscenePlaying: bool
var closestInteractable: String = "null"
var devCode: int = 0
var devMode: bool = false
var last_e_center: String = "rebirthECenter"
var last_pos: Vector2
var last_loc: String
var wildgen: Array
var wild: bool
var win_flag: String
var battler_name: String
var prize_credits: int
var opponent_creatures: Array
var e_device_caught: Array = []
var real_time: float = 0
var time: String
var credits: int = 300
var player_name: String = "Fire" # Default player name, will be changeable in release
var flags: Array = []
var playing_as_ice: bool = false

const usabilities: Dictionary = {
	# MSB to LSB: Used on one of your creatures, usability in battle, usability out of battle
	"Capture Cube": 2,
	"Super Capture Cube": 2,
	"Health Potion": 7,
	"Stamina Potion": 7
}



# Called when the node enters the scene tree for the first time.
func _ready():
	print("Initialized globalVars.gd")
	cutscenePlaying = false


func get_usability_for_item(item: String) -> int:
	return usabilities.get(item, 0)

# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta):
#	pass

func deserialize_save():
	var save_file: File = File.new()
	print("Will it open?")
	print(save_file.open("user://savefile.dat", 3))
	print("Will it serialize?")
	var json: String = save_file.get_line()
	var dict: Dictionary = parse_json(json)
	devMode = dict["dev_mode"]
	last_e_center = dict["last_e_center"]
	e_device_caught = []
	for i in dict["caught_creatures"]:
		e_device_caught.push_back(int(i))
	real_time = dict["real_time"]
	credits = dict["credits"]
	player_name = dict["player_name"]
	TEAM.team = []
	for elc in dict["team"]:
		if elc != null:
			var creature: Elecree = Elecree.new(0,0,0,0,0,0,0)
			TEAM.team.push_back(creature)
			creature.deserialize(elc)
		else:
			TEAM.team.push_back(null)
	_warpPlayer(Vector2(dict["x_position"], dict["y_position"]), dict["current_scene"])
	playing_as_ice = dict["playing_as_ice"]
	if playing_as_ice:
		BATTLER_CARD.get_node("CanvasLayer/Sprite").texture = load("res://OverSprites/sheet_ice.png")
	BAG.item_bag = dict["bag"]
	BAG.key_items = dict["key_items"]
	flags = dict["flags"]
	TEAM.creature_box = []
	for elc in dict["creature_box"]:
		var creature: Elecree = Elecree.new(0,0,0,0,0,0,0)
		TEAM.creature_box.push_back(creature)
		creature.deserialize(elc)
	BATTLER_CARD.get_node("CanvasLayer/Label").refresh()

func serialize_save() -> Dictionary:
	var output: Dictionary = {}
	output["current_scene"] = get_tree().current_scene.filename
	output["dev_mode"] = devMode
	output["last_e_center"] = last_e_center
	output["caught_creatures"] = e_device_caught
	output["real_time"] = real_time
	output["credits"] = credits
	output["player_name"] = player_name
	output["x_position"] = get_node(String(get_tree().current_scene.get_path()) + "/Player").global_position.x
	output["y_position"] = get_node(String(get_tree().current_scene.get_path()) + "/Player").global_position.y
	output["playing_as_ice"] = playing_as_ice
	output["team"] = []
	for elc in TEAM.team:
		if elc != null:
			output["team"].push_back(elc.serialize())
		else:
			output["team"].push_back(null)
	output["bag"] = BAG.item_bag
	output["flags"] = flags
	output["key_items"] = BAG.key_items
	output["creature_box"] = []
	for elc in TEAM.creature_box:
		output["creature_box"].push_back(elc.serialize())
	return output

func _warpPlayer(destination: Vector2, destination_scene: String, relative: bool = false):
	if relative:
		destination += get_node(String(get_tree().current_scene.get_path()) + "/Player").global_position
	if destination_scene.begins_with("res://"): 
		get_tree().change_scene(destination_scene)
	else:
		get_tree().change_scene("res://" + destination_scene + ".tscn")
	yield(get_tree(), "idle_frame")
	get_node(String(get_tree().current_scene.get_path()) + "/Player").global_position = destination
	get_node(String(get_tree().current_scene.get_path()) + "/Player/Sprite").global_position = get_node(String(get_tree().current_scene.get_path()) + "/Player").global_position
	get_node(String(get_tree().current_scene.get_path()) + "/Player/CollisionShape2D").global_position = get_node(String(get_tree().current_scene.get_path()) + "/Player").global_position
	

func start_wild_battle(creature: Elecree, lastPos: Vector2, lastLoc: String):
	cutscenePlaying = true
	last_pos = lastPos
	last_loc = lastLoc
	if devMode:
		GIMMICKS.gate_number = 1
		get_tree().change_scene("res://Joejoe/GladridgeCity/gatebattle.tscn")
	else:
		GIMMICKS.gate_number = 0
		get_tree().change_scene("res://battle.tscn")
	wild = true
	opponent_creatures = [creature, null, null, null, null, null, null]

func start_battler_battle(creatures: Array, lastPos: Vector2, lastLoc: String, win_flag: String, battler_name: String, prize_credits: int, gimmick: int = 0):
	cutscenePlaying = true
	last_pos = lastPos
	last_loc = lastLoc
	self.win_flag = win_flag
	self.battler_name = battler_name
	self.prize_credits = prize_credits
	opponent_creatures = creatures
	if gimmick == 1 || devMode:
		GIMMICKS.gate_number = 1
		get_tree().change_scene("res://Joejoe/GladridgeCity/gatebattle.tscn")
	else:
		GIMMICKS.gate_number = 0
		get_tree().change_scene("res://battle.tscn")
	wild = false

func get_flag(what: String) -> bool:
	return flags.has(what)

func set_flag(what: String, set: bool):
	if set != flags.has(what):
		if set:
			flags.push_back(what)
		else:
			flags.pop_at(flags.find(what))


func leading_zero(input: String) -> String:
	if input.length() == 1:
		return "0" + input
	else:
		return input

func _process(delta):
	
	real_time += delta
	var seconds: int = int(real_time)
	time = str(seconds / 60) + ":" + leading_zero(str(seconds % 60))
	
	
	if devMode && Input.is_key_pressed(KEY_L):
		deserialize_save()
	
	if Input.is_key_pressed(KEY_B):
		print("Bag is open: " + String(BAG.visible))
		
	
	if Input.is_key_pressed(KEY_C):
		print(closestInteractable)
	
	if Input.is_action_just_pressed("ui_up") && (devCode == 0 || devCode == 1):
		devCode += 1
	elif Input.is_action_just_pressed("ui_down"):
		if (devCode == 2 || devCode == 3):
			devCode += 1
		else:
			devCode = 0
	elif Input.is_action_just_pressed("ui_left"):
		if (devCode == 4 || devCode == 6):
			devCode += 1
		else:
			devCode = 0
	elif Input.is_action_just_pressed("ui_right"):
		if (devCode == 5 || devCode == 7):
			devCode += 1
		else:
			devCode = 0
	elif Input.is_action_just_pressed("ui_cancel"):
		if (devCode == 8):
			devCode += 1
		else:
			devCode = 0
	elif Input.is_action_just_pressed("ui_accept"):
		if (devCode == 9):
			devCode += 1
			devMode = !devMode
			print("Developer mode set to " + str(devMode)) 
		devCode = 0
