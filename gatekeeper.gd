extends NPC
class_name Gatekeeper

export var win_flag: String
export var battler_name: String
export var prize_money: int
export var team: Array
export var gimmick: int
export var medallion_flag: String

export var post_battle_flavor_text: Array
export var post_medallion_flavor_text: Array

var showing_post_battle_text: bool
var post_battle_number: int

func _ready():
	if GLOBAL_VARS.get_flag(medallion_flag):
		texts = post_medallion_flavor_text
		max_interact = texts.size()
	elif GLOBAL_VARS.get_flag(win_flag):
		GLOBAL_VARS.cutscenePlaying = true
		showing_post_battle_text = true
		TEXTBOX.show_text(post_battle_flavor_text[0])


func godot_3_is_stupid_and_does_not_know_how_to_override_process():
	if Input.is_action_just_pressed("ui_accept") && interact_number == max_interact && !GLOBAL_VARS.get_flag(win_flag):
		TEXTBOX.hide_text()
		var eteam: Array = []
		for si in team:
			eteam.push_back(ElecreeTemplate.make_random_elecree(si.a, si.b))
		GLOBAL_VARS.start_battler_battle(
			eteam,
			get_parent().get_node("Player").position,
			get_tree().current_scene.filename,
			win_flag,
			battler_name,
			prize_money,
			gimmick
		)
	elif Input.is_action_just_pressed("ui_accept") && showing_post_battle_text:
		post_battle_number += 1
		if post_battle_number < post_battle_flavor_text.size():
			TEXTBOX.show_text(post_battle_flavor_text[post_battle_number])
		else:
			GLOBAL_VARS.set_flag(medallion_flag, true)
			BATTLER_CARD.get_node("CanvasLayer/Label").refresh()
			TEXTBOX.hide_text()
			GLOBAL_VARS.cutscenePlaying = false
			showing_post_battle_text = false
			texts = post_medallion_flavor_text
			max_interact = texts.size()
	else:
		.godot_3_is_stupid_and_does_not_know_how_to_override_process()
