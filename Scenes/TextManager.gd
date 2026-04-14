extends Label

var sound = null
var soundplayed = false
##Determine which text to display after attack (Called from BattleScript.gd)
##Move used followed by next text with result, repeat for enemy (4 steps, defend skips results)
func new_text(txt):
	if UpdateValues.is_attacking == 0:
		txt = used(txt, 0)
	if UpdateValues.is_attacking == 1:
		txt = result(txt, 0, 1)
	if UpdateValues.is_attacking == 2:
		txt = used(txt, 1)
	if UpdateValues.is_attacking == 3:
		txt = result(txt, 1, 0)
	return(txt)

##Return text for attack used. If defend, return text and skip to next move
func used(txt, tkn):
	if UpdateValues.last_atk[tkn] <= 2:
		txt = Roster.roster[Roster.chara[tkn]][0] + " uses " + Roster.roster[Roster.chara[tkn]][1][UpdateValues.last_atk[tkn] + 1]
		if UpdateValues.sound == true:
			sound = get_node("Sounds/Move").get_child(Roster.moveSound[Roster.chara[tkn]][UpdateValues.last_atk[tkn]])
			sound.play()
	else:
		txt = Roster.roster[Roster.chara[tkn]][0] + " uses Defend"
		if UpdateValues.sound == true:
			sound = get_node("Sounds/confirm")
			sound.play()
	return(txt)

##Return description of attack and its result
func result(txt, tkn, dlt):
	if UpdateValues.last_atk_type[tkn] == -1:
		txt = Roster.roster[Roster.chara[tkn]][0] + " misses " + Roster.roster[Roster.chara[tkn]][1][UpdateValues.last_atk[tkn] + 1]
		if UpdateValues.sound == true:
			sound = get_node("Sounds/miss")
			sound.play()
	elif UpdateValues.last_atk_type[tkn] == 0:
		txt = Roster.roster[Roster.chara[tkn]][0] + " stands on guard"
		if UpdateValues.sound == true:
			sound = get_node("Sounds/confirm")
			sound.play()
	elif UpdateValues.last_atk_type[tkn] == 1:
		var playcrit = 0
		if UpdateValues.is_crit[tkn] == 1:
			playcrit = 2
		txt = Roster.roster[Roster.chara[dlt]][0] + " takes " + str(UpdateValues.temp_num[tkn]) + " HP of damage"
		if UpdateValues.sound == true:
			sound = get_node("Sounds/Effect_Dmg").get_child(dlt + playcrit)
			sound.play()
	elif UpdateValues.last_atk_type[tkn] == 2:
		txt = Roster.roster[Roster.chara[tkn]][0] + " gains " + str(UpdateValues.temp_num[tkn]) + " HP" 
		if UpdateValues.sound == true:
			sound = get_node("Sounds/heal")
			sound.play()
	elif UpdateValues.last_atk_type[tkn] == 3:
		txt = "Next attack will deal " + str(UpdateValues.temp_num[tkn]) + "% damage to " + Roster.roster[Roster.chara[dlt]][0]
		if UpdateValues.sound == true:
			sound = get_node("Sounds/confirm")
			sound.play()
	elif UpdateValues.last_atk_type[tkn] == 5:
		######################################################################
		# Special attack cases go below
		# If just one unique attack for character, copy the first elif and change it to chracter index. If two or more, you have to determine which character and move was used
		# Once if-else is done, set 'txt' to whatever you want, look around this script for reference
		######################################################################
		if Roster.roster[Roster.chara[tkn]][0] == Roster.roster[3][0]:
			txt = Roster.roster[Roster.chara[tkn]][0] + " gains " + str(UpdateValues.temp_num[tkn]) + " HP and stands on guard"
			if UpdateValues.sound == true:
				sound = get_node("Sounds/heal")
				sound.play()
		elif Roster.roster[Roster.chara[tkn]][0] == Roster.roster[4][0]:
			txt = Roster.roster[Roster.chara[dlt]][0] + " loses all their SP and " + Roster.roster[Roster.chara[tkn]][0] + " gains " + str(UpdateValues.temp_num[tkn]) + " HP"
			if UpdateValues.sound == true:
				sound = get_node("Sounds/heal")
				sound.play()
	elif UpdateValues.last_atk_type[tkn] == 6:
		if UpdateValues.sound == true:
			sound = get_node("Sounds/confirm")
			sound.play()
		txt = "MOVE UNKNOWN"
	return(txt)
