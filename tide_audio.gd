extends Node

var bank = {}
var players = {}
var music = AudioStreamPlayer.new()
var effects_volume = 70
var music_volume = 35
const RATE = 22050
const TUNES = {
	"tap":[660,880], "back":[660,440], "pickup":[880,1318], "stone":[659,988,1318],
	"shiny":[1047,1568,2093,1318,1760,2637,2093], "recruit":[523,659,784,1047],
	"clear":[392,523,659,784,659,784,1047,1318], "hit":[184,92], "special":[262,392,523,784],
	"dodge":[784,1175], "perfect":[784,988,1568], "boss":[196,147,98], "start":[392,494,587,784],
	"cook":[330,392,440,659,880], "equip":[523,784], "defeat":[392,330,294,196]
}

func _ready():
	add_child(music)
	for key in TUNES:
		var step = 0.073
		if key in ["tap","back","hit","pickup","dodge"]:
			step = 0.037
		elif key in ["clear","boss","defeat"]:
			step = 0.13
		bank[key] = render(TUNES[key],step,key)
		var player = AudioStreamPlayer.new()
		player.max_polyphony = 6 if key=="shiny" else 3
		player.stream = bank[key]
		add_child(player)
		players[key] = player
	bank.camp = render([523,0,659,784,0,659,587,0,440,523,659,0,587,0,392,0,523,0,784,880,0,784,659,0,587,659,523,0,392,0,494,0],0.32,"camp")
	bank.field = render([294,440,587,0,523,440,392,440,330,494,659,587,0,494,440,0,294,440,587,784,659,587,523,440,392,330,440,0,523,494,440,330],0.21,"field")
	levels(70,35)
	track(false)

func render(notes,step,key):
	var loop = key=="camp" or key=="field"
	var stride = int(RATE*step)
	var length = stride*notes.size()
	var samples = PackedByteArray()
	samples.resize(length*2)
	for i in range(length):
		var j = floori(float(i)/stride)
		var f = notes[j]
		var t = float(i%stride)/stride
		var phase = TAU*f*t*step
		var value = (sin(phase)+0.21*sin(phase*2.01)+0.09*sin(phase*3))*minf(1,t*14)*(1-t)*(1-t)
		if loop:
			var beat = float(i%(stride*4))/(stride*4)
			var root = [131,110,87,98][floori(j/4.0)%4] if key=="camp" else [147,131,110,98][floori(j/4.0)%4]
			value += 0.54*sin(TAU*root*beat*step*4)*sin(PI*beat)
		samples.encode_s16(i*2,clampi(roundi(value*17600),-32767,32767))
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = samples
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = length
	return stream

func track(field):
	var next = bank.field if field else bank.camp
	if music.stream!=next:
		music.stream = next
		music.play()

func levels(fx,bgm):
	effects_volume = int(fx)
	music_volume = int(bgm)
	music.volume_db = linear_to_db(maxf(0.00001,bgm/100.0))-12
	for key in players:
		players[key].volume_db = linear_to_db(maxf(0.00001,fx/100.0))-(3 if key=="shiny" else (14 if key in ["hit","tap","pickup"] else 8))

func cue(key):
	if effects_volume>0 and players.has(key):
		players[key].play()

func _exit_tree():
	music.stop()
	music.stream = null
	for player in players.values():
		player.stop()
		player.stream = null
	bank.clear()
