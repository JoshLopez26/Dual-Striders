extends Sprite2D

var cycle_speed = 1.5
var elap_time = 0
	
func bgCol(delta):
	elap_time += delta
	self.modulate = Color8(0, get_sine(3, 3), get_sine(23, 80), 255)

func get_sine(amp, origin):
	return (sin(elap_time * cycle_speed) * amp) + amp + origin
