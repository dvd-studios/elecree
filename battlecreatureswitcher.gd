extends CanvasLayer
class_name CreatureSwitcher

var page: int = 0
var select: int = 1

export var default_color: Color = Color(0, 0, 0)
export var select_color: Color = Color(1, 1, 1)

func _ready():
	self.visible = false
	get_node("TileMap").visible = false

func get_attack(pg: int, number: int) -> String:
	var order: int = (pg * 3) + number
	if order <= 0:
		return ""
	else:
		if get_parent().get_node("PlayerElecree").data.attacks.size() < order:
			return ""
		else:
			return get_parent().get_node("PlayerElecree").data.attacks[order - 1]

func get_creature_and_deets(number: int) -> String:
	var creature: Elecree = TEAM.team[number - 1]
	var status: String = ""

	if creature == null:
		return ""
	else:
		if creature.currenthp <= 0:
			return creature.get_name() + " :L" + str(creature.level) + " KO"
		return creature.get_name() + " :L" + str(creature.level) + " " + Creatures.status_to_string(creature.status) + " HP: " + str(creature.currenthp) + "/" + str(creature.stathp)

func _process(delta):
	get_node("VBoxContainer/Label").text = get_creature_and_deets(1)
	get_node("VBoxContainer/Label2").text = get_creature_and_deets(2)
	get_node("VBoxContainer/Label3").text = get_creature_and_deets(3)
	get_node("VBoxContainer/Label4").text = get_creature_and_deets(4)
	get_node("VBoxContainer/Label5").text = get_creature_and_deets(5)
	get_node("VBoxContainer/Label6").text = get_creature_and_deets(6)
	get_node("VBoxContainer/Label7").text = get_creature_and_deets(7)
	
	
	if self.visible && Input.is_action_just_pressed("ui_down") && !get_node("CreatureDetails").visible:
		select += 1 if select < 7 && (get_creature_and_deets(select + 1) != "") else 0
	
	if self.visible && Input.is_action_just_pressed("ui_up") && !get_node("CreatureDetails").visible:
		select -= 1 if select > 1 && (get_creature_and_deets(select - 1) != "") else 0
	
	if self.visible && !get_node("CreatureDetails").visible:
		
		if Input.is_action_just_pressed("ui_accept"): # Do later: Summary before switching
			get_node("CreatureDetails").wait_and_show()
			get_node("CreatureDetails").creature = select - 1
			get_node("CreatureDetails").creature_changed()
#			print("Running switching operation")
#			visible = false
#			get_node("TileMap").visible = false
#			yield(get_parent().get_node("PlayerElecree").switch_creature(select - 1), "completed")
#			#get_parent().get_node("PlayerElecree").data.attack(get_parent().get_node("OpposingElecree").data, get_attack(page, select))
#			#get_node("TileMap").visible = false
#			get_parent().lock = 0
	
		elif Input.is_action_just_pressed("ui_cancel"): # elif to avoid conflicts between accept and cancel
			if get_parent().get_node("PlayerElecree").data.currenthp > 0:
				self.visible = false
				get_parent().lock = 1
	
	get_node("VBoxContainer/Label" ).add_color_override("font_color", select_color if select == 1 else default_color)
	get_node("VBoxContainer/Label2").add_color_override("font_color", select_color if select == 2 else default_color)
	get_node("VBoxContainer/Label3").add_color_override("font_color", select_color if select == 3 else default_color)
	get_node("VBoxContainer/Label4").add_color_override("font_color", select_color if select == 4 else default_color)
	get_node("VBoxContainer/Label5").add_color_override("font_color", select_color if select == 5 else default_color)
	get_node("VBoxContainer/Label6").add_color_override("font_color", select_color if select == 6 else default_color)
	get_node("VBoxContainer/Label7").add_color_override("font_color", select_color if select == 7 else default_color)

func switch_creature():
	if get_parent().get_node("PlayerElecree").data != TEAM.team[select - 1] && TEAM.team[select - 1].currenthp > 0:
			print("Running switching operation")
			visible = false
			get_node("TileMap").visible = false
			get_node("CreatureDetails").visible = false
			get_parent().get_node("Attack Selector").select = 1
			get_parent().get_node("Attack Selector").page = 0
			yield(get_parent().get_node("PlayerElecree").switch_creature(select - 1), "completed")
			get_parent().lock = 0


func wait_and_show():
	yield(get_tree(), "idle_frame")
	visible = true
	get_node("TileMap").visible = true
