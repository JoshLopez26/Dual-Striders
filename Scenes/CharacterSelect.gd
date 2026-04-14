extends Node2D

var select = 0
var menu = 0
var button = 0
var hud_col = [Color8(0, 4, 104, 255), Color8(255, 78, 0, 255)]

##On game start
func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	if UpdateValues.music == true:
		$Menu.play()
	select = 0
	randomize()

##Main Function for CharacterSelect Scene (Choose menu to display)
func _process(delta):
	$BG/Grids.bg(delta)
	$BG/BGcolor.bgCol(delta)
	UpdateValues.fullscreen()
	if menu == 0:
		mainMenu()
	elif menu == 1:
		characterSelect()
	else:
		options()

##Parent function for main menu
func mainMenu():
	displayMenu("MainMenu/Buttons")
	if Input.is_action_just_pressed("z"):
		if UpdateValues.sound == true:
			$Sounds/confirm.play()
		if button == 0 or button == 1:
			$VersionNum.visible = false
			$MainMenu.visible = false
			$Title.visible = false
			$Charas.visible = true
			UpdateValues.is_pvp = button
			$Charas/HUD/PlayerIndicators/P2.frame = UpdateValues.is_pvp + 1
			menu = 1
			select = -1
		elif button == 2:
			$MainMenu.visible = false
			$Options.visible = true
			menu = 2
			button = 0
		else:
			get_tree().quit()
	inputMenu()
	clampMenu("MainMenu/Buttons")

##Keeps buttons from going past their limits
func clampMenu(clampNode):
	if button < 0:
		button = get_node(clampNode).get_child_count() - 1
	elif button >= get_node(clampNode).get_child_count():
		button = 0

##Controls for main menus
func inputMenu():
	if Input.is_action_just_pressed("battle_down"):
		if UpdateValues.sound == true:
			$Sounds/cursor.play()
		button += 1
	if Input.is_action_just_pressed("battle_up"):
		if UpdateValues.sound == true:
			$Sounds/cursor.play()
		button -= 1

##Displays main menu
func displayMenu(nodename):
	var parent = get_node(nodename)
	for i in range(parent.get_child_count()):
		var but = parent.get_child(i)
		var txt = but.get_child(0)
		if i == button:
			but.frame = 1
			txt.add_theme_color_override("font_color", hud_col[1])
		else:
			but.frame = 0
			txt.add_theme_color_override("font_color", hud_col[0])

##Parent function for options
func options():
	displayMenu("Options/Buttons")
	if Input.is_action_just_pressed("z"):
		if button == 0:
			if UpdateValues.sound == true:
				$Sounds/confirm.play()
			if UpdateValues.music == true:
				$Menu.stop()
			elif UpdateValues.music == false:
				$Menu.play()
			UpdateValues.music = !UpdateValues.music
		elif button == 1:
			UpdateValues.sound = !UpdateValues.sound
			if UpdateValues.sound == true:
				$Sounds/confirm.play()
		else:
			if UpdateValues.sound == true:
				$Sounds/deny.play()
			$MainMenu.visible = true
			$Options.visible = false
			menu = 0
			button = 2
	if Input.is_action_just_pressed("x"):
		$MainMenu.visible = true
		$Options.visible = false
		menu = 0
		button = 2
		if UpdateValues.sound == true:
			$Sounds/deny.play()
	inputMenu()
	clampMenu("Options/Buttons")
	displayOptions()

##Displays options
func displayOptions():
	if UpdateValues.music == true:
		$Options/Buttons/Button/ButtonTXT.text = "Music: ON"
	else:
		$Options/Buttons/Button/ButtonTXT.text = "Music: OFF"
	if UpdateValues.sound == true:
		$Options/Buttons/Button2/ButtonTXT.text = "Sound: ON"
	else:
		$Options/Buttons/Button2/ButtonTXT.text = "Sound: OFF"

##Parent function for character select screen
func characterSelect():
	if Input.is_action_just_pressed("x"):
		if UpdateValues.sound == true:
			$Sounds/deny.play()
		select -= 1
		if select < 0:
			$VersionNum.visible = true
			$Title.visible = true
			$MainMenu.visible = true
			$Charas.visible = false
			menu = 0
	#Start game-------------------------------------------
	if Input.is_action_just_pressed("z"):
		if select >= 0 and UpdateValues.sound == true:
			$Sounds/confirm.play()
		if select <= 0:
			select += 1
		else:
			$Menu.stop()
			UpdateValues.next_scene("res://Scenes/Battle.tscn")
	pickCharacter()
	clampChara()
	displayChara()

##Take user input to select between characters or pick a random one
func pickCharacter():
	if Input.is_action_just_pressed("battle_up"):
		if UpdateValues.sound == true:
			$Sounds/cursor.play()
		Roster.chara[select] = Roster.chara[select] - 1
	if Input.is_action_just_pressed("battle_down"):
		if UpdateValues.sound == true:
			$Sounds/cursor.play()
		Roster.chara[select] = Roster.chara[select] + 1

##restricts values
func clampChara():
	if Roster.chara[select] > Roster.roster.size() - 1:
		Roster.chara[select] = 0
	elif Roster.chara[select] < 0:
		Roster.chara[select] = Roster.roster.size() - 1
	if select < 0:
		select = 0

##func name says it all
func displayChara():
	for i in $Charas/HUD/moves.get_child_count():
		var names = get_node("Charas/HUD/moves").get_child(0)
		var costs = get_node("Charas/HUD/moves").get_child(1)
		var descs = get_node("Charas/HUD/moves").get_child(2)
		names.get_child(i).text = Roster.roster[Roster.chara[select]][1][i + 1]
		costs.get_child(i).text = "Cost: " + str(Roster.moveset[Roster.chara[select]][1][i]) + " SP"
		descs.get_child(i).text = Roster.moveset[Roster.chara[select]][0][i]
	for i in $Charas/HUD/Characters.get_child_count():
		var spr = get_node("Charas/HUD/Characters").get_child(i)
		if select >= i:
			spr.visible = true
			spr.frame = Roster.chara[i]
		else:
			spr.visible = false
	$Charas/HUD/RosterNum.text = "<  " + str(Roster.chara[select] + 1) + " / " + str(len(Roster.roster[0][0])) + "  >"
	$Charas/HUD/CharacterName.text = Roster.roster[Roster.chara[select]][0]
	$Charas/HUD/CharacterHP.text = Roster.roster[Roster.chara[select]][1][0]

#Loop music
func _on_Menu_finished():
	if UpdateValues.music == true:
		$Menu.play()
