extends Node2D

var new_text = ""
var button_bounds = [1,4]
var ui_button = 1
var controls = true
var winner = 0
var hud_col = [Color8(125, 125, 225, 255), Color8(255, 125, 125, 255)]

##Reset for battle
func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	UpdateValues.turn = [0, 1]
	if UpdateValues.music == true:
		$Music.play()
	randomize()
	controls = true
	winner = 0
	UpdateValues.reset()
	if UpdateValues.is_pvp == 0:
		hud_col[1] = Color8(255, 255, 125, 255)
	else:
		hud_col[1] = Color8(255, 125, 125, 255)
	visibility(true)
	$Fade.modulate = Color8(0, 0, 0, 0)
	stattxt()

##Main function for BattleScript
func _process(delta):
	if controls == true and winner <= 0:
		userInput()
	clampValues()
	setDisplay()
	UpdateValues.fullscreen()
	$BG/Grids.bg(delta)
	$BG/BGcolor.bgCol(delta)
	#End game
	if Input.is_action_just_pressed("next"):
		UpdateValues.next_scene("res://Scenes/CharacterSelect.tscn")

##Take user input for which and when to attack
func userInput():
	if Input.is_action_just_pressed("battle_up"):
		ui_button = ui_button - 1
		if UpdateValues.sound == true:
			$Char_moves/Sounds/Cursor.play()
	if Input.is_action_just_pressed("battle_down"):
		ui_button = ui_button + 1
		if UpdateValues.sound == true:
			$Char_moves/Sounds/Cursor.play()
	clampValues()
	if controls == true:
		if ui_button > button_bounds[1]:
			ui_button = button_bounds[0]
		elif ui_button < button_bounds[0]:
			ui_button = button_bounds[1]
	if Input.is_action_just_pressed("z") and UpdateValues.sp[UpdateValues.turn[0]] >= Roster.moveset[Roster.chara[UpdateValues.turn[0]]][1][ui_button - 1]:
		if UpdateValues.sound == true:
			$Char_moves/Sounds/confirm.play()
		abilities()
	elif Input.is_action_just_pressed("z") and UpdateValues.sp[UpdateValues.turn[0]] < Roster.moveset[Roster.chara[UpdateValues.turn[0]]][1][ui_button - 1] and UpdateValues.sound == true:
		$Char_moves/Sounds/deny.play()

##Call 'pickAbility' func in Moves.gd and switch to text box mode
func abilities():
	var temp = ui_button - 1
	$BattleHUD/Moves.pickAbility(temp, UpdateValues.turn[0])
	if UpdateValues.turn[0] == 0 and UpdateValues.is_pvp == 1:
		UpdateValues.turn = [1, 0]
		ui_button = 1
	else:
		controls = false
		ui_button = 0

##Clamp hp and sp
func clampValues():
	UpdateValues.hp[0] = clamp(UpdateValues.hp[0], 0, Roster.rosHP[Roster.chara[0]])
	UpdateValues.hp[1] = clamp(UpdateValues.hp[1], 0, Roster.rosHP[Roster.chara[1]])
	UpdateValues.sp[0] = clamp(UpdateValues.sp[0], 0, 100)
	UpdateValues.sp[1] = clamp(UpdateValues.sp[1], 0, 100)

##Update text and ui on screen
func setDisplay():
	$BattleHUD.frame = ui_button
	settxt()
	if controls == true and winner <= 0:
		if ui_button >= 1 and ui_button <= 3:
			$Char_moves.text = Roster.roster[Roster.chara[UpdateValues.turn[0]]][1][ui_button] + " - Cost: " + str(Roster.moveset[Roster.chara[UpdateValues.turn[0]]][1][ui_button - 1]) + " SP\n" + Roster.moveset[Roster.chara[UpdateValues.turn[0]]][0][ui_button - 1] + " (" +  str(Roster.moveset[Roster.chara[UpdateValues.turn[0]]][2][ui_button - 1]) + "% acc)"
		else:
			$Char_moves.text = "Defend - Cost: 0 SP\nNegates 50% of all damage taken and supplies 15 SP"
		var movesParent = get_node("BattleHUD/Moves")
		for i in movesParent.get_child_count():
			if movesParent.get_child(i).get_index() == ui_button - 1:
				movesParent.get_child(i).add_theme_color_override("font_color", Color8(255, 78, 0, 255))
			else:
				movesParent.get_child(i).add_theme_color_override("font_color", Color8(0, 4, 104, 255))
	else:
		if winner <= 0:
			textPrompt()
		for i in $BattleHUD/Moves.get_child_count():
			var temptxt = get_node("BattleHUD/Moves").get_child(i)
			temptxt.add_theme_color_override("font_color", Color8(0, 4, 104, 255))

##When in text box mode, call 'new_text' in TextManager.gs and update text box to result
func display_text():
	new_text = $Char_moves.new_text(new_text)
	$Char_moves.text = new_text

##Hit Space to see next text box, once through return to battle or determine winner
func textPrompt():
	UpdateValues.turn = [0, 1]
	$BattleHUD/TextBackdrop/Indicator.visible = true
	if Input.is_action_just_pressed("z") or Input.is_action_pressed("x"):
		UpdateValues.is_attacking += 1
		if UpdateValues.is_attacking == 1:
			$BattleHUD/Moves.useAbility(0, 1)
		if UpdateValues.is_attacking == 3:
			$BattleHUD/Moves.useAbility(1, 0)
		display_text()
	if UpdateValues.is_attacking >= 4:
		$BattleHUD/TextBackdrop/Indicator.visible = false
		UpdateValues.is_attacking = -1
		for i in range(-1,1):
			UpdateValues.deal[i] = 0
		ui_button = 1
		controls = true
		if UpdateValues.hp[UpdateValues.turn[0]] <= 0 or UpdateValues.hp[UpdateValues.turn[1]] <= 0:
			pickWinner()

##Picks winner of the match
func pickWinner():
	if UpdateValues.hp[UpdateValues.turn[0]] > 0 and UpdateValues.hp[UpdateValues.turn[1]] <= 0:
		$Fade.modulate = Color8(22, 0, 78, 150)
		winner = 1
		$Char_moves.text = UpdateValues.wintxt[UpdateValues.is_pvp][0]
	elif UpdateValues.hp[UpdateValues.turn[0]] <= 0 and UpdateValues.hp[UpdateValues.turn[1]] > 0:
		$Fade.modulate = Color8(100, 0, 0, 150)
		winner = 2
		if UpdateValues.is_pvp == 1:
			UpdateValues.turn = [1, 0]
		$Char_moves.text = UpdateValues.wintxt[UpdateValues.is_pvp][1]
	elif UpdateValues.hp[UpdateValues.turn[0]] <= 0 and UpdateValues.hp[UpdateValues.turn[1]] <= 0:
		$Fade.modulate = Color8(0, 0, 0, 175)
		winner = 3
		$Char_moves.text = UpdateValues.wintxt[UpdateValues.is_pvp][2]
	ui_button = 0
	visibility(false)
	$Char_moves/Timer.start(3)

##Update color and text depending on player or enemy turn
func settxt():
	var lc = 0
	stattxt()
	for i in range(0, 3, 2):
		if UpdateValues.turn[lc] == 0:
			$BattleHUD/Names/Enemy_name.add_theme_color_override("font_color", hud_col[0])
			get_node("BattleHUD/Player_Indicators").get_child(lc).frame = 0
			get_node("BattleHUD/Stats").get_child(i).add_theme_color_override("font_color", hud_col[0])
			get_node("BattleHUD/Stats").get_child(i + 1).add_theme_color_override("font_color", hud_col[0])
		else:
			$BattleHUD/Names/Enemy_name.add_theme_color_override("font_color", hud_col[1])
			get_node("BattleHUD/Player_Indicators").get_child(lc).frame = UpdateValues.is_pvp + 1
			get_node("BattleHUD/Stats").get_child(i).add_theme_color_override("font_color", hud_col[1])
			get_node("BattleHUD/Stats").get_child(i + 1).add_theme_color_override("font_color", hud_col[1])
		lc += 1

##changes text from settxt()
func stattxt():
	var lc = 0
	$BattleHUD/Names/Char_name.text = Roster.roster[Roster.chara[UpdateValues.turn[0]]][0]
	$BattleHUD/Names/Enemy_name.text = Roster.roster[Roster.chara[UpdateValues.turn[1]]][0]
	for i in $BattleHUD/Moves.get_child_count() - 1:
		get_node("BattleHUD/Moves").get_child(i).text = Roster.roster[Roster.chara[UpdateValues.turn[0]]][1][i + 1]
	for i in range(0, 3, 2):
		get_node("BattleHUD/Stats").get_child(i).text = str(UpdateValues.hp[UpdateValues.turn[lc]]) + " / " + str(Roster.rosHP[Roster.chara[UpdateValues.turn[lc]]]) + " HP"
		get_node("BattleHUD/Stats").get_child(i + 1).text = str(UpdateValues.sp[UpdateValues.turn[lc]]) + " / 100 SP   DMG: " + str(UpdateValues.proc[UpdateValues.turn[lc]] * 100) + "%"
		lc += 1

##toggles visibility of some UI elements
func visibility(tf):
	$BattleHUD/Player_Indicators.visible = tf
	$BattleHUD/Names/Enemy_name.visible = tf
	$BattleHUD/Stats.visible = tf

#End game after 3 second end timer
func _on_Timer_timeout():
	$Music.stop()
	UpdateValues.next_scene("res://Scenes/CharacterSelect.tscn")

#Loop music
func _on_Music_finished():
	if UpdateValues.music == true:
		$Music.play()
