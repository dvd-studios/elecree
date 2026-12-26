extends CanvasLayer
class_name TextboxManager

func show_text(text: String):
	text = text.replace("{playername}", GLOBAL_VARS.player_name)
	get_node("TextBox").show()
	get_node("TextBox/VBoxContainer/Label").text = text

func hide_text():
	get_node("TextBox").hide()
	get_node("TextBox/VBoxContainer/Label").text = ""
