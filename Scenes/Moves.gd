extends Node

var crit_dmg = 0
##Use attack used by player (called by BattleScript.gd) or enemy (called further down)
func pickAbility(temp, tkn):
	reset(temp, tkn)
	endOfTurn(tkn, temp)

##Calculates if player or enemy lands a critical hit
func crit(ex_dmg, tkn):
	var crit_per = randf_range(1,5) as int
	if crit_per == 1:
		UpdateValues.is_crit[tkn] = 1
		return(ex_dmg)
	else:
		return(0)

##Reset temporary values to help calculate numbers
func reset(temp, tkn):
	UpdateValues.temp_num[tkn] = 0
	UpdateValues.is_crit[tkn] = 0
	crit_dmg = 0
	UpdateValues.last_atk[tkn] = temp
	UpdateValues.last_atk_type[tkn] = Roster.mtype[Roster.chara[tkn]][UpdateValues.last_atk[tkn]]

##At the end of the 'pickAbility' func, either calculate enemies moves, or finish turn by applying damage
func endOfTurn(tkn, atk):
	UpdateValues.sp[tkn] -= Roster.moveset[Roster.chara[tkn]][1][atk]
	UpdateValues.deal[tkn] = 1
	calculateHit(tkn)
	if UpdateValues.is_pvp == 0:
		pickMove()

##Calculate if attack lands
func calculateHit(tkn):
	var hit = randf_range(0, 100) as int
	if hit > Roster.moveset[Roster.chara[tkn]][2][UpdateValues.last_atk[tkn]]:
		UpdateValues.last_atk_type[tkn] = -1

##Choose enemy attack (It randomly picks between what it can afford)
func pickMove():
	while UpdateValues.deal[1] == 0:
		var temp = randf_range(0,4) as int
		if UpdateValues.sp[1] >= Roster.moveset[Roster.chara[1]][1][temp] and temp != 4:
			pickAbility(temp, 1)

##Apply calculated values
func useAbility(tkn, dlt):
	## val is shortcut for the used moves effect (ex. '20' dmg, '40' healing)
	var val = Roster.moveset[Roster.chara[tkn]][3][UpdateValues.last_atk[tkn]]
	if UpdateValues.last_atk_type[tkn] == 0:
		defend(tkn)
	elif UpdateValues.last_atk_type[tkn] == 1:
		attack(tkn, dlt)
	elif UpdateValues.last_atk_type[tkn] == 2:
		UpdateValues.temp_num[tkn] = val
		UpdateValues.hp[tkn] += val
	elif UpdateValues.last_atk_type[tkn] == 3:
		UpdateValues.temp_num[tkn] = val
		UpdateValues.proc[dlt] = val / 100
	elif UpdateValues.last_atk_type[tkn] == 5:
		specialCase(tkn, dlt, val)

##Move functions in order of index   \/
func defend(tkn):
	if UpdateValues.proc[tkn] <= 1:
		UpdateValues.proc[tkn] = 0.5
	else:
		UpdateValues.proc[tkn] /= 2
	UpdateValues.sp[tkn] += 15


func attack(tkn, dlt):
	crit_dmg = crit(Roster.moveset[Roster.chara[tkn]][4][0], tkn) as int
	UpdateValues.temp_num[tkn] = (Roster.moveset[Roster.chara[tkn]][3][UpdateValues.last_atk[tkn]] + crit_dmg)
	UpdateValues.temp_num[tkn] *= UpdateValues.proc[dlt]
	UpdateValues.hp[dlt] -= UpdateValues.temp_num[tkn]
	UpdateValues.proc[dlt] = 1
	UpdateValues.sp[dlt] += 7
	UpdateValues.sp[tkn] += 4

######################################################################
# Special attack cases go below
######################################################################
func specialCase(tkn, dlt, val):
	if Roster.chara[tkn] == 3:
		UpdateValues.proc[tkn] = 0.5
		UpdateValues.temp_num[tkn] = val
		UpdateValues.hp[tkn] += val
	elif Roster.chara[tkn] == 4:
		UpdateValues.sp[dlt] = 0
		UpdateValues.temp_num[tkn] = val
		UpdateValues.hp[tkn] += val
