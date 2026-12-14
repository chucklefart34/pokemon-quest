extends RefCounted

# The default key also identifies the command passed to the original handlers.
# Physical keys are unique inside a context. Build and gallery controls can
# reuse gameplay keys because they take over input while open.
const PAGES = [
	["Movement & combat","play",[
		[KEY_W,"Forward"],[KEY_S,"Back"],[KEY_A,"Left"],[KEY_D,"Right"],
		[KEY_SPACE,"Attack"],[KEY_Q,"Special"],[KEY_SHIFT,"Dodge"],[KEY_R,"Move type"]]],
	["Team & Auto","play",[
		[KEY_1,"Leader 1"],[KEY_KP_1,"Leader 1 alt"],[KEY_2,"Leader 2"],[KEY_KP_2,"Leader 2 alt"],
		[KEY_3,"Leader 3"],[KEY_KP_3,"Leader 3 alt"],[KEY_TAB,"Cycle lead"],[KEY_F,"Auto battle"]]],
	["Base camp","play",[
		[KEY_E,"Interact"],[KEY_C,"Recruits"],[KEY_V,"Gallery"],[KEY_B,"Build mode"],
		[KEY_BRACKETLEFT,"Prev. stage"],[KEY_BRACKETRIGHT,"Next stage"],[KEY_ENTER,"Expedition"]]],
	["Menus & results","menu",[
		[KEY_ESCAPE,"Back"],[KEY_C,"Close menu"],[KEY_LEFT,"Prev. page"],[KEY_RIGHT,"Next page"]]],
	["Building","build",[
		[KEY_1,"Garden"],[KEY_2,"Yard"],[KEY_3,"Windmill"],[KEY_R,"Rotate"],
		[KEY_LEFT,"Prev. plot"],[KEY_RIGHT,"Next plot"],[KEY_U,"Upgrade"],[KEY_ENTER,"Place"]]],
	["Building shortcuts","build",[
		[KEY_KP_ENTER,"Place alt"],[KEY_B,"Exit build"],[KEY_ESCAPE,"Cancel"]]],
	["Model gallery","gallery",[
		[KEY_LEFT,"Previous"],[KEY_RIGHT,"Next"],[KEY_A,"Turn left"],[KEY_D,"Turn right"],
		[KEY_SPACE,"Spin"],[KEY_G,"Grid"],[KEY_S,"Shiny"],[KEY_H,"Edges"]]],
	["Gallery regions","gallery",[
		[KEY_N,"Kanto"],[KEY_J,"Johto"],[KEY_O,"Hoenn"],[KEY_I,"Sinnoh"],
		[KEY_U,"Unova"],[KEY_K,"Kalos"],[KEY_L,"Alola"],[KEY_E,"Galar"]]],
	["Gallery shortcuts","gallery",[
		[KEY_P,"Paldea"],[KEY_ESCAPE,"Close"],[KEY_V,"Close alt"]]]
]

var path = "user://keybinds.cfg"
var mapping = {}
var labels = {}

func _init():
	for page in PAGES:
		var context = page[1]
		if not labels.has(context):
			labels[context] = {}
		for row in page[2]:
			labels[context][row[0]] = row[1]
	load_keys()

func defaults():
	var result = {}
	for context in labels:
		result[context] = {}
		for command in labels[context]:
			result[context][command] = command
	return result

func load_keys():
	mapping = defaults()
	var config = ConfigFile.new()
	if config.load(path)!=OK:
		return
	for context in mapping:
		var saved = {}
		for command in mapping[context]:
			var code = config.get_value(context,str(command),command)
			if typeof(code)!=TYPE_INT or code<=0 or code>=KEY_UNKNOWN or saved.values().has(code):
				break
			saved[command] = code
		if saved.size()==mapping[context].size():
			mapping[context] = saved

func save_keys(next: Dictionary) -> bool:
	var config = ConfigFile.new()
	for context in next:
		for command in next[context]:
			config.set_value(context,str(command),next[context][command])
	if config.save(path)!=OK:
		return false
	mapping = next
	return true

func resolve(context: String, code: int) -> int:
	var command = mapping[context].find_key(code)
	return 0 if command==null else command

func assign(context: String, command: int, code: int) -> bool:
	if not mapping.has(context) or not mapping[context].has(command) or code<=0 or code>=KEY_UNKNOWN:
		return false
	var next = mapping.duplicate(true)
	var other = resolve(context,code)
	if other:
		next[context][other] = mapping[context][command]
	next[context][command] = code
	return save_keys(next)

func held(command: int, context = "play") -> bool:
	return Input.is_physical_key_pressed(mapping[context][command])

func key_text(code: int) -> String:
	var local = code
	if DisplayServer.get_name() in ["Windows","macOS","X11","Wayland"]:
		local = DisplayServer.keyboard_get_keycode_from_physical(code)
	var caption = OS.get_keycode_string(local if local else code)
	if caption.is_empty():
		return "Key %d" % code
	return caption.replace("Kp ","Num ").replace("Kp Enter","Num Enter").replace("Escape","Esc").replace("BracketLeft","[").replace("BracketRight","]")

func title(command: int, context = "play") -> String:
	return key_text(mapping[context][command])

