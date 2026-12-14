extends Node

const CUES = ["tap","back","pickup","stone","shiny","recruit","clear","hit","combo","finish","hurt","special","dodge","perfect","boss","start","cook","equip","defeat","switch","advantage","break","guard","chest","warning","trail","evolution","flame","splash","spark","chime","crush","slice","shade"]
const TIMBRES = {
	"fire":"flame","water":"splash","ice":"chime","electric":"spark",
	"rock":"crush","ground":"crush","fighting":"crush","normal":"slice",
	"ghost":"shade","dark":"shade","poison":"shade","psychic":"chime",
	"fairy":"chime","dragon":"flame","steel":"spark","bug":"slice",
	"grass":"slice","flying":"slice"
}
const PRIORITY = {"shiny":1.15,"recruit":0.55,"clear":1.2,"perfect":0.45,"defeat":0.9,"evolution":0.95}
var players = {}
var tracks = {}
var mix = {}
var last = {}
var effects_volume = 70
var music_volume = 35
var current = ""
var duck = 0.0
var gain = 1.0
var variation = 0
# The dummy backend has no mixer to drain queued playbacks on shutdown.
var output_enabled = DisplayServer.get_name()!="headless"

func make_voice(key):
	var path = "res://audio/generated/"+key+".wav"
	var stream
	if key=="shiny":
		var sample = JSON.parse_string(FileAccess.get_file_as_string("res://data/shiny.json"))
		if sample is Dictionary:
			stream = AudioStreamMP3.new()
			stream.data = Marshalls.base64_to_raw(sample.mp3)
			stream.loop = false
	if stream==null and ResourceLoader.exists(path):
		stream = load(path)
	if stream==null:
		return null
	var voice = AudioStreamPlayer.new()
	voice.stream = stream
	voice.volume_db = -80
	add_child(voice)
	return voice

func _ready():
	for key in CUES:
		var voice = make_voice(key)
		if voice:
			voice.max_polyphony = 1 if key in ["warning","tap","pickup","hurt"] else 2
			players[key] = voice
	for key in ["camp","field","boss_theme"]:
		var voice = make_voice(key)
		if voice:
			var clip = voice.stream as AudioStreamWAV
			clip.loop_end = int(clip.get_length()*clip.mix_rate+0.5)
			clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
			tracks[key] = voice
			mix[key] = 0.0
	levels(70,35)
	track(false)

func track(field,boss=false):
	var key = ("boss_theme" if boss else "field") if field else "camp"
	if current==key or not tracks.has(key):
		return
	current = key
	if output_enabled and not tracks[key].playing:
		tracks[key].play()

func _process(delta):
	duck = maxf(0,duck-delta)
	gain = move_toward(gain,0.36 if duck>0 else 1.0,delta*(12 if duck>0 else 1.7))
	for key in tracks:
		var voice = tracks[key]
		mix[key] = move_toward(mix[key],1.0 if current==key else 0.0,delta*1.9)
		if mix[key]==0 and key!=current:
			if voice.playing:
				voice.stop()
			continue
		voice.volume_db = linear_to_db(maxf(0.00001,music_volume*0.006*mix[key]*gain))

func levels(fx,bgm):
	effects_volume = clampi(int(fx),0,100)
	music_volume = clampi(int(bgm),0,100)
	for key in players:
		var trim = 7 if PRIORITY.has(key) else (16 if key in ["tap","back","pickup","hit","combo","warning","hurt"] else 11)
		players[key].volume_db = linear_to_db(maxf(0.00001,effects_volume/100.0))-trim
	_process(0.0)

func cue(key):
	if effects_volume==0 or not players.has(key):
		return
	var now = Time.get_ticks_msec()
	var gap = 240 if key in ["warning","recruit","break","guard","advantage"] else 65
	if key!="shiny" and now-last.get(key,-1000)<gap:
		return
	last[key] = now
	duck = maxf(duck,PRIORITY.get(key,0.0))
	var voice = players[key]
	if key in ["hit","combo","hurt","pickup","slice","break"]:
		variation = (variation+1)%5
		voice.pitch_scale = [1.0,1.045,0.97,1.07,0.99][variation]
	if output_enabled:
		voice.play()

func element(kind):
	cue(TIMBRES.get(kind,"slice"))

func _exit_tree():
	for voice in players.values()+tracks.values():
		voice.stop()
		voice.stream = null
	players.clear()
	tracks.clear()
