extends Node
##DON'T MODIFY THESE
##Global variables any script can access with UpdateValues.var_you_want
##Each list holds two values, index 0 - Player, index 1 - Enemy
var hp = [0, 0]
var sp = [0, 0]
var proc = [0, 0]
var is_crit = [0, 0]
var last_atk = [0, 0]
var last_atk_type = [0, 0]
var temp_num = [0, 0]
var deal = [0, 0]
var turn = [0, 1]
## 1 == true, 2 == false
var is_pvp = 0
##variable used for TextManager.gd
var is_attacking = 0
var skip_text = [false, false]
##general
var music = true
var sound = true

var wintxt = [["YOU WIN!", "YOU LOSE!", "DRAW"],["PLAYER 1 WINS!", "PLAYER 2 WINS!", "DRAW"]]

##Fullscreen scene
func fullscreen():
	if Input.is_action_just_pressed("f"):
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

##Load scene you ask give as string
func next_scene(scene):
	var change_scene = get_tree().change_scene_to_file(scene)
	if change_scene != 0:
		print("ERROR: ", change_scene)

##Resets all varibles for a new fight (called in BattleScript.gd)
func reset():
	UpdateValues.is_attacking = -1
	UpdateValues.skip_text = 0
	for i in 2:
		UpdateValues.hp[i] = Roster.rosHP[Roster.chara[i]]
		UpdateValues.sp[i] = 0
		UpdateValues.proc[i] = 1
		UpdateValues.is_crit[i] = 0
		UpdateValues.temp_num[i] = 0
		UpdateValues.deal[i] = 0
