extends Node2D
class_name OpponentAI

onready var global = get_node("/root/GLOBAL_VARS")
onready var wildgen = global.wildgen

# Arrays for the AI
var low_stamina: Array = ["Defend", "Dust Cloud", "Flare", "Gust", "Leer", "Parastrike", "Peck", "Scratch", "Splash", "Tackle", "Tremor", "Zap"]
var stamina_10: Array = ["Pyrobatics"]
var stamina_20: Array = []
var stamina_30: Array = []
var stamina_40: Array = []
var stamina_50: Array = []
var stamina_60: Array = []
var stamina_70: Array = []
var stamina_80: Array = []
var stamina_90: Array = []
var high_stamina: Array = []
var damaging_attacks: Array = ["Flare", "Gust", "Peck", "Pyrobatics", "Splash", "Tackle", "Tremor", "Zap"]


var party: Array = [null, null, null, null, null, null, null]
var data: Elecree
var test_int: int = 4

func _ready():
	for i in GLOBAL_VARS.opponent_creatures.size():
		if GLOBAL_VARS.opponent_creatures[i] is ElecreeTemplate:
			party[i] = GLOBAL_VARS.opponent_creatures[i].to_elecree()
		elif GLOBAL_VARS.opponent_creatures[i] is Elecree:
			party[i] = GLOBAL_VARS.opponent_creatures[i]
	data = party[0]

func get_attack_scores() -> Array:
	var attacks: Array = data.attacks.duplicate()
	var attack_scores: Array
	for i in attacks:
		attack_scores.push_back(0)
	for i in attacks.size():
		if low_stamina.has(attacks[i]):
			attack_scores[i] += 1 if data.currentst <= 10 else 0
		if stamina_10.has(attacks[i]):
			attack_scores[i] += 1 if data.currentst >= 10 else -(20 - data.currentst) / 10
		if stamina_20.has(attacks[i]):
			attack_scores[i] += 2 if data.currentst >= 20 else -(30 - data.currentst) / 10
		if stamina_30.has(attacks[i]):
			attack_scores[i] += 3 if data.currentst >= 30 else -(40 - data.currentst) / 10
		if stamina_40.has(attacks[i]):
			attack_scores[i] += 4 if data.currentst >= 40 else -(50 - data.currentst) / 10
		if stamina_50.has(attacks[i]):
			attack_scores[i] += 5 if data.currentst >= 50 else -(60 - data.currentst) / 10
		if stamina_60.has(attacks[i]):
			attack_scores[i] += 6 if data.currentst >= 60 else -(70 - data.currentst) / 10
		if stamina_70.has(attacks[i]):
			attack_scores[i] += 7 if data.currentst >= 70 else -(80 - data.currentst) / 10
		if stamina_80.has(attacks[i]):
			attack_scores[i] += 8 if data.currentst >= 80 else -(90 - data.currentst) / 10
		if stamina_90.has(attacks[i]):
			attack_scores[i] += 9 if data.currentst >= 90 else -(100 - data.currentst) / 10
		if damaging_attacks.has(attacks[i]):
			var player: Elecree = get_parent().get_node("PlayerElecree").data
			if player.currenthp <= float(player.stathp) / 10:
				attack_scores[i] += 3
			attack_scores[i] += int(log(player.statdf / player.floatdf) / log(1.5))
			attack_scores[i] += int(log(Creatures.multiplier(Creatures.get_element(attacks[i]), Creatures.data[player.species]["element"])) / log(1.5))
			if GIMMICKS.gate_number == 1 && GIMMICKS.alternator == 1 && Creatures.get_element(attacks[i]) == 3:
				attack_scores[i] -= 10
	return attack_scores
		
func sort_by_score(a, b) -> bool:
	var scores: Array = get_attack_scores()
	if scores[data.attacks.find(a)] < scores[data.attacks.find(b)]:
		return true
	elif scores[data.attacks.find(a)] > scores[data.attacks.find(b)]:
		return false
	else:
		return randi() % 2 == 0

func enemy_ai() -> String:
	var attacks: Array = data.attacks.duplicate()
	attacks.push_back("Defend")
	attacks.sort_custom(self, "sort_by_score")
	attacks.invert()
	return get_weighted_random(attacks)
	
func attack(target: Elecree, attack: String):
	if attack != "Defend":
		if GIMMICKS.gate_number == 1:
			if Creatures.get_element(attack) == 3:
				target = GIMMICKS.alternator_targets[GIMMICKS.alternator]
		yield(get_parent().display_text(["The opposing " + data.get_name() + " used " + attack + "!"]), "completed")
		var result = get_parent().display_text(data.attack(target, attack, true))
		if result is Object:
			yield(result, "completed")
	else:
		yield(get_parent().display_text(["The opposing " + data.get_name() + " defended!"]), "completed")
		data.defend()

var displaying_text: bool = false

func get_weighted_random(array: Array):
	randomize()
	for i in array:
		if randi() % 2 == 0:
			return i
	return array[-1]

func _process(delta: float):
	data.currentat = ceil(data.floatat)
	data.currentdf = ceil(data.floatdf)
	data.currentsp = ceil(data.floatsp)
	if data.currenthp <= 0 && !displaying_text && get_parent().get_node("PlayerElecree").data.currenthp > 0 && !get_parent().winning_sequence:
		displaying_text = true
		while get_parent().lock != 0:
			yield(get_tree(), "idle_frame")
		yield(get_parent().display_text(["The opposing " + data.get_name() + " is defeated!"]), "completed")
		for player in get_parent().creatures_that_will_gain_exp:
			if player.currenthp > 0:
				var player_exp: int = Creatures.data[data.species]["basexp"] * data.level
				player.experience += player_exp
				yield(get_parent().display_text([player.get_name() + " gained " + str(player_exp) + " EXP!"]), "completed")
				while player.experience >= Creatures.exp_to_next_level(player.level):
					print("EXP: " + str(player.experience) + " NEXT: " + str(Creatures.exp_to_next_level(player.level)))
					player.level_up()
					yield(get_parent().display_text([player.get_name() + "'s LV increased to " + str(player.level) + "!"]), "completed")
					if ![null, ""].has(Creatures.data[player.species]["attacks"].duplicate().pop_at(player.level - 1)):
						yield(get_parent().display_text([player.get_name() + " learned " + Creatures.data[player.species]["attacks"].duplicate().pop_at(player.level - 1) + "!"]), "completed")
						player.attacks.push_back(Creatures.data[player.species]["attacks"].duplicate().pop_at(player.level - 1))
		get_parent().creatures_that_will_gain_exp = []
		if ElecreeStatic.get_alive_creatures(party) != 0:
			data = party[ElecreeStatic.select_next_alive_creature(party)]
			yield(get_parent().display_text([data.get_name() + " was sent out!"]), "completed")
			get_parent().creatures_that_will_gain_exp.push_back(get_parent().get_node("PlayerElecree").data)
			if GIMMICKS.gate_number == 1:
				GIMMICKS.alternator_targets[1] = data
			get_parent().refresh_creatures()
			#print(data.currenthp)
			displaying_text = false
		else:
			displaying_text = false
			get_parent().win_battle()
