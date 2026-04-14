extends Node2D

##The higher the # the slower the scroll
const BG_SPEED = 10

var bgPos = Vector2.ZERO
var cycle_speed = 1.5
var elap_time = 0

##Move background grid and round to nearest pixel
func bg(delta):
	var transV = Vector2.ZERO
	bgPos += (Vector2(2, 1) / BG_SPEED)
	if bgPos.x >= 1:
		bgPos.x = 0
		transV.x = 1
	if bgPos.y >= 1:
		bgPos.y = 0
		transV.y = 1
	self.translate(Vector2(transV.x, transV.y))
	if self.position.x >= 300:
		self.position.x = 0
	if self.position.y >= 300:
		self.position.y = 0
	transV = Vector2.ZERO
	elap_time += delta
	self.modulate = Color8(0, get_sine(1, 1), get_sine(4, 28), 255) 

func get_sine(amp, origin):
	return (sin(elap_time * cycle_speed) * amp) + amp + origin
