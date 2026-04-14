extends Node2D
#################################################################################
# Global script that contains all character data that any scene can access
# Every character has 3 unique moves (+ Defend), more won't work
# To add a new one, add to the end of each array as the order matters (DON'T MOVE THEM)
# Instructions are in comments above the array
# Increment every first index within array value such as effect[3] by 1
# If your move doesn't fit a catagory in mType, you have to create a custom case in TextManager.gd and Moves.gd (Instructions will be in each to help)
#################################################################################
##Hp for each hero
var rosHP = [120, 100, 135, 110, 95]
##Characters output values for moveset[-][3] index (copies straight from this)
var effect = [[10, 250 as float, 30, 0],
[12, 25, 35, 0],
[10, 20, 20, 0],
[10, 200 as float, 25, 0],
[10, 45, 40, 0]]
##Characters and their HP(string) and moveset
##roster[character][character name][stats]
var roster = [["Lotus", [str(rosHP[0]) + " HP", "Corrode", "Impair", "Meditate"]],
["Scrappy", [str(rosHP[1]) + " HP", "Tail Whip", "Pierce", "Self Repair"]],
["Chance", [str(rosHP[2]) + " HP", "Punch", "Shockwave", "Remold"]],
["Hazel", [str(rosHP[3]) + " HP", "Punch", "Lullaby", "Melody"]],
["Ofi", [str(rosHP[4]) + " HP", "Corrode", "Migraine", "Soulreap"]]]
##moveset[character][0 = move descriptions, 1 = SP cost, 2 = Hit accuracy, 3 = effect(COPY AND DONT CHANGE, only change [] to correct index), 4 = crit bonus]
var moveset = [[["Deals " + str(effect[0][0]) + " HP to enemy" , "Next attack will deal " + str(effect[0][1]) + "% damage to enemy", "Self heal " + str(effect[0][2]) + " HP"],[0, 40, 55, 0],[90, 100, 100, 100],effect[0],[4]],
[["Deals " + str(effect[1][0]) + " HP to enemy", "Deals " + str(effect[1][1]) + " HP to enemy", "Self heal " + str(effect[1][2]) + " HP"],[0, 25, 60, 0],[90, 50, 100, 100],effect[1],[5]],
[["Deals " + str(effect[2][0]) + " HP to enemy", "Deals " + str(effect[2][1]) + " HP to enemy", "Self heal " + str(effect[2][2]) + " HP"],[0, 20, 40, 0],[85, 60, 100, 100],effect[2],[5]],
[["Deals " + str(effect[3][0]) + " HP to enemy", "Next attack will deal " + str(effect[3][1]) + "% damage to enemy", "Self heal " + str(effect[3][2]) + " HP and reduce damage taken by 50%"],[0, 35, 50, 0],[85, 100, 100, 100],effect[3],[4]],
[["Deals " + str(effect[4][0]) + " HP to enemy", "Deals " + str(effect[4][1]) + " HP to enemy", "Removes all enemy SP and heals Ofi " + str(effect[4][2]) + " HP"],[0, 50, 100, 0],[90, 75, 100, 100],effect[4],[4]]]
##mType determines what type of move was used to easily pick text and move code
##mtype[character][-1 = attack missed, 0 = def, 1 = atk, 2 = heal, 3 = lower def, 5 = other, 6 = unknown]
var mtype = [[1, 3, 2, 0],
[1, 1, 2, 0],
[1, 1, 2, 0],
[1, 3, 5, 0],
[1, 1, 5, 0]]
##sounds attached tp each attack
var moveSound = [[0, 1, 2],
[3, 4, 5],
[3, 6, 7],
[3, 10, 11],
[0, 8, 9]]
#chara[0 = player, 1 = bot], set in CharacterSelect.gd [DON"T MODIFY CHARA]
var chara = [0, 0]
